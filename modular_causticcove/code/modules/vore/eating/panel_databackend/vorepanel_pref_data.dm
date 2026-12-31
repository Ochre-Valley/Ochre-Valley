// Vars that are passed through to the UI as-is with the same var and key names
GLOBAL_LIST_INIT(vore_pref_data_var_passthrough, list(
	"digestable", "digestable", "devourable", "resizable", "feeding", "absorbable",
	"digest_leave_remains", "allowmobvore", "allowtemp", "permit_healbelly",
	"show_vore_fx", "can_be_drop_prey", "can_be_drop_pred",
	"can_be_afk_prey", "can_be_afk_pred", "latejoin_vore", "latejoin_prey",
	"allow_spontaneous_tf", "noisy", "autotransferable", "noisy_full",
	"allow_mind_transfer", "drop_vore", "slip_vore", "stumble_vore",
	"throw_vore", "phase_vore", "food_vore",
	"spont_belly_rear", "spont_belly_left", "spont_belly_front", "spont_belly_right",
	"consume_liquid_belly", "digest_pain", "eating_privacy_global",
	"vore_death_privacy", "allow_mimicry", "max_voreoverlay_alpha",
))

/datum/vore_look/proc/get_preference_data(mob/owner)
	. = list(
		"no_spawnpred_warning" = owner.no_latejoin_vore_warning,
		"no_spawnprey_warning" = owner.no_latejoin_prey_warning,
		"no_spawnpred_warning_time" = owner.no_latejoin_vore_warning_time,
		"no_spawnprey_warning_time" = owner.no_latejoin_prey_warning_time,
		"no_spawnpred_warning_save" = owner.no_latejoin_vore_warning_persists,
		"no_spawnprey_warning_save" = owner.no_latejoin_prey_warning_persists,
		"step_mechanics_active" = owner.step_mechanics_pref,
		"pickup_mechanics_active" = owner.pickup_pref,
		"strip_mechanics_active" = owner.strip_pref,
		"contaminate_worn_items" = owner.contaminate_pref,
		//liquid belly prefs
		"liq_rec" = owner.receive_reagents,
		"liq_giv" = owner.give_reagents,
		"liq_apply" = owner.apply_reagents,

		"dropdown_preferences" = list(
			"strip_active" = owner.size_strip_preference,
			"selective_active" = owner.selective_preference, //Reveal active selective mode in prefs
		)
	)

	for(var/var_name in GLOB.vore_pref_data_var_passthrough)
		.[var_name] = owner.vars[var_name]


#define SET_TASTE "Set Taste"
#define SET_SMELL "Set Smell"
#define SET_NUTRITION_EX "Set Nutrition Examine"
#define SET_WEIGHT_EX "Set Weight Examine"

/datum/vore_look/proc/get_general_data(mob/owner)
	return list(
		"active_belly" = owner.vore_selected?.belly_data.name,
		"belly_rub_target" = owner.belly_rub_target,
		// start, vore sprites
		"aestethic_messages" = compile_aesthetic_messages(owner),
		"vore_sprite_color" = owner.vore_sprite_color,
		"vore_sprite_multiply" = owner.vore_sprite_multiply,
		"vore_icon_options" = owner.vore_icon_bellies,
		// spont options
		"spont_rear" = owner.spont_belly_rear,
		"spont_front" = owner.spont_belly_front,
		"spont_left" = owner.spont_belly_left,
		"spont_right" = owner.spont_belly_right
	)

/datum/vore_look/proc/compile_aesthetic_messages(mob/owner)
	if(!aset_message_subtab)
		aset_message_subtab = SET_TASTE
	var/list/tab_data = list(
		"possible_messages" = list(SET_TASTE, SET_SMELL, SET_NUTRITION_EX, SET_WEIGHT_EX),
		"aest_subtab" = aset_message_subtab
		)
	switch(aset_message_subtab)
		if(SET_TASTE)
			tab_data["max_length"] = FLAVOR_MAX
			tab_data["active_message"] = owner.vore_taste
			tab_data["set_action"] = TASTE_FLAVOR
			tab_data["tooltip"] = "What your character tastes like. This text will be printed to the pred after 'X tastes of...' so just put something like 'strawberries and cream'"
		if(SET_SMELL)
			tab_data["max_length"] = FLAVOR_MAX
			tab_data["active_message"] = owner.vore_smell
			tab_data["set_action"] = SMELL_FLAVOR
			tab_data["tooltip"] = "What your character smells like. This text will be printed to the pred after 'X smells of...' so just put something like 'strawberries and cream'"
		if(SET_NUTRITION_EX)
			tab_data["max_length"] = BELLIES_EXAMINE_MAX
			tab_data["active_message"] = owner.nutrition_messages
			tab_data["set_action"] = "set_attribute"
			tab_data["sub_action"] = GENERAL_EXAMINE_NUTRI
			tab_data["tooltip"] = "Change the nutrition display messages on examine."
			tab_data["button_label"] = "Display Nutrition Examine"
			tab_data["button_action"] = "toggle_nutrition_ex"
			tab_data["button_data"] = owner.nutrition_message_visible
			tab_data["button_tooltip"] = "the nutition messages on examine." // those will automatically be preceeded by Enables / Disables!
		if(SET_WEIGHT_EX)
			tab_data["max_length"] = BELLIES_EXAMINE_MAX
			tab_data["active_message"] = owner.weight_messages
			tab_data["set_action"] = "set_attribute"
			tab_data["sub_action"] = GENERAL_EXAMINE_WEIGHT
			tab_data["tooltip"] = "Change the weight display messages on examine."
			tab_data["button_label"] = "Display Weight Examine"
			tab_data["button_action"] = "toggle_weight_ex"
			tab_data["button_data"] = owner.weight_message_visible
			tab_data["button_tooltip"] = "the weight messages on examine." // those will automatically be preceeded by Enables / Disables!
	return tab_data

#undef SET_TASTE
#undef SET_SMELL
#undef SET_NUTRITION_EX
#undef SET_WEIGHT_EX
