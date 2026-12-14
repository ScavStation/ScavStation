/decl/trait/valsal/bonus/iron_stomach
	name        = "Iron Stomach"
	description = "Unlike most of your kind, you can eat bread and other baked goods without getting sick."
	uid         = "trait_valsal_iron_stomach"
	trait_cost  = 2

// Only offered to species that actually have the gluten allergy (yinglets).
/decl/trait/valsal/bonus/iron_stomach/is_available_to_select(datum/preferences/pref)
	. = ..()
	if(.)
		var/decl/species/species = pref.get_species_decl()
		return species && (/decl/trait/gluten_allergy in species.traits)

/// TRUE if this mob gets sick from bread
/mob/living/proc/has_gluten_allergy()
	if(has_trait(/decl/trait/valsal/bonus/iron_stomach))
		return FALSE
	return has_trait(/decl/trait/gluten_allergy)

/decl/trait/valsal/bonus/cold_hardy
	name        = "Cold-Hardy"
	description = "You are used to bitter nights and cold caves, and can endure lower temperatures before they start to hurt."
	uid         = "trait_valsal_cold_hardy"
	trait_cost  = 1
	/// How many kelvin lower each cold damage threshold is.
	var/cold_threshold_reduction = 15

/mob/living/get_mob_temperature_threshold(threshold, bodypart)
	. = ..()
	if(isnum(.) && threshold < 0 && has_trait(/decl/trait/valsal/bonus/cold_hardy)) // COLD_LEVEL_* are negative
		var/decl/trait/valsal/bonus/cold_hardy/cold_hardy = GET_DECL(/decl/trait/valsal/bonus/cold_hardy)
		. -= cold_hardy.cold_threshold_reduction

/decl/trait/valsal/bonus/light_footed
	name        = "Light-Footed"
	description = "You are quick on your feet, and move a little faster than others."
	uid         = "trait_valsal_light_footed"
	trait_cost  = 2
	incompatible_with = list(/decl/trait/valsal/flaw/paraplegic)
	/// How much movement delay is removed per step.
	var/movement_bonus = 0.3

/mob/living/get_movement_delay(travel_dir)
	. = ..()
	if(has_trait(/decl/trait/valsal/bonus/light_footed))
		var/decl/trait/valsal/bonus/light_footed/light_footed = GET_DECL(/decl/trait/valsal/bonus/light_footed)
		. = max(1, . - light_footed.movement_bonus)
