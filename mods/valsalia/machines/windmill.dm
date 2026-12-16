// Windmill
//
// A flour mill driven by sail arms instead of the power grid. It's built on /obj/machinery/unpowered
// (see unpowered_machinery.dm), so it works on maps with no power.
//
// The mill is made of three swappable parts. Each one has three tiers and controls one stat:
//
//   * axle           - speed: how long each grind cycle takes.
//   * grinding stone - output: how much flour each grain makes.
//   * hopper         - storage: how much grain it holds waiting to be milled, and how much flour it holds once milled.
//
// How to use it:
//   - Load wheat into it by hand, or tip in a whole plant satchel.
//   - Click it with an empty hand to release (or set) the brake. Once running it grinds one grain per cycle by itself,
//     until the grain runs out, the flour store is full, or someone sets the brake.
//   - Use any open container (a flour sack, bowl, beaker) on it to scoop out flour.
//   - Wrench or hammer: work a part loose. Use a part on the mill to fit it again.
//   - A loose part is upgraded by using a stack of the right material on it, e.g. axle + 5 iron -> iron-banded axle.

// Mill parts
/obj/item/windmill_part
	abstract_type       = /obj/item/windmill_part
	icon                = 'icons/obj/kitchen.dmi' // TODO: dedicated windmill part sprites.
	icon_state          = "rgrinder"
	w_class             = ITEM_SIZE_LARGE
	material            = /decl/material/solid/organic/wood/oak
	material_alteration = MAT_FLAG_ALTERATION_COLOR

	// Current tier, 1 to length(tier_names).
	var/tier = 1
	// Display name for each tier.
	var/list/tier_names
	// Description for each tier.
	var/list/tier_descs
	// Cost to go up from each tier: list(material type = stack amount). One entry fewer than tier_names.
	var/list/tier_upgrades

/obj/item/windmill_part/Initialize()
	. = ..()
	set_tier(tier)

/obj/item/windmill_part/proc/get_max_tier()
	return length(tier_names)

/obj/item/windmill_part/proc/set_tier(new_tier)
	tier = clamp(new_tier, 1, get_max_tier())
	SetName(tier_names[tier])
	desc = tier_descs[tier]
	if(istype(loc, /obj/machinery/unpowered/windmill))
		var/obj/machinery/unpowered/windmill/mill = loc
		mill.on_parts_changed()

// Returns list(material type = amount) needed for the next tier, or null at the top tier.
/obj/item/windmill_part/proc/get_next_upgrade()
	if(tier >= get_max_tier())
		return null
	return tier_upgrades[tier]

/obj/item/windmill_part/proc/describe_next_upgrade()
	var/list/cost = get_next_upgrade()
	if(!cost)
		return "It has been improved as far as it will go."
	var/list/bits = list()
	for(var/mat_type in cost)
		var/decl/material/mat = GET_DECL(mat_type)
		bits += "[cost[mat_type]] [mat.solid_name || mat.name]"
	return "It could be improved with [english_list(bits)]."

// One-line summary of what this part does at its current tier.
/obj/item/windmill_part/proc/describe_stats()
	return null

/obj/item/windmill_part/get_examine_strings(mob/user, distance, infix, suffix)
	. = ..()
	var/stats = describe_stats()
	if(stats)
		. += SPAN_NOTICE(stats)
	. += SPAN_NOTICE(describe_next_upgrade())

/obj/item/windmill_part/attackby(obj/item/used_item, mob/user)
	if(istype(used_item, /obj/item/stack/material))
		return try_upgrade(user, used_item)
	return ..()

/obj/item/windmill_part/proc/try_upgrade(mob/user, obj/item/stack/material/stack)
	if(istype(loc, /obj/machinery/unpowered/windmill))
		to_chat(user, SPAN_WARNING("You can't work on \the [src] while it's fitted in the mill. Take it out first."))
		return TRUE

	var/list/cost = get_next_upgrade()
	if(!cost)
		to_chat(user, SPAN_WARNING("\The [src] can't be improved any further."))
		return TRUE

	var/needed = cost[stack.get_material_type()]
	if(!needed)
		to_chat(user, SPAN_WARNING("\The [src] won't take [stack.material?.solid_name || "that"]. [describe_next_upgrade()]"))
		return TRUE
	if(stack.get_amount() < needed)
		to_chat(user, SPAN_WARNING("You need [needed] [stack.singular_name]\s to improve \the [src], but you only have [stack.get_amount()]."))
		return TRUE

	var/old_name = name
	user.visible_message(
		SPAN_NOTICE("\The [user] starts working \the [stack] into \the [src]."),
		SPAN_NOTICE("You start working \the [stack] into \the [src].")
	)
	if(!do_after(user, 4 SECONDS, src) || QDELETED(src) || QDELETED(stack) || get_next_upgrade() != cost)
		return TRUE
	if(!stack.use(needed))
		return TRUE

	set_tier(tier + 1)
	user.visible_message(
		SPAN_NOTICE("\The [user] improves \the [old_name] into \a [src]."),
		SPAN_NOTICE("You improve \the [old_name] into \a [src].")
	)
	return TRUE

// Axle: speed

/obj/item/windmill_part/axle
	tier_names = list("wooden axle", "iron-banded axle", "steel axle")
	tier_descs = list(
		"A squared timber shaft that carries the sails' turning force down to the stones.",
		"A timber axle banded and pinned with iron, so it can take the sails at full speed.",
		"A forged steel axle. It barely flexes no matter how hard the wind drives it."
	)
	tier_upgrades = list(
		list(/decl/material/solid/metal/iron  = 5),  // tier 1 -> 2
		list(/decl/material/solid/metal/steel = 10)  // tier 2 -> 3
	)
	/// How long one grind cycle takes at each tier.
	var/list/cycle_times = list(8 SECONDS, 5 SECONDS, 3 SECONDS)

/obj/item/windmill_part/axle/proc/get_cycle_time()
	return cycle_times[tier]

/obj/item/windmill_part/axle/describe_stats()
	return "It turns the stones once every [get_cycle_time() / (1 SECOND)] seconds."

// Grinding stone: output

/obj/item/windmill_part/grindstone
	material   = /decl/material/solid/stone/sandstone
	tier_names = list("sandstone grinding stone", "granite grinding stone", "steel-hooped grinding stone")
	tier_descs = list(
		"A rough sandstone wheel. It does the job, but a lot of each grain is lost as grit and husk.",
		"A harder granite wheel with proper furrows cut into its face for a cleaner grind.",
		"A granite wheel bound in a steel hoop and trued to sit perfectly flat. Almost nothing is wasted."
	)
	tier_upgrades = list(
		list(/decl/material/solid/stone/granite = 10), // tier 1 -> 2
		list(/decl/material/solid/metal/steel   = 8)   // tier 2 -> 3
	)
	// Share of each grain's flour that ends up in the store, at each tier.
	var/list/yields = list(0.6, 0.8, 1)

/obj/item/windmill_part/grindstone/proc/get_yield()
	return yields[tier]

/obj/item/windmill_part/grindstone/describe_stats()
	return "It gets about [round(get_yield() * 100)]% of the flour out of each grain."

// Hopper: storage

/obj/item/windmill_part/hopper
	tier_names = list("small hopper", "large hopper", "iron-bound hopper")
	tier_descs = list(
		"A small wooden funnel for the grain, with a little bin underneath to catch the flour.",
		"A deeper wooden hopper, with a flour bin to match.",
		"A big hopper and flour bin bound in iron, so they hold their shape when packed full."
	)
	tier_upgrades = list(
		list(/decl/material/solid/organic/wood/oak = 10), // tier 1 -> 2
		list(/decl/material/solid/metal/iron       = 8)   // tier 2 -> 3
	)
	// How many grains it holds at each tier.
	var/list/grain_capacities = list(10, 20, 30)
	// How many units of flour it holds at each tier.
	var/list/flour_capacities = list(150, 300, 500)

/obj/item/windmill_part/hopper/proc/get_grain_capacity()
	return grain_capacities[tier]

/obj/item/windmill_part/hopper/proc/get_flour_capacity()
	return flour_capacities[tier]

/obj/item/windmill_part/hopper/describe_stats()
	return "It holds up to [get_grain_capacity()] grains and [get_flour_capacity()] units of flour."

// The mill
/obj/machinery/unpowered/windmill
	name       = "windmill"
	desc       = "A squat mill house with sail arms turning overhead. Grain goes in the hopper, flour comes out the bin."
	icon       = 'icons/obj/kitchen.dmi' // TODO: dedicated windmill sprite.
	icon_state = "rgrinder"
	density    = TRUE
	anchored   = TRUE
	layer      = BELOW_OBJ_LAYER
	base_type  = /obj/machinery/unpowered/windmill
	construct_state = null // No panel or circuit board, its parts are handled below.

	// Installed parts. Null while that part is taken out.
	var/obj/item/windmill_part/axle/axle
	var/obj/item/windmill_part/grindstone/grindstone
	var/obj/item/windmill_part/hopper/hopper
	// Grain waiting to be milled.
	var/list/obj/item/grain = list()
	// Units of flour milled and waiting to be collected.
	var/stored_flour = 0
	// TRUE while the brake is off and the stones are turning.
	var/milling = FALSE
	// Tier the parts start at.
	var/starting_tier = 1

/obj/machinery/unpowered/windmill/Initialize()
	. = ..()
	axle       = new(src)
	grindstone = new(src)
	hopper     = new(src)
	for(var/obj/item/windmill_part/part in get_installed_parts())
		part.set_tier(starting_tier)
	update_icon()

/obj/machinery/unpowered/windmill/Destroy()
	milling = FALSE
	QDEL_NULL(axle)
	QDEL_NULL(grindstone)
	QDEL_NULL(hopper)
	QDEL_NULL_LIST(grain)
	return ..()

/obj/machinery/unpowered/windmill/on_update_icon()
	icon_state = milling ? "[initial(icon_state)]_grinding" : initial(icon_state)

/obj/machinery/unpowered/windmill/proc/get_installed_parts()
	. = list()
	if(axle)
		. += axle
	if(grindstone)
		. += grindstone
	if(hopper)
		. += hopper

/obj/machinery/unpowered/windmill/proc/get_missing_part_names()
	. = list()
	if(!axle)
		. += "axle"
	if(!grindstone)
		. += "grinding stone"
	if(!hopper)
		. += "hopper"

// Called whenever a part is fitted, removed or changes tier.
/obj/machinery/unpowered/windmill/proc/on_parts_changed()
	if(milling && length(get_missing_part_names()))
		stop_milling("\The [src]'s stones shudder to a halt.")
	update_icon()

/obj/machinery/unpowered/windmill/proc/get_grain_capacity()
	return hopper ? hopper.get_grain_capacity() : 0

/obj/machinery/unpowered/windmill/proc/get_flour_capacity()
	return hopper ? hopper.get_flour_capacity() : 0

// How much flour this item holds, or 0 if it isn't grain.
/obj/machinery/unpowered/windmill/proc/get_grain_flour(obj/item/thing)
	return REAGENT_VOLUME(thing?.reagents, /decl/material/liquid/nutriment/flour) || 0

// Examine
/obj/machinery/unpowered/windmill/get_examine_strings(mob/user, distance, infix, suffix)
	. = ..()
	var/list/missing = get_missing_part_names()
	if(length(missing))
		. += SPAN_WARNING("It's missing its [english_list(missing)].")
	for(var/obj/item/windmill_part/part in get_installed_parts())
		. += SPAN_NOTICE("It has \a [part]. [part.describe_stats()]")
	if(hopper)
		. += SPAN_NOTICE("The hopper holds [length(grain)]/[get_grain_capacity()] grains and [round(stored_flour)]/[get_flour_capacity()] units of flour.")
	. += milling ? SPAN_NOTICE("The brake is off and the stones are turning.") : SPAN_NOTICE("The brake is on.")

// Interaction
/obj/machinery/unpowered/windmill/physical_attack_hand(mob/user)
	if(milling)
		stop_milling()
		user.visible_message(
			SPAN_NOTICE("\The [user] sets \the [src]'s brake."),
			SPAN_NOTICE("You set \the [src]'s brake and the stones slow to a stop.")
		)
		return TRUE
	if(!can_mill(user))
		return TRUE
	user.visible_message(
		SPAN_NOTICE("\The [user] releases \the [src]'s brake and the stones begin to turn."),
		SPAN_NOTICE("You release \the [src]'s brake and the stones begin to turn.")
	)
	start_milling()
	return TRUE

/obj/machinery/unpowered/windmill/attackby(obj/item/used_item, mob/user)

	if(istype(used_item, /obj/item/windmill_part))
		return install_part(user, used_item)

	if(IS_WRENCH(used_item) || IS_HAMMER(used_item))
		return remove_part(user, used_item)

	if(istype(used_item, /obj/item/plant_satchel))
		return load_from_satchel(user, used_item)

	if(get_grain_flour(used_item))
		return load_grain(user, used_item)

	if(istype(used_item, /obj/item/chems) && ATOM_IS_OPEN_CONTAINER(used_item))
		return collect_flour(user, used_item)

	return ..()

// Parts
/obj/machinery/unpowered/windmill/proc/install_part(mob/user, obj/item/windmill_part/part)
	if(milling)
		to_chat(user, SPAN_WARNING("Set the brake before working on \the [src]."))
		return TRUE
	var/obj/item/windmill_part/existing
	if(istype(part, /obj/item/windmill_part/axle))
		existing = axle
	else if(istype(part, /obj/item/windmill_part/grindstone))
		existing = grindstone
	else if(istype(part, /obj/item/windmill_part/hopper))
		existing = hopper
	else
		return FALSE
	if(existing)
		to_chat(user, SPAN_WARNING("\The [src] already has \a [existing] fitted."))
		return TRUE
	if(!user.try_unequip(part, src))
		return TRUE

	if(istype(part, /obj/item/windmill_part/axle))
		axle = part
	else if(istype(part, /obj/item/windmill_part/grindstone))
		grindstone = part
	else
		hopper = part
		// A smaller hopper may not hold everything that was in the mill.
		spill_overflow()

	user.visible_message(
		SPAN_NOTICE("\The [user] fits \the [part] into \the [src]."),
		SPAN_NOTICE("You fit \the [part] into \the [src].")
	)
	playsound(loc, 'sound/items/Deconstruct.ogg', 40, TRUE)
	on_parts_changed()
	return TRUE

/obj/machinery/unpowered/windmill/proc/remove_part(mob/user, obj/item/tool)
	if(milling)
		to_chat(user, SPAN_WARNING("Set the brake before working on \the [src]."))
		return TRUE
	var/list/parts = get_installed_parts()
	if(!length(parts))
		to_chat(user, SPAN_WARNING("\The [src] has no parts left to take out."))
		return TRUE

	var/obj/item/windmill_part/target = parts[1]
	if(length(parts) > 1)
		target = input(user, "Which part do you want to take out?", "Windmill") as null|anything in parts
	if(!target || QDELETED(src) || target.loc != src || milling)
		return TRUE
	if(user.get_active_held_item() != tool || !CanPhysicallyInteract(user))
		return TRUE

	playsound(loc, 'sound/items/Ratchet.ogg', 50, TRUE)
	user.visible_message(
		SPAN_NOTICE("\The [user] starts working \the [target] loose from \the [src]."),
		SPAN_NOTICE("You start working \the [target] loose from \the [src].")
	)
	if(!do_after(user, 4 SECONDS, src) || QDELETED(target) || target.loc != src || milling)
		return TRUE

	if(target == axle)
		axle = null
	else if(target == grindstone)
		grindstone = null
	else if(target == hopper)
		hopper = null
		// No hopper, nothing to hold the grain or flour.
		spill_overflow()

	target.dropInto(loc)
	user.put_in_hands(target)
	user.visible_message(
		SPAN_NOTICE("\The [user] takes \the [target] out of \the [src]."),
		SPAN_NOTICE("You take \the [target] out of \the [src].")
	)
	on_parts_changed()
	return TRUE

// Drops grain and flour the hopper can no longer hold.
/obj/machinery/unpowered/windmill/proc/spill_overflow()
	var/turf/T = get_turf(src)
	var/spilled = FALSE
	while(length(grain) > get_grain_capacity())
		var/obj/item/thing = grain[length(grain)]
		grain -= thing
		thing.dropInto(T)
		spilled = TRUE
	var/flour_capacity = get_flour_capacity()
	if(stored_flour > flour_capacity)
		var/spill = stored_flour - flour_capacity
		stored_flour = flour_capacity
		if(T)
			new /obj/effect/decal/cleanable/flour(T)
		if(spill >= 1)
			spilled = TRUE
	if(spilled)
		visible_message(SPAN_WARNING("Grain and flour spill out of \the [src]!"))

// Loading and collecting
/obj/machinery/unpowered/windmill/proc/load_grain(mob/user, obj/item/thing)
	if(!hopper)
		to_chat(user, SPAN_WARNING("\The [src] has no hopper to put grain in."))
		return TRUE
	if(length(grain) >= get_grain_capacity())
		to_chat(user, SPAN_WARNING("The hopper is full."))
		return TRUE
	if(!user.try_unequip(thing, src))
		return TRUE
	grain += thing
	to_chat(user, SPAN_NOTICE("You tip \the [thing] into \the [src]'s hopper."))
	return TRUE

/obj/machinery/unpowered/windmill/proc/load_from_satchel(mob/user, obj/item/plant_satchel/satchel)
	if(!hopper)
		to_chat(user, SPAN_WARNING("\The [src] has no hopper to put grain in."))
		return TRUE
	if(!satchel.storage)
		return TRUE
	var/loaded = 0
	for(var/obj/item/thing in satchel)
		if(length(grain) >= get_grain_capacity())
			break
		if(!get_grain_flour(thing))
			continue
		satchel.storage.remove_from_storage(user, thing, src)
		grain += thing
		loaded++
	satchel.storage.finish_bulk_removal()
	if(!loaded)
		if(length(grain) >= get_grain_capacity())
			to_chat(user, SPAN_WARNING("The hopper is full."))
		else
			to_chat(user, SPAN_WARNING("There's no grain in \the [satchel]."))
		return TRUE
	to_chat(user, SPAN_NOTICE("You tip [loaded] grain\s from \the [satchel] into \the [src]'s hopper."))
	return TRUE

/obj/machinery/unpowered/windmill/proc/collect_flour(mob/user, obj/item/chems/container)
	if(stored_flour < 1)
		to_chat(user, SPAN_WARNING("There's no flour in \the [src]'s bin."))
		return TRUE
	var/space = REAGENTS_FREE_SPACE(container.reagents)
	if(space <= 0)
		to_chat(user, SPAN_WARNING("\The [container] is full."))
		return TRUE
	var/amount = round(min(space, stored_flour))
	if(amount <= 0)
		return TRUE
	stored_flour -= amount
	container.add_to_reagents(/decl/material/liquid/nutriment/flour, amount)
	user.visible_message(
		SPAN_NOTICE("\The [user] scoops flour out of \the [src] into \the [container]."),
		SPAN_NOTICE("You scoop [amount] unit\s of flour out of \the [src] into \the [container].")
	)
	return TRUE

// Empties the grain back out of the hopper.
/obj/machinery/unpowered/windmill/verb/empty_hopper()
	set name = "Empty Windmill Hopper"
	set category = "Object"
	set src in oview(1)

	if(!isliving(usr) || !CanPhysicallyInteract(usr))
		return
	if(milling)
		to_chat(usr, SPAN_WARNING("Set the brake first."))
		return
	if(!length(grain))
		to_chat(usr, SPAN_WARNING("There's no grain in \the [src]'s hopper."))
		return
	for(var/obj/item/thing in grain)
		thing.dropInto(loc)
	grain.Cut()
	usr.visible_message(SPAN_NOTICE("\The [usr] empties the grain out of \the [src]'s hopper."))

// Milling
// Whether the mill could run right now. Tells the user why not if one is given.
/obj/machinery/unpowered/windmill/proc/can_mill(mob/user)
	var/list/missing = get_missing_part_names()
	if(length(missing))
		if(user)
			to_chat(user, SPAN_WARNING("\The [src] can't run without its [english_list(missing)]."))
		return FALSE
	if(!length(grain))
		if(user)
			to_chat(user, SPAN_WARNING("The hopper is empty."))
		return FALSE
	if(stored_flour >= get_flour_capacity())
		if(user)
			to_chat(user, SPAN_WARNING("The flour bin is full."))
		return FALSE
	return TRUE

/obj/machinery/unpowered/windmill/proc/start_milling()
	milling = TRUE
	update_icon()
	playsound(loc, 'sound/machines/grinder.ogg', 40, TRUE)
	addtimer(CALLBACK(src, PROC_REF(mill_cycle)), axle.get_cycle_time(), TIMER_UNIQUE | TIMER_OVERRIDE)

/obj/machinery/unpowered/windmill/proc/stop_milling(message)
	if(!milling)
		return
	milling = FALSE
	update_icon()
	if(message)
		visible_message(SPAN_NOTICE(message))

// Grinds one grain, then queues the next cycle if there's more to do.
/obj/machinery/unpowered/windmill/proc/mill_cycle()
	if(!milling || QDELETED(src))
		return
	if(!can_mill())
		stop_milling(length(grain) ? "\The [src]'s flour bin is full and the stones grind to a halt." : "\The [src]'s hopper runs empty and the stones grind to a halt.")
		return

	var/obj/item/thing = grain[1]
	grain -= thing
	stored_flour = min(stored_flour + get_grain_flour(thing) * grindstone.get_yield(), get_flour_capacity())
	qdel(thing)

	if(!can_mill())
		stop_milling(length(grain) ? "\The [src]'s flour bin is full and the stones grind to a halt." : "\The [src]'s hopper runs empty and the stones grind to a halt.")
		return
	playsound(loc, 'sound/machines/grinder.ogg', 40, TRUE)
	addtimer(CALLBACK(src, PROC_REF(mill_cycle)), axle.get_cycle_time(), TIMER_UNIQUE | TIMER_OVERRIDE)

// Map variants
/obj/machinery/unpowered/windmill/improved
	starting_tier = 2

/obj/machinery/unpowered/windmill/upgraded
	starting_tier = 3
