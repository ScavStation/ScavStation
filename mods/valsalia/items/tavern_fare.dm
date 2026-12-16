// Tavern fare: named, pre-filled drinks and bowls of soup for the innkeeper's menu
// They need names of their own because the trade window lists each product by its type's name, and plain
// "mug", "bowl" and "bottle" entries would be impossible to tell apart

// --- Drinks in wooden mugs

/obj/item/chems/glass/handmade/mug/wood/tavern
	abstract_type = /obj/item/chems/glass/handmade/mug/wood/tavern
	/// Reagent the mug is served full of.
	var/drink_type

/obj/item/chems/glass/handmade/mug/wood/tavern/populate_reagents()
	. = ..()
	if(drink_type)
		add_to_reagents(drink_type, REAGENT_MAXIMUM_VOLUME(reagents))

/obj/item/chems/glass/handmade/mug/wood/tavern/ale
	name = "mug of ale"
	drink_type = /decl/material/liquid/alcohol/ale

/obj/item/chems/glass/handmade/mug/wood/tavern/mead
	name = "mug of mead"
	drink_type = /decl/material/liquid/alcohol/mead

/obj/item/chems/glass/handmade/mug/wood/tavern/cider
	name = "mug of apple cider"
	drink_type = /decl/material/liquid/alcohol/cider_apple

/obj/item/chems/glass/handmade/mug/wood/tavern/perry
	name = "mug of pear cider"
	drink_type = /decl/material/liquid/alcohol/cider_pear

/obj/item/chems/glass/handmade/mug/wood/tavern/kvass
	name = "mug of kvass"
	drink_type = /decl/material/liquid/alcohol/kvass

/obj/item/chems/glass/handmade/mug/wood/tavern/milk
	name = "mug of milk"
	drink_type = /decl/material/liquid/drink/milk

/obj/item/chems/glass/handmade/mug/wood/tavern/tea
	name = "mug of tea"
	drink_type = /decl/material/liquid/drink/tea

// --- Bottles (the contents come from the core handmade bottle types)
/obj/item/chems/glass/handmade/bottle/beer/tavern
	name = "bottle of beer"

/obj/item/chems/glass/handmade/bottle/tall/wine/tavern
	name = "bottle of wine"

/obj/item/chems/glass/handmade/bottle/wide/whiskey/tavern
	name = "bottle of whiskey"

// --- Bowls of soup (the contents come from the core mapped bowl types)

/obj/item/chems/glass/bowl/mapped/stew/tavern
	name = "bowl of hearty stew"

/obj/item/chems/glass/bowl/mapped/vegetable/tavern
	name = "bowl of vegetable soup"

/obj/item/chems/glass/bowl/mapped/mushroom/tavern
	name = "bowl of mushroom soup"

/obj/item/chems/glass/bowl/mapped/nettle/tavern
	name = "bowl of nettle soup"

/obj/item/chems/glass/bowl/mapped/meatball/tavern
	name = "bowl of meatball soup"

/obj/item/chems/glass/bowl/mapped/beet/tavern
	name = "bowl of beet soup"
