// Town guard - stands watch at its post until a hostile-faction mob comes within line of sight,
// then gives chase before returning home
/mob/living/simple_animal/npc/guard
	name = "town guard"
	desc = "A watchful guard, lantern in hand, keeping an eye on the town."
	icon = 'mods/valsalia/icons/mobs/guards/guard.dmi'
	icon_state = "world-1" // Map editor preview only - the real skin is rolled in Initialize()
	faction = "town_guard"
	max_health = 150
	natural_weapon = /obj/item/natural_weapon/guard_blade
	ai = /datum/mob_controller/aggressive/guard
	move_intents = list(
		/decl/move_intent/walk/animal,
		/decl/move_intent/run/animal
	)
	base_movement_delay = 1
	wander_radius = 0 // Stands exactly at its post.
	var/skin_variants = 3 // Number of skin variants in the icon, as world-1, world-2, etc
	var/skin_variant // Which skin this guard uses, rolled randomly on spawn

/mob/living/simple_animal/npc/guard/Initialize()
	if(!skin_variant)
		skin_variant = rand(1, skin_variants)
	. = ..()
	// Same light as a lit lantern.
	set_light(6, 0.7, "#e09d37")

// Splices this guard's skin number into its icon state ("world" -> "world-2"), using the matching death sprite when dead.
/mob/living/simple_animal/npc/guard/on_update_icon()
	..()
	var/dead_state = (stat == DEAD) ? get_death_icon_state() : null
	if(dead_state)
		icon_state = dead_state
	else
		var/skinned_state = replacetext(icon_state, ICON_STATE_WORLD, "[ICON_STATE_WORLD]-[skin_variant]")
		if(check_state_in_icon(skinned_state, icon))
			icon_state = skinned_state
		else
			icon_state = "[ICON_STATE_WORLD]-[skin_variant]"

// The death sprite matching this guard's skin ("world-2" -> "world-2-dead"), or null if the icon has none.
/mob/living/simple_animal/npc/guard/proc/get_death_icon_state()
	var/dead_state = "[ICON_STATE_WORLD]-[skin_variant]-dead"
	return check_state_in_icon(dead_state, icon) ? dead_state : null

/obj/item/natural_weapon/guard_blade
	name = "blade"
	attack_verb = list("slashed", "struck", "cut down")
	_base_attack_force = 20
	sharp = TRUE
	edge = TRUE
	show_in_message = TRUE

/datum/mob_controller/aggressive/guard
	do_wander = FALSE // Stand the post - the stock idle AI would otherwise take a random step every couple of ticks.
	only_attack_enemies = FALSE // We use our own faction allowlist below instead of the ally/enemy system.
	attack_same_faction = FALSE
	// enemy factions kinda makes this fixed.....need to redo
	var/list/enemy_factions = list("thug", "bandit", "exile", "wild_man") // Factions this guard proactively attacks on sight - not players, not other town NPCs.
	target_scan_distance = 5 // How far (tiles) this guard notices a hostile.
	var/leash_distance = 20 // How far from its home tile this guard will chase before giving up and turning back

/datum/mob_controller/aggressive/guard/valid_target(atom/A)
	if(!ismob(A))
		return FALSE
	var/mob/M = A
	if(!(M.faction in enemy_factions))
		return FALSE
	return ..()

/datum/mob_controller/aggressive/guard/proc/leashed_too_far()
	var/mob/living/simple_animal/npc/guard/guard_body = body
	var/turf/home = istype(guard_body) ? guard_body.mapped_turf : null
	return home && get_dist(home, body) > leash_distance

/datum/mob_controller/aggressive/guard/move_to_target(move_only = FALSE)
	if(leashed_too_far())
		lose_target()
		return
	. = ..()

/datum/mob_controller/aggressive/guard/handle_attacking_target()
	if(leashed_too_far())
		lose_target()
		return FALSE
	return ..()

// Losing the target for any reason sends the guard walking back to its post instead of idling
/datum/mob_controller/aggressive/guard/lost_target()
	..()
	var/mob/living/simple_animal/npc/guard/guard_body = body
	if(istype(guard_body) && guard_body.mapped_turf && get_turf(body) != guard_body.mapped_turf)
		guard_body.npc_walk_to(guard_body.mapped_turf)
