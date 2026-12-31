var/global/list/sounds_cache = list()

/client/proc/play_sound(S as sound)
	set category = "Fun"
	set name = "Play Global Sound"
	if(!check_rights(R_SOUNDS))	return

	var/sound/uploaded_sound = sound(S, repeat = 0, wait = 1, channel = sound_channels.admin_channel)
	uploaded_sound.priority = 250

	sounds_cache += S

	if(alert("Song: [S]\n.", "Confirmation request" ,"Play", "Cancel") == "Cancel")
		return

	log_admin("[key_name(src)] played sound [S]")
	message_admins("[key_name_admin(src)] played sound [S]", 1)
	for(var/mob/M in global.player_list)
		if(M.get_preference_value(/datum/client_preference/play_admin_midis) == PREF_YES)
			sound_to(M, uploaded_sound)

	SSstatistics.add_field_details("admin_verb","PGS") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/play_local_sound(S as sound)
	set category = "Fun"
	set name = "Play Local Sound"
	if(!check_rights(R_SOUNDS))	return

	log_admin("[key_name(src)] played a local sound [S]")
	message_admins("[key_name_admin(src)] played a local sound [S]", 1)
	playsound(get_turf(src.mob), S, 50, 0, 0)
	SSstatistics.add_field_details("admin_verb","PLS") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!


/client/proc/play_server_sound()
	set category = "Fun"
	set name = "Play Server Sound"
	if(!check_rights(R_SOUNDS))	return

	var/list/sounds = list("sound/items/bikehorn.ogg","sound/effects/siren.ogg")
	sounds += sounds_cache	

	var/melody = input("Select a sound from the server to play", "Server sound list") as null|anything in sounds

	if(!melody)	
		return
		
	play_sound(melody)
	SSstatistics.add_field_details("admin_verb","PSS") //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

// Plays an uploaded MIDI through the instrument samples, heard only near where it plays: here, or on a nearby DAW.
/client/proc/play_midi(F as file)
	set category = "Fun"
	set name = "Play MIDI"
	if(!check_rights(R_SOUNDS))
		return
	var/datum/midi_song/song = load_midi_file(F, mob)
	if(!song)
		return
	var/file_name = song.name

	var/turf/here = get_turf(mob)
	if(!here)
		return
	var/list/spots = list("Right here" = null)
	for(var/obj/structure/daw/daw in range(world.view, here))
		spots["[daw] at [daw.x],[daw.y]"] = daw
	var/spot = "Right here"
	if(length(spots) > 1)
		spot = input("Where should it play from?", "Play MIDI") as null|anything in spots
		if(!spot)
			return
	var/range = input("How many tiles away can it be heard? (1-30)", "Play MIDI", 15) as null|num
	if(!range)
		return
	range = clamp(round(range), 1, 30)

	var/obj/structure/daw/daw = spots[spot]
	if(QDELETED(daw))
		daw = null
	if(daw)
		daw.range = range
		daw.load_track(song.name, "MIDI", song)
		daw.play()
	else
		var/datum/midi_playback/playback = new(song, new /obj/abstract/midi_speaker(here), range)
		playback.start()
	log_admin("[key_name(src)] played MIDI [file_name] at [here.x],[here.y],[here.z] ([range] tiles)")
	message_admins("[key_name_admin(src)] played MIDI [file_name] at [get_area(here)] ([range] tiles)", 1)
	SSstatistics.add_field_details("admin_verb","PMIDI")

// Stops any DAW or admin MIDI that is playing, picked from a list.
/client/proc/stop_midi()
	set category = "Fun"
	set name = "Stop DAW or MIDI"
	if(!check_rights(R_SOUNDS))
		return
	var/list/choices = list()
	for(var/obj/structure/daw/daw in global.daws)
		if(daw.track_name && (daw.playback?.playing || daw.audio_token))
			choices["[daw.track_name] on [daw] at [get_area(daw)] ([daw.x],[daw.y],[daw.z])"] = daw
	for(var/datum/midi_playback/playback in global.midi_playbacks)
		if(!istype(playback.source, /obj/structure/daw))
			var/turf/T = get_turf(playback.source)
			choices["[playback.song.name] at [get_area(T)] ([T?.x],[T?.y],[T?.z])"] = playback
	if(!length(choices))
		to_chat(src, SPAN_NOTICE("Nothing is playing."))
		return
	var/list/everything = choices.Copy()
	if(length(choices) > 1)
		choices = list("All of them" = null) + choices
	var/choice = input("What should stop?", "Stop DAW or MIDI") as null|anything in choices
	if(!choice)
		return
	for(var/key in (choices[choice] ? list(choice) : everything))
		var/datum/target = everything[key]
		if(istype(target, /obj/structure/daw))
			var/obj/structure/daw/daw = target
			daw.stop()
		else if(istype(target, /datum/midi_playback))
			var/datum/midi_playback/playback = target
			playback.stop()
	log_admin("[key_name(src)] stopped: [choice]")
	message_admins("[key_name_admin(src)] stopped: [choice]", 1)
