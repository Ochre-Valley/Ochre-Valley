// Initial bite on target
// src is the target
///Initial bite on target
/mob/living/carbon/onbite(mob/living/carbon/human/user)
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_warning("I don't want to harm [src]!"))
		return FALSE
	if(user.has_status_effect(/datum/status_effect/debuff/deadite_grace) && src.mind)
		to_chat(user, span_warning("Ah, Lux... I calm down considerably, but my hunger only increases."))
		user.remove_status_effect(/datum/status_effect/debuff/deadite_grace)
	if(!user.can_bite())
		to_chat(user, span_warning("My mouth has something in it."))
		return FALSE

	var/datum/intent/bite/bitten = new()
	if(checkdefense(bitten, user))
		return FALSE

	if(user.pulling != src)
		if(!lying_attack_check(user))
			return FALSE

	var/def_zone
	if(src.cmode)
		def_zone = melee_accuracy_check(user.zone_selected, user, src, /datum/skill/combat/unarmed, bitten, null)
	else
		def_zone = user.zone_selected

	switch(def_zone) // redirects that to where it makes sense, because I hate how soulless it is atm
		if(BODY_ZONE_PRECISE_R_EYE)
			def_zone = BODY_ZONE_HEAD

		if(BODY_ZONE_PRECISE_L_EYE)
			def_zone = BODY_ZONE_HEAD

		if(BODY_ZONE_PRECISE_SKULL)
			def_zone = BODY_ZONE_HEAD

		if(BODY_ZONE_PRECISE_MOUTH)
			def_zone = BODY_ZONE_PRECISE_NECK

	if(src.cmode) // no more hands/feet biting in combat, ser
		switch(def_zone)

			//Moved stomach bite redirect to combat mode only, as being able to bite a stomach has logical purpose.
			if(BODY_ZONE_PRECISE_STOMACH)
				def_zone = BODY_ZONE_CHEST

			if(BODY_ZONE_PRECISE_R_HAND)
				def_zone = BODY_ZONE_R_ARM

			if(BODY_ZONE_PRECISE_L_HAND)
				def_zone = BODY_ZONE_L_ARM

			if(BODY_ZONE_PRECISE_R_FOOT)
				def_zone = BODY_ZONE_R_LEG

			if(BODY_ZONE_PRECISE_L_FOOT)
				def_zone = BODY_ZONE_L_LEG

	var/obj/item/bodypart/affecting = get_bodypart(def_zone)
	if(!affecting)
		to_chat(user, span_warning("Nothing to bite."))
		return

	next_attack_msg.Cut()

	user.do_attack_animation_simple(src, ATTACK_EFFECT_BITE)
	playsound(user, 'sound/gore/flesh_eat_01.ogg', vol = 50, vary = FALSE, extrarange = -2, ignore_walls = FALSE, quiet = TRUE)
	var/nodmg = FALSE
	var/dam2do = 10*(user.STASTR/20)
	if(HAS_TRAIT(user, TRAIT_STRONGBITE))
		dam2do *= 2
	if(!HAS_TRAIT(user, TRAIT_STRONGBITE))
		if(!affecting.has_wound(/datum/wound/bite))
			nodmg = TRUE
	if(!nodmg)
		var/armor_block = run_armor_check(def_zone, "stab", armor_penetration = PEN_NONE, blade_dulling=BCLASS_BITE, damage = dam2do)

		var/vamp = user.mind?.has_antag_datum(/datum/antagonist/vampire)
		var/wolf = user.mind?.has_antag_datum(/datum/antagonist/werewolf)

		if(!vamp && !wolf)
			var/armor_class = src.get_armor_class(def_zone, "stab")
			var/recoil_mult

			switch(armor_class)
				if(ARMOR_CLASS_NONE)
					recoil_mult = 0.05
				if(ARMOR_CLASS_LIGHT)
					recoil_mult = 0.15
				if(ARMOR_CLASS_MEDIUM)
					recoil_mult = 0.30
				if(ARMOR_CLASS_HEAVY)
					recoil_mult = 0.50
				else
					recoil_mult = 0.05

			// if armor broke, your toof dont broke, ya git
			var/obj/item/clothing/armor = src.get_item_by_slot(def_zone)
			if(armor?.obj_broken)
				recoil_mult = 0.05

			var/recoil = round(dam2do * recoil_mult)
			user.apply_damage(recoil, BRUTE, BODY_ZONE_PRECISE_MOUTH)// cleaner, basically! this will recoil 25% damage to your mouth if you bite flesh, and 50% if you bite armor
		if(!apply_damage(dam2do, BRUTE, def_zone, armor_block, user))
			nodmg = TRUE
			next_attack_msg += VISMSG_ARMOR_BLOCKED
		else if(!nodmg && (HAS_TRAIT(user, TRAIT_VAMPBITE)) && !(src.dna?.species?.species_traits && (NOSTOMACH in src.dna?.species?.species_traits)))
			var/ramount = 15
			var/rid = /datum/reagent/vampsolution
			reagents.add_reagent(rid, ramount)
			rid = /datum/reagent/vampsolution
	var/datum/wound/caused_wound
	if(!nodmg)
		caused_wound = affecting.bodypart_attacked_by(BCLASS_BITE, dam2do, user, def_zone, crit_message = TRUE)
	visible_message(span_danger("[user] bites [src]'s [parse_zone(def_zone)]![next_attack_msg.Join()]"), \
					span_userdanger("[user] bites my [parse_zone(def_zone)]![next_attack_msg.Join()]"))

	next_attack_msg.Cut()
//nodmg if they don't have an open wound
//nodmg if we don't have strongbite
//nodmg if our teeth can't break through their armour
	if(!nodmg)
		playsound(src, "smallslash", vol = 50, vary = FALSE, extrarange = -1, ignore_walls = FALSE, quiet = TRUE)
		if(ishuman(src) && user.mind)
			var/mob/living/carbon/human/bite_victim = src
			/*
				WEREWOLF INFECTION VIA BITE
			*/
			if(istype(user.dna.species, /datum/species/werewolf))
				if(HAS_TRAIT(src, TRAIT_SILVER_BLESSED))
					to_chat(user, span_warning("BLEH! [bite_victim] tastes of SILVER! My gift cannot take hold."))
				else
					if(user.mind.has_antag_datum(/datum/antagonist/werewolf/noinfect)) //they can't infect anyone
						to_chat(user, span_warning("My curse is not strong enough to infect [bite_victim]."))
						if(prob(50))
							user.werewolf_feed(bite_victim, 10)
					else
						caused_wound?.werewolf_infect_attempt()
						if(prob(50))
							user.werewolf_feed(bite_victim, 10)
			if(istype(user.dna.species, /datum/species/gnoll))
				if(prob(30))
					user.gnoll_feed(bite_victim, 10)
			/*
				ZOMBIE INFECTION VIA BITE
			*/
			var/datum/antagonist/zombie/zombie_antag = user.mind.has_antag_datum(/datum/antagonist/zombie)
			if(zombie_antag && zombie_antag.has_turned)
				zombie_antag.last_bite = world.time
				if(bite_victim.zombie_infect_attempt())	// infect_attempt on bite
					to_chat(user, span_danger("You feel your gift trickling from your mouth into [bite_victim]'s wound..."))
	var/obj/item/grabbing/bite/B = new()
	user.equip_to_slot_or_del(B, SLOT_MOUTH)
	if(user.mouth == B)
		B.name = "[src]'s [parse_zone(def_zone)]"
		LAZYADD(affecting.grabbedby, B)
		B.grabbed = src
		B.grabbee = user
		B.limb_grabbed = affecting
		B.sublimb_grabbed = def_zone

		lastattacker = user.real_name
		lastattackerckey = user.ckey
		lastattacker_weakref = WEAKREF(user)
		if(mind)
			mind.attackedme[user.real_name] = world.time
		log_combat(user, src, "bit")

	return TRUE
