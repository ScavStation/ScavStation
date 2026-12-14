// Separate character generat point pool for ValSal traits (/decl/trait/valsal).
/datum/category_item/player_setup_item/traits
	/// Set while core code checks a ValSal trait, so get_trait_total() answers for the ValSal pool.
	var/checking_valsal_pool = FALSE

/// Total cost of the ValSal traits currently selected.
/datum/category_item/player_setup_item/traits/proc/get_valsal_trait_total()
	. = 0
	for(var/trait_type in pref.traits)
		if(ispath(trait_type, /decl/trait/valsal))
			var/decl/trait/trait = GET_DECL(trait_type)
			. += trait.trait_cost

/datum/category_item/player_setup_item/traits/get_trait_total()
	if(checking_valsal_pool)
		return get_valsal_trait_total() + get_config_value(/decl/config/num/max_character_traits) - global.max_valsal_trait_points
	. = ..()
	if(isnum(.))
		. -= get_valsal_trait_total()

/decl/trait/valsal/get_trait_selection_data(datum/category_item/player_setup_item/traits/calling_item, list/ticked_traits = list(), recurse_level = 0, ignore_children_if_unticked = 1, ignore_unticked)
	if(istype(calling_item))
		calling_item.checking_valsal_pool = TRUE
	. = ..()
	if(istype(calling_item))
		calling_item.checking_valsal_pool = FALSE

/datum/category_item/player_setup_item/traits/OnTopic(href, href_list, user)
	var/decl/trait/valsal/toggled_trait = href_list["toggle_trait"] ? locate(href_list["toggle_trait"]) : null
	checking_valsal_pool = istype(toggled_trait)
	. = ..()
	checking_valsal_pool = FALSE

// Drop ValSal bonuses until the ValSal pool is within budget
/datum/category_item/player_setup_item/traits/sanitize_character()
	. = ..()
	var/modified_list = FALSE
	while(get_valsal_trait_total() > global.max_valsal_trait_points)
		var/dropped_trait = FALSE
		for(var/trait_type in pref.traits)
			if(!ispath(trait_type, /decl/trait/valsal))
				continue
			var/decl/trait/trait = GET_DECL(trait_type)
			if(trait.trait_cost > 0)
				pref.traits -= trait_type
				dropped_trait = TRUE
				modified_list = TRUE
				break
		if(!dropped_trait)
			break
	if(modified_list)
		pref.prune_invalid_traits()

// OVERRIDE: copy of the core proc in code/datums/traits/_traits.dm ("Show Own Traits" / admin "Show Traits").
// Changes from core:
//  - the points line is split into the core pool and the ValSal pool;
//  - get_traits() holds trait types, not decls; core treated them as decls (reading .trait_cost off a
//    type, and checking decls against a list of types), so it errored or listed nothing. Fixed here.
// If upstream changes the core proc, update this copy.
/mob/get_trait_data(var/mob/show_to)

	var/list/traits = get_traits()
	if(!LAZYLEN(traits))
		to_chat(show_to, SPAN_WARNING("That mob has no traits."))
		return

	var/core_cost   = 0
	var/valsal_cost = 0
	for(var/trait_type in traits)
		var/decl/trait/trait = GET_DECL(trait_type)
		if(!istype(trait))
			continue
		if(istype(trait, /decl/trait/valsal))
			valsal_cost += trait.trait_cost
		else
			core_cost += trait.trait_cost

	var/dat = list(
		"<b>[core_cost]/[get_config_value(/decl/config/num/max_character_traits)] points spent.</b>",
		"<br><b>[valsal_cost]/[global.max_valsal_trait_points] bonus & flaw points spent.</b>"
	)
	for(var/trait_category_id in global.trait_categories)
		var/datum/trait_category/trait_category = global.trait_categories[trait_category_id]
		if(!istype(trait_category))
			continue
		var/printed_cat
		for(var/decl/trait/trait as anything in trait_category.items)
			if(trait.type in traits)
				if(!printed_cat)
					printed_cat = 1
					dat += "<br><b>[trait_category.name]:</b>"
				dat += "<br>[trait.name]: <font size=1><i>[trait.description]</i></font>"
		if(printed_cat)
			dat += "<hr>"

	var/datum/browser/popup = new(show_to, "trait_summary_\ref[src]", "Aspect Summary")
	popup.set_content(jointext(dat, null))
	popup.open()

// Show the ValSal pool under the core "points spent" line.
/datum/category_item/player_setup_item/traits/content()
	. = ..()
	if(!istext(.))
		return
	var/valsal_total = get_valsal_trait_total()
	var/fcolor = valsal_total >= global.max_valsal_trait_points ? COLOR_FONT_ORANGE : COLOR_CYAN_BLUE
	var/pool_line = "<center><b><font color = '[fcolor]'>[valsal_total]/[global.max_valsal_trait_points]</font> bonus & flaw points spent.</b></center>"
	var/insert_at = findtext(., "<br/>")
	if(insert_at)
		. = copytext(., 1, insert_at) + pool_line + copytext(., insert_at)
	else
		. = pool_line + .
