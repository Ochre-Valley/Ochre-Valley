// BE WARNED YE WHO TREAD THIS PLACE
// The original Mystic classes were a confusing mishmash of options that were hard to really, balance. Often they kinda just sucked, or someone tried to buff them to be viable and ended up overbuffing them. Or they made them too weird.
// The merging of Magic and Miracle and Martial is a design sin. I have attempted penance by eschewing defensive traits entirely and relying on the player to pick a virtue to flesh out their utility.
// In essence I took a mystagogue witch, stripped back most of the skillhound nature, and then gave it weapon options and a less specialized stat block. And also made it homeless. And removed the poke.
// Yes, this class was designed to be undertuned. But it has to be, because if it wasn't, god knows what a single change upstream could do to it.
/datum/advclass/mystic
	name = "Mystic"
	tutorial = "Your studies have been split between the scholarly and that of devotion. You wield the arcyne, the mundane, and the divine. But none of these exceptionally well."
	allowed_sexes = list(MALE, FEMALE)

	extra_context = "This class has T1 miracles, leyline attunement, miracle heal, blood transfer, and a ward."

	outfit = /datum/outfit/job/roguetown/adventurer/mystic
	class_select_category = CLASS_CAT_NOMAD //ig they can go here for now?? im not making a whole class category for this one class
	category_tags = list(CTAG_ADVENTURER, CTAG_COURTAGENT)
	townie_contract_gate_exempt = TRUE
	townie_contract_gate_hide_in_list = TRUE
	traits_applied = list(TRAIT_ARCYNE) //just the basics, you are meant to pay the virtue taxes if you want to get anything else
	subclass_stats = list(
		STATKEY_INT = 1,
		STATKEY_PER = 1,
		STATKEY_WIL = 1,
		STATKEY_CON = 1,
		STATKEY_LCK = 1,
	) //stat spread is +5 and broad because I want to make this harder to minmax and somewhat underwhelming to account for any stat swings from miracles & arcyne stuff
	age_mod = /datum/class_age_mod/adv_mage
	subclass_mage_aspects = list("mastery" = FALSE, "major" = 0, "minor" = 2, "utilities" = 5, "ward" = TRUE) //no major, 2 minor, 5 utility. no poke. Ward is honestly because im not giving them any other defensive traits
	subclass_choices = list(
		/datum/class_choice/mystic_weapon,
	) // you get a jman basic weapon and arcyne lance, which is a choice and not an immediate add so it DISPLAYS
	subclass_skills = list(
		/datum/skill/misc/climbing = SKILL_LEVEL_NOVICE, //the basics to be an advent and not get folded
		/datum/skill/misc/athletics = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT, //they are kind of a scholar, if an ADHD one
		/datum/skill/craft/alchemy = SKILL_LEVEL_JOURNEYMAN, //I am giving them no alch expert, but I am willing to give them enough to make supportive potions
		/datum/skill/magic/arcane = SKILL_LEVEL_APPRENTICE, //enough to do some crafting
		/datum/skill/magic/holy = SKILL_LEVEL_APPRENTICE, //paladin tier
		/datum/skill/misc/medicine = SKILL_LEVEL_NOVICE, //give them a small headstart for the early game party support but no traits
		/datum/skill/craft/sewing = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/carpentry = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/armorsmithing = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/weaponsmithing = SKILL_LEVEL_NOVICE,
	)

/datum/outfit/job/roguetown/adventurer/mystic/pre_equip(mob/living/carbon/human/H)
	..()
	to_chat(H, span_warning("Your studies have been split between the scholarly and that of devotion. You wield the arcyne, the mundane, and the divine. But none of these exceptionally well."))
	head = /obj/item/clothing/head/roguetown/roguehood
	shoes = /obj/item/clothing/shoes/roguetown/boots
	pants = /obj/item/clothing/under/roguetown/tights/random
	shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt
	cloak = /obj/item/clothing/suit/roguetown/shirt/robe/phys
	armor = /obj/item/clothing/suit/roguetown/armor/gambeson/light
	belt = /obj/item/storage/belt/rogue/leather
	beltr = /obj/item/storage/magebag
	beltl = /obj/item/storage/belt/rogue/pouch/coins/poor
	backl = /obj/item/storage/backpack/rogue/satchel
	neck = apply_cleric_pre_equip(H)
	if(H.mind)
		backpack_contents = list(
			/obj/item/rogueweapon/spellbook = 1,
			/obj/item/chalk = 1,
			/obj/item/reagent_containers/glass/bottle/alchemical/manapot = 1,
			/obj/item/reagent_containers/glass/bottle/alchemical/healthpot = 1
			) //2 basic potions in vials instead of one in a bottle
	backpack_contents |= list(
		/obj/item/rogueweapon/scabbard/sheath = 1,
		/obj/item/rogueweapon/huntingknife = 1,
		)
	H.cmode_music = 'sound/music/cmode/adventurer/combat_outlander2.ogg'
	var/datum/devotion/C = new /datum/devotion(H, H.patron)
	C.grant_miracles(H, cleric_tier = CLERIC_T1, passive_gain = CLERIC_REGEN_MINOR, devotion_limit = CLERIC_REQ_1) //paladin tier aka the worst
	C.max_devotion *= 0.5 //owie my devotion limits but its for the best

/datum/class_choice/mystic_weapon
	name = "Weapon"
	options = list(
		"Whip" = list(
			"skills" = list(/datum/skill/combat/whipsflails = SKILL_LEVEL_JOURNEYMAN),
			"r_hand" = /obj/item/rogueweapon/whip,
		),
		"Dagger" = list(
			"skills" = list(/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN),
			"r_hand" = /obj/item/rogueweapon/huntingknife/idagger,
		),
		"Spear" = list(
			"skills" = list(/datum/skill/combat/polearms = SKILL_LEVEL_JOURNEYMAN),
			"r_hand" = /obj/item/rogueweapon/spear,
			"backr" = /obj/item/rogueweapon/scabbard/gwstrap,
		),
		"Quarterstaff" = list(
			"skills" = list(/datum/skill/combat/staves = SKILL_LEVEL_JOURNEYMAN),
			"r_hand" = /obj/item/rogueweapon/woodstaff/quarterstaff/iron,
		),
		//and the ones that are for making artistic statements on the battlefield, not really meant to be viable/good
		"Katar" = list(
			"skills" = list(/datum/skill/combat/unarmed = SKILL_LEVEL_JOURNEYMAN),
			"r_hand" = /obj/item/rogueweapon/katar/bronze,
		),
		"Shovel" = list(
			"skills" = list(/datum/skill/combat/axes = SKILL_LEVEL_JOURNEYMAN),
			"r_hand" = /obj/item/rogueweapon/shovel,
		),
		"Dolabra" = list(
			"skills" = list(/datum/skill/labor/mining = SKILL_LEVEL_JOURNEYMAN), //no im not giving you the trait for free
			"r_hand" = /obj/item/rogueweapon/pick/bronze,
		),
	)
