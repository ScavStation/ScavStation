// Merchant objects
//
// TO ADD A MERCHANT: subtype /mob/living/simple_animal/merchant and set some of:
//   vendor_name        - name shown on the trade UI (defaults to the mob's name)
//   vendor_products    - fixed stock
//   vendor_stock_pool  - a wider catalogue; each visit shows vendor_stock_slots
//                        of these picked at random (vendor_stock_slots defaults to 4)
//   vendor_prices      - flat crown price for EVERY product and EVERY pool entry.
//                        A missing price logs a trace and falls back to 1 crown.
//   vendor_buys        - item type = base buy offer; Non-empty => the
//                        merchant buys these off players. Final offer is
//                        base * material value * condition
//   vendor_buy_budget  - coin on hand for buying; null = unlimited. Refills whenever stock is rolled
//
// TO MAKE ONE COME AND GO: map an /obj/abstract/landmark/merchant_post subtype
// instead of the merchant itself, and point its merchant_type at your merchant.
// Tunable on the landmark: present_time, absent_time, first_delay, start_present.

/mob/living/simple_animal/merchant/tailor
	home_tag = "tailor_home"
	business_tag = "tailor_business"
	schedule = list("sunrise" = "home", "daytime" = "business", "sunset" = "inn_seat", "night" = "home") // Daytime (left out) = at the stall
	name = "trade-post tailor"
	desc = "A fat short man offering nice clothes, and rope? And lamp oil? But not bombs...."
	icon = 'mods/valsalia/icons/mobs/merchants/tailor_merchant.dmi'
	icon_state = ICON_STATE_WORLD
	vendor_name = "Trade-Post Tailor"
	voiceline_key = "tailor"
	vendor_products = list(
		/obj/item/stack/material/thread/mapped/cotton      = 10,
		/obj/item/stack/material/bolt/mapped/cloth         = 10,
		/obj/item/stack/material/bolt/yellow               = 5,
		/obj/item/stack/material/bolt/teal                 = 5,
		/obj/item/stack/material/bolt/black                = 5,
		/obj/item/stack/material/bolt/green                = 5,
		/obj/item/stack/material/bolt/purple               = 5,
		/obj/item/stack/material/bolt/blue                 = 5,
		/obj/item/stack/material/bolt/red                  = 5,
		/obj/item/clothing/mask/spirit                     = 2,
		/obj/item/clothing/head/beret                      = 2,
		/obj/item/clothing/head/tank/olive                 = 2,
		/obj/item/clothing/head/fez                        = 2,
		/obj/item/clothing/head/collectable/wizard         = 2,
		/obj/item/clothing/suit/judgerobe                  = 2,
		/obj/item/clothing/suit/poncho                     = 2,
		/obj/item/clothing/suit/robe/yinglet/fancy         = 2,
		/obj/item/clothing/suit/robe/yinglet/countercoat   = 2,
		/obj/item/clothing/suit/robe/yinglet/zhorin        = 2,
		/obj/item/clothing/suit/robe/yinglet/librarian     = 2,
		/obj/item/clothing/suit/robe/yinglet/merchant      = 2,
		/obj/item/clothing/suit/jacket/redcoat             = 2,
		/obj/item/clothing/shoes/craftable/boots           = 2,
		/obj/item/clothing/shoes/craftable                 = 2,
		/obj/item/clothing/pants                           = 2,
		/obj/item/clothing/pants/loincloth                 = 2,
		/obj/item/clothing/shirt/tunic/blue                = 2,
		/obj/item/clothing/shirt/tunic/green               = 2,
		/obj/item/clothing/shirt/tunic/short               = 2
	)
	vendor_prices = list(
		/obj/item/stack/material/thread/mapped/cotton      = 5,
		/obj/item/stack/material/bolt/mapped/cloth         = 5,
		/obj/item/stack/material/bolt/yellow               = 2,
		/obj/item/stack/material/bolt/teal                 = 4,
		/obj/item/stack/material/bolt/black                = 8,
		/obj/item/stack/material/bolt/green                = 1,
		/obj/item/stack/material/bolt/purple               = 12,
		/obj/item/stack/material/bolt/blue                 = 5,
		/obj/item/stack/material/bolt/red                  = 7,
		/obj/item/clothing/head/tank/olive                 = 1,
		/obj/item/clothing/head/beret                      = 25,
		/obj/item/clothing/head/fez                        = 25,
		/obj/item/clothing/shirt/tunic/short               = 30,
		/obj/item/clothing/pants                           = 30,
		/obj/item/clothing/pants/loincloth                 = 7,
		/obj/item/clothing/shirt/tunic/blue                = 40,
		/obj/item/clothing/shirt/tunic/green               = 35,
		/obj/item/clothing/shoes/craftable                 = 20,
		/obj/item/clothing/shoes/craftable/boots           = 22,
		/obj/item/clothing/mask/spirit                     = 40,
		/obj/item/clothing/suit/poncho                     = 20,
		/obj/item/clothing/suit/robe/yinglet/librarian     = 12,
		/obj/item/clothing/suit/robe/yinglet/merchant      = 30,
		/obj/item/clothing/suit/jacket/redcoat             = 50,
		/obj/item/clothing/suit/robe/yinglet/countercoat   = 20,
		/obj/item/clothing/suit/robe/yinglet/zhorin        = 10,
		/obj/item/clothing/suit/judgerobe                  = 40,
		/obj/item/clothing/suit/robe/yinglet/fancy         = 30,
		/obj/item/clothing/head/collectable/wizard         = 60
	)

/mob/living/simple_animal/merchant/general
	home_tag = "general_home"
	business_tag = "general_business"
	schedule = list("sunrise" = "home", "daytime" = "business", "sunset" = "town_outside", "night" = "home") // Daytime (left out) = at the stall
	name = "trade-post general store"
	desc = "A well organized woman watching over her wares with a friendly smile."
	icon = 'mods/valsalia/icons/mobs/merchants/general_merchant.dmi'
	icon_state = ICON_STATE_WORLD
	vendor_name = "Trade-Post General Store"
	voiceline_key = "general"
	vendor_products = list(
		/obj/item/chems/glass/handmade/teapot                  = 3,
		/obj/item/stack/material/brick/mapped/sandstone/five   = 10,
		/obj/item/stack/material/brick/mapped/marble/five      = 10,
		/obj/item/stack/material/brick/mapped/graphite/five    = 10,
		/obj/item/stack/material/plank/mapped/wood/five        = 5,
		/obj/item/lockpick_roll/filled                         = 2,
		/obj/item/tool/pickaxe/iron                            = 3,
		/obj/item/tool/axe/iron                                = 3,
		/obj/item/knife/hook                                   = 2,
		/obj/item/tool/shovel                                  = 2,
		/obj/item/tool/hoe                                     = 2,
		/obj/item/tool/hammer                                  = 2,
		/obj/item/tool/hammer/forge/iron                       = 2,
		/obj/item/tongs                                        = 2,
		/obj/item/chems/cooking_vessel/pot/iron                = 1,
		/obj/item/chems/glass/handmade/bottle/wide/whiskey     = 3,
		/obj/item/stick                                        = 5,
		/obj/item/rock/flint/striker                           = 4,
		/obj/item/flame/fuelled/lantern/filled                 = 3,
		/obj/item/gun/launcher/bow/sling                       = 2,
		/obj/item/chems/cooking_vessel/baking_dish/earthenware = 3
	)
	vendor_prices = list(
		/obj/item/chems/glass/handmade/teapot                  = 15,
		/obj/item/stack/material/brick/mapped/sandstone/five   = 10,
		/obj/item/stack/material/brick/mapped/marble/five      = 8,
		/obj/item/stack/material/brick/mapped/graphite/five    = 7,
		/obj/item/stack/material/plank/mapped/wood/five        = 4,
		/obj/item/lockpick_roll/filled                         = 15,
		/obj/item/tool/pickaxe/iron                            = 66,
		/obj/item/tool/axe/iron                                = 46,
		/obj/item/knife/hook                                   = 34,
		/obj/item/tool/shovel                                  = 26,
		/obj/item/tool/hoe                                     = 21,
		/obj/item/tool/hammer                                  = 30,
		/obj/item/tool/hammer/forge/iron                       = 50,
		/obj/item/tongs                                        = 15,
		/obj/item/chems/cooking_vessel/pot/iron                = 60,
		/obj/item/chems/glass/handmade/bottle/wide/whiskey     = 30,
		/obj/item/stick                                        = 1,
		/obj/item/rock/flint/striker                           = 5,
		/obj/item/flame/fuelled/lantern/filled                 = 15,
		/obj/item/gun/launcher/bow/sling                       = 20,
		/obj/item/chems/cooking_vessel/baking_dish/earthenware = 42
	)
	// Base offers before material/condition scaling (see get_buy_offer in _merchant.dm: final = base * material value * condition).
	vendor_buys = list(
		// Produce and grown goods - a coin a piece
		/obj/item/food/grown                 = 1,
		/obj/item/food/processed_grown       = 1,
		// Meat, tiered roughly by the size of the animal it came off
		/obj/item/food/butchery/meat         = 1, // catch-all for anything not tiered below
		/obj/item/food/butchery/meat/chicken = 1,
		/obj/item/food/butchery/meat/insect  = 1,
		/obj/item/food/butchery/meat/goat    = 2,
		/obj/item/food/butchery/meat/beef    = 3,
		/obj/item/food/butchery/meat/bear    = 4,
		// Clothing worth mending and reselling, tiered by how much fabric goes into it.
		/obj/item/clothing                   = 1, // catch-all for anything not tiered below
		/obj/item/clothing/head              = 2,
		/obj/item/clothing/mask              = 2,
		/obj/item/clothing/shirt             = 2,
		/obj/item/clothing/pants             = 2,
		/obj/item/clothing/shoes             = 2,
		/obj/item/clothing/suit              = 4,
		// Raw materials, refined goods, and tools.
		/obj/item/stack/material             = 1, // ore, bricks, planks, bolts, thread, etc.
		/obj/item/stack/material/ore         = 2,
		/obj/item/stack/material/ingot       = 5,
		/obj/item/tool                       = 5,
		/obj/item/knife                      = 3
	)
	// Crowns per unit of reagent - priced on top of whatever the container itself is worth (or 0 if
	// it's not otherwise listed above), so a jar of yarrow tincture is worth more than an empty jar.
	vendor_reagent_buys = list(
		/decl/material/liquid/brute_meds  = 0.4, // yarrow and its tea/tincture
		/decl/material/liquid/burn_meds   = 0.4, // aloe and its tea/tincture
		/decl/material/liquid/antitoxins  = 0.3, // ginseng and its tea/tincture
		/decl/material/liquid/sedatives   = 0.3, // valerian and its tea/tincture
		/decl/material/liquid/painkillers = 0.3,
		/decl/material/liquid/oxy_meds    = 0.3,
		/decl/material/liquid/stabilizer  = 0.5
	)
	vendor_buy_budget = 600
	vendor_buy_budget_grows = TRUE // every sale tops the till back up, on top of the starting 600.

/mob/living/simple_animal/merchant/apothecary
	home_tag = "apothecary_home"
	business_tag = "apothecary_business"
	schedule = list("sunrise" = "home", "daytime" = "business", "sunset" = "lord_home", "night" = "home") // Daytime (left out) = at the stall
	name = "trade-post apothecary"
	desc = "Wearing gloves slightly tinged from fire and suffering from early arthritis, this man offers a variety of herbs and potions."
	icon = 'mods/valsalia/icons/mobs/merchants/apothecary_merchant.dmi'
	icon_state = ICON_STATE_WORLD
	vendor_name = "Trade-Post Apothecary"
	voiceline_key = "apothecary"
	vendor_products = list(
		/obj/item/food/grown/aloe                       = 4,
		/obj/item/food/grown/valerian                   = 4,
		/obj/item/food/grown/dried_tobacco/fine         = 3,
		/obj/item/food/grown/foxglove                   = 3,
		/obj/item/food/grown/ginseng                    = 3,
		/obj/item/food/processed_grown/crushed/garlic   = 4,
		/obj/item/food/grown/yarrow                     = 4,
		/obj/item/chems/drinks/bottle/holywater         = 2,
		/obj/item/chems/glass/handmade/bottle/tall/wine = 3,
		/obj/item/chems/glass/handmade/jar              = 4,
		/obj/item/ancient_surgery/scalpel               = 2,
		/obj/item/ancient_surgery/bonesetter            = 2,
		/obj/item/stack/medical/bandage/crafted/five    = 3,
		/obj/item/stack/medical/ointment/crafted/five   = 3,
		/obj/item/stack/medical/splint/crafted/five     = 3,
		/obj/item/chems/drinks/healthy_healthy_juice    = 1
	)
	vendor_prices = list(
		/obj/item/food/grown/aloe                       = 6,
		/obj/item/food/grown/valerian                   = 8,
		/obj/item/food/grown/dried_tobacco/fine         = 15,
		/obj/item/food/grown/foxglove                   = 6,
		/obj/item/food/grown/ginseng                    = 8,
		/obj/item/food/processed_grown/crushed/garlic   = 2,
		/obj/item/food/grown/yarrow                     = 10,
		/obj/item/chems/drinks/bottle/holywater         = 20,
		/obj/item/chems/glass/handmade/bottle/tall/wine = 30,
		/obj/item/chems/glass/handmade/jar              = 3,
		/obj/item/ancient_surgery/scalpel               = 29,
		/obj/item/ancient_surgery/bonesetter            = 32,
		/obj/item/stack/medical/bandage/crafted/five    = 10,
		/obj/item/stack/medical/ointment/crafted/five   = 20,
		/obj/item/stack/medical/splint/crafted/five     = 16,
		/obj/item/chems/drinks/healthy_healthy_juice	= 1999
	)

/mob/living/simple_animal/merchant/butcher
	home_tag = "butcher_home"
	business_tag = "butcher_business"
	schedule = list("sunrise" = "home", "daytime" = "business", "sunset" = "inn_seat", "night" = "home") // Daytime (left out) = at the stall
	name = "trade-post butcher"
	desc = "A blood-stained apron hangs from this woman's neck as the smell of fresh meat wafts around her."
	icon = 'mods/valsalia/icons/mobs/merchants/butcher_merchant.dmi'
	icon_state = ICON_STATE_WORLD
	vendor_name = "Trade-Post Butcher"
	voiceline_key = "butcher"
	vendor_products = list(
		/obj/item/stack/material/skin/mapped/leather/five     = 3,
		/obj/item/food/butchery/meat/beef                     = 4,
		/obj/item/food/butchery/meat/goat                     = 4,
		/obj/item/food/butchery/meat/chicken/game             = 4,
		/obj/item/food/butchery/meat/insect/ivenmoth          = 2,
		/obj/item/food/butchery/meat/bear                     = 2,
		/obj/item/chems/glass/waterskin/crafted               = 3,
		/obj/item/stack/material/bone/mapped/bone/five        = 4,
		/obj/item/stack/material/thread/mapped/dried_gut/five = 3,
		/obj/item/bowstring                                   = 3,
		/obj/item/stack/material/bow_ammo/arrow/iron          = 5
	)
	vendor_prices = list(
		/obj/item/stack/material/skin/mapped/leather/five     = 26,
		/obj/item/food/butchery/meat/beef                     = 20,
		/obj/item/food/butchery/meat/goat                     = 15,
		/obj/item/food/butchery/meat/chicken/game             = 30,
		/obj/item/food/butchery/meat/insect/ivenmoth          = 6,
		/obj/item/food/butchery/meat/bear                     = 39,
		/obj/item/chems/glass/waterskin/crafted               = 7,
		/obj/item/stack/material/bone/mapped/bone/five        = 5,
		/obj/item/stack/material/thread/mapped/dried_gut/five = 17,
		/obj/item/bowstring                                   = 53,
		/obj/item/stack/material/bow_ammo/arrow/iron          = 10
	)

/mob/living/simple_animal/merchant/farmer
	home_tag = "farmer_home"
	business_tag = "farmer_business"
	schedule = list("sunrise" = "home", "daytime" = "business", "sunset" = "inn", "night" = "home") // Daytime (left out) = at the stall
	name = "trade-post farmer"
	desc = "A weathered looking man stands against the harsh sun and wind, seeds falling from his pocket."
	icon = 'mods/valsalia/icons/mobs/merchants/farmer_merchant.dmi'
	icon_state = ICON_STATE_WORLD
	vendor_name = "Trade-Post Farmer"
	voiceline_key = "farmer"
	vendor_products = list(
		/obj/item/seeds/extracted/yarrow                      = 4,
		/obj/item/seeds/extracted/aloe                        = 4,
		/obj/item/seeds/extracted/ginseng                     = 3,
		/obj/item/seeds/extracted/valerian                    = 4,
		/obj/item/seeds/extracted/foxglove                    = 3,
		/obj/item/seeds/extracted/cabbage                     = 5,
		/obj/item/seeds/extracted/potato                      = 5,
		/obj/item/seeds/extracted/wheat                       = 5,
		/obj/item/seeds/extracted/rice                        = 5,
		/obj/item/seeds/grapeseed                             = 3,
		/obj/item/seeds/blueberryseed                         = 3,
		/obj/item/seeds/eggplantseed                          = 4,
		/obj/item/seeds/cornseed                              = 5,
		/obj/item/seeds/poppyseed                             = 3,
		/obj/item/seeds/soyaseed                              = 5,
		/obj/item/seeds/nettleseed                            = 4,
		/obj/item/seeds/whitebeetseed                         = 4,
		/obj/item/seeds/tobaccoseed                           = 3,
		/obj/item/seeds/onionseed                             = 5,
		/obj/item/seeds/flax                                  = 4,
		/obj/item/food/grown/cabbage                          = 4,
		/obj/item/food/grown/carrot                           = 4,
		/obj/item/food/grown/apple                            = 4,
		/obj/item/food/processed_grown/slice/large/watermelon = 3
	)
	vendor_prices = list(
		/obj/item/seeds/extracted/yarrow                      = 3,
		/obj/item/seeds/extracted/aloe                        = 3,
		/obj/item/seeds/extracted/ginseng                     = 4,
		/obj/item/seeds/extracted/valerian                    = 3,
		/obj/item/seeds/extracted/foxglove                    = 4,
		/obj/item/seeds/extracted/cabbage                     = 2,
		/obj/item/seeds/extracted/potato                      = 2,
		/obj/item/seeds/extracted/wheat                       = 2,
		/obj/item/seeds/extracted/rice                        = 2,
		/obj/item/seeds/grapeseed                             = 4,
		/obj/item/seeds/blueberryseed                         = 3,
		/obj/item/seeds/eggplantseed                          = 3,
		/obj/item/seeds/cornseed                              = 2,
		/obj/item/seeds/poppyseed                             = 4,
		/obj/item/seeds/soyaseed                              = 2,
		/obj/item/seeds/nettleseed                            = 2,
		/obj/item/seeds/whitebeetseed                         = 2,
		/obj/item/seeds/tobaccoseed                           = 4,
		/obj/item/seeds/onionseed                             = 2,
		/obj/item/seeds/flax                                  = 3,
		/obj/item/food/grown/cabbage                          = 2,
		/obj/item/food/grown/carrot                           = 2,
		/obj/item/food/grown/apple                            = 2,
		/obj/item/food/processed_grown/slice/large/watermelon = 3
	)

// The innkeeper never leaves the inn. Their day is spent between the kitchen and the bar, and at night
// they take whichever inn bed is free and sleep in it (no trading while asleep).
//   innkeeper_bar     - behind the bar; their "business"/storefront spot.
//   innkeeper_kitchen - by the stove, oven and pantry. Place several; one is picked each time.
//   inn_bed           - one per bed; a seat, so only one sleeper per bed. Falls back to the kitchen.
/mob/living/simple_animal/merchant/innkeeper
	home_tag = "inn_bed"
	business_tag = "innkeeper_bar"
	schedule = list(
		"sunrise" = "innkeeper_kitchen",
		"daytime" = list("business", "innkeeper_kitchen"), // Drifts between the bar and the kitchen through the day.
		"sunset"  = "business",                             // The evening rush - stays behind the bar.
		"night"   = "home"                                  // A free inn bed.
	)
	schedule_reroll_interval = 5 MINUTES
	name = "innkeeper"
	desc = "A stout, apron-clad sort with flour on their sleeves and a rag over one shoulder."
	icon = 'mods/valsalia/icons/mobs/merchants/innkeeper_merchant.dmi' // Placeholder until the innkeeper's own sheet is in.
	icon_state = ICON_STATE_WORLD
	vendor_name = "The Inn"
	voiceline_key = "innkeeper"
	vendor_products = list(
		// Bread and baking
		/obj/item/food/sliceable/bread                         = 4,
		/obj/item/food/bun                                     = 8,
		/obj/item/food/flatbread                               = 8,
		/obj/item/food/muffin                                  = 6,
		/obj/item/food/cookie                                  = 8,
		// Dairy and eggs
		/obj/item/food/dairy/cheese/wedge                      = 6,
		/obj/item/food/dairy/cheese/wheel                      = 2,
		/obj/item/food/boiledegg                               = 8,
		/obj/item/food/friedegg                                = 6,
		// Meat and fish
		/obj/item/food/sausage                                 = 8,
		/obj/item/food/fatsausage                              = 6,
		/obj/item/food/jerky/meat                              = 8,
		/obj/item/food/plainsteak                              = 4,
		/obj/item/food/meatsteak/grilled                       = 4,
		/obj/item/food/butchery/meat/fish/grilled              = 4,
		/obj/item/food/loadedbakedpotato                       = 5,
		// Pies and sweets
		/obj/item/food/meatpie                                 = 4,
		/obj/item/food/applepie                                = 3,
		/obj/item/food/cherrypie                               = 3,
		/obj/item/food/appletart                               = 4,
		/obj/item/food/sliceable/pumpkinpie                    = 2,
		// Soups and stews
		/obj/item/chems/glass/bowl/mapped/stew/tavern          = 6,
		/obj/item/chems/glass/bowl/mapped/vegetable/tavern     = 6,
		/obj/item/chems/glass/bowl/mapped/mushroom/tavern      = 4,
		/obj/item/chems/glass/bowl/mapped/nettle/tavern        = 4,
		/obj/item/chems/glass/bowl/mapped/meatball/tavern      = 4,
		/obj/item/chems/glass/bowl/mapped/beet/tavern          = 4,
		// Drink
		/obj/item/chems/glass/handmade/mug/wood/tavern/ale     = 10,
		/obj/item/chems/glass/handmade/mug/wood/tavern/mead    = 8,
		/obj/item/chems/glass/handmade/mug/wood/tavern/cider   = 8,
		/obj/item/chems/glass/handmade/mug/wood/tavern/perry   = 6,
		/obj/item/chems/glass/handmade/mug/wood/tavern/kvass   = 6,
		/obj/item/chems/glass/handmade/mug/wood/tavern/milk    = 8,
		/obj/item/chems/glass/handmade/mug/wood/tavern/tea     = 8,
		/obj/item/chems/glass/handmade/bottle/beer/tavern      = 6,
		/obj/item/chems/glass/handmade/bottle/tall/wine/tavern = 4,
		/obj/item/chems/glass/handmade/bottle/wide/whiskey/tavern = 2
	)
	vendor_prices = list(
		/obj/item/food/sliceable/bread                         = 12,
		/obj/item/food/bun                                     = 7,
		/obj/item/food/flatbread                               = 8,
		/obj/item/food/muffin                                  = 10,
		/obj/item/food/cookie                                  = 12,
		/obj/item/food/dairy/cheese/wedge                      = 10,
		/obj/item/food/dairy/cheese/wheel                      = 40,
		/obj/item/food/boiledegg                               = 9,
		/obj/item/food/friedegg                                = 12,
		/obj/item/food/sausage                                 = 20,
		/obj/item/food/fatsausage                              = 26,
		/obj/item/food/jerky/meat                              = 20,
		/obj/item/food/plainsteak                              = 30,
		/obj/item/food/meatsteak/grilled                       = 40,
		/obj/item/food/butchery/meat/fish/grilled              = 40,
		/obj/item/food/loadedbakedpotato                       = 34,
		/obj/item/food/meatpie                                 = 60,
		/obj/item/food/applepie                                = 60,
		/obj/item/food/cherrypie                               = 60,
		/obj/item/food/appletart                               = 23,
		/obj/item/food/sliceable/pumpkinpie                    = 60,
		/obj/item/chems/glass/bowl/mapped/stew/tavern          = 14,
		/obj/item/chems/glass/bowl/mapped/vegetable/tavern     = 12,
		/obj/item/chems/glass/bowl/mapped/mushroom/tavern      = 10,
		/obj/item/chems/glass/bowl/mapped/nettle/tavern        = 10,
		/obj/item/chems/glass/bowl/mapped/meatball/tavern      = 21,
		/obj/item/chems/glass/bowl/mapped/beet/tavern          = 14,
		/obj/item/chems/glass/handmade/mug/wood/tavern/ale     = 2,
		/obj/item/chems/glass/handmade/mug/wood/tavern/mead    = 3,
		/obj/item/chems/glass/handmade/mug/wood/tavern/cider   = 2,
		/obj/item/chems/glass/handmade/mug/wood/tavern/perry   = 2,
		/obj/item/chems/glass/handmade/mug/wood/tavern/kvass   = 2,
		/obj/item/chems/glass/handmade/mug/wood/tavern/milk    = 1,
		/obj/item/chems/glass/handmade/mug/wood/tavern/tea     = 1,
		/obj/item/chems/glass/handmade/bottle/beer/tavern      = 30,
		/obj/item/chems/glass/handmade/bottle/tall/wine/tavern = 40,
		/obj/item/chems/glass/handmade/bottle/wide/whiskey/tavern = 60
	)
	/// TRUE while tucked up in an inn bed for the night.
	var/asleep = FALSE

	// --- Cleaning (see the procs further down) ---
	/// How often to look around the inn for a fresh mess while awake.
	var/clean_check_interval = 30 SECONDS
	/// How long scrubbing up a single mess takes.
	var/clean_time = 4 SECONDS
	var/tmp/next_clean_check = 0
	/// The mess we're walking to or scrubbing.
	var/tmp/obj/effect/decal/cleanable/cleaning_target
	/// TRUE while actually scrubbing (stood next to the mess).
	var/tmp/scrubbing = FALSE
	/// Messes we couldn't reach, skipped until this list is cleared (every few minutes).
	var/tmp/list/unreachable_messes
	var/tmp/next_unreachable_reset = 0

// Reaching a bed during the night: lie down and sleep. Reaching a mess: clean it.
/mob/living/simple_animal/merchant/innkeeper/on_arrived()
	..()
	if(cleaning_target)
		start_scrubbing()
		return
	if(current_schedule_period == "night" && (locate(/obj/structure/bed) in get_turf(src)))
		fall_asleep()

// Any walk (morning, a full bed, being moved on) gets them up first.
/mob/living/simple_animal/merchant/innkeeper/npc_walk_to(atom/dest, replanning = FALSE)
	wake_up()
	return ..()

/mob/living/simple_animal/merchant/innkeeper/proc/fall_asleep()
	if(asleep)
		return
	asleep = TRUE
	SSnano.close_uis(src)
	icon_rotation = 90 // No lying-down sprite on the merchant sheets, so tip the standing one over.
	update_transform()
	visible_message(SPAN_NOTICE("\The [src] settles into bed and is soon snoring softly."))

/mob/living/simple_animal/merchant/innkeeper/proc/wake_up()
	if(!asleep)
		return
	asleep = FALSE
	icon_rotation = 0
	update_transform()
	visible_message(SPAN_NOTICE("\The [src] yawns, stretches and climbs out of bed."))

/mob/living/simple_animal/merchant/innkeeper/attack_hand(mob/user)
	if(asleep && !user.check_intent(I_FLAG_HARM))
		to_chat(user, SPAN_NOTICE("\The [src] is fast asleep. Best come back in the morning."))
		return TRUE
	return ..()

/mob/living/simple_animal/merchant/innkeeper/attackby(obj/item/W, mob/user)
	if(asleep && !user.check_intent(I_FLAG_HARM))
		to_chat(user, SPAN_NOTICE("\The [src] is fast asleep. Best come back in the morning."))
		return TRUE
	return ..()

/mob/living/simple_animal/merchant/innkeeper/get_examine_strings(mob/user, distance, infix, suffix)
	. = ..()
	if(asleep)
		. += SPAN_NOTICE("They're fast asleep.")
	else if(scrubbing)
		. += SPAN_NOTICE("They're busy scrubbing up a mess.")

// --- Cleaning ---------------------------------------------------------------------------------
// While awake (never at night), the innkeeper keeps an eye out for messes inside the inn - only the
// area their bar spot is in, never outside it. They walk over, scrub it up, then go back to whatever
// the schedule has them doing. They stay open for trade the whole time: anyone next to them can still shop.
// Dirt and filth mapped into the inn on purpose is left alone; only messes made during the round count.

/obj/effect/decal/cleanable
	/// TRUE for decals placed on the map (set dressing), as opposed to messes made during the round.
	var/mapped_mess = FALSE

/obj/effect/decal/cleanable/Initialize(ml, _age)
	if(ml)
		mapped_mess = TRUE
	return ..()

/mob/living/simple_animal/merchant/innkeeper/Life()
	. = ..()
	if(stat == DEAD || QDELETED(src) || leaving)
		return
	handle_cleaning()

/mob/living/simple_animal/merchant/innkeeper/Destroy()
	cleaning_target = null
	unreachable_messes = null
	return ..()

/// The area the innkeeper keeps clean: wherever their bar spot is.
/mob/living/simple_animal/merchant/innkeeper/proc/get_inn_area()
	var/turf/bar = get_storefront()
	return bar ? get_area(bar) : get_area(src)

/mob/living/simple_animal/merchant/innkeeper/proc/is_cleanable_mess(obj/effect/decal/cleanable/mess, area/inn)
	return istype(mess) && !QDELETED(mess) && !mess.mapped_mess && isturf(mess.loc) && get_area(mess) == inn && !(mess in unreachable_messes)

/mob/living/simple_animal/merchant/innkeeper/proc/handle_cleaning()
	if(asleep || scrubbing)
		return
	var/area/inn = get_inn_area()

	if(cleaning_target)
		// The mess vanished (someone else cleaned it, it dried up...) - stop and get back to work.
		if(!is_cleanable_mess(cleaning_target, inn))
			finish_cleaning_trip()
			return
		// Got there.
		if(get_dist(src, cleaning_target) <= 1)
			start_scrubbing()
			return
		// Gave up on the walk (blocked for good) - skip that mess for a while.
		if(!walking)
			LAZYDISTINCTADD(unreachable_messes, cleaning_target)
			finish_cleaning_trip()
		return

	if(current_schedule_period == "night" || walking || world.time < next_clean_check)
		return
	next_clean_check = world.time + clean_check_interval
	if(world.time >= next_unreachable_reset)
		unreachable_messes = null
		next_unreachable_reset = world.time + 5 MINUTES

	// Nearest fresh mess in the inn.
	var/obj/effect/decal/cleanable/nearest
	var/nearest_dist
	for(var/obj/effect/decal/cleanable/mess in inn)
		if(!is_cleanable_mess(mess, inn))
			continue
		var/dist = get_dist(src, mess)
		if(!nearest || dist < nearest_dist)
			nearest = mess
			nearest_dist = dist
	if(!nearest)
		return

	cleaning_target = nearest
	if(nearest_dist <= 1)
		start_scrubbing()
		return
	// Walk onto the mess, or next to it if it's somewhere we can't stand (under a table, say).
	var/turf/mess_turf = get_turf(nearest)
	var/turf/dest = npc_turf_standable(mess_turf) ? mess_turf : null
	if(!dest)
		for(var/dir in global.cardinal)
			var/turf/T = get_step(mess_turf, dir)
			if(npc_turf_standable(T) && get_area(T) == inn)
				dest = T
				break
	if(!dest)
		LAZYDISTINCTADD(unreachable_messes, nearest)
		cleaning_target = null
		return
	npc_walk_to(dest)

/mob/living/simple_animal/merchant/innkeeper/proc/start_scrubbing()
	if(scrubbing || !cleaning_target)
		return
	scrubbing = TRUE
	if(get_turf(cleaning_target) != get_turf(src))
		set_dir(get_dir(src, cleaning_target))
	visible_message(SPAN_NOTICE("\The [src] pulls the rag off their shoulder and starts scrubbing at \the [cleaning_target]."))
	addtimer(CALLBACK(src, PROC_REF(finish_scrubbing)), clean_time)

/mob/living/simple_animal/merchant/innkeeper/proc/finish_scrubbing()
	if(QDELETED(src))
		return
	scrubbing = FALSE
	if(stat != DEAD && !asleep && cleaning_target && !QDELETED(cleaning_target) && get_dist(src, cleaning_target) <= 1)
		var/turf/T = get_turf(cleaning_target)
		visible_message(SPAN_NOTICE("\The [src] wipes up \the [cleaning_target]."))
		qdel(cleaning_target)
		T?.clean() // Blood and the like left on the floor itself.
		next_clean_check = world.time + 5 SECONDS // Glance around again soon - messes rarely come alone.
	finish_cleaning_trip()

/// Done with (or giving up on) a mess: head back to wherever the schedule has us.
/mob/living/simple_animal/merchant/innkeeper/proc/finish_cleaning_trip()
	cleaning_target = null
	scrubbing = FALSE
	if(current_anchor && get_turf(src) != get_turf(current_anchor))
		npc_walk_to(current_anchor)

// While off cleaning, don't let the usual "get back to your post"/wander logic pull us away mid-job.
// A new schedule period still takes over as soon as the job is done.
/mob/living/simple_animal/merchant/innkeeper/update_schedule(force = FALSE)
	if(cleaning_target)
		return
	return ..()

/mob/living/simple_animal/merchant/innkeeper/check_off_post()
	if(cleaning_target)
		return
	return ..()

/mob/living/simple_animal/merchant/innkeeper/handle_wander()
	if(cleaning_target)
		return
	return ..()

// A wandering merchant: carries a shifting handful of oddments, cheap, and it buys.
// Meant to be placed via /obj/abstract/landmark/merchant_post/roadside, not mapped directly.
/mob/living/simple_animal/merchant/roadside
	name = "roadside pedlar"
	desc = "A hunched baxxid with a blanket of oddments spread on the ground, all covered in lots of dirt."
	icon = 'mods/valsalia/icons/mobs/merchants/travelling_merchant.dmi'
	icon_state = ICON_STATE_WORLD
	vendor_name = "Roadside Pedlar"
	voiceline_key = "roadside"
	vendor_stock_slots = 4 // Carries 4 of the pool below on any given visit.
	// Curios, not staples: 1 or 2 of anything (stock is re-rolled fresh each visit anyway)
	vendor_stock_pool = list(
		/obj/item/seeds/shandseed                     = 2,
		/obj/item/seeds/mtearseed                     = 2,
		/obj/item/seeds/bluetomatoseed                = 2,
		/obj/item/seeds/reishimycelium                = 2,
		/obj/item/seeds/deathnettleseed               = 1,
		/obj/item/seeds/goldappleseed                 = 1,
		/obj/item/food/egg/lizard                     = 2,
		/obj/item/yinglet_egg                         = 1,
		/obj/item/screwdriver/gold                    = 1,
		/obj/item/clothing/webbing/drop_pouches/brown = 2,
		/obj/item/stack/material/ore/oxygen           = 2,
		/obj/item/stack/medical/resin                 = 2,
		/obj/item/stack/tile/carpet/magenta/fifty     = 1,
		/obj/item/food/ghostburger                    = 2,
		/obj/item/food/spider/cooked                  = 2,
		/obj/item/box/candles/scented                 = 2,
		/obj/item/toy/plushie/face_hugger             = 1,
		/obj/item/toy/eightball                       = 1,
		/obj/item/chems/glass/bucket/paint/red        = 2,
		/obj/item/chems/drinks/healthy_healthy_juice  = 1,
		/obj/item/hourglass                           = 1,
		/obj/item/paper_fortune_teller                = 1,
		/obj/item/book/virtues                        = 1,
		/obj/item/bikehorn/rubberducky                = 1,
		/obj/item/organ/internal/brain/insectoid      = 1,
		/obj/item/fossil/animal/skull/horned          = 1
	)
	vendor_prices = list(
		/obj/item/seeds/shandseed                     = 38,
		/obj/item/seeds/mtearseed                     = 38,
		/obj/item/seeds/bluetomatoseed                = 38,
		/obj/item/seeds/reishimycelium                = 40,
		/obj/item/food/egg/lizard                     = 36,
		/obj/item/clothing/webbing/drop_pouches/brown = 36,
		/obj/item/stack/material/ore/oxygen           = 36,
		/obj/item/stack/medical/resin                 = 40,
		/obj/item/stack/tile/carpet/magenta/fifty     = 38,
		/obj/item/food/ghostburger                    = 38,
		/obj/item/food/spider/cooked                  = 36,
		/obj/item/box/candles/scented                 = 36,
		/obj/item/toy/plushie/face_hugger             = 40,
		/obj/item/toy/eightball                       = 38,
		/obj/item/chems/glass/bucket/paint/red        = 36,
		/obj/item/paper_fortune_teller                = 38,
		/obj/item/book/virtues                        = 38,
		/obj/item/bikehorn/rubberducky                = 36,
		/obj/item/screwdriver/gold                    = 42,
		/obj/item/seeds/deathnettleseed              = 45,
		/obj/item/seeds/goldappleseed                = 48,
		/obj/item/yinglet_egg                        = 195,
		/obj/item/hourglass                          = 45,
		/obj/item/organ/internal/brain/insectoid     = 45,
		/obj/item/fossil/animal/skull/horned         = 45,
		/obj/item/chems/drinks/healthy_healthy_juice = 999
	)
	// Base offers before material/condition scaling (see get_buy_offer in _merchant.dm: final = base * material value * condition).
	vendor_buys = list(
		/obj/item/flame/torch               = 3,
		/obj/item/mollusc/clam/fished/pearl = 9,
		/obj/item/chems/drinks/bottle       = 1,
		// Weapons and armour - he's always after something to defend the road with.
		/obj/item/bladed                    = 6,  // axes, knives, spears, polearms
		/obj/item/sword                     = 10,
		/obj/item/whip                      = 8,
		/obj/item/gun                       = 8,
		/obj/item/clothing/head/helmet      = 6,
		/obj/item/clothing/suit/armor       = 10,
		// High-tier metals and gems only - common iron/steel ingots aren't worth his while.
		/obj/item/stack/material/ingot/mapped/silver     = 8,
		/obj/item/stack/material/ingot/mapped/osmium     = 10,
		/obj/item/stack/material/ingot/mapped/gold       = 12,
		/obj/item/stack/material/puck/mapped/uranium     = 12,
		/obj/item/stack/material/ingot/mapped/platinum   = 14,
		/obj/item/stack/material/gemstone/mapped/diamond = 20,
		// Medicine - always good for the road.
		/obj/item/stack/medical = 3 // bandages, ointment, splints; stack/medical/resin above already prices its own
	)
	// Crowns per unit of reagent - priced on top of whatever the container itself is worth
	// so a jar of yarrow tincture is worth more than an empty jar.
	vendor_reagent_buys = list(
		/decl/material/liquid/brute_meds  = 0.4, // yarrow and its tea/tincture
		/decl/material/liquid/burn_meds   = 0.4, // aloe and its tea/tincture
		/decl/material/liquid/antitoxins  = 0.3, // ginseng and its tea/tincture
		/decl/material/liquid/sedatives   = 0.3, // valerian and its tea/tincture
		/decl/material/liquid/painkillers = 0.3,
		/decl/material/liquid/oxy_meds    = 0.3,
		/decl/material/liquid/stabilizer  = 0.5
	)
	vendor_buy_budget = 120 // resets every time he leaves
	vendor_buy_budget_grows = TRUE // Sales top the purse back up during a visit, but it's still reset to 120 on the next reroll.



// Map this where the roadside pedlar should appear; he cycles in and out on his own.
/obj/abstract/landmark/merchant_post/roadside
	name = "roadside pedlar post"
	merchant_type = /mob/living/simple_animal/merchant/roadside
