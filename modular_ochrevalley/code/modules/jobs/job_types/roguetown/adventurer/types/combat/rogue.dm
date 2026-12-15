
/datum/advclass/rogue/tinkerer //
	name = "Itinerant Tinkerer"
	tutorial = "In another life, your intellect, connections, and aptitude for blending well-worked bronze with Arcyne mysteries would have made for a fine guildsman. Whilst unnaccustomed to combat, your cleverness and inventions offer you a novel edge."
	outfit = /datum/outfit/job/roguetown/adventurer/tinkerer
	cmode_music = 'sound/music/combat_dungeoneer.ogg'
	traits_applied = list(TRAIT_SEEPRICES, TRAIT_INTELLECTUAL, TRAIT_ARCYNE, TRAIT_SMITHING_EXPERT)
	subclass_stats = list(
		STATKEY_INT = 3,
		STATKEY_PER = 2,
		STATKEY_SPD = 1,
	)
	subclass_mage_aspects = list("mastery" = FALSE, "major" = 0, "minor" = 1, "utilities" = 5, "locked_aspects" = list(/datum/magic_aspect/artifice))
	subclass_choices = list(
		/datum/class_choice/tinkerer_wrench,
		/datum/class_choice/tinkerer_gadget,
	)
	subclass_skills = list(
		/datum/skill/combat/wrestling = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/knives = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/maces = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/firearms = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/crossbows = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/sneaking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/swimming = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/lockpicking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/traps = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/crafting = SKILL_LEVEL_NOVICE,//besides engineering, they have the bare minimum to maintain most equipment. Meant to run a repair-support role in most parties
		/datum/skill/craft/weaponsmithing = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/armorsmithing = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/blacksmithing = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/engineering = SKILL_LEVEL_EXPERT,
		/datum/skill/craft/smelting = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/magic/arcane = SKILL_LEVEL_APPRENTICE
	)
	extra_context = "Chooses between a Pistol, a Rifle, a Grappler, a Clockwork Drill, Voltic Gauntlets, or Bronze Limbs. May have a big wrench, or a small wrench."

/datum/outfit/job/roguetown/adventurer/tinkerer/pre_equip(mob/living/carbon/human/H)
	..()
	to_chat(H, span_warning("In another life, your intellect, connections, and aptitude for blending well-worked bronze with Arcyne mysteries would have made for a fine guildsman. Whilst unnaccustomed to combat, your cleverness and inventions offer you a novel edge."))
	armor = /obj/item/clothing/suit/roguetown/armor/leather/jacket/artijacket
	head = /obj/item/clothing/mask/rogue/spectacles/golden //DRIP
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson
	backl = /obj/item/storage/backpack/rogue/backpack
	pants = /obj/item/clothing/under/roguetown/trou/leather
	shoes = /obj/item/clothing/shoes/roguetown/boots/leather
	neck = /obj/item/storage/belt/rogue/pouch/coins/poor
	belt = /obj/item/storage/belt/rogue/leather
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather
	gloves = /obj/item/clothing/gloves/roguetown/angle/grenzelgloves/blacksmith
	backpack_contents = list(
		/obj/item/rogueweapon/huntingknife = 1,
		/obj/item/rogueweapon/scabbard/sheath = 1,
		/obj/item/chalk = 1,
		/obj/item/rogueweapon/hammer/iron = 1,
		/obj/item/rogueweapon/tongs = 1,
		/obj/item/flashlight/flare/torch/lantern = 1,
		)

/datum/class_choice/tinkerer_wrench
	name = "Wrench"
	options = list(
		"Large Wrench" = list(
			"beltr" = /obj/item/rogueweapon/contraption/linker/mace/big/preloaded
		),
		"Compact Wrench" = list(
			"beltr" = /obj/item/rogueweapon/contraption/linker/mace/big/preloaded
		))

/datum/class_choice/tinkerer_gadget
	name = "Gadget"
	options = list(
		"Pistol" = list(
			"beltl" = /obj/item/quiver/bulletpouch/powderkit/bronze,
			"r_hand" = /obj/item/gun/ballistic/revolver/grenadelauncher/arquebus/pistol
		),
		"Blunderbuss" = list(
			//"beltl" = /obj/item/quiver/bulletpouch/powderkit/bronze //the tinkerer needs to make their own scattershot
			"beltl" = /obj/item/quiver/bulletpouch/powderkit/bronzescatter, //change to bronze shot if the blunderbuss is changed to accept normal shot
			"backr" = /obj/item/gun/ballistic/revolver/grenadelauncher/arquebus/blunderbuss
		),
		"Crossbow" = list(
			"backr" = /obj/item/gun/ballistic/revolver/grenadelauncher/crossbow,
			"beltl" = /obj/item/quiver/bolt/standard
		),
		"Grappling Hook" = list(
			"r_hand" = /obj/item/grapplinghook
		),
		"Clockwork Drill" = list(
			"backr" = /obj/item/rogueweapon/contraption/pick/drill/precharged
		),
		"Voltic Gauntlets" = list(
			"gloves" = /obj/item/clothing/gloves/roguetown/chain/contraption/voltic/precharged
		),
		"Bronze Limbs" = list(
		),
	)

/datum/class_choice/tinkerer_gadget/apply(mob/living/carbon/human/H, datum/outfit/outfit, option)
	..()
	if(option == "Bronze Limbs")
		for(var/choice in list("Right Arm", "Left Arm", "Right Leg", "Left Leg"))
			var/to_attach = null
			var/zone = null
			switch(choice)
				if("Right Arm")
					to_attach = /obj/item/bodypart/r_arm/prosthetic/bronzeright
					zone = BODY_ZONE_R_ARM
				if("Left Arm")
					to_attach = /obj/item/bodypart/l_arm/prosthetic/bronzeleft
					zone = BODY_ZONE_L_ARM
				if("Right Leg")
					to_attach = /obj/item/bodypart/r_leg/prosthetic/bronzeright
					zone = BODY_ZONE_R_LEG
				if("Left Leg")
					to_attach = /obj/item/bodypart/l_leg/prosthetic/bronzeleft
					zone = BODY_ZONE_L_LEG
			if(!to_attach || !zone)
				continue
			var/obj/item/bodypart/old_limb = H.get_bodypart(zone)
			if(old_limb)
				if(istype(old_limb, /obj/item/bodypart/l_arm/prosthetic/woodleft) || istype(old_limb, /obj/item/bodypart/l_arm/prosthetic/woodright)) //add prosthetic peg legs if those get a vice
					continue
				var/result = input(H, "Is your [choice] a prosthetic?", "Prosthetic limbs") in list("Yes", "No")
				if(result == "No")
					continue
				old_limb.drop_limb()
				qdel(old_limb)
			var/obj/item/bodypart/new_limb = new to_attach()
			new_limb.attach_limb(H)


/obj/item/clothing/gloves/roguetown/chain/contraption/voltic/precharged
	current_charge = 20

/obj/item/rogueweapon/contraption/pick/drill/precharged
	current_charge = 600
