// Smaller / Bigger: shift the mob one size step from its bodytype's size.
// The size is set from the bodytype in set_bodytype(), so it is reapplied after that as well as when the trait is applied.

/decl/trait/valsal/flaw/smaller
	name        = "Smaller"
	description = "You are one size smaller than most of your kind, and tire more easily."
	uid         = "trait_valsal_smaller"
	trait_cost  = -1
	incompatible_with = list(/decl/trait/valsal/bonus/bigger)
	// Highest stamina this mob can have (normally 100).
	var/max_stamina = 75

/decl/trait/valsal/flaw/smaller/is_available_to_select(datum/preferences/pref)
	. = ..()
	if(.)
		var/decl/bodytype/bodytype = pref.get_bodytype_decl()
		return bodytype && get_mob_size_step(bodytype.mob_size, -1) != bodytype.mob_size

/decl/trait/valsal/flaw/smaller/apply_trait(mob/living/holder)
	. = ..()
	if(.)
		holder.apply_valsal_size_traits()

/decl/trait/valsal/bonus/bigger
	name        = "Bigger"
	description = "You are one size bigger than most of your kind."
	uid         = "trait_valsal_bigger"
	trait_cost  = 1
	incompatible_with = list(/decl/trait/valsal/flaw/smaller)

/decl/trait/valsal/bonus/bigger/is_available_to_select(datum/preferences/pref)
	. = ..()
	if(.)
		var/decl/bodytype/bodytype = pref.get_bodytype_decl()
		return bodytype && get_mob_size_step(bodytype.mob_size, 1) != bodytype.mob_size

/decl/trait/valsal/bonus/bigger/apply_trait(mob/living/holder)
	. = ..()
	if(.)
		holder.apply_valsal_size_traits()

// Returns the mob size `steps` steps away from `size`, clamped to the smallest/largest size.
// Sizes that aren't one of the standard MOB_SIZE_* values are returned unchanged.
/proc/get_mob_size_step(size, steps)
	var/static/list/mob_sizes = list(MOB_SIZE_MINISCULE, MOB_SIZE_TINY, MOB_SIZE_SMALL, MOB_SIZE_MEDIUM, MOB_SIZE_LARGE)
	var/size_index = mob_sizes.Find(size)
	if(!size_index)
		return size
	return mob_sizes[clamp(size_index + steps, 1, length(mob_sizes))]

// Sets mob_size from the bodytype, shifted by the Smaller/Bigger traits.
/mob/living/proc/apply_valsal_size_traits()
	var/decl/bodytype/bodytype = get_bodytype()
	if(!bodytype)
		return
	var/steps = 0
	if(has_trait(/decl/trait/valsal/flaw/smaller))
		steps--
	if(has_trait(/decl/trait/valsal/bonus/bigger))
		steps++
	mob_size = get_mob_size_step(bodytype.mob_size, steps)

/mob/living/human/set_bodytype(decl/bodytype/new_bodytype, datum/mob_snapshot/snapshot_to_use = null)
	. = ..()
	if(.)
		apply_valsal_size_traits()

/mob/living/human/adjust_stamina(amt)
	. = ..()
	if(stamina > 0 && has_trait(/decl/trait/valsal/flaw/smaller))
		var/decl/trait/valsal/flaw/smaller/smaller = GET_DECL(/decl/trait/valsal/flaw/smaller)
		if(stamina > smaller.max_stamina)
			stamina = smaller.max_stamina
			refresh_hud_element(HUD_STAMINA)
