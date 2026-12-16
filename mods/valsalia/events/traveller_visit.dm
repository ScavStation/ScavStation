// A small group of travellers arrives at one of the map's "traveller_gate" waypoints, stays a while
// in town, then leaves the way they came. Purely flavour - no announcement.
/datum/event/traveller_visit
	var/min_travellers = 1
	var/max_travellers = 3
	var/min_stay = 30 MINUTES
	var/max_stay = 60 MINUTES

/datum/event/traveller_visit/start()
	var/list/gates = global.npc_waypoints_by_tag["traveller_gate"]
	if(!length(gates))
		log_debug("Traveller visit found no traveller_gate waypoints on the map. Aborting.")
		kill()
		return
	var/turf/gate = pick(gates)
	for(var/i = 1 to rand(min_travellers, max_travellers))
		var/mob/living/simple_animal/npc/traveller/traveller = new(gate)
		traveller.set_departure(rand(min_stay, max_stay))
