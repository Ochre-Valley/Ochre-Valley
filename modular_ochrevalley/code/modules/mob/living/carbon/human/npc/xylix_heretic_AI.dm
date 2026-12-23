#define DRAW_CARD_INITIAL_DELAY_MIN (5 SECONDS)
#define DRAW_CARD_INITIAL_DELAY_MAX (15 SECONDS)
#define DRAW_CARD_COOLDOWN_MIN (90 SECONDS)
#define DRAW_CARD_COOLDOWN_MAX (150 SECONDS)
#define BB_XYLIX_HERETIC_DRAW_CARD_COOLDOWN "xylix_heretic_draw_card_cooldown"

/datum/ai_controller/human_npc/xylix_heretic
	planning_subtrees = list(
		/datum/ai_planning_subtree/draw_card,
		/datum/ai_planning_subtree/being_a_minion,
		/datum/ai_planning_subtree/call_for_help,
		/datum/ai_planning_subtree/generic_break_restraints,
		/datum/ai_planning_subtree/use_throwable,
		/datum/ai_planning_subtree/generic_wield,
		/datum/ai_planning_subtree/kick_attack,
		/datum/ai_planning_subtree/generic_resist,
		/datum/ai_planning_subtree/generic_stand,
		/datum/ai_planning_subtree/flee_target,
		/datum/ai_planning_subtree/tree_climb,
		/datum/ai_planning_subtree/tree_descend,
		/datum/ai_planning_subtree/aggro_find_target,
		/datum/ai_planning_subtree/spell_rotation,
		/datum/ai_planning_subtree/sprint_burst,
		/datum/ai_planning_subtree/stamina_disengage,
		/datum/ai_planning_subtree/attack_obstacle_in_path,
		/datum/ai_planning_subtree/leap_attack,
		/datum/ai_planning_subtree/basic_melee_attack_subtree/human_npc,
		/datum/ai_planning_subtree/find_weapon,
		/datum/ai_planning_subtree/equip_item,
		/datum/ai_planning_subtree/loot,
		/datum/ai_planning_subtree/spell_rotation,

	)

/datum/ai_planning_subtree/draw_card/SelectBehaviors(datum/ai_controller/controller, seconds_per_tick)
	var/mob/living/carbon/human/species/human/northern/xylix_heretic/heretic = controller.pawn
	if(!istype(heretic))
		return
	var/mob/living/target = controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET]
	if(!isliving(target) || QDELETED(target) || target.stat == DEAD)
		return
	if(!controller.blackboard_key_exists(BB_XYLIX_HERETIC_DRAW_CARD_COOLDOWN))
		controller.set_blackboard_key(BB_XYLIX_HERETIC_DRAW_CARD_COOLDOWN, world.time + rand(DRAW_CARD_INITIAL_DELAY_MIN, DRAW_CARD_INITIAL_DELAY_MAX))
		return
	if(world.time < controller.blackboard[BB_XYLIX_HERETIC_DRAW_CARD_COOLDOWN])
		return
	controller.set_blackboard_key(BB_XYLIX_HERETIC_DRAW_CARD_COOLDOWN, world.time + rand(DRAW_CARD_COOLDOWN_MIN, DRAW_CARD_COOLDOWN_MAX))
	INVOKE_ASYNC(heretic, TYPE_PROC_REF(/mob/living/carbon/human/species/human/northern/xylix_heretic, draw_card))

#undef BB_XYLIX_HERETIC_DRAW_CARD_COOLDOWN
#undef DRAW_CARD_INITIAL_DELAY_MIN
#undef DRAW_CARD_INITIAL_DELAY_MAX
#undef DRAW_CARD_COOLDOWN_MIN
#undef DRAW_CARD_COOLDOWN_MAX

