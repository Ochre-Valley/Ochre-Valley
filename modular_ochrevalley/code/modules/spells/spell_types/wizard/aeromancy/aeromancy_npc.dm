/datum/action/cooldown/spell/projectile/windblade_volley
	npc_min_range = 1
	npc_max_range = 5

/datum/action/cooldown/spell/projectile/windblade_volley/proc/npc_set_mode(index)
	if(index != current_mode)
		current_mode = index
		apply_mode(current_mode)

/datum/action/cooldown/spell/projectile/windblade_volley/npc_use_chance(atom/target)
	var/mob/living/victim = target
	if(!isliving(victim))
		return 0
	var/fire_mode = rand(1,2)
	npc_set_mode(fire_mode)
	if(npc_line_blocked(victim))
		return 20
	return 50

/datum/action/cooldown/spell/tailwind
	npc_min_range = 2
	npc_max_range = 5
	var/datum/weakref/npc_line_ref

/datum/action/cooldown/spell/tailwind/npc_strafes_while_charging()
	return FALSE

/datum/action/cooldown/spell/tailwind/proc/npc_line_hostiles(atom/through)
	var/list/path = get_impact_turfs(through)
	if(!length(path) || npc_allies_in(path))
		return 0
	return npc_hostiles_in(path)

/datum/action/cooldown/spell/tailwind/npc_use_chance(atom/target)
	var/mob/living/victim = target
	if(!isliving(victim))
		return 0
	var/victim_count = npc_line_hostiles(victim)
	var/mob/living/best = victim
	var/best_count = victim_count
	for(var/mob/living/other in view(npc_max_range, owner))
		if(other == victim || other.stat == DEAD || npc_is_ally(other))
			continue
		var/count = npc_line_hostiles(other)
		if(count > best_count)
			best = other
			best_count = count
	if(get_dist(owner, victim) <= 2 && victim_count)
		if(best_count < 2)
			best = victim
			best_count = victim_count
		npc_line_ref = WEAKREF(best)
		return 60 + 10 * max(0, best_count - 1)
	if(best_count >= 2)
		npc_line_ref = WEAKREF(best)
		return 50 + 10 * (best_count - 2)
	npc_line_ref = null
	return 0

/datum/action/cooldown/spell/projectile/tempest
	npc_min_range = 1
	npc_max_range = 5

/datum/action/cooldown/spell/projectile/tempest/proc/npc_set_mode(index)
	if(index != current_mode)
		current_mode = index
		apply_mode(current_mode)

/datum/action/cooldown/spell/projectile/tempest/npc_use_chance(atom/target)
	var/mob/living/victim = target
	if(!isliving(victim))
		return 0
	var/fire_mode = rand(1,2)
	npc_set_mode(fire_mode)
	if(npc_line_blocked(victim))
		return 20
	return 50

/datum/action/cooldown/spell/projectile/wind_blade
	npc_min_range = 1
	npc_max_range = 5

/datum/action/cooldown/spell/projectile/wind_blade/npc_use_chance(atom/target)
	var/mob/living/victim = target
	if(!isliving(victim))
		return 0
	return 50
