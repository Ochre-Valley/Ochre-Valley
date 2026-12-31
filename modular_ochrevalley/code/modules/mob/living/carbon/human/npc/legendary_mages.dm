GLOBAL_LIST_INIT(pyromancer_aggro, world.file2list("modular_ochrevalley/strings/rt/pyromancerlines_legendary.txt"))
GLOBAL_LIST_INIT(fulgurmancer_aggro, world.file2list("modular_ochrevalley/strings/rt/fulgurmancerlines_legendary.txt"))
GLOBAL_LIST_INIT(cryomancer_aggro, world.file2list("modular_ochrevalley/strings/rt/cryomancerlines_legendary.txt"))
GLOBAL_LIST_INIT(umbramancer_aggro, world.file2list("modular_ochrevalley/strings/rt/umbramancerlines_legendary.txt"))
GLOBAL_LIST_INIT(geomancer_aggro, world.file2list("modular_ochrevalley/strings/rt/geomancerlines_legendary.txt"))
GLOBAL_LIST_INIT(ferramancer_aggro, world.file2list("modular_ochrevalley/strings/rt/ferramancerlines_legendary.txt"))
GLOBAL_LIST_INIT(aeromancer_aggro, world.file2list("modular_ochrevalley/strings/rt/aeromancerlines_legendary.txt"))
GLOBAL_LIST_INIT(telomancer_aggro, world.file2list("modular_ochrevalley/strings/rt/telomancerlines_legendary.txt"))
GLOBAL_LIST_INIT(archmage_aggro, world.file2list("modular_ochrevalley/strings/rt/archmagelines_legendary.txt"))
// MAGES

//Pyromancer
/mob/living/carbon/human/species/human/northern/legendary_pyromancer
	npc_archetype = /datum/npc_archetype/legendary_pyromancer
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN


/datum/npc_archetype/legendary_pyromancer
	name = "Legendary Pyromancer"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_LEGENDARY
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	statpack = /datum/npc_statpack/legendary/mage
	ai_controller = /datum/ai_controller/human_npc/caster
	body = /datum/npc_body/northern_commoner/legendary_pyromancer
	loadouts = list(
		/datum/npc_loadout/weapon/pyromancer_legendary,
		/datum/npc_loadout/armor/medium/steel_mixed,
		/datum/npc_loadout/kit/pyromancer_legendary,
	)

/datum/npc_body/northern_commoner/legendary_pyromancer
	voice = /datum/npc_voice/legendary_pyromancer
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)


/mob/living/carbon/human/species/human/northern/legendary_pyromancer/after_creation()
	..()
	job = "pyromancer"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)

/datum/npc_loadout/kit/pyromancer_legendary
	magic_aspects = list(
		/datum/magic_aspect/pyromancy,
	)
	cloak = /obj/item/clothing/suit/roguetown/shirt/robe/mageorange
	head = /obj/item/clothing/head/roguetown/roguehood/red


/datum/npc_loadout/weapon/pyromancer_legendary
	weapons = list(
		list(/obj/item/rogueweapon/woodstaff/implement/greater/ruby)
	)

//Fulgurmancer
/mob/living/carbon/human/species/human/northern/legendary_fulgurmancer
	npc_archetype = /datum/npc_archetype/legendary_fulgurmancer
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN


/datum/npc_archetype/legendary_fulgurmancer
	name = "Legendary Fulgarmancer"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_LEGENDARY
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	statpack = /datum/npc_statpack/legendary/mage
	ai_controller = /datum/ai_controller/human_npc/caster
	body = /datum/npc_body/northern_commoner/legendary_fulgurmancer
	loadouts = list(
		/datum/npc_loadout/weapon/fulgurmancer_legendary,
		/datum/npc_loadout/armor/medium/steel_mixed,
		/datum/npc_loadout/kit/fulgurmancer_legendary,
	)

/datum/npc_body/northern_commoner/legendary_fulgurmancer
	voice = /datum/npc_voice/legendary_fulgurmancer
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/legendary_fulgurmancer/after_creation()
	..()
	job = "fulgurmancer"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)

/datum/npc_loadout/kit/fulgurmancer_legendary
	magic_aspects = list(
		/datum/magic_aspect/fulgurmancy,
	)
	cloak = /obj/item/clothing/suit/roguetown/shirt/robe/mageyellow
	head = /obj/item/clothing/head/roguetown/roguehood/black


/datum/npc_loadout/weapon/fulgurmancer_legendary
	weapons = list(
		list(/obj/item/rogueweapon/woodstaff/implement/greater/quartz)
	)

//Cryomancer
/mob/living/carbon/human/species/human/northern/legendary_cryomancer
	npc_archetype = /datum/npc_archetype/legendary_cryomancer
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN


/datum/npc_archetype/legendary_cryomancer
	name = "Legendary Cryomancer"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_LEGENDARY
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	statpack = /datum/npc_statpack/legendary/mage
	ai_controller = /datum/ai_controller/human_npc/caster
	body = /datum/npc_body/northern_commoner/legendary_cryomancer
	loadouts = list(
		/datum/npc_loadout/weapon/cryomancer_legendary,
		/datum/npc_loadout/armor/medium/steel_mixed,
		/datum/npc_loadout/kit/cryomancer_legendary,
	)

/datum/npc_body/northern_commoner/legendary_cryomancer
	voice = /datum/npc_voice/legendary_cryomancer
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/legendary_cryomancer/after_creation()
	..()
	job = "cryomancer"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)

/datum/npc_loadout/kit/cryomancer_legendary
	magic_aspects = list(
		/datum/magic_aspect/cryomancy,
	)
	cloak = /obj/item/clothing/suit/roguetown/shirt/robe/mageblue
	head = /obj/item/clothing/head/roguetown/roguehood/mageblue


/datum/npc_loadout/weapon/cryomancer_legendary
	weapons = list(
		list(/obj/item/rogueweapon/woodstaff/implement/greater/sapphire)
	)

//Umbramancer
/mob/living/carbon/human/species/human/northern/legendary_umbramancer
	npc_archetype = /datum/npc_archetype/legendary_umbramancer
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN


/datum/npc_archetype/legendary_umbramancer
	name = "Legendary Umbramancer"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_LEGENDARY
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	statpack = /datum/npc_statpack/legendary/mage
	ai_controller = /datum/ai_controller/human_npc/caster
	body = /datum/npc_body/northern_commoner/legendary_umbramancer
	loadouts = list(
		/datum/npc_loadout/weapon/umbramancer_legendary,
		/datum/npc_loadout/armor/medium/steel_mixed,
		/datum/npc_loadout/kit/umbramancer_legendary,
	)

/datum/npc_body/northern_commoner/legendary_umbramancer
	voice = /datum/npc_voice/legendary_umbramancer
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/legendary_umbramancer/after_creation()
	..()
	job = "umbramancer"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)

/datum/npc_loadout/kit/umbramancer_legendary
	magic_aspects = list(
		/datum/magic_aspect/umbramancy,
	)
	cloak = /obj/item/clothing/suit/roguetown/shirt/robe/black
	head = /obj/item/clothing/head/roguetown/roguehood/black


/datum/npc_loadout/weapon/umbramancer_legendary
	weapons = list(
		list(/obj/item/rogueweapon/woodstaff/implement/greater/quartz)
	)

//Telomancer
/mob/living/carbon/human/species/human/northern/legendary_telomancer
	npc_archetype = /datum/npc_archetype/legendary_telomancer
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN


/datum/npc_archetype/legendary_telomancer
	name = "Legendary Telomancer"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_LEGENDARY
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	statpack = /datum/npc_statpack/legendary/mage
	ai_controller = /datum/ai_controller/human_npc/caster
	body = /datum/npc_body/northern_commoner/legendary_telomancer
	loadouts = list(
		/datum/npc_loadout/weapon/telomancer_legendary,
		/datum/npc_loadout/armor/medium/steel_mixed,
		/datum/npc_loadout/kit/telomancer_legendary,
	)

/datum/npc_body/northern_commoner/legendary_telomancer
	voice = /datum/npc_voice/legendary_telomancer
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/legendary_telomancer/after_creation()
	..()
	job = "telomancer"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)

/datum/npc_loadout/kit/telomancer_legendary
	magic_aspects = list(
		/datum/magic_aspect/telomancy,
	)
	cloak = /obj/item/clothing/suit/roguetown/shirt/robe/white
	head = /obj/item/clothing/head/roguetown/roguehood/white


/datum/npc_loadout/weapon/telomancer_legendary
	weapons = list(
		list(/obj/item/rogueweapon/woodstaff/implement/greater/quartz)
	)

//Geomancer
/mob/living/carbon/human/species/human/northern/legendary_geomancer
	npc_archetype = /datum/npc_archetype/legendary_geomancer
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN


/datum/npc_archetype/legendary_geomancer
	name = "Legendary Geomancer"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_LEGENDARY
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	statpack = /datum/npc_statpack/legendary/mage
	ai_controller = /datum/ai_controller/human_npc/caster
	body = /datum/npc_body/northern_commoner/legendary_geomancer
	loadouts = list(
		/datum/npc_loadout/weapon/geomancer_legendary,
		/datum/npc_loadout/armor/medium/steel_mixed,
		/datum/npc_loadout/kit/geomancer_legendary,
	)

/datum/npc_body/northern_commoner/legendary_geomancer
	voice = /datum/npc_voice/legendary_geomancer
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/legendary_geomancer/after_creation()
	..()
	job = "geomancer"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)

/datum/npc_loadout/kit/geomancer_legendary
	magic_aspects = list(
		/datum/magic_aspect/geomancy,
	)
	cloak = /obj/item/clothing/suit/roguetown/shirt/robe/magegreen
	head = /obj/item/clothing/head/roguetown/roguehood/darkgreen


/datum/npc_loadout/weapon/geomancer_legendary
	weapons = list(
		list(/obj/item/rogueweapon/woodstaff/implement/greater/sapphire)
	)

//Ferramancer
/mob/living/carbon/human/species/human/northern/legendary_ferramancer
	npc_archetype = /datum/npc_archetype/legendary_ferramancer
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN


/datum/npc_archetype/legendary_ferramancer
	name = "Legendary Ferramancer"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_LEGENDARY
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	statpack = /datum/npc_statpack/legendary/mage
	ai_controller = /datum/ai_controller/human_npc/caster/melee
	body = /datum/npc_body/northern_commoner/legendary_ferramancer
	loadouts = list(
		/datum/npc_loadout/weapon/ferramancer_legendary,
		/datum/npc_loadout/armor/medium/steel_mixed,
		/datum/npc_loadout/kit/ferramancer_legendary,
	)

/datum/npc_body/northern_commoner/legendary_ferramancer
	voice = /datum/npc_voice/legendary_ferramancer
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/legendary_ferramancer/after_creation()
	..()
	job = "ferramancer"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)

/datum/npc_loadout/kit/ferramancer_legendary
	magic_aspects = list(
		/datum/magic_aspect/ferramancy,
		/datum/magic_aspect/aegiscraft,
	)
	cloak = /obj/item/clothing/suit/roguetown/shirt/robe/black
	head = /obj/item/clothing/head/roguetown/roguehood/red


/datum/npc_loadout/weapon/ferramancer_legendary
	weapons = list(
		list(/obj/item/rogueweapon/greatsword/grenz)
	)

//Aeromancer
/mob/living/carbon/human/species/human/northern/legendary_aeromancer
	npc_archetype = /datum/npc_archetype/legendary_aeromancer
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN


/datum/npc_archetype/legendary_aeromancer
	name = "Legendary Aeromancer"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_LEGENDARY
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	statpack = /datum/npc_statpack/legendary/mage
	ai_controller = /datum/ai_controller/human_npc/caster
	body = /datum/npc_body/northern_commoner/legendary_aeromancer
	loadouts = list(
		/datum/npc_loadout/weapon/aeromancer_legendary,
		/datum/npc_loadout/armor/medium/steel_mixed,
		/datum/npc_loadout/kit/aeromancer_legendary,
	)

/datum/npc_body/northern_commoner/legendary_aeromancer
	voice = /datum/npc_voice/legendary_aeromancer
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/legendary_aeromancer/after_creation()
	..()
	job = "aeromancer"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)

/datum/npc_loadout/kit/aeromancer_legendary
	magic_aspects = list(
		/datum/magic_aspect/aeromancy,
	)
	cloak = /obj/item/clothing/suit/roguetown/shirt/robe/white
	head = /obj/item/clothing/head/roguetown/roguehood/darkgreen


/datum/npc_loadout/weapon/aeromancer_legendary
	weapons = list(
		list(/obj/item/rogueweapon/woodstaff/implement/greater/sapphire)
	)

//archmage
/mob/living/carbon/human/species/human/northern/legendary_archmage
	npc_archetype = /datum/npc_archetype/legendary_archmage
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN


/datum/npc_archetype/legendary_archmage
	name = "Legendary Archmage"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_LEGENDARY
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	statpack = /datum/npc_statpack/legendary/mage
	ai_controller = /datum/ai_controller/human_npc/caster
	body = /datum/npc_body/northern_commoner/legendary_archmage
	loadouts = list(
		/datum/npc_loadout/weapon/archmage_legendary,
		/datum/npc_loadout/armor/medium/steel_mixed,
		/datum/npc_loadout/kit/archmage_legendary,
	)

/datum/npc_body/northern_commoner/legendary_archmage
	voice = /datum/npc_voice/legendary_archmage
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/legendary_archmage/after_creation()
	..()
	job = "archmage"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)

/datum/npc_loadout/kit/archmage_legendary
	magic_aspects = list(
		/datum/magic_aspect/aeromancy,
		/datum/magic_aspect/pyromancy,
		/datum/magic_aspect/cryomancy,
		/datum/magic_aspect/umbramancy,
		/datum/magic_aspect/geomancy,
		/datum/magic_aspect/fulgurmancy,
		/datum/magic_aspect/telomancy,
	)
	cloak = /obj/item/clothing/suit/roguetown/shirt/robe/courtmage
	head = /obj/item/clothing/head/roguetown/roguehood/black


/datum/npc_loadout/weapon/archmage_legendary
	weapons = list(
		list(/obj/item/rogueweapon/woodstaff/implement/grand/blacksteel)
	)
