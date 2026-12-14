// ValSalia character generation traits.
// Core Nebula zeroes every trait's cost in /decl/trait/build_references()
// ValSal traits have their own point pool, separate from the core one
// Positive traits cost points, flaws give them back.

/// Points a new character has to spend on ValSal traits (Bonuses/Flaws). Flaws add to this.
var/global/max_valsal_trait_points = 2

#define VALSAL_TRAIT_CATEGORY_BONUS "Bonuses"
#define VALSAL_TRAIT_CATEGORY_FLAW  "Flaws"

/decl/trait/valsal
	abstract_type        = /decl/trait/valsal
	available_at_chargen = TRUE

/decl/trait/valsal/build_references()
	var/real_cost = trait_cost
	. = ..()
	trait_cost = real_cost

/decl/trait/valsal/bonus
	abstract_type = /decl/trait/valsal/bonus
	category      = VALSAL_TRAIT_CATEGORY_BONUS
	trait_cost    = 1

/decl/trait/valsal/flaw
	abstract_type = /decl/trait/valsal/flaw
	category      = VALSAL_TRAIT_CATEGORY_FLAW
	trait_cost    = -1

// Char-gen lists trait categories in the order they were created, so ours are created
// before any trait registers its own; this puts them ahead of the core categories.
/decl/trait/build_references()
	setup_valsal_trait_categories()
	. = ..()

/proc/setup_valsal_trait_categories()
	var/static/done = FALSE
	if(done)
		return
	done = TRUE
	for(var/category_name in list(VALSAL_TRAIT_CATEGORY_BONUS, VALSAL_TRAIT_CATEGORY_FLAW))
		if(!global.trait_categories[category_name])
			global.trait_categories[category_name] = new /datum/trait_category(category_name)

#undef VALSAL_TRAIT_CATEGORY_BONUS
#undef VALSAL_TRAIT_CATEGORY_FLAW
