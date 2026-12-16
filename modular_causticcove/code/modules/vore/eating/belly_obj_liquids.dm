///////////////////// NUTRITION REAGENT PRODUCTION /////////////////

/obj/belly/proc/HandleBellyReagents()
	if(belly_data.show_liquids && belly_data.reagentbellymode && belly_data.reagent_mode_flags & DM_FLAG_REAGENTSNUTRI && reagents.total_volume < belly_data.custom_max_volume && !isnewplayer(owner))
		if(owner.nutrition >= belly_data.gen_cost && belly_data.gen_interval >= belly_data.gen_time)
			if(owner.nutrition_percent() >= belly_data.reagent_gen_cost_limit)
				GenerateBellyReagents()
			belly_data.gen_interval = 0
			return
		belly_data.gen_interval++

/obj/belly/proc/HandleBellyReagentEffects(var/list/touchable_atoms)
	if(LAZYLEN(contents))
		if(belly_data.show_liquids && belly_data.reagent_touches && reagents.total_volume >= 5)
			var/affecting_amt = reagents.total_volume / max(LAZYLEN(touchable_atoms), 1)
			if(affecting_amt > 5)
				affecting_amt = 5
			if(affecting_amt >= 1)
				for(var/mob/living/L in touchable_atoms)
					if(!L.apply_reagents || L.absorbed)
						continue
					if((L.digestable && belly_data.digest_mode == DM_DIGEST))
						if(!L.permit_healbelly && belly_data.is_beneficial) // Healing reagents turned off in preferences!
							continue
						if(reagents.total_volume)
							reagents.trans_to(L, affecting_amt, 1, FALSE)
					if(L.permit_healbelly && belly_data.digest_mode == DM_HEAL)
						if(belly_data.is_beneficial && reagents.total_volume)
							reagents.trans_to(L, affecting_amt, 1, FALSE)
				for(var/obj/item/I in touchable_atoms)
					if(is_type_in_list(I, GLOB.item_digestion_blacklist))
						continue
					if(reagents.total_volume)
						reagents.trans_to(I, affecting_amt, 1, FALSE)
		SEND_SIGNAL(src, COMSIG_BELLY_UPDATE_VORE_FX, reagents.total_volume) // Signals vore_fx() reagents updates.
		for(var/mob/living/L in contents)
			vore_fx(L, reagents.total_volume)
	if(owner.previewing_belly == src)
		vore_fx(owner, reagents.total_volume)

/obj/belly/proc/GenerateBellyReagents()
	owner.adjust_nutrition(-belly_data.gen_cost)
	for(var/reagent in belly_data.generated_reagents)
		reagents.add_reagent(reagent, belly_data.generated_reagents[reagent])
	if(LAZYLEN(belly_surrounding))
		SEND_SIGNAL(src, COMSIG_BELLY_UPDATE_VORE_FX, reagents.total_volume) // Signals vore_fx() reagents updates.

//////////////////////////// REAGENT_DIGEST ////////////////////////

/obj/belly/proc/GenerateBellyReagents_digesting()	//The rate isnt based on selected reagent, due to the fact that the price of the reagent is already paid by nutrient not gained.
	if(reagents.total_volume + (belly_data.digest_nutri_gain * belly_data.gen_amount) <= belly_data.custom_max_volume) //By default a reagent with an amount of 1 should result in pred getting 100 units from a full health prey
		for(var/reagent in belly_data.generated_reagents)
			reagents.add_reagent(reagent, belly_data.generated_reagents[reagent] * belly_data.digest_nutri_gain / belly_data.gen_cost)
	else
		owner_adjust_nutrition(belly_data.digest_nutri_gain * owner.get_digestion_efficiency_modifier())
	belly_data.digest_nutri_gain = 0

/obj/belly/proc/GenerateBellyReagents_digested()
	if(reagents.total_volume <= belly_data.custom_max_volume - 25 * belly_data.gen_amount)
		for(var/reagent in belly_data.generated_reagents)
			reagents.add_reagent(reagent, belly_data.generated_reagents[reagent] * 25)
	else
		for(var/reagent in belly_data.generated_reagents)
			reagents.add_reagent(reagent, belly_data.generated_reagents[reagent] / belly_data.gen_amount * (belly_data.custom_max_volume - reagents.total_volume))
	belly_data.digest_nutri_gain = 0

//////////////////////////// REAGENT_ABSORB ////////////////////////

/obj/belly/proc/GenerateBellyReagents_absorbing()
	if(reagents.total_volume <= belly_data.custom_max_volume - 1.5 * belly_data.gen_amount) //Going for 1.5 amount of reagent per cycle, can be adjusted in future if need adjustments
		for(var/reagent in belly_data.generated_reagents)
			reagents.add_reagent(reagent, belly_data.generated_reagents[reagent] * 1.5)
	else
		for(var/reagent in belly_data.generated_reagents)
			reagents.add_reagent(reagent, belly_data.generated_reagents[reagent] / belly_data.gen_amount * (belly_data.custom_max_volume - reagents.total_volume))

/obj/belly/proc/GenerateBellyReagents_absorbed()
	if(reagents.total_volume <= belly_data.custom_max_volume - 25 * belly_data.gen_amount) //Going for 25 amount of reagent for absorbing the prey, can be adjusted in future if need adjustments
		for(var/reagent in belly_data.generated_reagents)
			reagents.add_reagent(reagent, belly_data.generated_reagents[reagent] * 10)
	else
		for(var/reagent in belly_data.generated_reagents)
			reagents.add_reagent(reagent, belly_data.generated_reagents[reagent] / belly_data.gen_amount * (belly_data.custom_max_volume - reagents.total_volume))

//////////////////////////// REAGENT_DRAIN ///////////////////////// //Currently not needed, maybe later a specific proc for drain needs to be made - Jack



/////////////////////// FULLNESS MESSAGES //////////////////////

// Get the line that should show up in Examine message if the owner of this belly is examined.
// Returns a string which shoul be appended to the Examine output.
// Yes I know it doesnt look great with 5 almost identical procs in a row, I didnt have a better idea at the time - Jack
/obj/belly/proc/get_reagent_examine_msg1()
	if(!LAZYLEN(belly_data.fullness1_messages))
		return ""
	var/formatted_message
	var/raw_message = pick(belly_data.fullness1_messages)

	formatted_message = replacetext(raw_message,"%belly", get_belly_name())
	formatted_message = replacetext(formatted_message, "%pred", owner)

	return(span_red("[formatted_message]<BR>"))

/obj/belly/proc/get_reagent_examine_msg2()
	if(!LAZYLEN(belly_data.fullness2_messages))
		return ""
	var/formatted_message
	var/raw_message = pick(belly_data.fullness2_messages)

	formatted_message = replacetext(raw_message,"%belly", get_belly_name())
	formatted_message = replacetext(formatted_message, "%pred", owner)

	return(span_red("[formatted_message]<BR>"))

/obj/belly/proc/get_reagent_examine_msg3()
	if(!LAZYLEN(belly_data.fullness3_messages))
		return ""
	var/formatted_message
	var/raw_message = pick(belly_data.fullness3_messages)

	formatted_message = replacetext(raw_message,"%belly", get_belly_name())
	formatted_message = replacetext(formatted_message, "%pred", owner)

	return(span_red("[formatted_message]<BR>"))

/obj/belly/proc/get_reagent_examine_msg4()
	if(!LAZYLEN(belly_data.fullness4_messages))
		return ""
	var/formatted_message
	var/raw_message = pick(belly_data.fullness4_messages)

	formatted_message = replacetext(raw_message,"%belly", get_belly_name())
	formatted_message = replacetext(formatted_message, "%pred", owner)

	return(span_red("[formatted_message]<BR>"))

/obj/belly/proc/get_reagent_examine_msg5()
	if(!LAZYLEN(belly_data.fullness5_messages))
		return ""
	var/formatted_message
	var/raw_message = pick(belly_data.fullness5_messages)

	formatted_message = replacetext(raw_message,"%belly", get_belly_name())
	formatted_message = replacetext(formatted_message, "%pred", owner)

	return(span_red("[formatted_message]<BR>"))

/////////////////////////// Process Cycle Lite /////////////////////////// CHOMP PCL
/obj/belly/proc/quick_cycle() //For manual belly cycling without straining the bellies subsystem.
	HandleBellyReagents()	//reagent belly stuff.
	// VERY early exit
	if(!contents.len)
		return

	var/to_update = FALSE //Did anything update worthy happen?

/////////////////////////// Exit Early //////////////////////////// CHOMP PCL
	var/list/touchable_atoms = contents - items_preserved
	if(!length(touchable_atoms))
		return

	var/datum/digest_mode/DM = GLOB.digest_modes["[belly_data.digest_mode]"]
	if(!DM)
		log_runtime("Digest mode [belly_data.digest_mode] didn't exist in the digest_modes list!!")
		return FALSE
	if(DM.handle_atoms(src, touchable_atoms))
		updateVRPanels()
		return

	var/list/touchable_mobs = null

	var/list/hta_returns = handle_touchable_atoms(touchable_atoms)
	if(islist(hta_returns))
		if(hta_returns["touchable_mobs"])
			touchable_mobs = hta_returns["touchable_mobs"]
		if(hta_returns["to_update"])
			to_update = hta_returns["to_update"]

	if(!LAZYLEN(touchable_mobs))
		return

///////////////////// Time to actually process mobs ///////////////////// CHOMP PCL
	for(var/target in touchable_mobs)
		var/mob/living/L = target
		if(!istype(L))
			continue
		var/list/returns = DM.process_mob(src, target)
		if(istype(returns) && returns["to_update"])
			to_update = TRUE

	if(to_update)
		updateVRPanels()
/////////////////////////// CHOMP PCL END ///////////////////////////

/obj/belly/proc/update_internal_overlay()
	if(LAZYLEN(belly_surrounding))
		SEND_SIGNAL(src, COMSIG_BELLY_UPDATE_VORE_FX, TRUE) // Signals vore_fx() to listening atoms. Atoms must handle appropriate isliving() checks.
	for(var/A in belly_surrounding)
		if(isliving(A))
			vore_fx(A,1)
	if(owner.previewing_belly == src)
		if(isbelly(owner.loc))
			owner.previewing_belly = null
			return
		vore_fx(owner,1)
