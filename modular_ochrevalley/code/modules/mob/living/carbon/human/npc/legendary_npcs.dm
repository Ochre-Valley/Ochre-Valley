//These are GM spawn only mobs for events, designed to be proper boss enemies
GLOBAL_LIST_INIT(psydonite_aggro, world.file2list("modular_ochrevalley/strings/rt/psydonhereticlines.txt"))
GLOBAL_LIST_INIT(bogbun_aggro, world.file2list("modular_ochrevalley/strings/rt/bogbunlines.txt"))
GLOBAL_LIST_INIT(searaider_aggro, world.file2list("strings/rt/searaideraggrolines.txt"))

//SEA RAIDER
/mob/living/carbon/human/species/human/northern/searaider_legendary
	npc_archetype = /datum/npc_archetype/searaider/legendary
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_GRONNMEN, FACTION_STATION)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_GRONNMEN

/datum/npc_archetype/searaider/legendary
	name = "Legendary Sea Raider"
	job = "Sea Raider"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_JOURNEYMAN
	brawl = SKILL_LEVEL_LEGENDARY
	body = /datum/npc_body/northern_commoner/searaider
	statpack = /datum/npc_statpack/legendary/t0
	loadouts = list(
		/datum/npc_loadout/armor/searaider_legendary,
		/datum/npc_loadout/weapon/searaider_legendary,
	)

/datum/npc_loadout/armor/searaider_legendary
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather/heavy
	armor = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/heavy
	shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/sailor
	pants = /obj/item/clothing/under/roguetown/chainlegs/iron
	head = /obj/item/clothing/head/roguetown/helmet/winged
	neck = /obj/item/clothing/neck/roguetown/gorget
	gloves = /obj/item/clothing/gloves/roguetown/chain/iron
	shoes = /obj/item/clothing/shoes/roguetown/boots/armor/iron

/datum/npc_loadout/weapon/searaider_legendary
	r_hand = /obj/item/rogueweapon/greataxe/steel/doublehead

/*
/mob/living/carbon/human/species/human/northern/searaider_legendary/Initialize()
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(after_creation)), 1 SECONDS)
*/

/mob/living/carbon/human/species/human/northern/searaider_legendary/after_creation()
	..()
	job = "Legendary Sea Raider"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)
	gender = pick(MALE, FEMALE)
	var/obj/item/organ/eyes/organ_eyes = getorgan(/obj/item/organ/eyes)
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	var/hairf = pick(list(/datum/sprite_accessory/hair/head/lowbraid,
						/datum/sprite_accessory/hair/head/countryponytailalt))
	var/hairm = pick(list(/datum/sprite_accessory/hair/head/ponytailwitcher,
						/datum/sprite_accessory/hair/head/lowbraid))
	var/beard = pick(list(/datum/sprite_accessory/hair/facial/viking,
						/datum/sprite_accessory/hair/facial/manly,
						/datum/sprite_accessory/hair/facial/longbeard))

	var/datum/bodypart_feature/hair/head/new_hair = new()
	var/datum/bodypart_feature/hair/facial/new_facial = new()

	if(gender == FEMALE)
		new_hair.set_accessory_type(hairf, null, src)
	else
		new_hair.set_accessory_type(hairm, null, src)
		new_facial.set_accessory_type(beard, null, src)

	if(prob(50))
		new_hair.accessory_colors = "#C1A287"
		new_hair.hair_color = "#C1A287"
		new_facial.accessory_colors = "#C1A287"
		new_facial.hair_color = "#C1A287"
		hair_color = "#C1A287"
	else
		new_hair.accessory_colors = "#A56B3D"
		new_hair.hair_color = "#A56B3D"
		new_facial.accessory_colors = "#A56B3D"
		new_facial.hair_color = "#A56B3D"
		hair_color = "#A56B3D"

	head.add_bodypart_feature(new_hair)
	head.add_bodypart_feature(new_facial)

	dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)
	dna.species.handle_body(src)

	if(organ_eyes)
		organ_eyes.eye_color = "#336699"
		organ_eyes.accessory_colors = "#336699#336699"

	if(gender == FEMALE)
		real_name = pick(world.file2list("strings/rt/names/human/vikingf.txt"))
	else
		real_name = pick(world.file2list("strings/rt/names/human/vikingm.txt"))

//ORC
/mob/living/carbon/human/species/orc/orc_legendary
	npc_archetype = /datum/npc_archetype/orc/legendary
	faction = list(FACTION_ORCS, FACTION_STATION)
	ai_controller = /datum/ai_controller/human_npc
	cmode_music = FALSE

/datum/npc_archetype/orc/legendary
	name = "Legendary Savage Orc"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_JOURNEYMAN
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	statpack = /datum/npc_statpack/legendary/t1
	loadouts = list(
		/datum/npc_loadout/armor/orc_legendary,
		/datum/npc_loadout/weapon/orc_legendary,
	)

/mob/living/carbon/human/species/orc/orc_legendary/after_creation()
	..()
	job = "Legendary Orc"
	gender = pick(MALE, FEMALE)
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	var/hairf = pick(list(/datum/sprite_accessory/hair/head/lowbraid,
						/datum/sprite_accessory/hair/head/countryponytailalt))
	var/hairm = pick(list(/datum/sprite_accessory/hair/head/ponytailwitcher,
						/datum/sprite_accessory/hair/head/lowbraid))
	var/beard = pick(list(/datum/sprite_accessory/hair/facial/viking,
						/datum/sprite_accessory/hair/facial/manly,
						/datum/sprite_accessory/hair/facial/longbeard))

	src.set_patron(/datum/patron/inhumen/graggar)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)

	var/datum/bodypart_feature/hair/head/new_hair = new()
	var/datum/bodypart_feature/hair/facial/new_facial = new()
	var/obj/item/organ/eyes/organ_eyes = getorgan(/obj/item/organ/eyes)
	var/obj/item/organ/ears/organ_ears = getorgan(/obj/item/organ/ears)

	if(organ_eyes)
		organ_eyes.eye_color = "#FF0000"
		organ_eyes.accessory_colors = "#FF0000#FF0000"

	skin_tone = "50715C"

	if(organ_ears)
		organ_ears.accessory_colors = "#50715C"

	if(gender == FEMALE)
		new_hair.set_accessory_type(hairf, null, src)
	else
		new_hair.set_accessory_type(hairm, null, src)
		new_facial.set_accessory_type(beard, null, src)

	head.add_bodypart_feature(new_hair)
	head.add_bodypart_feature(new_facial)

	new_hair.accessory_colors = "#31302E"
	new_hair.hair_color = "#31302E"
	new_facial.accessory_colors = "#31302E"
	new_facial.hair_color = "#31302E"
	hair_color = "#31302E"

	dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)
	dna.species.handle_body(src)
	if(gender == FEMALE)
		real_name = pick(world.file2list("strings/rt/names/other/halforcf.txt"))
	else
		real_name = pick(world.file2list("strings/rt/names/other/halforcm.txt"))

/datum/npc_loadout/armor/orc_legendary
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather/heavy
	armor = /obj/item/clothing/suit/roguetown/armor/leather/studded
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy
	head = /obj/item/clothing/head/roguetown/helmet/leather/advanced
	shoes = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced

/datum/npc_loadout/weapon/orc_legendary
	r_hand = /obj/item/rogueweapon/stoneaxe/woodcut/troll
	l_hand = /obj/item/rogueweapon/shield/tower/metal

//LEGENDARY WILDMAN
/mob/living/carbon/human/species/human/northern/wildman_legendary
	npc_archetype = /datum/npc_archetype/legendary_wildman
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN

/datum/npc_archetype/legendary_wildman
	name = "Legendary Wildsoul"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_JOURNEYMAN
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	body = /datum/npc_body/northern_commoner/legendary_wildman
	statpack = /datum/npc_statpack/legendary/t2
	loadouts = list(
		/datum/npc_loadout/armor/wildman_legendary,
		/datum/npc_loadout/weapon/wildman_legendary,
	)

/datum/npc_body/northern_commoner/legendary_wildman
	voice = /datum/npc_voice/legendary_wildman
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/wildman_legendary/Initialize()
	. = ..()
	set_species(/datum/species/human/northern)

/mob/living/carbon/human/species/human/northern/wildman_legendary/after_creation()
	..()
	job = "Wildsoul"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_DODGEEXPERT, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CIVILIZEDBARBARIAN, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)
	//ADD_TRAIT(src, TRAIT_DUALWIELDER, TRAIT_GENERIC)
	gender = pick(MALE, FEMALE)
	var/obj/item/organ/eyes/organ_eyes = getorgan(/obj/item/organ/eyes)
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	var/hairf = pick(list(/datum/sprite_accessory/hair/head/lowbraid,
						/datum/sprite_accessory/hair/head/countryponytailalt))
	var/hairm = pick(list(/datum/sprite_accessory/hair/head/ponytailwitcher,
						/datum/sprite_accessory/hair/head/lowbraid))
	var/beard = pick(list(/datum/sprite_accessory/hair/facial/viking,
						/datum/sprite_accessory/hair/facial/manly,
						/datum/sprite_accessory/hair/facial/longbeard))

	var/datum/bodypart_feature/hair/head/new_hair = new()
	var/datum/bodypart_feature/hair/facial/new_facial = new()

	if(gender == FEMALE)
		new_hair.set_accessory_type(hairf, null, src)
	else
		new_hair.set_accessory_type(hairm, null, src)
		new_facial.set_accessory_type(beard, null, src)

	if(prob(50))
		new_hair.accessory_colors = "#C1A287"
		new_hair.hair_color = "#C1A287"
		new_facial.accessory_colors = "#C1A287"
		new_facial.hair_color = "#C1A287"
		hair_color = "#C1A287"
	else
		new_hair.accessory_colors = "#A56B3D"
		new_hair.hair_color = "#A56B3D"
		new_facial.accessory_colors = "#A56B3D"
		new_facial.hair_color = "#A56B3D"
		hair_color = "#A56B3D"

	head.add_bodypart_feature(new_hair)
	head.add_bodypart_feature(new_facial)

	dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)
	dna.species.handle_body(src)

	if(organ_eyes)
		organ_eyes.eye_color = "#336699"
		organ_eyes.accessory_colors = "#336699#336699"

	if(gender == FEMALE)
		real_name = pick(world.file2list("strings/rt/names/human/vikingf.txt"))
	else
		real_name = pick(world.file2list("strings/rt/names/human/vikingm.txt"))

	skin_armor = new /obj/item/clothing/suit/roguetown/armor/skin_armor/natural_armor/dense(src)

/datum/npc_loadout/armor/wildman_legendary
	pants = /obj/item/clothing/under/roguetown/loincloth
	head = /obj/item/clothing/head/roguetown/helmet/leather/volfhelm

/datum/npc_loadout/weapon/wildman_legendary
	l_hand = /obj/item/rogueweapon/wildman_fist
	r_hand = /obj/item/rogueweapon/wildman_fist

/obj/item/rogueweapon/wildman_fist
	name = "strong fist"
	desc = "A strong, ready fist."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = null
	force = 30
	wdefense = 10
	associated_skill = /datum/skill/combat/unarmed
	wlength = WLENGTH_LONG
	wbalance = WBALANCE_NORMAL
	can_parry = TRUE
	sharpness = IS_BLUNT
	parrysound = list('sound/combat/parry/parrygen.ogg')
	possible_item_intents = list(/datum/intent/simple/slam)
	item_flags = DROPDEL
	special = /datum/special_intent/upper_cut
	max_blade_int = 8000
	max_integrity = 8000

//PSYDONITE
/mob/living/carbon/human/species/human/northern/psydonite_heretic_legendary
	npc_archetype = /datum/npc_archetype/legendary_psydonite
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_HERETICAL_FIEND)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN


/datum/npc_archetype/legendary_psydonite
	name = "Legendary Psydonite Heretic"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_JOURNEYMAN
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	patron = /datum/patron/old_god
	body = /datum/npc_body/northern_commoner/legendary_psydonite
	statpack = /datum/npc_statpack/legendary/t3
	loadouts = list(
		/datum/npc_loadout/armor/psydonite_legendary,
		/datum/npc_loadout/weapon/psydonite_legendary,
	)

/datum/npc_body/northern_commoner/legendary_psydonite
	voice = /datum/npc_voice/legendary_psydonite
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/psydonite_heretic_legendary/after_creation()
	..()
	job = "Psydonite Heretic"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_PSYDONITE, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_PSYDONIAN_GRIT, TRAIT_GENERIC)
	gender = pick(MALE, FEMALE)
	var/obj/item/organ/eyes/organ_eyes = getorgan(/obj/item/organ/eyes)
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	var/hairf = pick(list(/datum/sprite_accessory/hair/head/bob,
						/datum/sprite_accessory/hair/head/ponytail3))
	var/hairm = pick(list(/datum/sprite_accessory/hair/head/bald,
						/datum/sprite_accessory/hair/head/monk))
	var/beard = pick(list(/datum/sprite_accessory/hair/facial/shaved))

	var/datum/bodypart_feature/hair/head/new_hair = new()
	var/datum/bodypart_feature/hair/facial/new_facial = new()

	if(gender == FEMALE)
		new_hair.set_accessory_type(hairf, null, src)
	else
		new_hair.set_accessory_type(hairm, null, src)
		new_facial.set_accessory_type(beard, null, src)

	if(prob(50))
		new_hair.accessory_colors = "#C1A287"
		new_hair.hair_color = "#C1A287"
		new_facial.accessory_colors = "#C1A287"
		new_facial.hair_color = "#C1A287"
		hair_color = "#C1A287"
	else
		new_hair.accessory_colors = "#A56B3D"
		new_hair.hair_color = "#A56B3D"
		new_facial.accessory_colors = "#A56B3D"
		new_facial.hair_color = "#A56B3D"
		hair_color = "#A56B3D"

	head.add_bodypart_feature(new_hair)
	head.add_bodypart_feature(new_facial)

	dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)
	dna.species.handle_body(src)

	if(organ_eyes)
		organ_eyes.eye_color = "#336699"
		organ_eyes.accessory_colors = "#336699#336699"

/datum/npc_loadout/armor/psydonite_legendary
	wrists = /obj/item/clothing/wrists/roguetown/bracers/psythorns
	armor = /obj/item/clothing/suit/roguetown/armor/plate/full/fluted/ornate
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/inq
	pants = /obj/item/clothing/under/roguetown/platelegs/blacksteel
	head = /obj/item/clothing/head/roguetown/helmet/heavy/ornate/absolver/unblessed
	neck = /obj/item/clothing/neck/roguetown/gorget/steel
	cloak = /obj/item/clothing/neck/roguetown/psicross/weeping
	gloves = /obj/item/clothing/gloves/roguetown/chain/psydon
	shoes = /obj/item/clothing/shoes/roguetown/boots/armor/blacksteel

/datum/npc_loadout/weapon/psydonite_legendary
	weapons = list(
		list(/obj/item/rogueweapon/sword/long/broadsword/silver/psy/forgotten/unforgotten),
		list(/obj/item/rogueweapon/mace/goden/psy, /obj/item/rogueweapon/shield/tower/metal/psy),
	)

//Bog Bunny
/mob/living/carbon/human/species/human/northern/bogbun_legendary
	npc_archetype = /datum/npc_archetype/legendary_bogbunny
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BANDITS, FACTION_STATION)
	ambushable = FALSE
	dodgetime = 30
	blood_toll_bucket = STATS_KILLED_HIGHWAYMEN

/datum/npc_archetype/legendary_bogbunny
	name = "Bog Bunny Deserter"
	threat_point = THREAT_LEGENDARY
	melee = SKILL_LEVEL_LEGENDARY
	magic = SKILL_LEVEL_JOURNEYMAN
	brawl = SKILL_LEVEL_LEGENDARY
	armor_training = ARMOR_CLASS_HEAVY
	body = /datum/npc_body/northern_commoner/legendary_bogbunny
	statpack = /datum/npc_statpack/legendary/t3
	loadouts = list(
		/datum/npc_loadout/armor/bogbun_legendary,
		/datum/npc_loadout/weapon/bogbun_legendary,
	)

/datum/npc_body/northern_commoner/legendary_bogbunny
	voice = /datum/npc_voice/legendary_bogbunny
	voicepack_chance = 100
	voicepacks = list(
		list(/datum/voicepack/male/warrior, /datum/voicepack/female/warrior),
	)

/mob/living/carbon/human/species/human/northern/bogbun_legendary/Initialize()
	. = ..()
	set_species(/datum/species/human/northern)

/mob/living/carbon/human/species/human/northern/bogbun_legendary/after_creation()
	..()
	job = "Garrison Deserter"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_BADTRAINER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CRITICAL_RESISTANCE, TRAIT_GENERIC)
	gender = pick(MALE, FEMALE)
	var/obj/item/organ/eyes/organ_eyes = getorgan(/obj/item/organ/eyes)
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	var/hairf = pick(list(/datum/sprite_accessory/hair/head/long_over_eye,
						/datum/sprite_accessory/hair/head/bobcurl))
	var/hairm = pick(list(/datum/sprite_accessory/hair/head/crew,
						/datum/sprite_accessory/hair/head/bald))
	var/beard = pick(list(/datum/sprite_accessory/hair/facial/viking,
						/datum/sprite_accessory/hair/facial/manly,
						/datum/sprite_accessory/hair/facial/longbeard))

	var/datum/bodypart_feature/hair/head/new_hair = new()
	var/datum/bodypart_feature/hair/facial/new_facial = new()

	if(gender == FEMALE)
		new_hair.set_accessory_type(hairf, null, src)
	else
		new_hair.set_accessory_type(hairm, null, src)
		new_facial.set_accessory_type(beard, null, src)

	if(prob(50))
		new_hair.accessory_colors = "#C1A287"
		new_hair.hair_color = "#C1A287"
		new_facial.accessory_colors = "#C1A287"
		new_facial.hair_color = "#C1A287"
		hair_color = "#C1A287"
	else
		new_hair.accessory_colors = "#A56B3D"
		new_hair.hair_color = "#A56B3D"
		new_facial.accessory_colors = "#A56B3D"
		new_facial.hair_color = "#A56B3D"
		hair_color = "#A56B3D"

	head.add_bodypart_feature(new_hair)
	head.add_bodypart_feature(new_facial)

	//Bog bunny ears
	var/obj/item/organ/ears/new_ears = new /obj/item/organ/ears/anthro
	new_ears.accessory_colors = new_hair.hair_color
	new_ears.accessory_type = /datum/sprite_accessory/ears/big/rabbit_large
	var/obj/item/organ/ears/old_part = getorganslot(ORGAN_SLOT_EARS)
	if(old_part)
		old_part.Remove(src)
		qdel(old_part)
	new_ears.Insert(src, TRUE, FALSE)

	for(var/obj/item/clothing/head/roguetown/helmet in contents)
		helmet.flags_inv &= ~HIDE_HEADTOP
	for(var/obj/item/clothing/neck/roguetown/coif in contents)
		coif.flags_inv &= ~HIDE_HEADTOP
	update_inv_head()

	dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)
	dna.species.handle_body(src)

	if(organ_eyes)
		organ_eyes.eye_color = "#336699"
		organ_eyes.accessory_colors = "#336699#336699"

/datum/npc_loadout/armor/bogbun_legendary
	shirt = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk
	armor = /obj/item/clothing/suit/roguetown/armor/plate/scale
	cloak = /obj/item/clothing/cloak/tabard/stabard/bog
	neck = /obj/item/clothing/neck/roguetown/chaincoif/full
	head = /obj/item/clothing/head/roguetown/helmet/heavy/knight/armet
	gloves = /obj/item/clothing/gloves/roguetown/plate
	wrists = /obj/item/clothing/wrists/roguetown/bracers
	belt = /obj/item/storage/belt/rogue/leather
	pants = /obj/item/clothing/under/roguetown/chainlegs
	shoes = /obj/item/clothing/shoes/roguetown/boots/armor

/datum/npc_loadout/weapon/bogbun_legendary
	weapons = list(
		list(/obj/item/rogueweapon/sword/decorated, /obj/item/rogueweapon/shield/tower/metal),
		list(/obj/item/rogueweapon/mace/warhammer/steel, /obj/item/rogueweapon/shield/tower/metal),
		list(/obj/item/rogueweapon/pick/militia, /obj/item/rogueweapon/shield/tower/metal),
	)
