GLOBAL_LIST_INIT(xylix_heretic_aggro, world.file2list("modular_ochrevalley/strings/rt/xylix_heretic_lines.txt"))

/mob/living/carbon/human/species/human/northern/xylix_heretic
	npc_archetype = /datum/npc_archetype/xylix_heretic
	ai_controller = /datum/ai_controller/human_npc/xylix_heretic
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	cmode = 1
	setparrytime = 30
	a_intent = INTENT_HELP
	d_intent = INTENT_PARRY
	possible_mmb_intents = list(INTENT_BITE, INTENT_JUMP, INTENT_KICK, INTENT_SPECIAL)
	threat_point = THREAT_ELITE
	var/list/tarot_cards = list(
		"magician",
		"priestess",
		"empress",
		"emperor",
		"hierophant",
		"lovers",
		"chariot",
		"hermit",
		"wheel-of-fortune",
		"hanged-man",
		"devil",
		"tower",
		"star",
		"moon",
		"sun",
		"world",
		"fool",
		"justice",
		"strength",
		"death",
		"temperance",
		"judgement",
	)
	var/last_tarot = ""

/mob/living/carbon/human/species/human/northern/xylix_heretic/after_creation()
	..()
	job = "Cultist of the Fates"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_MEDIUMARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NPC_EXAMINE, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_STEELHEARTED, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_XYLIX, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_XYLIX_DEVOTEE, TRAIT_GENERIC)

/mob/living/carbon/human/species/human/northern/xylix_heretic/proc/draw_card()
	var/chosen_card = pick(tarot_cards)
	last_tarot = chosen_card
	playsound(src, pick('sound/magic/ahh1.ogg', 'sound/magic/ahh2.ogg'), 120, TRUE, 8)
	switch(chosen_card)
		if("magician")
			say("I draw the Magician! Grant onto me creation manifest!")
			var/datum/magic_aspect/aspect = GLOB.magic_aspect_singletons[/datum/magic_aspect/telomancy]
			aspect.grant_npc_spells(src, /datum/magic_aspect/telomancy)
		if("priestess")
			say("My High Priestess... Help me focus...")
			apply_status_effect(/datum/status_effect/buff/xylix_heretic_priestess)
		if("empress")
			say("The Empress in my hand commands aid come to me!")
			var/our_loc = get_turf(src)
			var/mob/living/simple_animal/hostile/retaliate/rogue/wolf/dire/ally = new(our_loc)
			ally.faction |= FACTION_BANDITS
		if("emperor")
			say("I draw your card, oh Fateweaver, lend me your strength!")
			apply_status_effect(/datum/status_effect/buff/xylix_heretic_emperor)
		if("hierophant")
			say("The hierophant reminds me of your teachings, oh Xylix, my resolve does not faulter.")
			apply_status_effect(/datum/status_effect/buff/xylix_heretic_hierophant)
		if("lovers")
			say("I draw the lovers, my weapons share their passion.")
			//ADD_TRAIT(src, TRAIT_DUALWIELDER, TRAIT_GENERIC)
			drop_all_held_items()
			var/our_loc = get_turf(src)
			var/obj/item/rogueweapon/sword/sabre/bronzekhopesh/weapon1 = new(our_loc)
			var/obj/item/rogueweapon/sword/sabre/bronzekhopesh/weapon2 = new(our_loc)
			put_in_l_hand(weapon1)
			put_in_r_hand(weapon2)
			weapon1.AddComponent(/datum/component/item_on_drop/dust)
			weapon2.AddComponent(/datum/component/item_on_drop/dust)
		if("chariot")
			say("I become the Chariot, direction, purpose and speed.")
			apply_status_effect(/datum/status_effect/buff/xylix_heretic_chariot)
		if("hermit")
			say("The search for truth, the Hermit, teachers us that we might shrink away and search the smallest places.")
			resize(0.6, TRUE)
		if("wheel-of-fortune")
			say("THE WHEEL OF FORTUNE, THE SYMBOL OF THE GOD OF FREEDOM!!!")
			drop_all_held_items()
			var/our_loc = get_turf(src)
			var/weapon_type = pick(list(
				/obj/item/rogueweapon/sword/bronze,
				/obj/item/rogueweapon/greataxe/bronze,
				/obj/item/rogueweapon/spear/bronze,
				/obj/item/rogueweapon/flail/bronze,
				/obj/item/rogueweapon/mace/bronze,
				/obj/item/rogueweapon/whip/bronze,
			))
			var/obj/item/rogueweapon/new_weapon = new weapon_type(our_loc)
			put_in_r_hand(new_weapon)
			new_weapon.AddComponent(/datum/component/item_on_drop/dust)
		if("hanged-man")
			say("I draw the Hanged Man... I must give myself as sacrifice for the fates.")
			for(var/obj/item/clothing/our_armour in contents)
				if(istype(our_armour, /obj/item/storage/belt))
					continue
				qdel(our_armour)
			ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)
			ADD_TRAIT(src, TRAIT_BLOOD_RESISTANCE, TRAIT_GENERIC)
			ADD_TRAIT(src, TRAIT_INFINITE_ENERGY, TRAIT_GENERIC)
		if("devil")
			say("The Devil herself, an ill card to draw, she will bring an end to all things.")
			apply_status_effect(/datum/status_effect/buff/xylix_heretic_devil)
		if("tower")
			say("AHAHAHA! THE TOWER! I GIVE MYSELF INTO THE TANGLE OF FATES!!!")
			addtimer(CALLBACK(src, PROC_REF(explode_self)), 10 SECONDS)
			add_filter("exploding", 2, list("type" = "outline", "color" = "#fcff4f", "size" = 0.5))
		if("star")
			say("I draw the Star, Xylix themselves, my vigor renewed.")
			energy = max_energy
			stamina = max_stamina
		if("moon")
			say("The Moon at my finger tips, I know of illusions.")
			alpha = 100
		if("sun")
			say("The Sun? Our Trickster triumps over you, I am restored!")
			fully_heal()
		if("world")
			say("The World beneath my feet! It seems to grow ever smaller, don't you think?")
			resize(2, TRUE)
		if("fool")
			say("The Fool! THE FOOL! IT IS ME, THE FOOL!!!")
			ADD_TRAIT(src, TRAIT_INFINITE_STAMINA, TRAIT_GENERIC)
			ADD_TRAIT(src, TRAIT_NOPAIN, TRAIT_GENERIC)
		if("justice")
			say("I draw upon Justice in the name of freedom, my weapon strikes true.")
			apply_status_effect(/datum/status_effect/buff/xylix_heretic_justice)
		if("strength")
			say("Xylix has given me STRENGTH!!")
			apply_status_effect(/datum/status_effect/buff/xylix_heretic_strength)
		if("death")
			say("I draw Death... It is time for change.")
			var/mob/living/new_mob = pick(list(
				/mob/living/carbon/human/species/goblin/npc/large,
				/mob/living/carbon/human/species/human/northern/bog_deserters/better_gear,
				/mob/living/carbon/human/species/human/northern/searaider/huscarl,
				/mob/living/carbon/human/species/lizardfolk/psy_vault_guard/caster,
				/mob/living/carbon/human/species/human/northern/doppelganger,
				/mob/living/carbon/human/species/human/northern/mad_touched_treasure_hunter/ambush,
			))
			var/our_loc = get_turf(src)
			new new_mob(our_loc)
			dust()
		if("temperance")
			say("I draw Temperance... I bide my time and wait for Xylix's guidance.")
		if("judgement")
			say("I have drawn Judgement! Xylix, give me strength for every wound I carry!")
			for(var/datum/wound/wound in get_wounds())
				change_stat(STATKEY_STR, 1)
				change_stat(STATKEY_SPD, 1)
				change_stat(STATKEY_LCK, 1)
				change_stat(STATKEY_CON, 1)
				adjust_bloodpool(100)


/mob/living/carbon/human/species/human/northern/xylix_heretic/proc/explode_self()
	if(stat == DEAD)
		return
	var/our_loc = get_turf(src)
	new /obj/effect/temp_visual/explosion(our_loc)
	playsound(our_loc, 'sound/misc/explode/bomb.ogg', 120, TRUE, 8)
	for(var/turf/T in range(1, our_loc))
		new /obj/effect/temp_visual/fire(T)
		for(var/mob/living/L in T)
			L.apply_status_effect(/datum/status_effect/debuff/vulnerable, 5 SECONDS)
			L.apply_slowdown(3 SECONDS)
			L.apply_damage(60, BURN, BODY_ZONE_CHEST)
	gib()

///BUFFS

/datum/status_effect/buff/xylix_heretic_priestess
	id = "xylix_highpriestess"
	duration = 2 MINUTES
	effectedstats = list(STATKEY_WIL = 6)

/datum/status_effect/buff/xylix_heretic_emperor
	id = "xylix_emperor"
	duration = 2 MINUTES
	effectedstats = list(STATKEY_WIL = 2, STATKEY_STR = 2, STATKEY_CON = 2, STATKEY_SPD = 2)

/datum/status_effect/buff/xylix_heretic_hierophant
	id = "xylix_hierophant"
	duration = 2 MINUTES
	effectedstats = list(STATKEY_LCK = 3)

/datum/status_effect/buff/xylix_heretic_chariot
	id = "xylix_chariot"
	duration = 2 MINUTES
	effectedstats = list(STATKEY_SPD = 6)

/datum/status_effect/buff/xylix_heretic_devil
	id = "xylix_devil"
	duration = 2 MINUTES
	effectedstats = list(STATKEY_SPD = -2, STATKEY_STR = -2, STATKEY_CON = -2, STATKEY_WIL = -2)

/datum/status_effect/buff/xylix_heretic_justice
	id = "xylix_justice"
	duration = 2 MINUTES
	effectedstats = list(STATKEY_PER = 6)

/datum/status_effect/buff/xylix_heretic_strength
	id = "xylix_strength"
	duration = 2 MINUTES
	effectedstats = list(STATKEY_STR = 6)


///////////OUTFIT

/datum/npc_archetype/xylix_heretic
	name = "Cultist of the Fates"
	job = "Cultist of the Fates"
	category = FACTION_MADMEN
	faction_tag = "fatecult"
	threat_point = THREAT_ELITE
	statpack = /datum/npc_statpack/line/t2
	body = /datum/npc_body/northern_commoner/xylix_heretic
	tactics = NPC_TACTICS_ELITE
	melee = SKILL_LEVEL_EXPERT
	brawl = SKILL_LEVEL_JOURNEYMAN
	survival = SKILL_LEVEL_APPRENTICE
	skills = list(
		/datum/skill/combat/polearms = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/swords = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/whipsflails = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/maces = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/axes = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/knives = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/shields = SKILL_LEVEL_EXPERT,
	)
	loadouts = list(
		/datum/npc_loadout/armor/xylix_heretic,
		/datum/npc_loadout/kit/xylix_heretic,
		/datum/npc_loadout/weapon/xylix_heretic,
	)

/datum/npc_loadout/armor/xylix_heretic
	armor = list(
		/obj/item/clothing/suit/roguetown/armor/chainmail/bronze,
		/obj/item/clothing/suit/roguetown/armor/leather/bikini,
		/obj/item/clothing/suit/roguetown/armor/plate/cuirass/bronze,
		/obj/item/clothing/suit/roguetown/armor/leather/studded,
	)
	wrists = list(
		/obj/item/clothing/wrists/roguetown/bracers/leather,
		/obj/item/clothing/wrists/roguetown/bracers/bronze,
	)
	pants = list(
		/obj/item/clothing/under/roguetown/chainlegs/kilt/bronze,
		/obj/item/clothing/under/roguetown/heavy_leather_pants/bronzeskirt,
	)
	head = list( //60% of a random helmet
		/obj/item/clothing/head/roguetown/helmet/bronze = 50,
		/obj/item/clothing/head/roguetown/helmet/heavy/bronze = 50,
		/obj/item/clothing/head/roguetown/helmet/heavy/xylixhelm = 5,
	)
	neck = list(
		/obj/item/clothing/neck/roguetown/gorget/bronze,
		/obj/item/clothing/neck/roguetown/chaincoif/bronze,
	)
	gloves = list(
		/obj/item/clothing/gloves/roguetown/leather = 60,
		/obj/item/clothing/gloves/roguetown/plate/iron/banded = 40,
	)
	shoes = list(
		/obj/item/clothing/shoes/roguetown/boots/armor/bronze,
		/obj/item/clothing/shoes/roguetown/gladiator,
	)

/datum/npc_loadout/kit/xylix_heretic
	belt = /obj/item/storage/belt/rogue/leather/donator_bronze //Cosmetic + Holding repair kits for looting mostly.
	beltl = list(
		/obj/item/deck/tarot,
		/obj/item/deck/tarot/includes_minor_arcana,
	)
	shirt = list(
		/obj/item/clothing/suit/roguetown/shirt/undershirt/vagrant,
		/obj/item/clothing/suit/roguetown/shirt/undershirt/sailor, //We don't want anything that dips below waist, looks bad w/kilt
	)
	beltr = list(
		/obj/item/clothing/neck/roguetown/psicross/xylix/g,
		/obj/item/clothing/neck/roguetown/psicross/xylix,
		/obj/item/clothing/neck/roguetown/psicross/xylix/wood,
	)
	cloak = list(
		/obj/item/clothing/cloak/tabard/devotee/xylix/heretic,
	)
	mask = list(
		/obj/item/clothing/mask/rogue/xylixmask = 1,
		/obj/item/clothing/mask/rogue/xylixmask/weathered = 1,
		/obj/item/clothing/mask/rogue/xylixmask/xylixhalfmask = 1,
	)

/datum/npc_loadout/weapon/xylix_heretic
	weapons = list(
		list(/obj/item/rogueweapon/sword/bronze, /obj/item/rogueweapon/shield/bronze),
		list(/obj/item/rogueweapon/greataxe/bronze),
		list(/obj/item/rogueweapon/spear/bronze),
		list(/obj/item/rogueweapon/flail/bronze),
		list(/obj/item/rogueweapon/mace/bronze),
		list(/obj/item/rogueweapon/whip/bronze),
	)

/datum/npc_body/northern_commoner/xylix_heretic
	voice = /datum/npc_voice/xylix_heretic
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/datum/npc_voice/xylix_heretic
	parent_voice = /datum/npc_voice/fighter
	engage = list(
		"AHAHA!",
		"HERE WE GO!!!",
		"The fates come for you!",
		"THIS FIGHT IS PREDESTINED!",
		"I draw my cards!",
		"Fortunes upon you!",
		"You will never take our freedom!",
		"THERE IS ONE GOD!",
		"*chuckle",
		"*giggle",
	)
	taunt = list(
		"Our will is free, but we are beholden to fate!",
		"The futures are known, they can not be changed!",
		"Watch as I commune with the fateweaver!!",
		"The mere fact of fate proves the other 'gods' have no power.",
		"The deaths this dae are predestined, we can not change them.",
		"Can you comprehend that you can do as you wish, but the outcome is known?",
		"The wheel spins, ahaha!",
		"The power of tarot, it brings us so much closer to understanding.",
		"There is but one god, and he is all that is yet to come!",
		"LAUGH!!! AHA!!! WHAT A JOYOUS COMMUNION!!!",
	)
	idle = list(
		"Guide me fateweaver!",
		"I'm ready for what comes next!",
		"I anticipate the tower...",
		"There is no ten...",
		"We will have the last laugh.",
		"It's rather funny really.",
		"A laughing mask.",
		"Eheheheh.",
		"*laugh",
		"Soon...",
		"I'm so ready.",
		"The next step is near.",
		"The wheel, the wheel...",
	)
	saw_caster = list(
		"Your magic has nothing on the fateweaver!",
		"Cast THIS!!",
	)
	saw_archer = list(
		"Shoot me will ya!",
	)
	leap = list(
		"HIIIYA!!!",
		"For xylix!",
		"FOR THE FATES!",
	)
	wounded_target = list(
		"Your end is known!",
		"Fear not, your death is required!",
		"*laugh",
	)
	dodged_shot = list(
		"I told you it was predestined.",
		"Xylix warned me of that!",
	)

///Special clothes

/obj/item/clothing/cloak/tabard/devotee/xylix/heretic
	name = "Cultist of the Fates tabard"
	desc = "An outer garment commonly worn by the Cultists of the Fates. For we are free and our path is set. What shall come, shall come, and we must play our parts in ushering the inevitable."
	icon_state = "tabard_xylixheretic"
	icon = 'modular_ochrevalley/icons/roguetown/clothing/cloaks.dmi'
	mob_overlay_icon = 'modular_ochrevalley/icons/roguetown/clothing/onmob/tabards.dmi'
	sleeved = 'modular_ochrevalley/icons/roguetown/clothing/onmob/tabards.dmi'
	sleevetype = "shirt"

/obj/item/clothing/cloak/tabard/devotee/xylix/heretic/get_examine_highlight_status()
	return (..() || list(EXAMINEHIGHLIGHT_HERESYSEVERITY_SUSPICIOUS, HERESYDESC_FATES_CLOAK))
