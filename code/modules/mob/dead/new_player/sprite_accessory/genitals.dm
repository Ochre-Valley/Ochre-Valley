/datum/sprite_accessory/penis
	icon = 'modular_ochrevalley/icons/mob/sprite_accessory/genitals/pintle.dmi'
	color_keys = 2
	color_key_names = list("Member", "Skin")
//Caustic Edit, adds dynamic state changes
	relevant_layers = list(/*BODY_BEHIND_LAYER,*/ CROTCH_LAYER) //Vrell - Yes I know this is hacky but it works for now //OV EDIT - Genital adjustments src. Caustic replaced BODY_FRONT_LAYER

/datum/sprite_accessory/penis/adjust_appearance_list(list/appearance_list, obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	generic_gender_feature_adjust(appearance_list, organ, bodypart, owner, OFFSET_BELT, OFFSET_BELT_F)

/datum/sprite_accessory/penis/get_icon_state(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	var/obj/item/organ/penis/pp = organ
	if(pp.sheath_type != SHEATH_TYPE_NONE && pp.erect_state < 1) //Do they have a sheath type and is the state bigger than 1?
		switch(pp.sheath_type)
			if(SHEATH_TYPE_NORMAL)
				if(pp.erect_state == ERECT_STATE_NONE)
					return "sheath_1"
				else
					return "sheath_2"
			if(SHEATH_TYPE_SLIT)
				if(pp.erect_state == ERECT_STATE_NONE)
					return "slit_1"
				else
					return "slit_2"

	if(pp.erect_state == ERECT_STATE_HARD)
		return "[icon_state]_[max(1, min(MAX_PENIS_SIZE, pp.penis_size))]_1"
	if(pp.erect_state == ERECT_STATE_STIFF)
		return "[icon_state]_[max(1, min(MAX_PENIS_SIZE, pp.penis_size))]_0"
	if(pp.erect_state == ERECT_STATE_PARTIAL) // Not revealed if they have a sheath, see above.
		return "[icon_state]_[max(1, min(MAX_PENIS_SIZE, pp.penis_size-1))]_0"

	//Normal penis check for those without a sheath, just hang flaccid with -1 size.
	else if(pp.sheath_type == SHEATH_TYPE_NONE && pp.erect_state == ERECT_STATE_NONE)
		return "[icon_state]_[max(1, min(MAX_PENIS_SIZE, pp.penis_size-1))]_0"

	//Penis should no longer be aroused, and is hidden, transitions with sheath states as well.
	else
		return "blank"
//Caustic edit end

/datum/sprite_accessory/penis/is_visible(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	//OV EDIT START - Based on Caustic Cove Reveal Organ Work
	if(organ.visible_organ && organ.always_show)
		return TRUE
	//OV EDIT END
	if(owner.underwear)
		return FALSE
	return is_human_part_visible(owner, HIDEJUMPSUIT|HIDECROTCH)

/datum/sprite_accessory/penis/human
	icon_state = "human"
	preview_states = list("human_2_1_FRONT_1")
	name = "Plain"
	color_key_defaults = list(KEY_CHEST_COLOR) //OV EDIT - list(KEY_CHEST_COLOR, KEY_CHEST_COLOR)

/datum/sprite_accessory/penis/knotted
	icon_state = "knotted"
	preview_states = list("knotted_2_1_FRONT_1")
	name = "Knotted"
	color_key_defaults = list(KEY_CHEST_COLOR) //OV EDIT - list(null, KEY_CHEST_COLOR)
	default_colors = list("C52828") //OV EDIT - list("C52828", null)

/datum/sprite_accessory/penis/knotted2
	name = "Knotted 2"
	icon_state = "knotted2"
	preview_states = list("knotted2_2_1_FRONT_1")
	color_key_defaults = list(KEY_CHEST_COLOR) //OV EDIT - list(null, KEY_CHEST_COLOR)
	default_colors = list("C52828") //OV EDIT - list("C52828", null)

/datum/sprite_accessory/penis/flared
	icon_state = "flared"
	preview_states = list("flared_2_1_FRONT_1")
	name = "Flared"
	color_key_defaults = list(KEY_CHEST_COLOR) //OV EDIT - list(KEY_CHEST_COLOR, KEY_CHEST_COLOR)

/datum/sprite_accessory/penis/barbknot
	icon_state = "barbknot"
	preview_states = list("barbknot_2_1_FRONT_1")
	name = "Barbed, Knotted"
	color_key_defaults = list(KEY_CHEST_COLOR) //OV EDIT - list(null, KEY_CHEST_COLOR)
	default_colors = list("C52828") //OV EDIT - list("C52828", null)

/datum/sprite_accessory/penis/tapered
	icon_state = "tapered"
	preview_states = list("tapered_2_1_FRONT_1")
	name = "Tapered"
	default_colors = list("C52828") //OV EDIT - list("C52828", "C52828")

/datum/sprite_accessory/penis/tapered_mammal
	icon_state = "tapered"
	preview_states = list("tapered_2_1_FRONT_1")
	name = "Tapered"
	color_key_defaults = list(KEY_CHEST_COLOR) //OV EDIT - list(null, KEY_CHEST_COLOR)
	default_colors = list("C52828") //OV EDIT - list("C52828", null)

/datum/sprite_accessory/penis/tentacle
	icon_state = "tentacle"
	preview_states = list("tentacle_2_1_FRONT_1")
	name = "Tentacled"
	default_colors = list("C52828") //OV EDIT - list("C52828", "C52828")

/datum/sprite_accessory/penis/hemi
	icon_state = "hemi"
	preview_states = list("hemi_2_1_FRONT_1")
	name = "Hemi"
	default_colors = list("C52828") //OV EDIT - list("C52828", "C52828")

/datum/sprite_accessory/penis/hemiknot
	icon_state = "hemiknot"
	preview_states = list("hemiknot_2_1_FRONT_1")
	name = "Knotted Hemi"
	default_colors = list("C52828") //OV EDIT - list("C52828", "C52828")

/datum/sprite_accessory/testicles
	icon = 'modular_ochrevalley/icons/mob/sprite_accessory/genitals/gonads_cc.dmi' //OV EDIT
	color_key_name = "Sack"
	relevant_layers = list(BODY_BEHIND_LAYER, TESTICLES_LAYER) //OV EDIT - Genitals Adjustments src. Caustic - Replaces BODY_FRONT_LAYER

/datum/sprite_accessory/testicles/adjust_appearance_list(list/appearance_list, obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	generic_gender_feature_adjust(appearance_list, organ, bodypart, owner, OFFSET_BELT, OFFSET_BELT_F)

/datum/sprite_accessory/testicles/get_icon_state(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	var/obj/item/organ/testicles/testes = organ
	return "[icon_state]_[testes.ball_size]"

/datum/sprite_accessory/testicles/is_visible(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	//OV EDIT START - Based on Caustic Cove Reveal Organ Work
	if(organ.visible_organ && organ.always_show)
		return TRUE
	//OV EDIT END
	if(owner.underwear)
		return FALSE
	//Caustic Edit - Allow visible balls even with a slit!
	//var/obj/item/organ/penis/pp = owner.getorganslot(ORGAN_SLOT_PENIS)
	//if(pp && pp.sheath_type == SHEATH_TYPE_SLIT)
		//return FALSE
	//Caustic Edit End
	return is_human_part_visible(owner, HIDEJUMPSUIT|HIDECROTCH)

/datum/sprite_accessory/testicles/pair
	name = "Pair"
	icon_state = "pair"
	preview_states = list("pair_2_FRONT") //OV EDIT
	color_key_defaults = list(KEY_SKIN_COLOR)

//OV ADD START
/datum/sprite_accessory/testicles/sheath
	name = "Sheath"
	icon_state = "sheath"
	preview_states = list("sheath_2_FRONT")
	color_key_defaults = list(KEY_SKIN_COLOR)
//OV ADD END

/datum/sprite_accessory/breasts
	icon = 'icons/mob/sprite_accessory/genitals/breasts_ccoriginal.dmi' //OV EDIT - Custom Base Breasts, AP File moved to genitals_cc as part of Breasts (AP)
	color_key_name = "Breasts"
	//Caustic Edit, our chests run off different layers than default
	relevant_layers = list(BODY_BEHIND_LAYER, BREASTS_LAYER) //OV EDIT - Genitals adjustments src. Caustic - Replace BODY_FRONTEST_LAYER
	//Caustic Edit end

/datum/sprite_accessory/breasts/get_icon_state(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	var/obj/item/organ/breasts/badonkers = organ
	return "[icon_state]_[badonkers.breast_size]"

/datum/sprite_accessory/breasts/adjust_appearance_list(list/appearance_list, obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	generic_gender_feature_adjust(appearance_list, organ, bodypart, owner, OFFSET_ID, OFFSET_ID_F)

/datum/sprite_accessory/breasts/is_visible(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	//OV EDIT START - Based on Caustic Cove Reveal Organ Work
	if(organ.visible_organ && organ.always_show)
		return TRUE
	//OV EDIT END
	if(owner.underwear && owner.underwear.covers_breasts)
		return FALSE
	return is_human_part_visible(owner, HIDEBOOB|HIDEJUMPSUIT)

/datum/sprite_accessory/breasts/pair
	icon_state = "pair"
	preview_states = list("pair_2_FRONT") // OV EDIT - Layering Fix
	name = "Pair"
	color_key_defaults = list(KEY_CHEST_COLOR)

/datum/sprite_accessory/breasts/quad
	icon_state = "quad"
	preview_states = list("quad_2_FRONT") // OV EDIT - Layering Fix
	name = "Quad"
	color_key_defaults = list(KEY_CHEST_COLOR)

/datum/sprite_accessory/breasts/sextuple
	icon_state = "sextuple"
	preview_states = list("sextuple_2_FRONT") // OV EDIT - Layering Fix
	name = "Sextuple"
	color_key_defaults = list(KEY_CHEST_COLOR)

/datum/sprite_accessory/vagina
	icon = 'icons/mob/sprite_accessory/genitals/nethers.dmi'
	color_key_name = "Nethers"
	relevant_layers = list(CROTCH_LAYER) //OV EDIT - Genital adjustments src. Caustic - Replace BODY_FRONT_LAYER

/datum/sprite_accessory/vagina/adjust_appearance_list(list/appearance_list, obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	generic_gender_feature_adjust(appearance_list, organ, bodypart, owner, OFFSET_BELT, OFFSET_BELT_F)

/datum/sprite_accessory/vagina/is_visible(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	//OV EDIT START - Based on Caustic Cove Reveal Organ Work
	if(organ.visible_organ && organ.always_show)
		return TRUE
	//OV EDIT END
	if(owner.underwear)
		return FALSE
	return is_human_part_visible(owner, HIDECROTCH|HIDEJUMPSUIT)

/datum/sprite_accessory/vagina/human
	icon_state = "human"
	name = "Plain"
	default_colors = list("ea6767")

/datum/sprite_accessory/vagina/hairy
	icon_state = "hairy"
	name = "Hairy"
	color_key_defaults = list(KEY_HAIR_COLOR)

/datum/sprite_accessory/vagina/spade
	icon_state = "spade"
	name = "Spade"
	default_colors = list("C52828")

/datum/sprite_accessory/vagina/furred
	icon_state = "furred"
	name = "Furred"
	color_key_defaults = list(KEY_MUT_COLOR_ONE)

/datum/sprite_accessory/vagina/gaping
	icon_state = "gaping"
	name = "Gaping"
	default_colors = list("f99696")

/datum/sprite_accessory/vagina/cloaca
	icon_state = "cloaca"
	name = "Cloaca"
	default_colors = list("f99696")
