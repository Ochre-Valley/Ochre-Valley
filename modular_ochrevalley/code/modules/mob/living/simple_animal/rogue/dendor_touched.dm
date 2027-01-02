/mob/living/carbon/human/species/wildshape/dendor_touched
	name = "animal"
	race = /datum/species/shapedendor_touched
	footstep_type = FOOTSTEP_MOB_CLAW
	ambushable = FALSE
	var/dendor_animal = "mouse"

/mob/living/carbon/human/species/wildshape/dendor_touched/proc/set_dendor_animal(animal, animal_colour)
	if(!(animal in GLOB.dendor_touched_animals))
		CRASH("Invalid Dendor Touched animal form: [animal]")
	dendor_animal = animal
	real_name = animal
	name = animal
	color = animal_colour
	regenerate_icons()

/mob/living/carbon/human/species/wildshape/dendor_touched/gain_inherent_skills()
	. = ..()
	if(!mind)
		return
	STACON = 10
	STASTR = 10
	STASPD = 10

/datum/species/shapedendor_touched
	name = "Dendor Touched animal"
	id = "shapedendor_touched"
	species_traits = list(NO_UNDERWEAR, NO_ORGAN_FEATURES, NO_BODYPART_FEATURES)
	inherent_traits = list(
		TRAIT_KNEESTINGER_IMMUNITY,
		TRAIT_WILD_EATER,
		TRAIT_HARDDISMEMBER,
		TRAIT_NOFALLDAMAGE1,
		TRAIT_WEAPONLESS,
	)
	inherent_biotypes = MOB_HUMANOID
	no_equip = list(SLOT_SHIRT, SLOT_HEAD, SLOT_WEAR_MASK, SLOT_ARMOR, SLOT_GLOVES, SLOT_SHOES, SLOT_PANTS, SLOT_CLOAK, SLOT_BELT, SLOT_BACK_R, SLOT_BACK_L, SLOT_S_STORE, SLOT_RING)
	nojumpsuit = TRUE
	sexes = 1
	organs = list(
		ORGAN_SLOT_BRAIN = /obj/item/organ/brain,
		ORGAN_SLOT_HEART = /obj/item/organ/heart,
		ORGAN_SLOT_LUNGS = /obj/item/organ/lungs,
		ORGAN_SLOT_EYES = /obj/item/organ/eyes/night_vision,
		ORGAN_SLOT_EARS = /obj/item/organ/ears,
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue/wild_tongue,
		ORGAN_SLOT_LIVER = /obj/item/organ/liver,
		ORGAN_SLOT_STOMACH = /obj/item/organ/stomach,
		ORGAN_SLOT_APPENDIX = /obj/item/organ/appendix,
		ORGAN_SLOT_GUTS = /obj/item/organ/guts,
	)
	languages = list(
		/datum/language/beast,
		/datum/language/common,
	)

/datum/species/shapedendor_touched/regenerate_icons(mob/living/carbon/human/H)
	var/mob/living/carbon/human/species/wildshape/dendor_touched/dendor_form = H
	H.icon = 'modular_ochrevalley/icons/roguetown/mob/dendor_touched.dmi'
	H.icon_state = dendor_form.dendor_animal
	H.update_damage_overlays()
	return TRUE

/datum/species/shapedendor_touched/update_damage_overlays(mob/living/carbon/human/H)
	H.remove_overlay(DAMAGE_LAYER)
	return TRUE

/proc/dendor_touched_transform(mob/living/carbon/human/caster, animal, animal_colour)
	if(!caster?.mind)
		CRASH("Dendor Touched transformation called without a mind")
	var/datum/mind/transforming_mind = caster.mind
	for(var/obj/item/I in caster.contents)
		caster.dropItemToGround(I) //Drop every single item, bellies should be safe as they're not obj/item, and this proc does not force drop cursed stuff
	caster.wildshape_transformation(/mob/living/carbon/human/species/wildshape/dendor_touched, null, null, FALSE)
	var/mob/living/carbon/human/species/wildshape/dendor_touched/animal_form = transforming_mind.current
	if(!istype(animal_form))
		CRASH("Dendor Touched transformation did not create its carbon animal form")
	animal_form.set_dendor_animal(animal, animal_colour)
	return animal_form

/obj/effect/proc_holder/spell/targeted/shapeshift/dendor_touched
	name = "Animal Form"
	desc = ""
	overlay_state = ""
	gesture_required = TRUE
	chargetime = 5 SECONDS
	recharge_time = 5 MINUTES
	cooldown_min = 5 MINUTES
	die_with_shapeshifted_form = FALSE
	shapeshift_type = /mob/living/carbon/human/species/wildshape/dendor_touched
	convert_damage = FALSE
	do_gib = FALSE

/obj/effect/proc_holder/spell/targeted/shapeshift/dendor_touched/Shapeshift(mob/living/caster)
	if(istype(caster, /mob/living/carbon/human/species/wildshape/dendor_touched))
		var/mob/living/carbon/human/species/wildshape/dendor_touched/dendor_form = caster
		dendor_form.wildshape_untransform()
		return
	if(istype(caster, /mob/living/carbon/human/species/wildshape))
		to_chat(caster, span_warning("I cannot change form while already transformed."))
		return
	var/mob/living/carbon/human/human_caster = caster
	if(!istype(human_caster))
		return
	dendor_touched_transform(human_caster, caster.client?.prefs?.cursed_animal, caster.client?.prefs?.cursed_animal_colour)

/datum/stressevent/dendor_touched
	timer = 6 MINUTES
	stressadd = 7
	desc = span_red("It has been daes since I turned! The beast is burning inside me, I must let it free!")

/datum/status_effect/debuff/dendor_touched
	id = "dendor_touched"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dendor_touched
	effectedstats = list(STATKEY_WIL = -3,STATKEY_INT = -2)
	duration = 200

/atom/movable/screen/alert/status_effect/debuff/dendor_touched
	name = "Dendor Touched"
	desc = "You must unleash the beast!"
	icon_state = "debuff"
