// Species with gluttony (yinglets: anything smaller than them, baxxid: anything at all) could swallow
// anything whole including other players. This is a check to ensure it doesnt happen to actual players
// or their bodies. This is a simple override method used in valsalia mods if valsalia is called
/mob/living/human/can_devour(atom/movable/victim, silent = FALSE)
	var/mob/living/victim_mob = victim
	// ckey: a player is in it now. last_ckey: a player has been in it (corpses, disconnected players).
	// mind key: a player's mind belongs to it (e.g. while they're ghosted)
	if(istype(victim_mob) && (victim_mob.ckey || victim_mob.last_ckey || victim_mob.mind?.key))
		if(!silent)
			to_chat(src, SPAN_WARNING("You can't devour \the [victim]!"))
		return FALSE
	return ..()
