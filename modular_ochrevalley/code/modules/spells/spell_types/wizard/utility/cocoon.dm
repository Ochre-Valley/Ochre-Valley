/datum/action/cooldown/spell/touch/cocoon
	name = "Weave Cocoon"
	desc = "Weave a cocoon of silk around yourself or another. (( Abuse of this spell for combat purposes will lead to consequences from staff. ))"
	spell_tier = 1
	cooldown_time = 2 MINUTES

	button_icon = 'icons/mob/actions/roguespells.dmi'

	self_cast_possible = TRUE
	ignore_armor_penalty = TRUE

	draw_message = span_notice ("I prepare to weave a cocoon.")
	drop_message = span_notice ("I stop preparing to weave a cocoon.")

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_UTILITY_BUFF

	associated_skill = /datum/skill/magic/arcane
	hand_path = /obj/item/melee/new_touch_attack/cocoon

	spell_tier = 0
	spell_impact_intensity = SPELL_IMPACT_NONE

/datum/action/cooldown/spell/touch/cocoon/cast_on_hand_hit(obj/item/melee/new_touch_attack/hand, atom/victim, mob/living/carbon/caster, list/modifiers)
	switch(caster.used_intent.type)
		if(/datum/intent/hand/weave)
			cast_weave(hand, victim, caster)
			qdel(hand)
			StartCooldown()
			return TRUE
	return FALSE

/obj/item/melee/new_touch_attack/cocoon
	name = "\improper spinnerets"
	desc = "Your spinnerets are ready to weave."
	possible_item_intents = list(/datum/intent/hand/weave)
	icon = 'icons/mob/roguehudgrabs.dmi'
	icon_state = "grabbing_greyscale"
	color = "#FFFFFF"
	associated_skill = /datum/skill/magic/arcane
	experimental_inhand = FALSE

	var/right_click = FALSE

/obj/item/melee/new_touch_attack/cocoon/afterattack(atom/target, mob/living/carbon/user, proximity)
	if(!proximity)
		return
	var/datum/action/cooldown/spell/touch/cocoon/spell = spell_which_made_us?.resolve()
	if(spell)
		spell.cast_on_hand_hit(src, target, user)

/datum/action/cooldown/spell/touch/cocoon/proc/cast_weave(obj/item/melee/new_touch_attack/hand, atom/victim, mob/living/carbon/caster, list/modifiers)
	var/cast_time = 60
	if (!victim.Adjacent(caster))
		to_chat(caster, span_info("I need to be next to [victim] to cocoon them!"))
		return

	if(!isliving(victim))
		to_chat(caster, span_notice("Only creachers can be woven into a cocoon."))
		return

	if(victim != caster)
		caster.visible_message(span_notice("[caster] reaches towards [victim], preparing to cocoon them..."))
	else
		caster.visible_message(span_notice("[caster] begins to cocoon themselves..."))

	if(!do_after(caster, cast_time, target = victim))
		return
	var/mob/living/living_thing = victim
	if (living_thing.has_status_effect(/datum/status_effect/buff/healing/spider_cocoon))
		caster.visible_message(span_notice("[living_thing] is already wrapped tightly within a cocoon..."), span_notice("[living_thing] is already wrapped tightly within a cocoon..."))
	else
		caster.visible_message(span_notice("A silken cocoon is woven around [living_thing]!"), span_notice("[living_thing] is tightly cocooned in silk."))

	var/turf/T = get_turf(victim)
	var/cocoon = new /obj/structure/spider/cocoon/playermade(T)
	living_thing.forceMove(cocoon)

		// Very gentle healing effect that restores a lot of bloodloss. Allows the target to break out later.
	living_thing.apply_status_effect(/datum/status_effect/buff/healing/spider_cocoon, 0.25)

	return
