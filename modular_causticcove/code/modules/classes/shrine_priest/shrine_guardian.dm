# define SHRINEGUARDIAN_TUTORIAL "You were once a guardian of a shrine in the far eastern lands of Kazengun. For one reason or another you have departed from your homeland and sailed far across the seas to these western lands. Perhaps you were forced out by marauding ronin or beasts. Or maybe you have an unusual desire to spread the word of Aisata and Saidon's Twelve Children to the west. These foreign lands are lethal indeed, but you will be more so."

// Meant to be a dodge-focused glass cannon version of paladins with a Kazengun theme for style points and aura
/datum/advclass/foreigner/shrine_guardian
	name = "Shrine Guardian"
	tutorial = SHRINEGUARDIAN_TUTORIAL
	allowed_sexes = list(MALE, FEMALE)
	allowed_patrons = ALL_KAZENGUN_PATRONS //guardian of the twelve... and saidon but no undivided
	outfit = /datum/outfit/job/roguetown/adventurer/shrine_guardian
	subclass_languages = list(/datum/language/kazengunese)
	category_tags = list(CTAG_ADVENTURER)
	forbidden_races = list()
	traits_applied = list(TRAIT_STEELHEARTED, TRAIT_DODGEEXPERT) // Hit fast, hit hard, but survive attacks by  avoidance. You have spacing tools to avoid getting whacked - use 'em!
	cmode_music = 'sound/music/combat_kazengite.ogg'
	//OV edit
	subclass_stats = list(
		STATKEY_WIL = 2, // Stamina is important for dodging!
		STATKEY_PER = 1, // Good for the bow and ensuring we hit where we're actually aiming
		STATKEY_SPD = 2, // Needed for dexpert to be reliable
	)
	//OV edit end
	subclass_skills = list(
		/datum/skill/magic/holy = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/swords = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/polearms = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/bows = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/tracking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/medicine = SKILL_LEVEL_NOVICE,
	)

	subclass_choices = list(
		/datum/class_choice/shrine_guardian_weapon_melee,
		/datum/class_choice/shrine_guardian_side,
	)

	extra_context = "This class also has access to Tier 1 miracles, existing as a dodge-focused, glass cannon side-grade to the Paladin."

/datum/outfit/job/roguetown/adventurer/shrine_guardian/pre_equip(mob/living/carbon/human/H)
	..()
	to_chat(H, span_notice(SHRINEGUARDIAN_TUTORIAL))
	var/datum/devotion/C = new /datum/devotion(H, H.patron)
	C.grant_miracles(H, cleric_tier = CLERIC_T1, passive_gain = CLERIC_REGEN_WEAK, devotion_limit = CLERIC_REQ_1) //Capped to T1 miracles.
	head = /obj/item/clothing/head/roguetown/mentorhat
	cloak = /obj/item/clothing/cloak/kazengun //OV Add: Added Kazengun Drip to Kazengun Class
	pants = /obj/item/clothing/under/roguetown/heavy_leather_pants/eastpants2
	armor = /obj/item/clothing/suit/roguetown/shirt/undershirt/eastshirt2
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/black
	shoes = /obj/item/clothing/shoes/roguetown/gladiator //OV Edit: Fixed pathing for sandals
	neck = /obj/item/storage/belt/rogue/pouch/coins/poor
	gloves = /obj/item/clothing/gloves/roguetown/plate/kote //OV Edit: Parity with priest + fashion
	belt = /obj/item/storage/belt/rogue/leather/tossbelt/blade/black/kazengun
	backl = /obj/item/storage/backpack/rogue/satchel
	beltr = /obj/item/quiver/arrows
	backpack_contents = list(
		/obj/item/flashlight/flare/torch,
		/obj/item/needle/thorn/cleric
		)

	switch(H.patron?.type)
		if(/datum/patron/divine/astrata)
			wrists = /obj/item/clothing/neck/roguetown/psicross/astrata
		if(/datum/patron/divine/noc)
			wrists = /obj/item/clothing/neck/roguetown/psicross/noc
		if(/datum/patron/divine/abyssor)
			wrists = /obj/item/clothing/neck/roguetown/psicross/abyssor
		if(/datum/patron/divine/dendor)
			wrists = /obj/item/clothing/neck/roguetown/psicross/dendor
		if(/datum/patron/divine/necra)
			wrists = /obj/item/clothing/neck/roguetown/psicross/necra
		if(/datum/patron/divine/malum)
			wrists = /obj/item/clothing/neck/roguetown/psicross/malum
		if(/datum/patron/divine/eora)
			wrists = /obj/item/clothing/neck/roguetown/psicross/eora
		if(/datum/patron/divine/ravox)
			wrists = /obj/item/clothing/neck/roguetown/psicross/ravox
		if(/datum/patron/divine/xylix)
			wrists = /obj/item/clothing/neck/roguetown/psicross/xylix
		if(/datum/patron/divine/pestra)
			wrists = /obj/item/clothing/neck/roguetown/psicross/pestra
		if(/datum/patron/inhumen/zizo)
			wrists = /obj/item/clothing/neck/roguetown/psicross
			H.mind?.special_items["Amulet of Zimiko"] = /obj/item/clothing/neck/roguetown/psicross/inhumen
		if(/datum/patron/inhumen/baotha)
			wrists = /obj/item/clothing/neck/roguetown/psicross
			H.mind?.special_items["Amulet of Baosumi"] = /obj/item/clothing/neck/roguetown/psicross/inhumen/baotha
		if(/datum/patron/inhumen/matthios)
			wrists = /obj/item/clothing/neck/roguetown/psicross
			H.mind?.special_items["Amulet of Matoko"] = /obj/item/clothing/neck/roguetown/psicross/inhumen/matthios
		if(/datum/patron/inhumen/graggar)
			wrists = /obj/item/clothing/neck/roguetown/psicross
			H.mind?.special_items["Amulet of Gaiyuke"] = /obj/item/clothing/neck/roguetown/psicross/inhumen/graggar
		else
			wrists = /obj/item/clothing/neck/roguetown/psicross

/datum/class_choice/shrine_guardian_weapon_melee
	name = "Melee Weapon"
	options = list(
		"Naginata" = list(
			"skills" = list(/datum/skill/combat/polearms = SKILL_LEVEL_JOURNEYMAN),
			"r_hand" = /obj/item/rogueweapon/spear/naginata,
			"backr" = /obj/item/rogueweapon/scabbard/gwstrap,
		),
		"Kanabo" = list(
			"skills" = list(/datum/skill/combat/maces = SKILL_LEVEL_JOURNEYMAN),
			"r_hand" = /obj/item/rogueweapon/mace/goden/steel/kanabo
		),
		"Hwando" = list(
			"skills" = list(/datum/skill/combat/swords = SKILL_LEVEL_JOURNEYMAN),
			"r_hand" = /obj/item/rogueweapon/sword/sabre/mulyeog,
			"beltl" = /obj/item/rogueweapon/scabbard/sword/kazengun,
		),
		"Nodachi" = list(
			"skills" = list(/datum/skill/combat/swords = SKILL_LEVEL_JOURNEYMAN),
			"r_hand" = /obj/item/rogueweapon/greatsword/nodachi/iron,
			"backr" = /obj/item/rogueweapon/scabbard/gwstrap,
		),
	)

/datum/class_choice/shrine_guardian_side
	name = "Sidearm"
	options = list(
		"Shortbow" = list(
			"l_hand" = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/short
		),
		"Recurve Bow" = list(
			"l_hand" = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve
		),
	)

#undef SHRINEGUARDIAN_TUTORIAL
