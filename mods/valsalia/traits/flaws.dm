/decl/trait/valsal/flaw/paraplegic
	name        = "Paraplegic"
	description = "Your legs do not work. You start the round in a wheelchair, and can only crawl without one."
	uid         = "trait_valsal_paraplegic"
	trait_cost  = -3
	incompatible_with = list(
		/decl/trait/valsal/bonus/light_footed,
		/decl/trait/malus/amputation/left_leg,
		/decl/trait/malus/amputation/right_leg,
		/decl/trait/malus/amputation/left_foot,
		/decl/trait/malus/amputation/right_foot,
		/decl/trait/prosthetic_limb/left_leg,
		/decl/trait/prosthetic_limb/right_leg,
		/decl/trait/prosthetic_limb/left_foot,
		/decl/trait/prosthetic_limb/right_foot
	)

// Unusable legs and feet make handle_stance() put the mob down when not sitting on something.
/obj/item/organ/external/leg/is_usable()
	. = ..()
	if(. && owner?.has_trait(/decl/trait/valsal/flaw/paraplegic))
		return FALSE

/obj/item/organ/external/foot/is_usable()
	. = ..()
	if(. && owner?.has_trait(/decl/trait/valsal/flaw/paraplegic))
		return FALSE

// Keeps the mob lying down when not buckled, and makes job spawning
// (SSjobs.equip_job_title) give them a wheelchair.
/mob/living/cannot_stand()
	. = ..() || has_trait(/decl/trait/valsal/flaw/paraplegic)

/decl/trait/valsal/flaw/frail
	name        = "Frail"
	description = "Your body is delicate, and can take less punishment before giving out."
	uid         = "trait_valsal_frail"
	trait_cost  = -1
	/// Multiplier applied to max health.
	var/health_multiplier = 0.85

/mob/living/get_max_health()
	. = ..()
	if(isnum(.) && has_trait(/decl/trait/valsal/flaw/frail))
		var/decl/trait/valsal/flaw/frail/frail = GET_DECL(/decl/trait/valsal/flaw/frail)
		. = round(. * frail.health_multiplier)

/decl/trait/valsal/flaw/weak_lungs
	name        = "Weak Lungs"
	description = "You run out of breath quickly, and tire faster when exerting yourself."
	uid         = "trait_valsal_weak_lungs"
	trait_cost  = -1
	/// Multiplier applied to stamina loss.
	var/stamina_loss_multiplier = 1.5

/mob/living/human/adjust_stamina(amt)
	if(amt < 0 && has_trait(/decl/trait/valsal/flaw/weak_lungs))
		var/decl/trait/valsal/flaw/weak_lungs/weak_lungs = GET_DECL(/decl/trait/valsal/flaw/weak_lungs)
		amt *= weak_lungs.stamina_loss_multiplier
	. = ..(amt)

/decl/trait/valsal/flaw/deaf
	name        = "Deaf"
	description = "You cannot hear."
	uid         = "trait_valsal_deaf"
	trait_cost  = -2
	reapply_on_rejuvenation = TRUE

/decl/trait/valsal/flaw/deaf/apply_trait(mob/living/holder)
	. = ..()
	if(.)
		holder.add_genetic_condition(GENE_COND_DEAFENED)

/decl/trait/valsal/flaw/mute
	name        = "Mute"
	description = "You cannot speak, though you can still emote and write."
	uid         = "trait_valsal_mute"
	trait_cost  = -2
	reapply_on_rejuvenation = TRUE

/decl/trait/valsal/flaw/mute/apply_trait(mob/living/holder)
	. = ..()
	if(.)
		holder.add_genetic_condition(GENE_COND_MUTED)
