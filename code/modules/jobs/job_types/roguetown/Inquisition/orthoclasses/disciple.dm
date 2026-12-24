/datum/advclass/disciple
	name = "Disciple" //OV Edit - was "Disciple"
	tutorial = "Once you have been a monk or priest of PSYDON, but your wanderlust got the better of you. Joining the Missionata, you now preach before wayward children and aberrants - and have learned to knock their lights out when they try to silence you with violence." //OV Edit per Lore Doc
	allowed_sexes = list(MALE, FEMALE)

	outfit = /datum/outfit/job/roguetown/disciple
	category_tags = list(CTAG_ORTHODOXIST)
	subclass_languages = list(/datum/language/otavan)
	subclass_choices = list(
		/datum/class_choice/disciple_weapon,
	)
	traits_applied = list(
		TRAIT_CIVILIZEDBARBARIAN,
		TRAIT_RITUALIST // OV EDIT
	)
	subclass_stats = list(
		STATKEY_STR = 3,
		STATKEY_WIL = 3,
		STATKEY_CON = 3,
		STATKEY_INT = -1,
		STATKEY_SPD = -1
	)
	subclass_skills = list(
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/unarmed = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/climbing = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/swimming = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/medicine = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_NOVICE,
		/datum/skill/magic/holy = SKILL_LEVEL_APPRENTICE,
	)
	subclass_stashed_items = list(
		"The Book" = /obj/item/book/rogue/bibble/psy
	)
	extra_context = "This subclass can choose from multiple Disciplines. Your unarmed skills are inversely scaled; the better that a chosen Discipline is at fistfighting, the worse that they'll be at wrestling."

/datum/outfit/job/roguetown/disciple
	job_bitflag = BITFLAG_HOLY_WARRIOR

/obj/item/storage/belt/rogue/leather/rope/upgraded/dark
	color = "#505050"

/datum/outfit/job/roguetown/disciple/pre_equip(mob/living/carbon/human/H, visualsOnly)
	..()
	head = /obj/item/clothing/head/roguetown/roguehood/psydon
	mask = /obj/item/clothing/head/roguetown/helmet/blacksteel/psythorns
	backl = /obj/item/storage/backpack/rogue/satchel/otavan
	pants = /obj/item/clothing/under/roguetown/heavy_leather_pants/otavan
	wrists = /obj/item/clothing/wrists/roguetown/bracers/psythorns
	neck = /obj/item/clothing/neck/roguetown/psicross/silver
	id = /obj/item/clothing/ring/signet/psy
	shoes = /obj/item/clothing/shoes/roguetown/boots/psydonboots
	armor = /obj/item/clothing/suit/roguetown/armor/manual/tool/needle/chest/disciple //A leather armor.
	shirt = /obj/item/clothing/suit/roguetown/armor/manual/tool/needle/body/disciple //A heavy gambeson.
	backpack_contents = list(
		/obj/item/roguekey/inquisitionmanor = 1,
		/obj/item/ritechalk = 1, // OV EDIT
		/obj/item/paper/inqslip/arrival/ortho = 1
		)
	belt = /obj/item/storage/belt/rogue/leather/rope/upgraded
	beltl = /obj/item/storage/belt/rogue/pouch/coins/mid
	cloak = /obj/item/clothing/cloak/tabard/psydontabard/alt

	var/datum/devotion/C = new /datum/devotion(H, H.patron)
	C.grant_miracles(H, cleric_tier = CLERIC_T2, passive_gain = CLERIC_REGEN_WEAK, devotion_limit = CLERIC_REQ_1) //Capped to T2 miracles.

	change_origin(H, /datum/virtue/origin/otava, "Holy order")

	//OV Edit: Let more classes test faith
	add_verb(H, /mob/living/carbon/human/proc/faith_test)
	add_verb(H, /mob/living/carbon/human/proc/torture_victim)
	//OV Edit End

/datum/class_choice/disciple_weapon
	name = "Weapon"
	desc = "TAKE UP PSYDON'S ARMS."
	options = list(
		"Abboteer" = list(
			"desc" = "Pugilist with Master Unarmed, Weaponless Oath & No Wrestling",
			"skills" = list(
				/datum/skill/misc/athletics = SKILL_LEVEL_MASTER,
				/datum/skill/misc/swimming = SKILL_LEVEL_EXPERT,
				/datum/skill/combat/unarmed = SKILL_LEVEL_MASTER,
				/datum/skill/magic/holy = SKILL_LEVEL_JOURNEYMAN,
			),
			"stats" = list(STATKEY_INT = 1, STATKEY_SPD = 1),
			"traits" = list(TRAIT_NOPAINSTUN, TRAIT_WEAPONLESS, TRAIT_STRONGBITE),
			"gloves" = /obj/item/clothing/gloves/roguetown/bandages/pugilist,
		),
		"Pugilist" = list(
			"skills" = list(
				/datum/skill/misc/athletics = SKILL_LEVEL_MASTER,
				/datum/skill/combat/wrestling = SKILL_LEVEL_EXPERT,
			),
			"traits" = list(TRAIT_NOPAINSTUN),
			"gloves" = /obj/item/clothing/gloves/roguetown/bandages/pugilist,
		),
		"Psydonic Quarterstaff" = list(
			"skills" = list(
				/datum/skill/combat/wrestling = SKILL_LEVEL_EXPERT,
				/datum/skill/combat/staves = SKILL_LEVEL_EXPERT,
				/datum/skill/combat/polearms = SKILL_LEVEL_JOURNEYMAN,
			),
			"stats" = list(STATKEY_PER = 1),
			"r_hand" = /obj/item/rogueweapon/woodstaff/quarterstaff/steel/silver/psy,
			"gloves" = /obj/item/clothing/gloves/roguetown/bandages/weighted,
		),
		"Psydonic Katar" = list(
			"skills" = list(/datum/skill/combat/wrestling = SKILL_LEVEL_EXPERT),
			"r_hand" = /obj/item/rogueweapon/katar/silver/psy,
			"gloves" = /obj/item/clothing/gloves/roguetown/bandages/weighted,
		),
		"Psydonic Knuckles" = list(
			"skills" = list(/datum/skill/combat/wrestling = SKILL_LEVEL_EXPERT),
			"gloves" = /obj/item/clothing/gloves/roguetown/knuckles/silver/psy,
		),
	)
