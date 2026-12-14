// Low-Light Vision / Night Blind, each in a minor and major form.
// Two things control seeing in the dark:
//  - darksight range: how many tiles of unlit area you can see (default 2, hnoll/kobaloi 7).
//  - low-light effectiveness: how much the darkness overlay is lifted in dim light (0 to 1).

/decl/trait/valsal/bonus/low_light_vision
	name        = "Low-Light Vision"
	description = "Your eyes adjust well to the dark. You can see a little further in unlit areas."
	uid         = "trait_valsal_low_light_minor"
	trait_cost  = 1
	incompatible_with = list(
		/decl/trait/valsal/bonus/low_light_vision/major,
		/decl/trait/valsal/flaw/night_blind,
		/decl/trait/valsal/flaw/night_blind/major
	)
	var/darksight_range         = 2
	var/low_light_effectiveness = 0.2

/decl/trait/valsal/bonus/low_light_vision/major
	name        = "Low-Light Vision (Major)"
	description = "You see in the dark nearly as well as a creature born to it."
	uid         = "trait_valsal_low_light_major"
	trait_cost  = 2
	incompatible_with = list(
		/decl/trait/valsal/bonus/low_light_vision,
		/decl/trait/valsal/flaw/night_blind,
		/decl/trait/valsal/flaw/night_blind/major
	)
	darksight_range         = 7
	low_light_effectiveness = 0.4

/decl/trait/valsal/flaw/night_blind
	name        = "Night Blind"
	description = "Your eyes struggle in the dark. You can barely make out anything in unlit areas, regardless of your species."
	uid         = "trait_valsal_night_blind_minor"
	trait_cost  = -1
	incompatible_with = list(
		/decl/trait/valsal/flaw/night_blind/major,
		/decl/trait/valsal/bonus/low_light_vision,
		/decl/trait/valsal/bonus/low_light_vision/major
	)
	var/darksight_range = 1

/decl/trait/valsal/flaw/night_blind/major
	name        = "Night Blind (Major)"
	description = "You are effectively blind in the dark, regardless of your species."
	uid         = "trait_valsal_night_blind_major"
	trait_cost  = -2
	incompatible_with = list(
		/decl/trait/valsal/flaw/night_blind,
		/decl/trait/valsal/bonus/low_light_vision,
		/decl/trait/valsal/bonus/low_light_vision/major
	)
	darksight_range = 0

/// Returns the vision trait affecting this mob, if any.
/mob/living/proc/get_valsal_vision_trait()
	for(var/trait_type in list(
		/decl/trait/valsal/flaw/night_blind/major,
		/decl/trait/valsal/flaw/night_blind,
		/decl/trait/valsal/bonus/low_light_vision/major,
		/decl/trait/valsal/bonus/low_light_vision
	))
		if(has_trait(trait_type))
			return GET_DECL(trait_type)

/obj/item/organ/internal/eyes/get_darksight_range()
	. = ..()
	var/mob/living/holder = owner
	if(!istype(holder))
		return
	var/decl/trait/vision_trait = holder.get_valsal_vision_trait()
	if(istype(vision_trait, /decl/trait/valsal/flaw/night_blind))
		var/decl/trait/valsal/flaw/night_blind/night_blind = vision_trait
		. = min(., night_blind.darksight_range)
	else if(istype(vision_trait, /decl/trait/valsal/bonus/low_light_vision))
		var/decl/trait/valsal/bonus/low_light_vision/low_light = vision_trait
		. = max(., low_light.darksight_range)

// Low-light effectiveness after vision traits are applied.
/mob/living/proc/get_low_light_vision_effectiveness(decl/bodytype/my_bodytype)
	. = my_bodytype.eye_low_light_vision_effectiveness
	var/decl/trait/vision_trait = get_valsal_vision_trait()
	if(istype(vision_trait, /decl/trait/valsal/flaw/night_blind))
		. = 0
	else if(istype(vision_trait, /decl/trait/valsal/bonus/low_light_vision))
		var/decl/trait/valsal/bonus/low_light_vision/low_light = vision_trait
		. = max(., low_light.low_light_effectiveness)

// OVERRIDE: copy of the core proc in code/modules/mob/living/life.dm, changed only to read
// effectiveness through get_low_light_vision_effectiveness(). Core reads it straight off the
// bodytype, which traits can't change. If upstream changes the core proc, this needs updating as well
/mob/living/handle_low_light_vision()

	// No client means nothing to update.
	if(!client || !lighting_master)
		return

	var/decl/bodytype/my_bodytype = get_bodytype()
	var/turf/my_turf = get_turf(src)
	if(!isturf(my_turf) || !my_bodytype)
		lighting_master.set_alpha(255)
		return

	var/target_value = 255 * (1-my_bodytype.eye_base_low_light_vision)
	var/loc_lumcount = my_turf.get_lumcount()
	if(loc_lumcount < my_bodytype.eye_low_light_vision_threshold)
		target_value = round(target_value * (1-get_low_light_vision_effectiveness(my_bodytype)))

	if(lighting_master.alpha == target_value)
		return

	var/difference = round((target_value-lighting_master.alpha) * my_bodytype.eye_low_light_vision_adjustment_speed)
	if(abs(difference) > 1)
		target_value = lighting_master.alpha + difference
	lighting_master.set_alpha(target_value)
