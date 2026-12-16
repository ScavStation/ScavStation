// Traveller - someone passing through town. Spawned only by the traveller_visit event at a
// "traveller_gate" waypoint (see maps/valSal_port/npc_waypoints.dm), walks in, spends a while
// around the inn and town on a fixed routine, then walks back out the gate they came in by and
// is gone. Like the other townsfolk they never speak - they just add to the crowd ambience.
/mob/living/simple_animal/npc/traveller
	name = "traveller"
	desc = "Road-dusty and footsore, just passing through."
	icon = 'mods/valsalia/icons/mobs/merchants/travelling_merchant.dmi' // Placeholder until a dedicated traveller sheet exists - needs a "world" state.
	icon_state = ICON_STATE_WORLD
	max_health = 60
	anchored = TRUE // Players can't shove, drag or swap places with them; they still walk under their own power (see _npc.dm)
	wander_radius = 4
	// Morning and night at the inn; daytime and afternoon drifting between the inn and the streets.
	schedule = list(
		"sunrise" = "inn",
		"daytime" = list("inn", "town_outside"),
		"sunset"  = list("inn", "town_outside"),
		"night"   = "inn"
	)
	var/static/list/traveller_descs = list(
		"Road-dusty and footsore, just passing through.",
		"A weary wayfarer with a heavy pack and an eye on the weather.",
		"A pilgrim of some sort, staff in hand, stopping only long enough to rest.",
		"Someone from far off, taking in the town with open curiosity.",
		"A hard-travelled sort with mud to the knees and coin to spend."
	)
	var/leaving_town = FALSE

/mob/living/simple_animal/npc/traveller/Initialize()
	. = ..()
	desc = pick(traveller_descs)

// How long until we pack up and head back out the gate. Set by whatever spawned us.
/mob/living/simple_animal/npc/traveller/proc/set_departure(delay)
	addtimer(CALLBACK(src, PROC_REF(depart)), delay)

// Drop the routine and walk back to the gate we arrived at (mapped_turf - where we were spawned).
/mob/living/simple_animal/npc/traveller/proc/depart()
	if(QDELETED(src) || stat == DEAD || leaving_town)
		return
	leaving_town = TRUE
	schedule = null // update_schedule() is a no-op without one.
	release_seat()
	current_anchor = mapped_turf
	npc_walk_to(mapped_turf)
	// Safety net if the road out is blocked for good - don't leave them stranded forever.
	addtimer(CALLBACK(src, PROC_REF(leave_town)), 5 MINUTES)

/mob/living/simple_animal/npc/traveller/on_arrived()
	if(leaving_town && get_turf(src) == mapped_turf)
		leave_town()

/mob/living/simple_animal/npc/traveller/proc/leave_town()
	if(QDELETED(src) || stat == DEAD)
		return
	visible_message(SPAN_NOTICE("\The [src] heads off down the road."))
	qdel(src)
