// NPC schedule waypoints for this map's town.

// Outdoors but inside the village
/obj/abstract/landmark/npc_waypoint/town_outside
	name = "npc waypoint - town outside"
	waypoint_tag = "town_outside"

// General standing/milling spot inside the inn.
/obj/abstract/landmark/npc_waypoint/inn
	name = "npc waypoint - inn"
	waypoint_tag = "inn"

// One per chair in the inn. Seats are held by one NPC at a time and they don't wander off them
/obj/abstract/landmark/npc_waypoint/inn_seat
	name = "npc waypoint - inn seat"
	waypoint_tag = "inn_seat"
	seat = TRUE
	fallback_tag = "inn" // All taken -> stand around the inn instead

// General spot inside the lord's home
/obj/abstract/landmark/npc_waypoint/lord_home
	name = "npc waypoint - lord's home"
	waypoint_tag = "lord_home"

// One per chair in the lord's home
/obj/abstract/landmark/npc_waypoint/lord_home_seat
	name = "npc waypoint - lord's home seat"
	waypoint_tag = "lord_home_seat"
	seat = TRUE
	fallback_tag = "lord_home"

// Where travellers (traveller_visit event) appear, and the way they leave again - put these at the
// roads into town. Each traveller leaves by the gate they arrived at.
/obj/abstract/landmark/npc_waypoint/traveller_gate
	name = "npc waypoint - traveller gate"
	waypoint_tag = "traveller_gate"

// Generic per-NPC home marker - set waypoint_tag per placed instance (e.g. "tailor_home") to
// match the home_tag var on the one NPC that should walk here
/obj/abstract/landmark/npc_waypoint/home
	name = "npc waypoint - home (set waypoint_tag!)"

// Each merchant's home and shop, matching its home_tag/business_tag.
// Place a few of each around a building to have them move between spots.

/obj/abstract/landmark/npc_waypoint/tailor_home
	name = "npc waypoint - tailor home"
	waypoint_tag = "tailor_home"

/obj/abstract/landmark/npc_waypoint/tailor_business
	name = "npc waypoint - tailor business"
	waypoint_tag = "tailor_business"
	stay_put = TRUE // Work spot - stand here trading, don't wander

/obj/abstract/landmark/npc_waypoint/general_home
	name = "npc waypoint - general store home"
	waypoint_tag = "general_home"

/obj/abstract/landmark/npc_waypoint/general_business
	name = "npc waypoint - general store business"
	waypoint_tag = "general_business"
	stay_put = TRUE // Work spot - stand here trading, don't wander

/obj/abstract/landmark/npc_waypoint/apothecary_home
	name = "npc waypoint - apothecary home"
	waypoint_tag = "apothecary_home"

/obj/abstract/landmark/npc_waypoint/apothecary_business
	name = "npc waypoint - apothecary business"
	waypoint_tag = "apothecary_business"
	stay_put = TRUE // Work spot - stand here trading, don't wander

/obj/abstract/landmark/npc_waypoint/butcher_home
	name = "npc waypoint - butcher home"
	waypoint_tag = "butcher_home"

/obj/abstract/landmark/npc_waypoint/butcher_business
	name = "npc waypoint - butcher business"
	waypoint_tag = "butcher_business"
	stay_put = TRUE // Work spot - stand here trading, don't wander

/obj/abstract/landmark/npc_waypoint/farmer_home
	name = "npc waypoint - farmer home"
	waypoint_tag = "farmer_home"

/obj/abstract/landmark/npc_waypoint/farmer_business
	name = "npc waypoint - farmer business"
	waypoint_tag = "farmer_business"
	stay_put = TRUE // Work spot - stand here trading, don't wander

// Innkeeper - never leaves the inn.

// Behind the bar. Their storefront: where they stand to serve.
/obj/abstract/landmark/npc_waypoint/innkeeper_bar
	name = "npc waypoint - innkeeper bar"
	waypoint_tag = "innkeeper_bar"
	stay_put = TRUE

// Kitchen work spots (stove, oven, pantry). Place several - one is picked each time.
/obj/abstract/landmark/npc_waypoint/innkeeper_kitchen
	name = "npc waypoint - innkeeper kitchen"
	waypoint_tag = "innkeeper_kitchen"
	stay_put = TRUE

// One on each inn bed. Held by one sleeper at a time; if every bed is taken, sleep it off in the kitchen.
/obj/abstract/landmark/npc_waypoint/inn_bed
	name = "npc waypoint - inn bed"
	waypoint_tag = "inn_bed"
	seat = TRUE
	fallback_tag = "innkeeper_kitchen"
