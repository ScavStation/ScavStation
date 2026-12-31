#define MIDI_MAX_FILE_SIZE 524288
#define MIDI_MAX_NOTES 30000
#define MIDI_MAX_LENGTH (20 MINUTES)

#define MIDI_EVENT_NOTE_ON 1
#define MIDI_EVENT_NOTE_OFF 2
#define MIDI_EVENT_PROGRAM 3
#define MIDI_EVENT_VOLUME 4
#define MIDI_EVENT_TEMPO 5

#define MIDI_READ16(B, P) (B[P] * 256 + B[(P) + 1])
#define MIDI_READ32(B, P) (((B[P] * 256 + B[(P) + 1]) * 256 + B[(P) + 2]) * 256 + B[(P) + 3])

// A MIDI file turned into notes, each one list(start, duration, channel, key, velocity, program, volume) with times in deciseconds.
/datum/midi_song
	var/name
	var/list/notes = list()
	var/length = 0
	var/error

/datum/midi_song/New(file, name)
	src.name = name
	if(length(file) > MIDI_MAX_FILE_SIZE)
		error = "the file is over [MIDI_MAX_FILE_SIZE / 1024] KB"
		return
	var/list/bytes = file2bytes(file)
	error = bytes ? parse(bytes) : "the file could not be read"
	if(!error && !length(notes))
		error = "the file has no notes"

// Turns an uploaded file into a song, telling the user and returning null if it isn't a playable MIDI.
/proc/load_midi_file(file, mob/user)
	if(!file)
		return null
	var/file_name = "[file]"
	var/extension = lowertext(copytext(file_name, findlasttext(file_name, ".")))
	if(extension != ".mid" && extension != ".midi")
		to_chat(user, SPAN_WARNING("[file_name] isn't a .mid file."))
		return null
	var/datum/midi_song/song = new(file, file_name)
	if(song.error)
		to_chat(user, SPAN_WARNING("Couldn't load [file_name]: [song.error]."))
		return null
	return song

// Reads a file's raw bytes by saving it into a savefile, which exports it as base64.
/proc/file2bytes(file)
	var/savefile/S = new
	S["data"] = file
	var/text = S.ExportText("data")
	var/start = findtext(text, "{\"")
	var/end = findtext(text, "\"}", start)
	if(!start || !end)
		return null
	return base64_to_bytes(copytext(text, start + 2, end))

/proc/base64_to_bytes(text)
	var/static/list/lookup
	if(!lookup)
		lookup = new /list(256)
		var/alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		for(var/i in 1 to 64)
			lookup[text2ascii(alphabet, i) + 1] = i - 1
	var/list/bytes = new /list(round(length(text) * 3 / 4) + 3)
	var/count = 0
	var/buffer = 0
	var/bits = 0
	for(var/i in 1 to length(text))
		var/value = lookup[(text2ascii(text, i) & 255) + 1]
		if(isnull(value))
			continue
		buffer = buffer * 64 + value
		bits += 6
		if(bits >= 8)
			bits -= 8
			var/place = 2 ** bits
			bytes[++count] = round(buffer / place)
			buffer %= place
		if(!(i % 8192))
			CHECK_TICK
	bytes.len = count
	return bytes

// Fills in notes from the file's bytes. Returns an error message, or null on success.
/datum/midi_song/proc/parse(list/B)
	if(length(B) < 14 || ascii2text(B[1]) + ascii2text(B[2]) + ascii2text(B[3]) + ascii2text(B[4]) != "MThd")
		return "it is not a MIDI file"
	var/data_end = length(B)
	B += list(0, 0, 0, 0) // Padding so a cut-off file reads zeroes instead of running off the end.
	var/track_count = MIDI_READ16(B, 11)
	var/division = MIDI_READ16(B, 13)
	var/smpte_ticks_per_second = 0
	if(division & 32768)
		smpte_ticks_per_second = (256 - round(division / 256)) * (division & 255)
		if(!smpte_ticks_per_second)
			return "it has a broken timing header"
	else if(!division)
		return "it has a broken timing header"

	var/list/tracks = list()
	var/pos = 9 + MIDI_READ32(B, 5)
	while(length(tracks) < track_count && pos + 8 <= data_end)
		var/chunk_length = MIDI_READ32(B, pos + 4)
		var/chunk_start = pos + 8
		var/is_track = B[pos] == 77 && B[pos + 1] == 84 && B[pos + 2] == 114 && B[pos + 3] == 107 // "MTrk"
		pos = chunk_start + chunk_length
		if(is_track)
			tracks += list(read_track(B, chunk_start, min(pos, data_end + 1)))
		CHECK_TICK
	if(!length(tracks))
		return "it has no tracks"
	return merge_tracks(tracks, division, smpte_ticks_per_second)

// Reads one track into a list of events, each list(tick, type, channel, a, b).
/datum/midi_song/proc/read_track(list/B, p, track_end)
	var/list/events = list()
	var/tick = 0
	var/status = 0
	while(p < track_end)
		var/byte = 128
		var/delta = 0
		while(byte & 128 && p < track_end)
			byte = B[p++]
			delta = delta * 128 + (byte & 127)
		tick += delta
		if(B[p] & 128)
			status = B[p++]
		switch(status)
			if(255) // Meta event: tempo changes and end of track matter.
				var/meta_type = B[p++]
				var/meta_length = 0
				byte = 128
				while(byte & 128 && p < track_end)
					byte = B[p++]
					meta_length = meta_length * 128 + (byte & 127)
				if(meta_type == 81 && meta_length == 3)
					events += list(list(tick, MIDI_EVENT_TEMPO, 0, (B[p] * 256 + B[p + 1]) * 256 + B[p + 2], 0))
				else if(meta_type == 47)
					break
				p += meta_length
				status = 0
			if(240, 247) // System exclusive, skipped.
				var/sysex_length = 0
				byte = 128
				while(byte & 128 && p < track_end)
					byte = B[p++]
					sysex_length = sysex_length * 128 + (byte & 127)
				p += sysex_length
				status = 0
			if(128 to 239)
				var/channel = status & 15
				switch(status & 240)
					if(128)
						events += list(list(tick, MIDI_EVENT_NOTE_OFF, channel, B[p], 0))
						p += 2
					if(144)
						events += list(list(tick, B[p + 1] ? MIDI_EVENT_NOTE_ON : MIDI_EVENT_NOTE_OFF, channel, B[p], B[p + 1]))
						p += 2
					if(176)
						if(B[p] == 7)
							events += list(list(tick, MIDI_EVENT_VOLUME, channel, B[p + 1], 0))
						p += 2
					if(192)
						events += list(list(tick, MIDI_EVENT_PROGRAM, channel, B[p], 0))
						p += 1
					if(208)
						p += 1
					else
						p += 2
			else // Data with no status to go with it: the rest of the track is unreadable.
				break
		if(length(events) > MIDI_MAX_NOTES * 3)
			break
	return events

// Merges the tracks in time order, turning ticks into deciseconds and pairing each note's start and end.
/datum/midi_song/proc/merge_tracks(list/tracks, division, smpte_ticks_per_second)
	var/list/next_event = new /list(length(tracks))
	for(var/i in 1 to length(tracks))
		next_event[i] = 1
	var/list/programs = new /list(16)
	var/list/volumes = new /list(16)
	for(var/i in 1 to 16)
		programs[i] = 0
		volumes[i] = 100
	var/list/held_notes = list()
	var/ds_per_tick = smpte_ticks_per_second ? 10 / smpte_ticks_per_second : 500000 / division / 100000
	var/last_tick = 0
	var/time = 0
	while(TRUE)
		var/best_track = 0
		var/best_tick
		for(var/i in 1 to length(tracks))
			var/list/track = tracks[i]
			if(next_event[i] <= length(track))
				var/list/candidate = track[next_event[i]]
				if(!best_track || candidate[1] < best_tick)
					best_track = i
					best_tick = candidate[1]
		if(!best_track)
			break
		var/list/track = tracks[best_track]
		var/list/event = track[next_event[best_track]++]
		time += (event[1] - last_tick) * ds_per_tick
		last_tick = event[1]
		if(time > MIDI_MAX_LENGTH)
			break
		var/channel = event[3]
		switch(event[2])
			if(MIDI_EVENT_NOTE_ON)
				var/list/note = list(time, 0, channel, event[4], event[5], programs[channel + 1], volumes[channel + 1])
				notes += list(note)
				var/key = "[channel]-[event[4]]"
				if(!held_notes[key])
					held_notes[key] = list()
				var/list/held = held_notes[key]
				held += list(note)
				if(length(notes) >= MIDI_MAX_NOTES)
					break
			if(MIDI_EVENT_NOTE_OFF)
				var/list/held = held_notes["[channel]-[event[4]]"]
				if(length(held))
					var/list/note = held[1]
					held.Cut(1, 2)
					note[2] = time - note[1]
			if(MIDI_EVENT_PROGRAM)
				programs[channel + 1] = event[4]
			if(MIDI_EVENT_VOLUME)
				volumes[channel + 1] = event[4]
			if(MIDI_EVENT_TEMPO)
				if(!smpte_ticks_per_second && event[4])
					ds_per_tick = event[4] / division / 100000
		CHECK_TICK
	for(var/list/note in notes)
		if(!note[2]) // Never released: give it a short default length.
			note[2] = 5
		length = max(length, note[1] + note[2])

#undef MIDI_MAX_FILE_SIZE
#undef MIDI_MAX_NOTES
#undef MIDI_MAX_LENGTH
#undef MIDI_EVENT_NOTE_ON
#undef MIDI_EVENT_NOTE_OFF
#undef MIDI_EVENT_PROGRAM
#undef MIDI_EVENT_VOLUME
#undef MIDI_EVENT_TEMPO
#undef MIDI_READ16
#undef MIDI_READ32
