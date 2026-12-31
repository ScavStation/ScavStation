#define MIDI_MAX_VOICES 64
#define MIDI_MAX_HOLD 80
#define MIDI_RELEASE 4
#define MIDI_DRUM_RING 15
#define MIDI_FADE_STEPS 3
#define MIDI_DRUM_CHANNEL 9

var/global/list/midi_playbacks = list()
var/global/list/midi_instruments = list()

// One shared, ready-to-play copy of each instrument used by MIDI playback.
/proc/get_midi_instrument(path)
	var/datum/instrument/instrument = global.midi_instruments[path]
	if(!instrument)
		instrument = new path
		instrument.create_full_sample_deviation_map()
		global.midi_instruments[path] = instrument
	return instrument

// The closest sampled instrument for a General MIDI program (0-127), or null for ones that are skipped.
/proc/gm_program_instrument(program)
	switch(program)
		if(0, 1, 3)
			return /datum/instrument/piano/grand_piano
		if(2, 4, 5)
			return /datum/instrument/piano/crisis_brightpiano_uni
		if(6)
			return /datum/instrument/piano/harpsichord
		if(7)
			return /datum/instrument/piano/crisis_harpsichord
		if(8, 9, 14, 96 to 103, 112)
			return /datum/instrument/chromatic/celeste
		if(10, 108)
			return /datum/instrument/chromatic/musicbox1
		if(11 to 13, 113, 114)
			return /datum/instrument/chromatic/vibraphone1
		if(15, 24, 45, 46, 107)
			return /datum/instrument/guitar/nylon_crisis
		if(16 to 18, 88 to 95)
			return /datum/instrument/organ/crisis_hammond
		if(19, 52 to 54)
			return /datum/instrument/organ/crisis_church
		if(20, 21, 109)
			return /datum/instrument/organ/crisis_accordian
		if(22)
			return /datum/instrument/organ/crisis_harmonica
		if(23)
			return /datum/instrument/organ/crisis_tango_accordian
		if(25, 104 to 106)
			return /datum/instrument/guitar/steel_crisis
		if(26, 27, 29 to 31)
			return /datum/instrument/guitar/clean_crisis
		if(28, 115 to 119)
			return /datum/instrument/guitar/muted_crisis
		if(32 to 39, 43, 47)
			return /datum/instrument/bass/fingered_bass
		if(40 to 42, 44, 48 to 51, 110)
			return /datum/instrument/strings/violin
		if(55, 60 to 67)
			return /datum/instrument/brass/crisis_section
		if(56, 59)
			return /datum/instrument/brass/crisis_trumpet
		if(57, 58)
			return /datum/instrument/brass/crisis_trombone
		if(68 to 79, 82, 83, 111)
			return /datum/instrument/woodwind/flute
		if(80)
			return /datum/instrument/tones/square_wave
		if(81, 84, 86, 87)
			return /datum/instrument/tones/saw_wave
		if(85)
			return /datum/instrument/tones/sine_wave
	return null

// Sound player whose hearing range is set when it is made.
/datum/sound_player/midi/New(obj/where, datum/instrument/what, new_range)
	if(new_range)
		range = new_range
	..(where, what)

// Invisible spot a MIDI plays from when it isn't played from a DAW. Deletes itself when the song stops.
/obj/abstract/midi_speaker
	name = "music"

// Plays a MIDI song from one object, heard only by those within range, until it ends or is stopped.
/datum/midi_playback
	var/datum/midi_song/song
	var/atom/movable/source
	var/datum/sound_player/midi/player
	var/volume = 50
	var/mix_gain = 1
	var/next_note = 1
	var/start_time
	var/playing = FALSE
	var/paused = FALSE
	var/looping = FALSE
	var/paused_at

/datum/midi_playback/New(datum/midi_song/song, atom/movable/source, range = 15)
	src.song = song
	src.source = source
	player = new(source, get_midi_instrument(/datum/instrument/piano/grand_piano), range)
	player.song.available_channels = MIDI_MAX_VOICES
	// Every note is a full sample, so busy songs are turned down by how many notes usually sound at once.
	var/sounding_time = 0
	for(var/list/note in song.notes)
		sounding_time += note[3] == MIDI_DRUM_CHANNEL ? MIDI_DRUM_RING : min(note[2], MIDI_MAX_HOLD) + MIDI_RELEASE
	mix_gain = 0.75 / sqrt(max(sounding_time / max(song.length, 1), 1))

/datum/midi_playback/Destroy()
	stop()
	song = null
	source = null
	return ..()

/datum/midi_playback/proc/start()
	if(playing)
		return
	playing = TRUE
	start_time = world.time
	global.midi_playbacks |= src
	player.event_manager.activate()
	source.update_icon()
	addtimer(CALLBACK(src, PROC_REF(play_loop)), 0)

// Freezes the song where it is and cuts off the notes still sounding.
/datum/midi_playback/proc/pause()
	if(!playing || paused)
		return
	paused = TRUE
	paused_at = world.time
	for(var/datum/musical_event/event in player.event_manager.events)
		event.destroy_sound()
	player.event_manager.events.Cut()

/datum/midi_playback/proc/resume()
	if(!playing || !paused)
		return
	start_time += world.time - paused_at
	paused = FALSE

// How far into the song it is, in deciseconds.
/datum/midi_playback/proc/get_position()
	if(!playing)
		return 0
	return (paused ? paused_at : world.time) - start_time

// Silences every note at once and cleans up.
/datum/midi_playback/proc/stop()
	if(!playing)
		return
	playing = FALSE
	global.midi_playbacks -= src
	QDEL_NULL(player)
	if(istype(source, /obj/abstract/midi_speaker))
		qdel(source)
	else if(!QDELETED(source))
		source.update_icon()

/datum/midi_playback/proc/play_loop()
	var/list/notes = song.notes
	while(playing && !QDELETED(source))
		if(paused)
			sleep(world.tick_lag)
			continue
		var/elapsed = world.time - start_time
		while(next_note <= length(notes))
			var/list/note = notes[next_note]
			if(note[1] > elapsed)
				break
			next_note++
			if(note[1] > elapsed - 10) // Notes more than a second late, from lag, are skipped instead of piling up.
				play_note(note)
		if(looping && elapsed >= song.length) // Start the next pass right as the last note ends.
			start_time += song.length
			next_note = 1
			continue
		if(elapsed > song.length + MIDI_DRUM_RING)
			break
		sleep(world.tick_lag)
	stop()

/datum/midi_playback/proc/play_note(list/note)
	var/channel = note[3]
	var/key = note[4]
	var/instrument_path
	if(channel == MIDI_DRUM_CHANNEL)
		if(key < 35 || key > 81) // Only the standard General MIDI drum keys have samples.
			return
		instrument_path = /datum/instrument/percussion/drum_kit
	else
		instrument_path = gm_program_instrument(note[6])
	if(!instrument_path || player.song.available_channels <= 0)
		return
	var/datum/instrument/instrument = get_midi_instrument(instrument_path)
	var/datum/sample_pair/pair = instrument.sample_map[global.musical_config.n2t(key)]
	var/note_volume = volume * mix_gain * (note[5] / 127) * (note[7] / 127)
	if(!pair || note_volume <= 0)
		return

	var/sound/sound = sound(pair.sample)
	sound.wait = 0
	sound.repeat = 0
	sound.frequency = 2 ** (pair.deviation / 12)
	sound.volume = min(note_volume, 100)
	sound.falloff = player.falloff
	sound.environment = 0
	player.song.available_channels--
	var/datum/sound_token/token = new /datum/sound_token/instrument(source, "midi_[sequential_id(/datum/midi_playback)]", sound, player.range, FALSE, FALSE, player)

	// Drums ring out whole; other notes hold for their length, then fade out quickly.
	if(channel == MIDI_DRUM_CHANNEL)
		player.event_manager.push_event(player, token, MIDI_DRUM_RING, 0)
		return
	var/hold = min(note[2], MIDI_MAX_HOLD)
	for(var/step in 1 to MIDI_FADE_STEPS)
		player.event_manager.push_event(player, token, hold + MIDI_RELEASE * step / MIDI_FADE_STEPS, sound.volume * (MIDI_FADE_STEPS - step) / MIDI_FADE_STEPS)

#undef MIDI_MAX_VOICES
#undef MIDI_MAX_HOLD
#undef MIDI_RELEASE
#undef MIDI_DRUM_RING
#undef MIDI_FADE_STEPS
#undef MIDI_DRUM_CHANNEL
