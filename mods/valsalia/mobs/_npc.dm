// Shared base for any NPC that should be able to (optionally) follow a daily schedule between
// map-specific landmarks - trade-post merchants today, wandering townsfolk or guards later.
//
// Scheduling is entirely opt-in: an NPC with no `schedule` list set never moves on its own and
// behaves exactly like a mob with no automove logic at all. Landmarks themselves are map content
// (see e.g. maps/valSal_port/npc_waypoints.dm), not mod content, so a schedule here only ever
// refers to them by tag - swapping maps just means that map defines its own tags or the NPC's
// schedule silently does nothing.
//
// TO GIVE AN NPC A SCHEDULE, set on the subtype:
//   schedule  - assoc list of daycycle period name ("sunrise","daytime","sunset","night") to a
//               waypoint tag. Any period left out of the list defaults to "storefront" (wherever
//               this NPC was originally mapped/spawned), so you only need to list the exceptions,
//               e.g. schedule = list("night" = "home", "sunset" = "inn").
//               A period can also list several tags, e.g. "daytime" = list("inn", "town_outside"):
//               one is picked at random, and re-picked every schedule_reroll_interval while that
//               period lasts, so the NPC drifts between them.
//   home_tag  - the waypoint tag that "home" in the schedule above resolves to for THIS NPC.
//               Should be unique per-NPC (e.g. "tailor_home") - see npc_waypoints.dm.
//   business_tag - same idea for "business" in the schedule: the NPC's own shop/workplace to
//               potter around before or after hours (e.g. "tailor_business").
//   wander_radius - once "at" a schedule point, how far (tiles) the NPC roams around it instead
//               of standing frozen on the landmark. 0 disables wandering.
//
// Waypoint tags with more than one landmark placed under them (e.g. inn_landmark1,
// inn_landmark2) are picked from at random each time an NPC is sent there, so a crowd of
// townsfolk scheduled to the same building doesn't all pile onto the exact same tile.
//
// SEATS: landmarks with `seat = TRUE` (e.g. inn_seat) are claimed by one NPC at a time - an NPC
// sent to a seat tag only picks a seat nobody else is holding, and once there it stays put
// instead of wandering.
//
// FALLBACKS: a waypoint is "unusable" if every landmark under its tag is either a seat someone
// else holds, or a spot currently exposed to rain/snow (checked from the turf's real weather
// exposure, so any outdoor landmark gets this for free - patios, the town square, etc). When
// that happens the NPC follows that tag's `fallback_tag` (set on the landmark type, e.g.
// inn_seat -> "inn"), and keeps following fallbacks until something is usable. If the chain
// runs out it goes "home", and failing that back to "storefront" (where it was mapped).
// If rain starts while an NPC is parked somewhere exposed, it re-resolves on the spot.
//
// CROWD AMBIENCE: see handle_crowd_ambience() - areas opt in with npc_crowd_messages.

/mob/living/simple_animal/npc
	abstract_type = /mob/living/simple_animal/npc

	var/list/schedule // Assoc list of daycycle period name to waypoint tag. Null/absent = never moves on a schedule
	var/home_tag // Waypoint tag "home" resolves to in `schedule`, for this specific NPC. Set per-subtype.
	var/business_tag // Waypoint tag "business" resolves to in `schedule`, for this specific NPC. Set per-subtype.
	var/wander_radius = 4 // Tiles to roam from the current schedule point once arrived. 0 = stand still
	var/wander_interval = 20 SECONDS // Minimum deciseconds between wander re-rolls while parked at a schedule point
	var/turf/mapped_turf              // Where this NPC was originally placed - the "storefront" tag.
	var/current_schedule_period       // Which daycycle period we last resolved a destination for.
	var/atom/current_anchor           // The landmark (or mapped_turf) we're currently assigned to.
	var/tmp/turf/storefront_turf      // Where "storefront" actually sends us - see get_storefront().
	var/tmp/next_wander_time = 0
	var/max_path_length = 150 // Furthest (in steps) we'll plan a route - beyond this we fall back to walking in a straight line.
	var/tmp/list/walk_path    // Remaining turfs of the route we're following, next step first.
	var/tmp/turf/walk_destination
	var/tmp/walking = FALSE
	var/tmp/walk_failures = 0 // Consecutive blocked steps - enough of them and we re-plan the route.
	var/tmp/walk_replans = 0
	var/tmp/next_post_retry = 0 // world.time we may next retry reaching a spot we gave up walking to
	var/schedule_reroll_interval = 10 MINUTES // For periods listing several tags: how often to re-pick between them
	var/tmp/next_schedule_reroll = 0

/mob/living/simple_animal/npc/Initialize()
	. = ..()
	// Swap the stock "anchored/buckled/pinned" movement check for one that lets an anchored NPC walk
	// under its own power - see /datum/movement_handler/mob/physically_restrained/npc below.
	if(GetMovementHandler(/datum/movement_handler/mob/physically_restrained))
		AddMovementHandler(/datum/movement_handler/mob/physically_restrained/npc, /datum/movement_handler/mob/physically_restrained)
		RemoveMovementHandler(/datum/movement_handler/mob/physically_restrained)
	global.npc_list += src
	mapped_turf = get_turf(src)
	// Mapped merchants often carry a pixel_x/pixel_y nudge so they *look* like they're standing behind
	// their counter while really sitting on the table tile. Once an NPC walks around that offset
	// travels with it and the sprite is drawn a tile away from where it actually is - so anything
	// with a schedule drops it and physically stands behind the counter instead (see get_storefront()).
	if(length(schedule) && (default_pixel_x || default_pixel_y || pixel_x || pixel_y))
		default_pixel_x = 0
		default_pixel_y = 0
		reset_offsets(0)
	// No update_schedule() here - during map load the waypoint landmarks may not have registered
	// yet. current_schedule_period starts null, so the first Life() tick resolves it instead.

/mob/living/simple_animal/npc/Destroy()
	mapped_turf = null
	storefront_turf = null
	release_seat()
	global.npc_list -= src
	current_anchor = null
	. = ..()

// Mobs are ticked by SSmobs calling Life() every couple of seconds - they never get Process().
/mob/living/simple_animal/npc/Life()
	. = ..()
	if(stat == DEAD || QDELETED(src))
		return
	update_schedule()
	check_off_post()
	handle_wander()
	handle_crowd_ambience()

// NPCs don't talk out loud in shared public spaces (it'd bury real players' RP in babble).
// Instead, an area can list `npc_crowd_messages`, and while any NPC is standing in it, players in
// that area occasionally see one line of background noise.
/mob/living/simple_animal/npc/proc/handle_crowd_ambience()
	var/area/A = get_area(src)
	if(!A || !length(A.npc_crowd_messages) || world.time < A.next_npc_crowd_message)
		return
	A.next_npc_crowd_message = world.time + rand(A.npc_crowd_message_min_delay, A.npc_crowd_message_max_delay)

	var/list/listeners = list()
	for(var/mob/living/M in global.player_list)
		if(get_area(M) == A && M.stat == CONSCIOUS)
			listeners += M
	if(!length(listeners))
		return

	var/list/lines = A.npc_crowd_messages
	if(length(A.npc_busy_messages))
		var/npc_count = 0
		for(var/mob/living/simple_animal/npc/N in global.npc_list)
			if(N.stat != DEAD && get_area(N) == A)
				npc_count++
		if(npc_count >= A.npc_busy_threshold)
			lines = A.npc_busy_messages
	var/message = SPAN_NOTICE(FONT_SMALL("<i>[pick(lines)]</i>"))
	for(var/mob/living/M as anything in listeners)
		to_chat(M, message)

/area
	// Background lines shown to players here while at least one NPC is present. Null = never.
	var/list/npc_crowd_messages
	// Used instead of npc_crowd_messages once npc_busy_threshold or more NPCs are here. Optional.
	var/list/npc_busy_messages
	var/npc_busy_threshold = 3
	var/npc_crowd_message_min_delay = 4 MINUTES
	var/npc_crowd_message_max_delay = 8 MINUTES
	var/tmp/next_npc_crowd_message = 0

// Checks the current daycycle period for our z-level and, if it changed since last check, starts
// walking toward whatever the schedule says for it. Cheap no-op otherwise - safe to call every Life() tick.
/mob/living/simple_animal/npc/proc/update_schedule(force = FALSE)
	if(!length(schedule))
		return
	var/turf/T = get_turf(src)
	var/datum/level_data/level = T && SSmapping.levels_by_z[T.z]
	var/datum/daycycle/cycle = level?.daycycle_id ? SSdaycycle.get_daycycle(level.daycycle_id) : null
	var/period_name = cycle?.current_period?.name
	if(!period_name)
		return
	// Same period and still somewhere usable - nothing changes, else (new period, or rain has
	// started on our current spot) re-resolve the schedule.
	if(!force && period_name == current_schedule_period && !(current_anchor != get_storefront() && npc_waypoint_rained_on(current_anchor)) && !schedule_reroll_due())
		return
	current_schedule_period = period_name

	var/entry = schedule[period_name]
	if(islist(entry))
		entry = pick(entry)
		next_schedule_reroll = world.time + schedule_reroll_interval
	var/atom/anchor = resolve_waypoint(entry || "storefront")
	if(!anchor)
		return
	if(anchor == current_anchor)
		// Same spot as last period (e.g. business at sunrise, then the stall on that same tile for
		// daytime) - but we may have wandered off it or given up on the walk, so head back anyway.
		if(!walking && get_turf(src) != get_turf(anchor))
			npc_walk_to(anchor)
		return
	release_seat()
	current_anchor = anchor
	if(global.npc_seat_turfs[anchor])
		global.npc_seat_claims[anchor] = src
	next_wander_time = 0 // Arriving should let us roll a wander point right away, not wait a full interval.
	npc_walk_to(anchor)

// A walk can give up short of its spot (someone standing in a doorway, a door mid-swing...). For
// spots we're meant to stand still on - work spots, seats - keep retrying every so often instead of
// idling one tile off until the next period. Wander anchors only care if we've drifted out of range.
/mob/living/simple_animal/npc/proc/check_off_post()
	if(walking || !current_anchor || world.time < next_post_retry)
		return
	var/turf/post = get_turf(current_anchor)
	if(!post || get_turf(src) == post)
		return
	var/must_stand_on_it = global.npc_stay_put_turfs[current_anchor] || current_anchor == storefront_turf
	if(!must_stand_on_it && get_dist(src, post) <= wander_radius)
		return
	next_post_retry = world.time + 10 SECONDS
	npc_walk_to(current_anchor)

// TRUE when the current period lists several tags and it's time to re-pick between them.
/mob/living/simple_animal/npc/proc/schedule_reroll_due()
	return islist(schedule[current_schedule_period]) && world.time >= next_schedule_reroll

// Resolves a schedule tag to a turf, walking a fallback chain until
// something usable turns up, then "home", then "storefront" as the final safety nets.
/mob/living/simple_animal/npc/proc/resolve_waypoint(waypoint_tag)
	var/list/tried = list()
	for(var/next_tag in list(waypoint_tag, "home", "storefront"))
		next_tag = expand_waypoint_alias(next_tag)
		while(next_tag && !(next_tag in tried)) // `tried` also stops a fallback loop (a -> b -> a) spinning forever
			tried += next_tag
			var/atom/found = (next_tag == "storefront") ? get_storefront() : pick_npc_waypoint(next_tag, src)
			if(found)
				return found
			next_tag = expand_waypoint_alias(global.npc_waypoint_fallbacks[next_tag])
	return null

// "home"/"business" are stand-ins for this NPC's own home_tag/business_tag (e.g. "tailor_home"),
// swapped for the real tag up front so that tag's own fallback_tag is followed too
/mob/living/simple_animal/npc/proc/expand_waypoint_alias(waypoint_tag)
	if(waypoint_tag == "home")
		return home_tag
	if(waypoint_tag == "business")
		return business_tag
	return waypoint_tag

// "storefront" is where we work during opening hours: our business waypoint if one is placed -
// that's the tile a merchant should stand on, unmoving, while trading. Without one, it's where we
// were mapped, or the floor beside it if we were mapped standing ON the counter table (which
// nobody can walk back onto). Worked out on first use rather than in Initialize(), since
// waypoints don't exist yet during map load.
/mob/living/simple_animal/npc/proc/get_storefront()
	if(storefront_turf)
		return storefront_turf
	var/list/business_spots = global.npc_waypoints_by_tag[business_tag]
	if(length(business_spots))
		storefront_turf = business_spots[1]
		return storefront_turf
	if(!mapped_turf)
		return null
	if(npc_turf_standable(mapped_turf))
		storefront_turf = mapped_turf
		return storefront_turf
	for(var/dir in global.cardinal)
		var/turf/T = get_step(mapped_turf, dir)
		if(npc_turf_standable(T))
			storefront_turf = T
			return storefront_turf
	return mapped_turf // Boxed in on every side - nothing better to offer.

// Frees up the seat we're holding for the next NPC scheduled there.
/mob/living/simple_animal/npc/proc/release_seat()
	if(current_anchor && global.npc_seat_claims[current_anchor] == src)
		global.npc_seat_claims -= current_anchor

// Plain start_automove() just steps in a straight line at the target and jams on the first wall,
// so schedule/wander walks plan a route with AStar first (through closed, unlocked doors - bumping
// a structure door opens it) and then automove to each turf of it in turn.
/mob/living/simple_animal/npc/proc/npc_walk_to(atom/dest, replanning = FALSE)
	var/turf/goal = get_turf(dest)
	walk_path = null
	walk_destination = goal
	walk_failures = 0
	if(!replanning)
		walk_replans = 0
	if(!goal)
		return
	walking = TRUE
	// Planned in its own call: npc_walk_to() is reached from Life(), which must never sleep, and the
	// pathfinder is allowed to (it can spread big searches over several ticks).
	INVOKE_ASYNC(src, PROC_REF(plan_route), goal)

/mob/living/simple_animal/npc/proc/plan_route(turf/goal)
	var/list/path = find_path_astar(get_turf(src), goal, TYPE_PROC_REF(/turf, npc_walkable_cardinals), TYPE_PROC_REF(/turf, npc_path_cost), 0, max_path_length)
	if(QDELETED(src) || !walking || walk_destination != goal)
		return // Sent somewhere else (or stopped) while planning - this route is stale.
	if(length(path) > 1)
		path.Cut(1, 2) // First entry is the turf we're already standing on.
		walk_path = path
		start_automove(walk_path[1])
	else
		if(get_turf(src) != goal)
			log_debug("NPC [src] ([x],[y],[z]) found no route to [goal] ([goal.x],[goal.y],[goal.z]) - falling back to a straight line.")
		start_automove(goal) // No route found - straight line is better than nothing.

// Merchants stay anchored permanently: anchored is what stops players pushing, pulling or
// swapping places with them (a help-intent swap teleports both mobs and skips railing/table
// checks - that's how a walking NPC ended up "phasing" through things when this used to be
// toggled off mid-walk). The NPC's own steps get through via the handler below instead.
/datum/movement_handler/mob/physically_restrained/npc/MayMove(mob/mover, is_external)
	if(mover != mob || !mob.anchored)
		return ..()
	// Walking under our own power: run the buckled/pinned/grabbed checks, just not the anchored one.
	mob.anchored = FALSE
	. = ..()
	mob.anchored = TRUE

// Never shove, swap places with, or push anything out of the way - just the normal bump (which is
// what opens a structure door). A blocked step counts as a failed_automove() and we re-plan.
/mob/living/simple_animal/npc/Bump(atom/movable/AM, yes)
	if(ismovable(AM) && !istype(AM, /obj/structure/door))
		return
	return ..()

/mob/living/simple_animal/npc/can_swap_with(mob/living/tmob)
	return FALSE

/mob/living/simple_animal/npc/stop_automove()
	walking = FALSE
	walk_path = null
	return ..()

/mob/living/simple_animal/npc/finished_automove()
	. = ..()
	// Only react to our own route - AI-driven automoves (a guard's chase) pass straight through.
	if(!walking || _automove_target != (length(walk_path) ? walk_path[1] : walk_destination))
		return
	walk_failures = 0
	if(length(walk_path))
		walk_path.Cut(1, 2)
		if(length(walk_path))
			start_automove(walk_path[1])
			return
		if(get_turf(src) != walk_destination)
			start_automove(walk_destination)
			return
	// Arrived. Linger a while before the first wander roll instead of immediately setting off again.
	stop_automove()
	next_wander_time = world.time + wander_interval
	face_spot_direction()
	on_arrived()

// Called whenever a walk reaches its destination. For subtypes to hook (e.g. a traveller leaving town).
/mob/living/simple_animal/npc/proc/on_arrived()
	return

// If the tile we're standing on has a facing marker (see /obj/abstract/landmark/npc_facing), turn
// that way - e.g. a shopkeeper looking out over the counter instead of at the wall behind them.
// Failing that, sitting on a chair faces the way the chair does.
/mob/living/simple_animal/npc/proc/face_spot_direction()
	var/turf/T = get_turf(src)
	var/face = T && global.npc_facing_by_turf[T]
	if(!face)
		var/obj/structure/chair/chair = locate() in T
		face = chair?.dir
	if(face && dir != face)
		set_dir(face)

/mob/living/simple_animal/npc/failed_automove()
	. = ..()
	if(!walking || !walk_destination)
		return
	// Blocked (a player in the way, a door that won't budge...). A door that's opening clears
	// itself in a tick or two; anything longer gets a fresh route, and eventually we give up.
	if(++walk_failures < 10)
		return
	if(++walk_replans > 3)
		log_debug("NPC [src] ([x],[y],[z]) gave up walking to [walk_destination] ([walk_destination.x],[walk_destination.y]) after repeated blocked steps.")
		stop_automove()
		return
	npc_walk_to(walk_destination, TRUE)

// Waypoint lookup and the landmark type itself live here
var/global/list/npc_waypoints_by_tag = list()
var/global/list/npc_list = list() // Every live /mob/living/simple_animal/npc, for cheap "how many NPCs are in this area" counts
var/global/list/npc_seat_turfs = list() // Assoc list of turf = TRUE for every turf placed as a seat waypoint
var/global/list/npc_stay_put_turfs = list() // Assoc list of turf = TRUE for waypoints NPCs stand still on (seats, work spots)
var/global/list/npc_facing_by_turf = list() // Assoc list of turf = dir an NPC standing there should face
var/global/list/npc_seat_claims = list() // Assoc list of seat turf = the NPC currently holding it
var/global/list/npc_waypoint_fallbacks = list() // Assoc list: waypoint tag -> the fallback tag to try instead when nothing under it is usable

// TRUE if this spot is out in the open while it's raining/snowing/hailing on it.
/proc/npc_waypoint_rained_on(atom/A)
	var/turf/T = get_turf(A)
	var/obj/abstract/weather_system/weather = T?.weather // Only set on turfs actually exposed to the sky
	var/decl/state/weather/state = weather?.weather_system?.current_state
	return istype(state) && (state.is_liquid || state.is_ice)

// Returns a random usable turf registered under the given tag, or null if there isn't one -
// none placed, all seats held by some other (live) NPC, or all exposed to bad weather.
/proc/pick_npc_waypoint(waypoint_tag, mob/claimant)
	var/list/turfs = waypoint_tag ? global.npc_waypoints_by_tag[waypoint_tag] : null
	if(!length(turfs))
		return null
	var/list/free = list()
	for(var/turf/T in turfs)
		if(npc_waypoint_rained_on(T))
			continue
		var/mob/holder = global.npc_seat_claims[T]
		if(holder && (holder == claimant || QDELETED(holder) || holder.stat == DEAD))
			holder = null
		if(!holder)
			free += T
	return length(free) ? pick(free) : null

// Place one of these anywhere an NPC schedule should be able to
// send someone. Multiple landmarks can share a tag; pick_npc_waypoint() above then picks one at
// random each time, so a crowd scheduled to the same building doesn't all pile onto one tile.
/obj/abstract/landmark/npc_waypoint
	name = "npc waypoint"
	delete_me = TRUE
	var/waypoint_tag
	var/seat = FALSE // One NPC at a time; NPCs parked here sit still instead of wandering
	var/fallback_tag // Tag to try instead when nothing under our waypoint_tag is usable
	var/stay_put = FALSE // NPCs parked here stand still instead of wandering (seats always do). Use for work spots.

/obj/abstract/landmark/npc_waypoint/Initialize()
	if(!waypoint_tag)
		PRINT_STACK_TRACE("npc_waypoint placed with no waypoint_tag set at [get_turf(src)].")
	else
		var/turf/T = get_turf(src)
		LAZYADD(global.npc_waypoints_by_tag[waypoint_tag], T)
		if(seat)
			global.npc_seat_turfs[T] = TRUE
		if(seat || stay_put)
			global.npc_stay_put_turfs[T] = TRUE
		if(fallback_tag)
			global.npc_waypoint_fallbacks[waypoint_tag] = fallback_tag
	return ..()

// Drop one on the same tile as a waypoint (a merchant's business spot, a seat...) to set which way
// an NPC faces once it arrives there. Pick the subtype for the direction you want.
/obj/abstract/landmark/npc_facing
	abstract_type = /obj/abstract/landmark/npc_facing
	name = "npc facing"
	delete_me = TRUE
	var/face_dir = SOUTH

/obj/abstract/landmark/npc_facing/Initialize()
	var/turf/T = get_turf(src)
	if(T)
		global.npc_facing_by_turf[T] = face_dir
	return ..()

/obj/abstract/landmark/npc_facing/south
	name = "npc facing - south"
	face_dir = SOUTH

/obj/abstract/landmark/npc_facing/north
	name = "npc facing - north"
	face_dir = NORTH

/obj/abstract/landmark/npc_facing/east
	name = "npc facing - east"
	face_dir = EAST

/obj/abstract/landmark/npc_facing/west
	name = "npc facing - west"
	face_dir = WEST

// Once current schedule point, drift to a random nearby tile every so often instead of standing frozen on the landmark itself.
/mob/living/simple_animal/npc/proc/handle_wander()
	if(!current_anchor)
		return
	if(global.npc_stay_put_turfs[current_anchor] || current_anchor == storefront_turf)
		// Seated, or minding the shop - stay put until the schedule sends us elsewhere, and keep
		// facing the right way (being bumped or turning to trade can spin us around).
		if(!walking && get_turf(src) == get_turf(current_anchor))
			face_spot_direction()
		return
	if(wander_radius <= 0 || world.time < next_wander_time)
		return
	next_wander_time = world.time + wander_interval
	var/turf/anchor_turf = get_turf(current_anchor)
	if(!anchor_turf)
		return
	if(get_dist(src, anchor_turf) > wander_radius)
		return // Still travelling to the anchor - don't wander off until we're actually near it.
	if(walking)
		return
	var/list/spots = list()
	for(var/turf/T in orange(wander_radius, anchor_turf))
		if(npc_turf_standable(T))
			spots += T
	var/turf/dest = length(spots) && pick(spots)
	if(dest && dest != get_turf(src))
		npc_walk_to(dest)

// How deep the water on this turf is for someone walking on it - 0 if dry, or if there's a
// bridge/platform over it.
/proc/npc_turf_water_depth(turf/T)
	if(!istype(T) || T.get_supporting_platform())
		return 0
	return T.get_fluid_depth()

// AStar step cost for NPC routes: the usual distance, but wading through shallow water costs a lot
// more, so they only splash through when there's no reasonable dry way round. (Deep water is
// ruled out entirely in npc_walkable_cardinals().)
/turf/proc/npc_path_cost(turf/T)
	. = Distance(T)
	if(get_dist(src, T) == 1 && npc_turf_water_depth(T) >= FLUID_SHALLOW)
		. += 10

// Somewhere an NPC could actually stand - not a wall, not water, not inside a table/crate/other dense object.
/proc/npc_turf_standable(turf/T)
	if(!istype(T) || T.density)
		return FALSE
	if(npc_turf_water_depth(T) >= FLUID_SHALLOW)
		return FALSE
	for(var/obj/O in T)
		if(O.density && !(O.atom_flags & ATOM_FLAG_CHECKS_BORDER) && !istype(O, /obj/structure/door))
			return FALSE
	return TRUE

// AStar adjacency for NPC routes: cardinal neighbours we can step into - deep water excluded. Closed doors count as open
// (walking into one opens it) unless locked; border objects (railings, windows) only block their edge.
/turf/proc/npc_walkable_cardinals()
	. = list()
	for(var/dir in global.cardinal)
		var/turf/T = get_step(src, dir)
		if(!istype(T) || T.density)
			continue
		if(npc_turf_water_depth(T) >= FLUID_DEEP)
			continue // Never route through water deep enough to swim in.
		if(npc_link_blocked(src, T, dir))
			continue
		. += T

/proc/npc_link_blocked(turf/from_turf, turf/to_turf, dir)
	var/back_dir = global.reverse_dir[dir]
	for(var/obj/O in from_turf)
		if(O.density && (O.atom_flags & ATOM_FLAG_CHECKS_BORDER) && O.dir == dir)
			return TRUE
	for(var/obj/O in to_turf)
		if(!O.density)
			continue
		if(istype(O, /obj/structure/door))
			var/obj/structure/door/door = O
			if(door.lock?.isLocked())
				return TRUE
			continue
		if(O.atom_flags & ATOM_FLAG_CHECKS_BORDER)
			if(O.dir == back_dir)
				return TRUE
			continue
		return TRUE
	return FALSE
