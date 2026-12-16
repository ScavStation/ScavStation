/datum/map/valSal_port
	event_container_mundane  = /datum/event_container/mundane/fantasy
	event_container_moderate = /datum/event_container/moderate/fantasy
	event_container_major    = /datum/event_container/major/fantasy

// TODO: more appropriate events.
/datum/event_container/mundane/fantasy
	available_events = list(
		new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Nothing", /datum/event/nothing,	100),
		new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Vermin Infestation", /datum/event/infestation_valsalia, 100,	list(ASSIGNMENT_JANITOR = 100)),
		new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Bristleback Attack", /datum/event/bristleback_attack, 5, list(ASSIGNMENT_SECURITY = 20)),
		new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Bandit Attack", /datum/event/thug_attack, 5, list(ASSIGNMENT_SECURITY = 20)),
		new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Random Ailments",				/datum/event/ailments,				50, 	list(ASSIGNMENT_ANY = 1)),
		new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Random Bear Attack", /datum/event/random_bear_walks_in,	10, list(ASSIGNMENT_SECURITY = 20)),
		new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Wildlife Sighting", /datum/event/wildlife_spawn, 60),
		new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Travellers", /datum/event/traveller_visit, 40)
	)

/datum/event_container/moderate/fantasy
	available_events = list(
		new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Nothing", /datum/event/nothing,	100),
		new /datum/event_meta(EVENT_LEVEL_MODERATE, "Bristleback Attack", /datum/event/bristleback_attack, 13, list(ASSIGNMENT_SECURITY = 20)),
		new /datum/event_meta(EVENT_LEVEL_MODERATE, "Bandit Attack", /datum/event/thug_attack, 13, list(ASSIGNMENT_SECURITY = 20)),
		new /datum/event_meta(EVENT_LEVEL_MODERATE, "Heat Wave", /datum/event/heat_wave, 25),
		new /datum/event_meta(EVENT_LEVEL_MODERATE, "Cold Front", /datum/event/cold_front, 25),
		new /datum/event_meta(EVENT_LEVEL_MODERATE, "Meteor Strike", /datum/event/meteor_strike, 25),
		new /datum/event_meta(EVENT_LEVEL_MODERATE, "Restless Shade", /datum/event/stalker_attack, 7, list(ASSIGNMENT_SECURITY = 20)),
		new /datum/event_meta(EVENT_LEVEL_MODERATE, "Wildlife Sighting", /datum/event/wildlife_spawn, 40)
	)

/datum/event_container/major/fantasy
	available_events = list(
		new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Nothing", /datum/event/nothing,	100),
		new /datum/event_meta(EVENT_LEVEL_MAJOR, "Bristleback Attack", /datum/event/bristleback_attack, 0, list(ASSIGNMENT_SECURITY = 20)),
		new /datum/event_meta(EVENT_LEVEL_MAJOR, "Bandit Attack", /datum/event/thug_attack, 0, list(ASSIGNMENT_SECURITY = 20)),
		new /datum/event_meta(EVENT_LEVEL_MAJOR, "Random Bear Attack",	/datum/event/random_bear_walks_in,	0, list(ASSIGNMENT_SECURITY = 20)),
		new /datum/event_meta(EVENT_LEVEL_MAJOR, "Restless Shade", /datum/event/stalker_attack, 8, list(ASSIGNMENT_SECURITY = 20)),
		//new /datum/event_meta(EVENT_LEVEL_MAJOR, "Night Terror", /datum/event/night_terror_attack/valSal_port, 15, list(ASSIGNMENT_SECURITY = 20))
	)
