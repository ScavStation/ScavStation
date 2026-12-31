#define DAW_STOPPED 0
#define DAW_PLAYING 1
#define DAW_PAUSED 2
#define DAW_MAX_UPLOAD_SIZE 20971520

var/global/list/daws = list()

// An instrument anyone can use: load a MIDI or audio file, then play, pause or stop it. Heard only nearby.
/obj/structure/daw
	name = "digital audio workstation"
	desc = "Cutting edge music technology, straight from the 90s."
	icon = 'icons/obj/structures/daw.dmi'
	icon_state = "daw"
	anchored = TRUE
	density = TRUE
	var/range = 12
	var/volume = 50
	var/state = DAW_STOPPED
	var/locked = FALSE
	var/looping = FALSE

	var/track_name
	var/track_source
	var/datum/midi_song/midi_song
	var/audio_file
	var/audio_length = 0

	var/datum/midi_playback/playback
	var/datum/sound_token/daw/audio_token
	var/played_before = 0
	var/resumed_at = 0

	var/next_load = 0

/obj/structure/daw/Initialize()
	. = ..()
	global.daws += src

/obj/structure/daw/Destroy()
	global.daws -= src
	stop()
	midi_song = null
	audio_file = null
	return ..()

/obj/structure/daw/on_update_icon()
	. = ..()
	icon_state = state == DAW_PLAYING ? "daw-playing" : "daw"

/obj/structure/daw/get_examine_strings(mob/user, distance, infix, suffix)
	. = ..()
	if(track_name)
		. += "The display reads \"[track_name]\"[state == DAW_PLAYING ? ", and it's playing" : ""]."
	else
		. += "Nothing is loaded on it."

/obj/structure/daw/attack_hand(mob/user)
	SHOULD_CALL_PARENT(FALSE)
	ui_interact(user)
	return TRUE

/obj/structure/daw/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null, force_open = 1)
	var/position = get_position()
	var/list/data = list(
		"track" = track_name || "Nothing loaded",
		"source" = track_source,
		"has_track" = !!track_name,
		"playing" = state == DAW_PLAYING,
		"paused" = state == DAW_PAUSED,
		"position" = daw_time_text(position),
		"length" = audio_length ? daw_time_text(audio_length) : (midi_song ? daw_time_text(midi_song.length) : null),
		"volume" = volume,
		"looping" = looping,
		"locked" = locked,
		"is_admin" = is_daw_admin(user)
	)
	ui = SSnano.try_update_ui(user, src, ui_key, ui, data, force_open)
	if(!ui)
		ui = new(user, src, ui_key, "daw.tmpl", "Digital Audio Workstation", 400, 380)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update(TRUE)

/obj/structure/daw/OnTopic(mob/user, href_list, datum/topic_state/topic_state)
	if(href_list["lock"])
		if(is_daw_admin(user))
			locked = !locked
			log_and_message_admins("[locked ? "locked" : "unlocked"] \the [src].", user, get_turf(src))
		return TOPIC_REFRESH
	if(locked && !is_daw_admin(user))
		to_chat(user, SPAN_WARNING("\The [src] has been locked by staff."))
		return TOPIC_HANDLED

	if(href_list["play"])
		play()
	else if(href_list["pause"])
		pause()
	else if(href_list["stop"])
		stop()
	else if(href_list["restart"])
		restart()
	else if(href_list["loop"])
		set_looping(!looping)
	else if(href_list["volume"])
		set_volume(text2num(href_list["volume"]))
	else if(href_list["upload"])
		upload_file(user)
	SSnano.update_uis(src)
	return TOPIC_REFRESH

/obj/structure/daw/proc/is_daw_admin(mob/user)
	return user?.client && check_rights(R_ADMIN|R_MOD, FALSE, user.client)

// How far into the loaded track it is, in deciseconds.
/obj/structure/daw/proc/get_position()
	if(playback)
		return playback.get_position()
	if(state == DAW_STOPPED)
		return 0
	. = played_before + (state == DAW_PLAYING ? world.time - resumed_at : 0)
	if(looping && audio_length)
		. -= round(. / audio_length) * audio_length

/obj/structure/daw/proc/play()
	if(!track_name)
		return
	if(state == DAW_PAUSED)
		state = DAW_PLAYING
		if(playback)
			playback.resume()
		else if(audio_token)
			resumed_at = world.time
			audio_token.Unpause()
		update_icon()
		return
	if(state == DAW_PLAYING)
		return
	if(midi_song)
		playback = new(midi_song, src, range)
		playback.volume = volume
		playback.looping = looping
		playback.start()
	else if(audio_file)
		var/sound/track = sound(audio_file)
		track.volume = volume / 2
		track.falloff = 3
		track.environment = 0
		played_before = 0
		resumed_at = world.time
		audio_token = new(src, "daw_[sequential_id(/obj/structure/daw)]", track, range, TRUE, /datum/client_preference/play_instruments)
		if(!audio_length)
			INVOKE_ASYNC(src, PROC_REF(measure_audio_length), audio_token)
	state = DAW_PLAYING
	START_PROCESSING(SSobj, src)
	update_icon()

/obj/structure/daw/proc/pause()
	if(state != DAW_PLAYING)
		return
	state = DAW_PAUSED
	if(playback)
		playback.pause()
	else if(audio_token)
		played_before += world.time - resumed_at
		audio_token.Pause()
	update_icon()

// Stops the song and removes it, so it has to be loaded again.
/obj/structure/daw/proc/stop()
	halt()
	track_name = null
	track_source = null
	midi_song = null
	audio_file = null
	audio_length = 0

/obj/structure/daw/proc/restart()
	if(!track_name)
		return
	halt()
	play()

// Silences the song but keeps it loaded.
/obj/structure/daw/proc/halt()
	state = DAW_STOPPED
	QDEL_NULL(playback)
	QDEL_NULL(audio_token)
	played_before = 0
	STOP_PROCESSING(SSobj, src)
	if(!QDELETED(src))
		update_icon()

/obj/structure/daw/proc/set_looping(new_looping)
	if(audio_token)
		played_before = get_position() // Counts from the current pass, so turning loop off ends at the right time.
		resumed_at = world.time
	looping = new_looping
	if(playback)
		playback.looping = looping
	if(audio_token)
		audio_token.PrivUpdateListeners()

/obj/structure/daw/proc/set_volume(new_volume)
	if(!isnum(new_volume))
		return
	volume = clamp(round(new_volume), 0, 100)
	if(playback)
		playback.volume = volume
	if(audio_token)
		audio_token.SetVolume(volume / 2)

// Stops the song once it finishes, leaving it loaded to restart.
/obj/structure/daw/Process()
	if(state == DAW_STOPPED)
		return PROCESS_KILL
	if(playback ? !playback.playing : (audio_length && !looping && get_position() >= audio_length))
		halt()
		SSnano.update_uis(src)
		return PROCESS_KILL

// Swaps in a new track, ready to play.
/obj/structure/daw/proc/load_track(name, source, datum/midi_song/song, audio, length = 0)
	halt()
	track_name = name
	track_source = source
	midi_song = song
	audio_file = audio
	audio_length = length

/obj/structure/daw/proc/upload_file(mob/user)
	if(!can_load(user))
		return
	var/file = input(user, "Pick a .mid, .ogg, .mp3 or .wav file to play.", "[src]") as null|file
	if(!file || !can_load(user))
		return
	next_load = world.time + 5 SECONDS
	var/file_name = "[file]"
	var/extension = lowertext(copytext(file_name, findlasttext(file_name, ".")))
	if(extension in list(".ogg", ".mp3", ".wav"))
		if(length(file) > DAW_MAX_UPLOAD_SIZE)
			to_chat(user, SPAN_WARNING("[file_name] is over [DAW_MAX_UPLOAD_SIZE / 1048576] MB."))
			return
		load_track(file_name, "Audio file", null, file)
	else
		var/datum/midi_song/song = load_midi_file(file, user)
		if(!song || QDELETED(src))
			return
		load_track(song.name, "MIDI", song)
	log_and_message_admins("loaded [file_name] into \the [src].", user, get_turf(src))
	play()

/obj/structure/daw/proc/can_load(mob/user)
	if(QDELETED(src) || CanUseTopic(user) != STATUS_INTERACTIVE)
		return FALSE
	if(world.time < next_load)
		to_chat(user, SPAN_WARNING("\The [src] is busy, give it a moment."))
		return FALSE
	return TRUE

// Asks a listening client how long the audio file is, retrying until someone can answer.
/obj/structure/daw/proc/measure_audio_length(datum/sound_token/daw/token)
	for(var/attempt in 1 to 60)
		sleep(1 SECOND)
		if(QDELETED(src) || audio_token != token || audio_length)
			return
		for(var/mob/listener in token.listeners)
			var/list/playing = listener.client?.SoundQuery()
			if(audio_token != token)
				return
			for(var/sound/query in playing)
				if(query.channel == token.sound.channel && query.len > 0)
					audio_length = query.len * 10
					SSnano.update_uis(src)
					return

/proc/daw_time_text(deciseconds)
	var/seconds = round(deciseconds / 10)
	return "[round(seconds / 60)]:[pad_left("[seconds % 60]", 2, "0")]"

// Keeps a channel for pause, volume and loop changes, and starts late listeners at the current spot.
/datum/sound_token/daw
	var/obj/structure/daw/daw

/datum/sound_token/daw/New(atom/source, sound_id, sound/sound, range, prefer_mute, datum/client_preference/preference)
	daw = source
	sound.repeat = TRUE // Only looping sounds get a channel of their own.
	..(source, sound_id, sound, range, prefer_mute, preference)

/datum/sound_token/daw/PrivUpdateListener(atom/listener, update_sound = TRUE)
	sound.repeat = daw?.looping
	// Before a looped file's length is known, late listeners start it from the top.
	sound.offset = (!update_sound && daw && (daw.audio_length || !daw.looping)) ? daw.get_position() / 10 : 0
	return ..()

/datum/sound_token/daw/Destroy()
	daw = null
	return ..()

#undef DAW_STOPPED
#undef DAW_PLAYING
#undef DAW_PAUSED
#undef DAW_MAX_UPLOAD_SIZE
