/datum/action/cooldown/spell/projectile/shadow_bolt
	npc_min_range = 1
	npc_max_range = 6

/datum/action/cooldown/spell/projectile/shadow_bolt/proc/npc_set_mode(index)
	if(index != current_mode)
		current_mode = index
		apply_mode(current_mode)

/datum/action/cooldown/spell/projectile/shadow_bolt/npc_use_chance(atom/target)
	var/mob/living/victim = target
	if(!isliving(victim))
		return 0
	if(npc_line_blocked(victim))
		npc_set_mode(2)
		return 50
	npc_set_mode(1)
	return 50

/datum/action/cooldown/spell/projectile/shadowcrash
	npc_max_range = 5
	npc_escape = TRUE

/datum/action/cooldown/spell/projectile/shadowcrash/proc/npc_set_mode(index)
	if(index != current_mode)
		current_mode = index
		apply_mode(current_mode)

/datum/action/cooldown/spell/projectile/shadowcrash/npc_use_chance(atom/target)
	var/mob/living/victim = target
	if(!isliving(victim))
		return 0
	var/mode_pick = rand(1, 2)
	npc_set_mode(mode_pick)
	return 40

/datum/action/cooldown/spell/shadowbreach
	npc_min_range = 2
	npc_max_range = 5
	npc_escape = TRUE

/datum/action/cooldown/spell/shadowbreach/npc_use_chance(atom/target)
	var/mob/living/victim = target
	if(!isliving(victim))
		return 0
	var/pinned = npc_target_pinned(victim)
	if(!pinned && !npc_target_closing(victim))
		return 0
	. = pinned ? 50 + pyro_npc_scorch_bonus(victim, 2) : 60
	if(victim.client)
		. *= 0.6

/datum/action/cooldown/spell/shadowbreach/npc_strafes_while_charging()
	return FALSE
