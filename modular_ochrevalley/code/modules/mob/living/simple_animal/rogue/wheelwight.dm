/mob/living/simple_animal/hostile/boss/wheelwight
	name = "Wheelwight"
	desc = "A monstrous abomination of humen and device, built in a corrupted devotion to Xylix the Fateweaver."
	mob_biotypes = MOB_HUMANOID|MOB_UNDEAD
	boss_abilities = list(/datum/action/boss/lich_summon_minions)
	faction = list(FACTION_BANDITS)
	icon = 'modular_ochrevalley/icons/mob/wheelwight.dmi'
	icon_state = "wheelwight"
	icon_dead = "wheelwight_dead"
	ai_controller = /datum/ai_controller/wheelwight
	ranged = 1
	rapid = 3
	rapid_fire_delay = 8
	ranged_message = "invokes"
	ranged_cooldown_time = 40
	environment_smash = 0
	obj_damage = 100
	base_intents = list(/datum/intent/simple/wheelwight)
	melee_damage_lower = 40
	melee_damage_upper = 60
	health = 3000
	maxHealth = 3000
	STASTR = 20
	STAPER = 10
	STAINT = 10
	STACON = 20
	STAWIL = 10
	STASPD = 5
	STALUC = 20
	loot = list(/obj/effect/temp_visual/lich_dying)
	projectiletype = /obj/projectile/bullet/reusable/sling_bullet/bronze/wight
	var/allowed_projectile_types = list(/obj/projectile/magic/lightning,
	/obj/projectile/magic/sickness,
	/obj/projectile/magic/arcane_barrage,
	/obj/projectile/magic/acidsplash,
	/obj/projectile/magic/spitfire)
	patron = /datum/patron/divine/xylix
	footstep_type = FOOTSTEP_MOB_SHOE

	var/mob_type
	var/mob/new_mob
	var/minions_to_spawn = 5
	var/list/heretics = list(
		/mob/living/carbon/human/species/human/northern/xylix_heretic = 60,
	)
	var/list/weirdos = list(
		/mob/living/simple_animal/hostile/retaliate/rogue/troll/cave = 5,
		/mob/living/simple_animal/hostile/retaliate/rogue/wolf = 15,
		/mob/living/carbon/human/species/wildshape/bear = 5,
		/mob/living/simple_animal/hostile/retaliate/rogue/fae/glimmerwing = 10,
		/mob/living/carbon/human/species/human/northern/doppelganger = 1,
		/mob/living/simple_animal/hostile/rogue/deepone/hound = 10,
		/mob/living/carbon/human/species/goblin/npc = 10,
	)
	capture_difficulty = INFINITY

	anchored = TRUE
	var/spinning = FALSE

	pixel_x = -16
	pixel_y = -16

/datum/intent/simple/wheelwight
	name = "force"
	icon_state = "instrike"
	attack_verb = list("forces", "smashes")
	animname = "strike"
	blade_class = BCLASS_BLUNT
	hitsound = "punch_hard"
	chargetime = 0
	penfactor = PEN_NONE
	swingdelay = 0
	candodge = TRUE
	canparry = TRUE
	miss_text = "rams nothing"
	miss_sound = "bluntwooshmed"
	item_d_type = "blunt"

/mob/living/simple_animal/hostile/boss/wheelwight/proc/spin_wheel()
	if(stat == DEAD)
		return
	if(spinning)
		return
	icon_state = "wheelwight_spin"
	playsound(get_turf(target), 'sound/effects/net_impact.ogg', 100)
	spinning = TRUE
	addtimer(CALLBACK(src, PROC_REF(roll_spell)), 5 SECONDS)

/mob/living/simple_animal/hostile/boss/wheelwight/proc/roll_spell()
	if(stat == DEAD)
		return
	var/our_roll = rand(1,8)
	playsound(get_turf(target), 'sound/magic/mockery.ogg', 100)
	switch(our_roll)
		if(1)
			icon_state = "wheelwight_n"
			spawn_help()
		if(2)
			icon_state = "wheelwight_ne"
			spawn_coin()
		if(3)
			icon_state = "wheelwight_e"
			spin_view()
		if(4)
			icon_state = "wheelwight_se"
			lightning_blast()
		if(5)
			icon_state = "wheelwight_s"
			spawn_weird_help()
		if(6)
			icon_state = "wheelwight_sw"
			knock_over()
		if(7)
			icon_state = "wheelwight_w"
			mockery()
		if(8)
			icon_state = "wheelwight_nw"
			fireball()
	addtimer(CALLBACK(src, PROC_REF(reset_roll)), 5 SECONDS)

/mob/living/simple_animal/hostile/boss/wheelwight/proc/reset_roll()
	if(stat == DEAD)
		return
	spinning = FALSE
	icon_state = "wheelwight"

//1 spawn help
/mob/living/simple_animal/hostile/boss/wheelwight/proc/spawn_help()
	var/spawn_chance = 100
	if (prob(spawn_chance))
		var/turf/spawn_turf
		var/i = 0
		while (i < minions_to_spawn)
			spawn_turf = get_random_valid_turf()
			if (spawn_turf)
				mob_type = pickweight(heretics)
				new_mob = new mob_type(spawn_turf)
			i++

/mob/living/simple_animal/hostile/boss/wheelwight/proc/get_random_valid_turf()
	var/list/valid_turfs = list()
	for (var/turf/T in range(6, src))
		if(is_valid_spawn_turf(T))
			valid_turfs += T
	if(valid_turfs.len == 0)
		return null
	return pick(valid_turfs)

/mob/living/simple_animal/hostile/boss/wheelwight/proc/is_valid_spawn_turf(turf/T)
	if (!(istype(T, /turf/open/floor/rogue)))
		return FALSE
	if (istype(T, /turf/closed))
		return FALSE
	return TRUE

//2 spawn coin
/mob/living/simple_animal/hostile/boss/wheelwight/proc/spawn_coin()
	var/spawn_chance = 100
	var/gold = rand(1,5)
	if(prob(spawn_chance))
		var/turf/spawn_turf = get_random_valid_turf()
		if(spawn_turf)
			new /obj/item/roguecoin/gold(spawn_turf, gold)

//3 spin view
/mob/living/simple_animal/hostile/boss/wheelwight/proc/spin_view()
	var/list/nearby_players = list()
	for(var/mob/living/nearby_player in range(7, src))
		if(nearby_player == src || !nearby_player.client || nearby_player.stat == DEAD)
			continue
		nearby_players += nearby_player
	if(!nearby_players.len)
		return

	var/mob/living/target = pick(nearby_players)
	if(!target.hud_used)
		return
	for(var/screen_type in target.hud_used.plane_masters)
		var/atom/movable/screen/plane_master/whole_screen = target.hud_used.plane_masters[screen_type]
		animate(whole_screen, transform = matrix(50, MATRIX_ROTATE), time = 0.5 SECONDS, easing = QUAD_EASING, loop = -1)
		animate(transform = matrix(-50, MATRIX_ROTATE), time = 0.5 SECONDS, easing = QUAD_EASING)
	addtimer(CALLBACK(src, PROC_REF(reset_view_spin), target), 10 SECONDS)

/mob/living/simple_animal/hostile/boss/wheelwight/proc/reset_view_spin(mob/living/target)
	if(!target?.hud_used)
		return
	for(var/screen_type in target.hud_used.plane_masters)
		var/atom/movable/screen/plane_master/whole_screen = target.hud_used.plane_masters[screen_type]
		animate(whole_screen, transform = matrix(), time = 0.5 SECONDS, easing = QUAD_EASING)

//4 lightning blast
/mob/living/simple_animal/hostile/boss/wheelwight/proc/lightning_blast()
	var/list/nearby_players = list()
	for(var/mob/living/nearby_player in range(7, src))
		if(nearby_player == src || !nearby_player.client || nearby_player.stat == DEAD)
			continue
		nearby_players += nearby_player
	if(!nearby_players.len)
		return

	var/mob/living/target = pick(nearby_players)
	var/turf/start_turf = get_turf(src)
	var/obj/projectile/magic/lightning/bolt = new(start_turf)
	apply_ranged_accuracy(bolt)
	bolt.firer = src
	bolt.fired_from = src
	bolt.def_zone = ran_zone()
	bolt.preparePixelProjectile(target, src)
	visible_message(span_danger("[src] hurls a bolt of lightning at [target]!"))
	playsound(src, 'sound/magic/lightning.ogg', 100, TRUE)
	bolt.fire()

//5 spawn weirdos
/mob/living/simple_animal/hostile/boss/wheelwight/proc/spawn_weird_help()
	var/spawn_chance = 100
	if (prob(spawn_chance))
		var/turf/spawn_turf
		var/i = 0
		while (i < minions_to_spawn)
			spawn_turf = get_random_valid_turf()
			if (spawn_turf)
				mob_type = pickweight(weirdos)
				new_mob = new mob_type(spawn_turf)
			i++

//6 knock over
/mob/living/simple_animal/hostile/boss/wheelwight/proc/knock_over()
	for(var/mob/living/carbon/human/nearby_human in range(7, src))
		if(nearby_human.stat == DEAD)
			continue
		nearby_human.Knockdown(5 SECONDS)

//7 mockery
/mob/living/simple_animal/hostile/boss/wheelwight/proc/mockery()
	var/list/nearby_players = list()
	for(var/mob/living/nearby_player in range(7, src))
		if(nearby_player == src || !nearby_player.client || nearby_player.stat == DEAD)
			continue
		nearby_players += nearby_player
	if(!nearby_players.len)
		return

	var/mob/living/target = pick(nearby_players)
	say(pick(GLOB.mockery_insults), forced = "spell", language = /datum/language/common)
	var/obj/projectile/magic/mockery_note/mockery_note = new(get_turf(src))
	apply_ranged_accuracy(mockery_note)
	mockery_note.firer = src
	mockery_note.fired_from = src
	mockery_note.preparePixelProjectile(target, src)
	visible_message(span_danger("[src] hurls a vicious insult at [target]!"))
	mockery_note.fire()

//8 fireball
/mob/living/simple_animal/hostile/boss/wheelwight/proc/fireball()
	var/list/nearby_players = list()
	for(var/mob/living/nearby_player in range(7, src))
		if(nearby_player == src || !nearby_player.client || nearby_player.stat == DEAD)
			continue
		nearby_players += nearby_player
	if(!nearby_players.len)
		return

	var/mob/living/target = pick(nearby_players)
	var/obj/projectile/magic/aoe/fireball/rogue/fireball = new(get_turf(src))
	apply_ranged_accuracy(fireball)
	fireball.firer = src
	fireball.fired_from = src
	fireball.def_zone = ran_zone()
	fireball.preparePixelProjectile(target, src)
	visible_message(span_danger("[src] hurls a fireball at [target]!"))
	playsound(src, 'sound/magic/fireball.ogg', 100, TRUE)
	fireball.fire()


/mob/living/simple_animal/hostile/boss/wheelwight/simple_limb_hit(zone)
	if(!zone)
		return ""
	switch(zone)
		if(BODY_ZONE_PRECISE_R_EYE)
			return "head"
		if(BODY_ZONE_PRECISE_L_EYE)
			return "head"
		if(BODY_ZONE_PRECISE_NOSE)
			return "nose"
		if(BODY_ZONE_PRECISE_MOUTH)
			return "mouth"
		if(BODY_ZONE_PRECISE_SKULL)
			return "head"
		if(BODY_ZONE_PRECISE_EARS)
			return "head"
		if(BODY_ZONE_PRECISE_NECK)
			return "wheel"
		if(BODY_ZONE_PRECISE_L_HAND)
			return "stand"
		if(BODY_ZONE_PRECISE_R_HAND)
			return "stand"
		if(BODY_ZONE_PRECISE_L_FOOT)
			return "stand"
		if(BODY_ZONE_PRECISE_R_FOOT)
			return "stand"
		if(BODY_ZONE_PRECISE_STOMACH)
			return "stand"
		if(BODY_ZONE_PRECISE_GROIN)
			return "stand"
		if(BODY_ZONE_HEAD)
			return "stand"
		if(BODY_ZONE_R_LEG)
			return "stand"
		if(BODY_ZONE_L_LEG)
			return "stand"
		if(BODY_ZONE_R_ARM)
			return "stand"
		if(BODY_ZONE_L_ARM)
			return "stand"
	return ..()

//Projectile
/obj/projectile/bullet/reusable/sling_bullet/bronze/wight
	name = "bronze ball bearing"
	damage = 20

//AI
#define BB_WHEELWIGHT_SPIN_WHEEL_COOLDOWN "wheelwight_spin_wheel_cooldown"

/datum/ai_controller/wheelwight

	ai_movement = /datum/ai_movement/hybrid_pathing

	blackboard = list(
		BB_TARGETTING_DATUM = new /datum/targetting_datum/basic(),
		BB_WHEELWIGHT_SPIN_WHEEL_COOLDOWN = 0
	)

	planning_subtrees = list(
		/datum/ai_planning_subtree/aggro_find_target,
		/datum/ai_planning_subtree/wheelwight_spin_wheel,
		/datum/ai_planning_subtree/targeted_mob_ability/any/continue_planning,
		/datum/ai_planning_subtree/basic_melee_attack_subtree/opportunistic,
		/datum/ai_planning_subtree/basic_ranged_attack_subtree/opportunistic,
	)

/datum/ai_planning_subtree/wheelwight_spin_wheel/SelectBehaviors(datum/ai_controller/controller, seconds_per_tick)
	var/mob/living/simple_animal/hostile/boss/wheelwight/wheelwight = controller.pawn
	if(!istype(wheelwight) || wheelwight.stat == DEAD || wheelwight.spinning)
		return
	var/mob/living/target = controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET]
	if(!target || QDELETED(target) || target.stat == DEAD || target.z != wheelwight.z || get_dist(wheelwight, target) > 7)
		return
	if(world.time < controller.blackboard[BB_WHEELWIGHT_SPIN_WHEEL_COOLDOWN])
		return
	controller.set_blackboard_key(BB_WHEELWIGHT_SPIN_WHEEL_COOLDOWN, world.time + 20 SECONDS)
	wheelwight.spin_wheel()

#undef BB_WHEELWIGHT_SPIN_WHEEL_COOLDOWN
