/datum/vore_look/import_panel/proc/open_import_panel(mob/user)
	ui_interact(user)

/datum/vore_look/import_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "VorePanelImport", "Vore Import Panel")
		ui.open()

/datum/vore_look/import_panel/ui_act(action, list/params, datum/tgui/ui)
	if(..())
		return TRUE

	switch(action)
		//if("import_soulcatcher")
		//	import_soulcatcher(host, params["data"])
		if("import_bellies")
			import_belly(ui.user, params["data"])

/datum/vore_look/import_panel/proc/import_belly(mob/host, list/input_data)
	var/list/valid_names = list()
	var/list/valid_lists = list()
	var/list/updated = list()
	for(var/list/raw_list in input_data)
		if(length(valid_names) >= BELLIES_MAX)
			break
		if(!islist(raw_list))
			continue
		if(!istext(raw_list["name"]))
			continue
		if(length(raw_list["name"]) > BELLIES_NAME_MAX || length(raw_list["name"]) < BELLIES_NAME_MIN)
			continue
		if(raw_list["name"] in valid_names)
			continue
		for(var/obj/belly/B in host.vore_organs)
			if(lowertext(B.belly_data.name) == lowertext(raw_list["name"]))
				updated += raw_list["name"]
				break
		if(length(host.vore_organs)+length(valid_names)-length(updated) >= BELLIES_MAX)
			continue
		valid_names += raw_list["name"]
		valid_lists += list(raw_list)

	if(length(valid_names) == 0)
		tgui_alert_async(host, "The supplied VRDB file does not contain any valid bellies.", "Error!")
		return FALSE

	var/list/alert_msg = list()
	if(length(valid_names)-length(updated) > 0)
		alert_msg += "add [length(valid_names)-length(updated)] new bell[length(valid_names)-length(updated) == 1 ? "y" : "ies"]"
	if(length(updated) > 0)
		alert_msg += "update [length(updated)] existing bell[length(updated) == 1 ? "y" : "ies"]. Please make sure you have saved a copy of your existing bellies"

	var/confirm = tgui_alert(host, "WARNING: This will [jointext(alert_msg," and ")]. You can revert the import by using the Reload Prefs button under Preferences as long as you don't Save Prefs. Are you sure?","Import bellies?",list("Yes","Cancel"))
	if(confirm != "Yes") return FALSE

	for(var/list/belly_data in valid_lists)
		var/obj/belly/new_belly
		for(var/obj/belly/existing_belly in host.vore_organs)
			if(lowertext(existing_belly.belly_data.name) == lowertext(belly_data["name"]))
				new_belly = existing_belly
				break
		if(!new_belly && length(host.vore_organs) < BELLIES_MAX)
			new_belly = new(host)
			new_belly.set_name(html_encode(belly_data["name"]))
		if(!new_belly) continue

		if(istext(belly_data["display_name"]))
			new_belly.belly_data.display_name = html_encode(belly_data["display_name"])

		// Controls
		if(istext(belly_data["mode"]))
			var/new_mode = html_encode(belly_data["mode"])
			if(new_mode in new_belly.digest_modes)
				new_belly.belly_data.digest_mode = new_mode

		if(istext(belly_data["item_mode"]))
			var/new_item_mode = html_encode(belly_data["item_mode"])
			if(new_item_mode in new_belly.item_digest_modes)
				new_belly.belly_data.item_digest_mode = new_item_mode

		if(isnum(belly_data["message_mode"]))
			var/new_message_mode = belly_data["message_mode"]
			if(new_message_mode == 0)
				new_belly.belly_data.message_mode = FALSE
			if(new_message_mode == 1)
				new_belly.belly_data.message_mode = TRUE

		if(islist(belly_data["addons"]))
			new_belly.belly_data.mode_flags = 0
			new_belly.belly_data.slow_digestion = FALSE
			new_belly.belly_data.speedy_mob_processing = FALSE
			STOP_PROCESSING(SSbellies, new_belly)
			STOP_PROCESSING(SSobj, new_belly)
			START_PROCESSING(SSbellies, new_belly)
			for(var/addon in belly_data["addons"])
				new_belly.belly_data.mode_flags += new_belly.mode_flag_list[addon]
				switch(addon)
					if("Slow Body Digestion")
						new_belly.belly_data.slow_digestion = TRUE
					if("TURBO MODE")
						new_belly.belly_data.speedy_mob_processing = TRUE
						STOP_PROCESSING(SSbellies, new_belly)
						START_PROCESSING(SSobj, new_belly)

		// Descriptions
		if(istext(belly_data["desc"]))
			var/new_desc = html_encode(belly_data["desc"])
			if(new_desc)
				new_desc = readd_quotes(new_desc)
			if(length(new_desc) > 0 && length(new_desc) <= BELLIES_DESC_MAX)
				new_belly.belly_data.desc = new_desc

		if(istext(belly_data["absorbed_desc"]))
			var/new_absorbed_desc = html_encode(belly_data["absorbed_desc"])
			if(new_absorbed_desc)
				new_absorbed_desc = readd_quotes(new_absorbed_desc)
			if(length(new_absorbed_desc) > 0 && length(new_absorbed_desc) <= BELLIES_DESC_MAX)
				new_belly.belly_data.absorbed_desc = new_absorbed_desc

		if(istext(belly_data["vore_verb"]))
			var/new_vore_verb = html_encode(belly_data["vore_verb"])
			if(new_vore_verb)
				new_vore_verb = readd_quotes(new_vore_verb)
			if(length(new_vore_verb) >= BELLIES_NAME_MIN && length(new_vore_verb) <= BELLIES_NAME_MAX)
				new_belly.belly_data.vore_verb = new_vore_verb

		if(istext(belly_data["release_verb"]))
			var/new_release_verb = html_encode(belly_data["release_verb"])
			if(new_release_verb)
				new_release_verb = readd_quotes(new_release_verb)
			if(length(new_release_verb) >= BELLIES_NAME_MIN && length(new_release_verb) <= BELLIES_NAME_MAX)
				new_belly.belly_data.release_verb = new_release_verb

		if(islist(belly_data["digest_messages_prey"]))
			var/new_digest_messages_prey = sanitize(jointext(belly_data["digest_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_digest_messages_prey)
				new_belly.set_messages(new_digest_messages_prey,DIGEST_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["digest_messages_owner"]))
			var/new_digest_messages_owner = sanitize(jointext(belly_data["digest_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_digest_messages_owner)
				new_belly.set_messages(new_digest_messages_owner,DIGEST_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorb_messages_prey"]))
			var/new_absorb_messages_prey = sanitize(jointext(belly_data["absorb_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorb_messages_prey)
				new_belly.set_messages(new_absorb_messages_prey,ABSORB_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorb_messages_owner"]))
			var/new_absorb_messages_owner = sanitize(jointext(belly_data["absorb_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorb_messages_owner)
				new_belly.set_messages(new_absorb_messages_owner,ABSORB_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["unabsorb_messages_prey"]))
			var/new_unabsorb_messages_prey = sanitize(jointext(belly_data["unabsorb_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_unabsorb_messages_prey)
				new_belly.set_messages(new_unabsorb_messages_prey,UNABSORBS_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["unabsorb_messages_owner"]))
			var/new_unabsorb_messages_owner = sanitize(jointext(belly_data["unabsorb_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_unabsorb_messages_owner)
				new_belly.set_messages(new_unabsorb_messages_owner,UNABSORBS_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["struggle_messages_outside"]))
			var/new_struggle_messages_outside = sanitize(jointext(belly_data["struggle_messages_outside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_struggle_messages_outside)
				new_belly.set_messages(new_struggle_messages_outside,STRUGGLE_OUTSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["struggle_messages_inside"]))
			var/new_struggle_messages_inside = sanitize(jointext(belly_data["struggle_messages_inside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_struggle_messages_inside)
				new_belly.set_messages(new_struggle_messages_inside,STRUGGLE_INSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorbed_struggle_messages_outside"]))
			var/new_absorbed_struggle_messages_outside = sanitize(jointext(belly_data["absorbed_struggle_messages_outside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorbed_struggle_messages_outside)
				new_belly.set_messages(new_absorbed_struggle_messages_outside,ABSORBED_STRUGGLE_OUSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorbed_struggle_messages_inside"]))
			var/new_absorbed_struggle_messages_inside = sanitize(jointext(belly_data["absorbed_struggle_messages_inside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorbed_struggle_messages_inside)
				new_belly.set_messages(new_absorbed_struggle_messages_inside,ABSORBED_STRUGGLE_INSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_attempt_messages_prey"]))
			var/new_escape_attempt_messages_prey = sanitize(jointext(belly_data["escape_attempt_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_attempt_messages_prey)
				new_belly.set_messages(new_escape_attempt_messages_prey,ESCAPE_ATTEMPT_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_attempt_messages_owner"]))
			var/new_escape_attempt_messages_owner = sanitize(jointext(belly_data["escape_attempt_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_attempt_messages_owner)
				new_belly.set_messages(new_escape_attempt_messages_owner,ESCAPE_ATTEMPT_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_messages_prey"]))
			var/new_escape_messages_prey = sanitize(jointext(belly_data["escape_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_messages_prey)
				new_belly.set_messages(new_escape_messages_prey,ESCAPE_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_messages_owner"]))
			var/new_escape_messages_owner = sanitize(jointext(belly_data["escape_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_messages_owner)
				new_belly.set_messages(new_escape_messages_owner,ESCAPE_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_messages_outside"]))
			var/new_escape_messages_outside = sanitize(jointext(belly_data["escape_messages_outside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_messages_outside)
				new_belly.set_messages(new_escape_messages_outside,ESCAPE_OUTSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_item_messages_prey"]))
			var/new_escape_item_messages_prey = sanitize(jointext(belly_data["escape_item_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_item_messages_prey)
				new_belly.set_messages(new_escape_item_messages_prey,ESCAPE_ITEM_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_item_messages_owner"]))
			var/new_escape_item_messages_owner = sanitize(jointext(belly_data["escape_item_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_item_messages_owner)
				new_belly.set_messages(new_escape_item_messages_owner,ESCAPE_ITEM_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_item_messages_outside"]))
			var/new_escape_item_messages_outside = sanitize(jointext(belly_data["escape_item_messages_outside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_item_messages_outside)
				new_belly.set_messages(new_escape_item_messages_outside,ESCAPE_ITEM_OUTSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_fail_messages_prey"]))
			var/new_escape_fail_messages_prey = sanitize(jointext(belly_data["escape_fail_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_fail_messages_prey)
				new_belly.set_messages(new_escape_fail_messages_prey,ESCAPE_FAIL_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_fail_messages_owner"]))
			var/new_escape_fail_messages_owner = sanitize(jointext(belly_data["escape_fail_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_fail_messages_owner)
				new_belly.set_messages(new_escape_fail_messages_owner,ESCAPE_FAIL_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_attempt_absorbed_messages_prey"]))
			var/new_escape_attempt_absorbed_messages_prey = sanitize(jointext(belly_data["escape_attempt_absorbed_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_attempt_absorbed_messages_prey)
				new_belly.set_messages(new_escape_attempt_absorbed_messages_prey,ABSORBED_ESCAPE_ATTEMPT_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_attempt_absorbed_messages_owner"]))
			var/new_escape_attempt_absorbed_messages_owner = sanitize(jointext(belly_data["escape_attempt_absorbed_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_attempt_absorbed_messages_owner)
				new_belly.set_messages(new_escape_attempt_absorbed_messages_owner,ABSORBED_ESCAPE_ATTEMPT_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_absorbed_messages_prey"]))
			var/new_escape_absorbed_messages_prey = sanitize(jointext(belly_data["escape_absorbed_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_absorbed_messages_prey)
				new_belly.set_messages(new_escape_absorbed_messages_prey,ABSORBED_ESCAPE_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_absorbed_messages_owner"]))
			var/new_escape_absorbed_messages_owner = sanitize(jointext(belly_data["escape_absorbed_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_absorbed_messages_owner)
				new_belly.set_messages(new_escape_absorbed_messages_owner,ABSORBED_ESCAPE_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_absorbed_messages_outside"]))
			var/new_escape_absorbed_messages_outside = sanitize(jointext(belly_data["escape_absorbed_messages_outside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_absorbed_messages_outside)
				new_belly.set_messages(new_escape_absorbed_messages_outside,ABSORBED_ESCAPE_OUTSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_fail_absorbed_messages_prey"]))
			var/new_escape_fail_absorbed_messages_prey = sanitize(jointext(belly_data["escape_fail_absorbed_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_fail_absorbed_messages_prey)
				new_belly.set_messages(new_escape_fail_absorbed_messages_prey,ABSORBED_ESCAPE_FAIL_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_fail_absorbed_messages_owner"]))
			var/new_escape_fail_absorbed_messages_owner = sanitize(jointext(belly_data["escape_fail_absorbed_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_fail_absorbed_messages_owner)
				new_belly.set_messages(new_escape_fail_absorbed_messages_owner,ABSORBED_ESCAPE_FAIL_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["primary_transfer_messages_prey"]))
			var/new_primary_transfer_messages_prey = sanitize(jointext(belly_data["primary_transfer_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_primary_transfer_messages_prey)
				new_belly.set_messages(new_primary_transfer_messages_prey,PRIMARY_TRANSFER_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["primary_transfer_messages_owner"]))
			var/new_primary_transfer_messages_owner = sanitize(jointext(belly_data["primary_transfer_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_primary_transfer_messages_owner)
				new_belly.set_messages(new_primary_transfer_messages_owner,PRIMARY_TRANSFER_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["secondary_transfer_messages_prey"]))
			var/new_secondary_transfer_messages_prey = sanitize(jointext(belly_data["secondary_transfer_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_secondary_transfer_messages_prey)
				new_belly.set_messages(new_secondary_transfer_messages_prey,SECONDARY_TRANSFER_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["secondary_transfer_messages_owner"]))
			var/new_secondary_transfer_messages_owner = sanitize(jointext(belly_data["secondary_transfer_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_secondary_transfer_messages_owner)
				new_belly.set_messages(new_secondary_transfer_messages_owner,SECONDARY_TRANSFER_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["primary_autotransfer_messages_prey"]))
			var/new_primary_autotransfer_messages_prey = sanitize(jointext(belly_data["primary_autotransfer_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_primary_autotransfer_messages_prey)
				new_belly.set_messages(new_primary_autotransfer_messages_prey,PRIMARY_AUTO_TRANSFER_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["primary_autotransfer_messages_owner"]))
			var/new_primary_autotransfer_messages_owner = sanitize(jointext(belly_data["primary_autotransfer_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_primary_autotransfer_messages_owner)
				new_belly.set_messages(new_primary_autotransfer_messages_owner,PRIMARY_AUTO_TRANSFER_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["secondary_autotransfer_messages_prey"]))
			var/new_secondary_autotransfer_messages_prey = sanitize(jointext(belly_data["secondary_autotransfer_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_secondary_autotransfer_messages_prey)
				new_belly.set_messages(new_secondary_autotransfer_messages_prey,SECONDARY_AUTO_TRANSFER_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["secondary_autotransfer_messages_owner"]))
			var/new_secondary_autotransfer_messages_owner = sanitize(jointext(belly_data["secondary_autotransfer_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_secondary_autotransfer_messages_owner)
				new_belly.set_messages(new_secondary_autotransfer_messages_owner,SECONDARY_AUTO_TRANSFER_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["digest_chance_messages_prey"]))
			var/new_digest_chance_messages_prey = sanitize(jointext(belly_data["digest_chance_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_digest_chance_messages_prey)
				new_belly.set_messages(new_digest_chance_messages_prey,DIGEST_CHANCE_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["digest_chance_messages_owner"]))
			var/new_digest_chance_messages_owner = sanitize(jointext(belly_data["digest_chance_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_digest_chance_messages_owner)
				new_belly.set_messages(new_digest_chance_messages_owner,DIGEST_CHANCE_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorb_chance_messages_prey"]))
			var/new_absorb_chance_messages_prey = sanitize(jointext(belly_data["absorb_chance_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorb_chance_messages_prey)
				new_belly.set_messages(new_absorb_chance_messages_prey,ABSORB_CHANCE_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorb_chance_messages_owner"]))
			var/new_absorb_chance_messages_owner = sanitize(jointext(belly_data["absorb_chance_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorb_chance_messages_owner)
				new_belly.set_messages(new_absorb_chance_messages_owner,ABSORB_CHANCE_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["examine_messages"]))
			var/new_examine_messages = sanitize(jointext(belly_data["examine_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_examine_messages)
				new_belly.set_messages(new_examine_messages,EXAMINES, limit = BELLIES_EXAMINE_MAX)

		if(islist(belly_data["examine_messages_absorbed"]))
			var/new_examine_messages_absorbed = sanitize(jointext(belly_data["examine_messages_absorbed"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_examine_messages_absorbed)
				new_belly.set_messages(new_examine_messages_absorbed,EXAMINES_ABSORBED, limit = BELLIES_EXAMINE_MAX)

		if(islist(belly_data["emotes_digest"]))
			var/new_emotes_digest = sanitize(jointext(belly_data["emotes_digest"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_digest)
				new_belly.set_messages(new_emotes_digest,BELLY_MODE_DIGEST, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["trash_eater_in"]))
			var/new_trash_eater_in = sanitize(jointext(belly_data["trash_eater_in"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_trash_eater_in)
				new_belly.set_messages(new_trash_eater_in ,BELLY_TRASH_EATER_IN, limit = BELLIES_EXAMINE_MAX)

		if(islist(belly_data["trash_eater_out"]))
			var/new_trash_eater_out = sanitize(jointext(belly_data["trash_eater_out"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_trash_eater_out)
				new_belly.set_messages(new_trash_eater_out,BELLY_TRASH_EATER_OUT, limit = BELLIES_EXAMINE_MAX)

		if(islist(belly_data["emotes_hold"]))
			var/new_emotes_hold = sanitize(jointext(belly_data["emotes_hold"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_hold)
				new_belly.set_messages(new_emotes_hold,BELLY_MODE_HOLD, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_holdabsorbed"]))
			var/new_emotes_holdabsorbed = sanitize(jointext(belly_data["emotes_holdabsorbed"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_holdabsorbed)
				new_belly.set_messages(new_emotes_holdabsorbed,BELLY_MODE_HOLD_ABSORB, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_absorb"]))
			var/new_emotes_absorb = sanitize(jointext(belly_data["emotes_absorb"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_absorb)
				new_belly.set_messages(new_emotes_absorb,BELLY_MODE_ABSORB, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_heal"]))
			var/new_emotes_heal = sanitize(jointext(belly_data["emotes_heal"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_heal)
				new_belly.set_messages(new_emotes_heal,BELLY_MODE_HEAL, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_drain"]))
			var/new_emotes_drain = sanitize(jointext(belly_data["emotes_drain"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_drain)
				new_belly.set_messages(new_emotes_drain,BELLY_MODE_DRAIN, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_steal"]))
			var/new_emotes_steal = sanitize(jointext(belly_data["emotes_steal"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_steal)
				new_belly.set_messages(new_emotes_steal,BELLY_MODE_STEAL, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_egg"]))
			var/new_emotes_egg = sanitize(jointext(belly_data["emotes_egg"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_egg)
				new_belly.set_messages(new_emotes_egg,BELLY_MODE_EGG, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_shrink"]))
			var/new_emotes_shrink = sanitize(jointext(belly_data["emotes_shrink"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_shrink)
				new_belly.set_messages(new_emotes_shrink,BELLY_MODE_SHRINK, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_grow"]))
			var/new_emotes_grow = sanitize(jointext(belly_data["emotes_grow"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_grow)
				new_belly.set_messages(new_emotes_grow,BELLY_MODE_GROW, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_unabsorb"]))
			var/new_emotes_unabsorb = sanitize(jointext(belly_data["emotes_unabsorb"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_unabsorb)
				new_belly.set_messages(new_emotes_unabsorb,BELLY_MODE_UNABSORB, limit = BELLIES_IDLE_MAX)

		if(isnum(belly_data["displayed_message_flags"]))
			new_belly.belly_data.displayed_message_flags = NONE
			new_belly.toggle_displayed_message_flags(belly_data["displayed_message_flags"])

		// Options
		if(isnum(belly_data["can_taste"]))
			var/new_can_taste = belly_data["can_taste"]
			if(new_can_taste == 0)
				new_belly.belly_data.can_taste = FALSE
			if(new_can_taste == 1)
				new_belly.belly_data.can_taste = TRUE

		if(isnum(belly_data["is_feedable"]))
			var/new_is_feedable = belly_data["is_feedable"]
			if(new_is_feedable == 0)
				new_belly.belly_data.is_feedable = FALSE
			if(new_is_feedable == 1)
				new_belly.belly_data.is_feedable = TRUE

		if(isnum(belly_data["contaminates"]))
			var/new_contaminates = belly_data["contaminates"]
			if(new_contaminates == 0)
				new_belly.belly_data.contaminates = FALSE
			if(new_contaminates == 1)
				new_belly.belly_data.contaminates = TRUE

		if(istext(belly_data["contamination_flavor"]))
			var/new_contamination_flavor = sanitize(belly_data["contamination_flavor"],MAX_MESSAGE_LEN,0,0,0)
			if(new_contamination_flavor)
				if(new_contamination_flavor in GLOB.contamination_flavors)
					new_belly.belly_data.contamination_flavor = new_contamination_flavor

		if(istext(belly_data["contamination_color"]))
			var/new_contamination_color = sanitize(belly_data["contamination_color"],MAX_MESSAGE_LEN,0,0,0)
			if(new_contamination_color)
				if(new_contamination_color in GLOB.contamination_colors)
					new_belly.belly_data.contamination_color = new_contamination_color

		if(isnum(belly_data["nutrition_percent"]))
			var/new_nutrition_percent = belly_data["nutrition_percent"]
			new_belly.belly_data.nutrition_percent = CLAMP(new_nutrition_percent,0.01,100)

		if(isnum(belly_data["bulge_size"]))
			var/new_bulge_size = belly_data["bulge_size"]
			if(new_bulge_size == 0)
				new_belly.belly_data.bulge_size = 0
			else
				new_belly.belly_data.bulge_size = CLAMP(new_bulge_size,0.25,2)

		if(isnum(belly_data["display_absorbed_examine"]))
			var/new_display_absorbed_examine = belly_data["display_absorbed_examine"]
			if(new_display_absorbed_examine == 0)
				new_belly.belly_data.display_absorbed_examine = FALSE
			if(new_display_absorbed_examine == 1)
				new_belly.belly_data.display_absorbed_examine = TRUE

		if(isnum(belly_data["save_digest_mode"]))
			var/new_save_digest_mode = belly_data["save_digest_mode"]
			if(new_save_digest_mode == 0)
				new_belly.belly_data.save_digest_mode = FALSE
			if(new_save_digest_mode == 1)
				new_belly.belly_data.save_digest_mode = TRUE

		if(isnum(belly_data["emote_active"]))
			var/new_emote_active = belly_data["emote_active"]
			if(new_emote_active == 0)
				new_belly.belly_data.emote_active = FALSE
			if(new_emote_active == 1)
				new_belly.belly_data.emote_active = TRUE

		if(isnum(belly_data["emote_time"]))
			var/new_emote_time = belly_data["emote_time"]
			new_belly.belly_data.emote_time = CLAMP(new_emote_time, 60, 600)

		new_belly.set_zero_digestion_damage() // Needed for importing a belly to overwrite an existing belly; otherwise pre-existing values throw off the unused digestion damage.

		if(isnum(belly_data["digest_brute"]))
			var/new_digest_brute = belly_data["digest_brute"]
			new_belly.belly_data.digest_brute = CLAMP(new_digest_brute, 0, new_belly.get_unused_digestion_damage())

		if(isnum(belly_data["digest_burn"]))
			var/new_digest_burn = belly_data["digest_burn"]
			new_belly.belly_data.digest_burn = CLAMP(new_digest_burn, 0, new_belly.get_unused_digestion_damage())

		if(isnum(belly_data["digest_oxy"]))
			var/new_digest_oxy = belly_data["digest_oxy"]
			new_belly.belly_data.digest_oxy = CLAMP(new_digest_oxy, 0, new_belly.get_unused_digestion_damage())

		if(isnum(belly_data["digest_tox"]))
			var/new_digest_tox = belly_data["digest_tox"]
			new_belly.belly_data.digest_tox = CLAMP(new_digest_tox, 0, new_belly.get_unused_digestion_damage())

		if(isnum(belly_data["digest_clone"]))
			var/new_digest_clone = belly_data["digest_clone"]
			new_belly.belly_data.digest_clone = CLAMP(new_digest_clone, 0, new_belly.get_unused_digestion_damage())

		if(isnum(belly_data["bellytemperature"]))
			var/new_bellytemperature = belly_data["bellytemperature"]
			new_belly.belly_data.bellytemperature = CLAMP(new_bellytemperature, T0C, 473.15)

		if(isnum(belly_data["shrink_grow_size"]))
			var/new_shrink_grow_size = belly_data["shrink_grow_size"]
			new_belly.belly_data.shrink_grow_size = CLAMP(new_shrink_grow_size, 0.25, 2)

		if(isnum(belly_data["vorespawn_blacklist"]))
			var/new_vorespawn_blacklist = belly_data["vorespawn_blacklist"]
			if(new_vorespawn_blacklist == 0)
				new_belly.belly_data.vorespawn_blacklist = FALSE
			if(new_vorespawn_blacklist == 1)
				new_belly.belly_data.vorespawn_blacklist = TRUE

		if(islist(belly_data["vorespawn_whitelist"]))
			var/new_vorespawn_whitelist = splittext(sanitize(lowertext(jointext(belly_data["vorespawn_whitelist"],"\n")),MAX_MESSAGE_LEN,0,0,0),"\n")
			new_belly.belly_data.vorespawn_whitelist = new_vorespawn_whitelist

		if(isnum(belly_data["vorespawn_absorbed"]))
			var/new_vorespawn_absorbed = 0
			var/updated_vorespawn_absorbed = belly_data["vorespawn_absorbed"]
			if(updated_vorespawn_absorbed & VS_FLAG_ABSORB_YES)
				new_vorespawn_absorbed |= VS_FLAG_ABSORB_YES
			if(updated_vorespawn_absorbed & VS_FLAG_ABSORB_PREY)
				new_vorespawn_absorbed |= VS_FLAG_ABSORB_YES
				new_vorespawn_absorbed |= VS_FLAG_ABSORB_PREY
			new_belly.belly_data.vorespawn_absorbed = new_vorespawn_absorbed

		if(istext(belly_data["egg_type"]))
			var/new_egg_type = sanitize(belly_data["egg_type"],MAX_MESSAGE_LEN,0,0,0)
			if(new_egg_type)
				if(new_egg_type in GLOB.global_vore_egg_types)
					new_belly.belly_data.egg_type = new_egg_type

		if(istext(belly_data["egg_name"]))
			var/new_egg_name = html_encode(belly_data["egg_name"])
			if(new_egg_name)
				new_egg_name = readd_quotes(new_egg_name)
			if(length(new_egg_name) >= BELLIES_NAME_MIN && length(new_egg_name) <= BELLIES_NAME_MAX)
				new_belly.belly_data.egg_name = new_egg_name

		if(istext(belly_data["egg_size"]))
			var/new_egg_size = belly_data["egg_size"]
			if(new_egg_size == 0)
				new_belly.belly_data.egg_size = 0
			else
				new_belly.belly_data.egg_size = CLAMP(new_egg_size,0.25,2)

		if(isnum(belly_data["recycling"]))
			var/new_recycling = belly_data["recycling"]
			if(new_recycling == 0)
				new_belly.belly_data.recycling = FALSE
			if(new_recycling == 1)
				new_belly.belly_data.recycling = TRUE

		if(isnum(belly_data["temperature_damage"]))
			var/new_temp_damage = belly_data["temperature_damage"]
			if(new_temp_damage == 0)
				new_belly.belly_data.temperature_damage = FALSE
			if(new_temp_damage == 1)
				new_belly.belly_data.temperature_damage = TRUE

		if(isnum(belly_data["storing_nutrition"]))
			var/new_storing_nutrition = belly_data["storing_nutrition"]
			if(new_storing_nutrition == 0)
				new_belly.belly_data.storing_nutrition = FALSE
			if(new_storing_nutrition == 1)
				new_belly.belly_data.storing_nutrition = TRUE

		if(isnum(belly_data["entrance_logs"]))
			var/new_entrance_logs = belly_data["entrance_logs"]
			if(new_entrance_logs == 0)
				new_belly.belly_data.entrance_logs = FALSE
			if(new_entrance_logs == 1)
				new_belly.belly_data.entrance_logs = TRUE

		if(isnum(belly_data["item_digest_logs"]))
			var/new_item_digest_logs = belly_data["item_digest_logs"]
			if(new_item_digest_logs == 0)
				new_belly.belly_data.item_digest_logs = FALSE
			if(new_item_digest_logs == 1)
				new_belly.belly_data.item_digest_logs = TRUE

		//OV edit
		if(isnum(belly_data["hidden_by_armor"]))
			var/new_hidden_by_armor = belly_data["hidden_by_armor"]
			if(new_hidden_by_armor == 0)
				new_belly.belly_data.hidden_by_armor = FALSE
			if(new_hidden_by_armor == 1)
				new_belly.belly_data.hidden_by_armor = TRUE
		//OV edit end

		if(istext(belly_data["selective_preference"]))
			var/new_selective_preference = belly_data["selective_preference"]
			if(new_selective_preference == "Digest")
				new_belly.belly_data.selective_preference = DM_DIGEST
			if(new_selective_preference == "Absorb")
				new_belly.belly_data.selective_preference = DM_ABSORB

		if(isnum(belly_data["private_struggle"]))
			var/new_private_struggle = belly_data["private_struggle"]
			if(new_private_struggle == 0)
				new_belly.belly_data.private_struggle = FALSE
			if(new_private_struggle == 1)
				new_belly.belly_data.private_struggle = TRUE

		if(isnum(belly_data["absorbedrename_enabled"]))
			var/new_absorbedrename_enabled = belly_data["absorbedrename_enabled"]
			if(new_absorbedrename_enabled == 0)
				new_belly.belly_data.absorbedrename_enabled = FALSE
			if(new_absorbedrename_enabled == 1)
				new_belly.belly_data.absorbedrename_enabled = TRUE

		if(istext(belly_data["absorbedrename_name"]))
			var/new_absorbedrename_name = sanitize(belly_data["absorbedrename_name"],MAX_MESSAGE_LEN,0,0,0)
			if(new_absorbedrename_name)
				new_belly.belly_data.absorbedrename_name = new_absorbedrename_name

		if(istext(belly_data["eating_privacy_local"]))
			var/new_eating_privacy_local = html_encode(belly_data["eating_privacy_local"])
			if(new_eating_privacy_local && (new_eating_privacy_local in list("default","subtle","loud")))
				new_belly.belly_data.eating_privacy_local = new_eating_privacy_local

		// Sounds
		if(isnum(belly_data["is_wet"]))
			var/new_is_wet = belly_data["is_wet"]
			if(new_is_wet == 0)
				new_belly.belly_data.is_wet = FALSE
			if(new_is_wet == 1)
				new_belly.belly_data.is_wet = TRUE

		if(isnum(belly_data["wet_loop"]))
			var/new_wet_loop = belly_data["wet_loop"]
			if(new_wet_loop == 0)
				new_belly.belly_data.wet_loop = FALSE
			if(new_wet_loop == 1)
				new_belly.belly_data.wet_loop = TRUE

		if(isnum(belly_data["fancy_vore"]))
			var/new_fancy_vore = belly_data["fancy_vore"]
			if(new_fancy_vore == 0)
				new_belly.belly_data.fancy_vore = FALSE
			if(new_fancy_vore == 1)
				new_belly.belly_data.fancy_vore = TRUE

		if(new_belly.belly_data.fancy_vore)
			if(!(new_belly.belly_data.vore_sound in GLOB.fancy_vore_sounds))
				new_belly.belly_data.vore_sound = "Gulp"
			if(!(new_belly.belly_data.release_sound in GLOB.fancy_vore_sounds))
				new_belly.belly_data.release_sound = "Splatter"
		else
			if(!(new_belly.belly_data.vore_sound in GLOB.classic_vore_sounds))
				new_belly.belly_data.vore_sound = "Gulp"
			if(!(new_belly.belly_data.release_sound in GLOB.classic_vore_sounds))
				new_belly.belly_data.release_sound = "Splatter"

		if(istext(belly_data["vore_sound"]))
			var/new_vore_sound = sanitize(belly_data["vore_sound"],MAX_MESSAGE_LEN,0,0,0)
			if(new_vore_sound)
				if (new_belly.belly_data.fancy_vore && (new_vore_sound in GLOB.fancy_vore_sounds))
					new_belly.belly_data.vore_sound = new_vore_sound
				if (!new_belly.belly_data.fancy_vore && (new_vore_sound in GLOB.classic_vore_sounds))
					new_belly.belly_data.vore_sound = new_vore_sound

		if(istext(belly_data["release_sound"]))
			var/new_release_sound = sanitize(belly_data["release_sound"],MAX_MESSAGE_LEN,0,0,0)
			if(new_release_sound)
				if (new_belly.belly_data.fancy_vore && (new_release_sound in GLOB.fancy_release_sounds))
					new_belly.belly_data.release_sound = new_release_sound
				if (!new_belly.belly_data.fancy_vore && (new_release_sound in GLOB.classic_release_sounds))
					new_belly.belly_data.release_sound = new_release_sound

		if(isnum(belly_data["sound_volume"]))
			var/new_sound_volume = belly_data["sound_volume"]
			new_belly.belly_data.sound_volume = sanitize_integer(new_sound_volume, 0, 100, initial(new_belly.belly_data.sound_volume))

		if(isnum(belly_data["noise_freq"]))
			var/new_noise_freq = belly_data["noise_freq"]
			new_belly.belly_data.noise_freq = sanitize_integer(new_noise_freq, MIN_VOICE_FREQ, MAX_VOICE_FREQ, initial(new_belly.belly_data.noise_freq))

		// Visuals
		if(istext(belly_data["belly_fullscreen_color"]))
			var/new_belly_fullscreen_color = sanitize_hexcolor(belly_data["belly_fullscreen_color"],default = new_belly.belly_data.belly_fullscreen_color)
			new_belly.belly_data.belly_fullscreen_color = new_belly_fullscreen_color

		if(istext(belly_data["belly_fullscreen_color2"]))
			var/new_belly_fullscreen_color2 = sanitize_hexcolor(belly_data["belly_fullscreen_color2"],default = new_belly.belly_data.belly_fullscreen_color2)
			new_belly.belly_data.belly_fullscreen_color2 = new_belly_fullscreen_color2
		else if(istext(belly_data["belly_fullscreen_color_secondary"])) // Inter server support between virgo and chomp!
			var/new_belly_fullscreen_color2 = sanitize_hexcolor(belly_data["belly_fullscreen_color_secondary"],default = new_belly.belly_data.belly_fullscreen_color2)
			new_belly.belly_data.belly_fullscreen_color2 = new_belly_fullscreen_color2

		if(istext(belly_data["belly_fullscreen_color3"]))
			var/new_belly_fullscreen_color3 = sanitize_hexcolor(belly_data["belly_fullscreen_color3"],default = new_belly.belly_data.belly_fullscreen_color3)
			new_belly.belly_data.belly_fullscreen_color3 = new_belly_fullscreen_color3
		else if(istext(belly_data["belly_fullscreen_color_trinary"])) // Inter server support between virgo and chomp!
			var/new_belly_fullscreen_color3 = sanitize_hexcolor(belly_data["belly_fullscreen_color_trinary"],default = new_belly.belly_data.belly_fullscreen_color3)
			new_belly.belly_data.belly_fullscreen_color3 = new_belly_fullscreen_color3

		if(istext(belly_data["belly_fullscreen_color4"]))
			var/new_belly_fullscreen_color4 = sanitize_hexcolor(belly_data["belly_fullscreen_color4"],default = new_belly.belly_data.belly_fullscreen_color4)
			new_belly.belly_data.belly_fullscreen_color4 = new_belly_fullscreen_color4

		if(istext(belly_data["belly_fullscreen_alpha"]))
			var/new_belly_fullscreen_alpha = sanitize_integer(belly_data["belly_fullscreen_alpha"],0,255,initial(new_belly.belly_data.belly_fullscreen_alpha))
			new_belly.belly_data.belly_fullscreen_alpha = new_belly_fullscreen_alpha

		if(isnum(belly_data["colorization_enabled"]))
			var/new_colorization_enabled = belly_data["colorization_enabled"]
			if(new_colorization_enabled == 0)
				new_belly.belly_data.colorization_enabled = FALSE
			if(new_colorization_enabled == 1)
				new_belly.belly_data.colorization_enabled = TRUE

		if(isnum(belly_data["disable_hud"]))
			var/new_disable_hud = belly_data["disable_hud"]
			if(new_disable_hud == 0)
				new_belly.belly_data.disable_hud = FALSE
			if(new_disable_hud == 1)
				new_belly.belly_data.disable_hud = TRUE

		var/possible_fullscreens = cached_icon_states('modular_causticcove/icons/mob/vore_fullscreens/screen_full_vore_list.dmi')
		if(!new_belly.belly_data.colorization_enabled)
			possible_fullscreens = cached_icon_states('modular_causticcove/icons/mob/vore_fullscreens/screen_full_vore.dmi')
		if(!(new_belly.belly_data.belly_fullscreen in possible_fullscreens))
			new_belly.belly_data.belly_fullscreen = ""

		if(istext(belly_data["belly_fullscreen"]))
			var/new_belly_fullscreen = sanitize(belly_data["belly_fullscreen"],MAX_MESSAGE_LEN,0,0,0)
			if(new_belly_fullscreen)
				if(new_belly_fullscreen in possible_fullscreens)
					new_belly.belly_data.belly_fullscreen = new_belly_fullscreen

		// Interactions
		if(isnum(belly_data["escapable"]))
			var/new_escapable = belly_data["escapable"]
			if(new_escapable == 0)
				new_belly.belly_data.escapable = B_ESCAPABLE_NONE
			if(new_escapable == 1)
				new_belly.belly_data.escapable = B_ESCAPABLE_DEFAULT
			if(new_escapable == 2)
				new_belly.belly_data.escapable = B_ESCAPABLE_INTENT

		if(isnum(belly_data["escapechance"]))
			var/new_escapechance = belly_data["escapechance"]
			new_belly.belly_data.escapechance = sanitize_integer(new_escapechance, 0, 100, initial(new_belly.belly_data.escapechance))

		if(isnum(belly_data["escapechance_absorbed"]))
			var/new_escapechance_absorbed = belly_data["escapechance_absorbed"]
			new_belly.belly_data.escapechance_absorbed = sanitize_integer(new_escapechance_absorbed, 0, 100, initial(new_belly.belly_data.escapechance_absorbed))


		if(isnum(belly_data["escapetime"]))
			var/new_escapetime = belly_data["escapetime"]
			new_belly.belly_data.escapetime = sanitize_integer(new_escapetime*10, 10, 600, initial(new_belly.belly_data.escapetime))

		if(isnum(belly_data["transferchance"]))
			var/new_transferchance = belly_data["transferchance"]
			new_belly.belly_data.transferchance = sanitize_integer(new_transferchance, 0, 100, initial(new_belly.belly_data.transferchance))

		if(istext(belly_data["transferlocation"]))
			var/new_transferlocation = sanitize(belly_data["transferlocation"],MAX_MESSAGE_LEN,0,0,0)
			if(new_transferlocation)
				for(var/obj/belly/existing_belly in host.vore_organs)
					if(existing_belly.belly_data.name == new_transferlocation)
						new_belly.belly_data.transferlocation = new_transferlocation
						break
				if(new_transferlocation in valid_names)
					new_belly.belly_data.transferlocation = new_transferlocation
				if(new_transferlocation == new_belly.belly_data.name)
					new_belly.belly_data.transferlocation = null

		if(isnum(belly_data["transferchance_secondary"]))
			var/new_transferchance_secondary = belly_data["transferchance_secondary"]
			new_belly.belly_data.transferchance_secondary = sanitize_integer(new_transferchance_secondary, 0, 100, initial(new_belly.belly_data.transferchance_secondary))

		if(istext(belly_data["transferlocation_secondary"]))
			var/new_transferlocation_secondary = sanitize(belly_data["transferlocation_secondary"],MAX_MESSAGE_LEN,0,0,0)
			if(new_transferlocation_secondary)
				for(var/obj/belly/existing_belly in host.vore_organs)
					if(existing_belly.belly_data.name == new_transferlocation_secondary)
						new_belly.belly_data.transferlocation_secondary = new_transferlocation_secondary
						break
				if(new_transferlocation_secondary in valid_names)
					new_belly.belly_data.transferlocation_secondary = new_transferlocation_secondary
				if(new_transferlocation_secondary == new_belly.belly_data.name)
					new_belly.belly_data.transferlocation_secondary = null

		if(islist(belly_data["autotransfer_whitelist"]))
			new_belly.belly_data.autotransfer_whitelist = 0
			for(var/at_flag in belly_data["autotransfer_whitelist"])
				new_belly.belly_data.autotransfer_whitelist += new_belly.autotransfer_flags_list[at_flag]

		if(islist(belly_data["autotransfer_blacklist"]))
			new_belly.belly_data.autotransfer_blacklist = 0
			for(var/at_flag in belly_data["autotransfer_blacklist"])
				new_belly.belly_data.autotransfer_blacklist += new_belly.autotransfer_flags_list[at_flag]

		if(islist(belly_data["autotransfer_secondary_whitelist"]))
			new_belly.belly_data.autotransfer_secondary_whitelist = 0
			for(var/at_flag in belly_data["autotransfer_secondary_whitelist"])
				new_belly.belly_data.autotransfer_secondary_whitelist += new_belly.autotransfer_flags_list[at_flag]

		if(islist(belly_data["autotransfer_secondary_blacklist"]))
			new_belly.belly_data.autotransfer_secondary_blacklist = 0
			for(var/at_flag in belly_data["autotransfer_secondary_blacklist"])
				new_belly.belly_data.autotransfer_secondary_blacklist += new_belly.autotransfer_flags_list[at_flag]

		if(isnum(belly_data["absorbchance"]))
			var/new_absorbchance = belly_data["absorbchance"]
			new_belly.belly_data.absorbchance = sanitize_integer(new_absorbchance, 0, 100, initial(new_belly.belly_data.absorbchance))

		if(isnum(belly_data["digestchance"]))
			var/new_digestchance = belly_data["digestchance"]
			new_belly.belly_data.digestchance = sanitize_integer(new_digestchance, 0, 100, initial(new_belly.belly_data.digestchance))

		if(isnum(belly_data["autotransfer_enabled"]))
			var/new_autotransfer_enabled = belly_data["autotransfer_enabled"]
			if(new_autotransfer_enabled == 0)
				new_belly.belly_data.autotransfer_enabled = FALSE
			if(new_autotransfer_enabled == 1)
				new_belly.belly_data.autotransfer_enabled = TRUE

		if(isnum(belly_data["autotransferwait"]))
			var/new_autotransferwait = belly_data["autotransferwait"]
			new_belly.belly_data.autotransferwait = sanitize_integer(new_autotransferwait*10, 10, 18000, initial(new_belly.belly_data.autotransferwait))

		if(isnum(belly_data["autotransferchance"]))
			var/new_autotransferchance = belly_data["autotransferchance"]
			new_belly.belly_data.autotransferchance = sanitize_integer(new_autotransferchance, 0, 100, initial(new_belly.belly_data.autotransferchance))

		if(istext(belly_data["autotransferlocation"]))
			var/new_autotransferlocation = sanitize(belly_data["autotransferlocation"],MAX_MESSAGE_LEN,0,0,0)
			if(new_autotransferlocation)
				for(var/obj/belly/existing_belly in host.vore_organs)
					if(existing_belly.belly_data.name == new_autotransferlocation)
						new_belly.belly_data.autotransferlocation = new_autotransferlocation
						break
				if(new_autotransferlocation in valid_names)
					new_belly.belly_data.autotransferlocation = new_autotransferlocation
				if(new_autotransferlocation == new_belly.belly_data.name)
					new_belly.belly_data.autotransferlocation = null

		if(islist(belly_data["autotransferextralocation"]))
			var/new_autotransferextralocation = belly_data["autotransferextralocation"]
			if(new_autotransferextralocation)
				new_belly.belly_data.autotransferextralocation = list()
				for(var/extra_belly in new_autotransferextralocation)
					if(extra_belly in valid_names)
						new_belly.belly_data.autotransferextralocation += extra_belly

		if(isnum(belly_data["autotransferchance_secondary"]))
			var/new_autotransferchance_secondary = belly_data["autotransferchance_secondary"]
			new_belly.belly_data.autotransferchance_secondary = sanitize_integer(new_autotransferchance_secondary, 0, 100, initial(new_belly.belly_data.autotransferchance_secondary))

		if(istext(belly_data["autotransferlocation_secondary"]))
			var/new_autotransferlocation_secondary = sanitize(belly_data["autotransferlocation_secondary"],MAX_MESSAGE_LEN,0,0,0)
			if(new_autotransferlocation_secondary)
				for(var/obj/belly/existing_belly in host.vore_organs)
					if(existing_belly.belly_data.name == new_autotransferlocation_secondary)
						new_belly.belly_data.autotransferlocation_secondary = new_autotransferlocation_secondary
						break
				if(new_autotransferlocation_secondary in valid_names)
					new_belly.belly_data.autotransferlocation_secondary = new_autotransferlocation_secondary
				if(new_autotransferlocation_secondary == new_belly.belly_data.name)
					new_belly.belly_data.autotransferlocation_secondary = null

		if(islist(belly_data["autotransferextralocation_secondary"]))
			var/new_autotransferextralocation_secondary = belly_data["autotransferextralocation_secondary"]
			if(new_autotransferextralocation_secondary)
				new_belly.belly_data.autotransferextralocation_secondary = list()
				for(var/extra_belly in new_autotransferextralocation_secondary)
					if(extra_belly in valid_names)
						new_belly.belly_data.autotransferextralocation_secondary += extra_belly


		if(isnum(belly_data["autotransfer_min_amount"]))
			var/new_autotransfer_min_amount = belly_data["autotransfer_min_amount"]
			new_belly.belly_data.autotransfer_min_amount = sanitize_integer(new_autotransfer_min_amount, 0, 100, initial(new_belly.belly_data.autotransfer_min_amount))

		if(isnum(belly_data["autotransfer_max_amount"]))
			var/new_autotransfer_max_amount = belly_data["autotransfer_max_amount"]
			new_belly.belly_data.autotransfer_max_amount = sanitize_integer(new_autotransfer_max_amount, 0, 100, initial(new_belly.belly_data.autotransfer_max_amount))

		if(isnum(belly_data["belchchance"]))
			var/new_belchchance = belly_data["belchchance"]
			new_belly.belly_data.belchchance = sanitize_integer(new_belchchance, 0, 100, initial(new_belly.belly_data.belchchance))

		// Liquid Options
		if(isnum(belly_data["show_liquids"]))
			var/new_show_liquids = belly_data["show_liquids"]
			if(new_show_liquids == 0)
				new_belly.belly_data.show_liquids = FALSE
			if(new_show_liquids == 1)
				new_belly.belly_data.show_liquids = TRUE

		if(isnum(belly_data["reagent_gen_cost_limit"]))
			var/new_reagent_gen_cost_limit = belly_data["reagent_gen_cost_limit"]
			new_belly.belly_data.reagent_gen_cost_limit = sanitize_integer(new_reagent_gen_cost_limit, 0, 100, initial(new_belly.belly_data.reagent_gen_cost_limit))

		if(isnum(belly_data["reagentbellymode"]))
			var/new_reagentbellymode = belly_data["reagentbellymode"]
			if(new_reagentbellymode == 0)
				new_belly.belly_data.reagentbellymode = FALSE
			if(new_reagentbellymode == 1)
				new_belly.belly_data.reagentbellymode = TRUE

		if(istext(belly_data["reagent_chosen"]))
			var/new_reagent_chosen = sanitize(belly_data["reagent_chosen"],MAX_MESSAGE_LEN,0,0,0)
			if(new_reagent_chosen)
				if(new_reagent_chosen in new_belly.reagent_choices)
					new_belly.belly_data.reagent_chosen = new_reagent_chosen
					new_belly.ReagentSwitch()

		if(istext(belly_data["reagent_name"]))
			var/new_reagent_name = html_encode(belly_data["reagent_name"])
			if(new_reagent_name)
				new_reagent_name = readd_quotes(new_reagent_name)
			if(length(new_reagent_name) >= BELLIES_NAME_MIN && length(new_reagent_name) <= BELLIES_NAME_MAX)
				new_belly.belly_data.reagent_name = new_reagent_name

		if(istext(belly_data["reagent_transfer_verb"]))
			var/new_reagent_transfer_verb = html_encode(belly_data["reagent_transfer_verb"])
			if(new_reagent_transfer_verb)
				new_reagent_transfer_verb = readd_quotes(new_reagent_transfer_verb)
			if(length(new_reagent_transfer_verb) >= BELLIES_NAME_MIN && length(new_reagent_transfer_verb) <= BELLIES_NAME_MAX)
				new_belly.belly_data.reagent_transfer_verb = new_reagent_transfer_verb

		if(istext(belly_data["gen_time_display"]))
			var/new_gen_time_display = sanitize(belly_data["gen_time_display"],MAX_MESSAGE_LEN,0,0,0)
			if(new_gen_time_display)
				if(new_gen_time_display in list("10 minutes","30 minutes","1 hour","3 hours","6 hours","12 hours","24 hours"))
					new_belly.belly_data.gen_time_display = new_gen_time_display
					switch(new_gen_time_display)
						if("10 minutes")
							new_belly.belly_data.gen_time = 0
						if("30 minutes")
							new_belly.belly_data.gen_time = 2
						if("1 hour")
							new_belly.belly_data.gen_time = 5
						if("3 hours")
							new_belly.belly_data.gen_time = 17
						if("6 hours")
							new_belly.belly_data.gen_time = 35
						if("12 hours")
							new_belly.belly_data.gen_time = 71
						if("24 hours")
							new_belly.belly_data.gen_time = 143

		if(isnum(belly_data["custom_max_volume"]))
			var/new_custom_max_volume = belly_data["custom_max_volume"]
			new_belly.belly_data.custom_max_volume = CLAMP(new_custom_max_volume, 10, 300)

		if(isnum(belly_data["vorefootsteps_sounds"]))
			var/new_vorefootsteps_sounds = belly_data["vorefootsteps_sounds"]
			if(new_vorefootsteps_sounds == 0)
				new_belly.belly_data.vorefootsteps_sounds = FALSE
			if(new_vorefootsteps_sounds == 1)
				new_belly.belly_data.vorefootsteps_sounds = TRUE

		if(islist(belly_data["reagent_mode_flag_list"]))
			new_belly.belly_data.reagent_mode_flags = 0
			for(var/reagent_flag in belly_data["reagent_mode_flag_list"])
				new_belly.belly_data.reagent_mode_flags += new_belly.reagent_mode_flag_list[reagent_flag]

		if(istext(belly_data["custom_reagentcolor"]))
			var/custom_reagentcolor = sanitize_hexcolor(belly_data["custom_reagentcolor"],default = new_belly.belly_data.custom_reagentcolor)
			new_belly.belly_data.custom_reagentcolor = custom_reagentcolor

		if(istext(belly_data["mush_color"]))
			var/mush_color = sanitize_hexcolor(belly_data["mush_color"],default = new_belly.belly_data.mush_color)
			new_belly.belly_data.mush_color = mush_color

		if(istext(belly_data["mush_alpha"]))
			var/new_mush_alpha = sanitize_integer(belly_data["mush_alpha"],0,255,initial(new_belly.belly_data.mush_alpha))
			new_belly.belly_data.mush_alpha = new_mush_alpha

		if(isnum(belly_data["max_mush"]))
			var/max_mush = belly_data["max_mush"]
			new_belly.belly_data.max_mush = CLAMP(max_mush, 0, 6000)

		if(isnum(belly_data["min_mush"]))
			var/min_mush = belly_data["min_mush"]
			new_belly.belly_data.min_mush = CLAMP(min_mush, 0, 100)

		if(isnum(belly_data["item_mush_val"]))
			var/item_mush_val = belly_data["item_mush_val"]
			new_belly.belly_data.item_mush_val = CLAMP(item_mush_val, 0, 1000)

		if(isnum(belly_data["liquid_overlay"]))
			var/new_liquid_overlay = belly_data["liquid_overlay"]
			if(new_liquid_overlay == 0)
				new_belly.belly_data.liquid_overlay = FALSE
			if(new_liquid_overlay == 1)
				new_belly.belly_data.liquid_overlay = TRUE

		if(isnum(belly_data["max_liquid_level"]))
			var/max_liquid_level = belly_data["max_liquid_level"]
			new_belly.belly_data.max_liquid_level = CLAMP(max_liquid_level, 0, 100)

		if(isnum(belly_data["reagent_touches"]))
			var/new_reagent_touches = belly_data["reagent_touches"]
			if(new_reagent_touches == 0)
				new_belly.belly_data.reagent_touches = FALSE
			if(new_reagent_touches == 1)
				new_belly.belly_data.reagent_touches = TRUE

		if(isnum(belly_data["mush_overlay"]))
			var/new_mush_overlay = belly_data["mush_overlay"]
			if(new_mush_overlay == 0)
				new_belly.belly_data.mush_overlay = FALSE
			if(new_mush_overlay == 1)
				new_belly.belly_data.mush_overlay = TRUE

		// Liquid Messages
		if(isnum(belly_data["show_fullness_messages"]))
			var/new_show_fullness_messages = belly_data["show_fullness_messages"]
			if(new_show_fullness_messages == 0)
				new_belly.belly_data.show_fullness_messages = FALSE
			if(new_show_fullness_messages == 1)
				new_belly.belly_data.show_fullness_messages = TRUE

		if(isnum(belly_data["liquid_fullness1_messages"]))
			var/new_liquid_fullness1_messages = belly_data["liquid_fullness1_messages"]
			if(new_liquid_fullness1_messages == 0)
				new_belly.belly_data.liquid_fullness1_messages = FALSE
			if(new_liquid_fullness1_messages == 1)
				new_belly.belly_data.liquid_fullness1_messages = TRUE

		if(isnum(belly_data["liquid_fullness2_messages"]))
			var/new_liquid_fullness2_messages = belly_data["liquid_fullness2_messages"]
			if(new_liquid_fullness2_messages == 0)
				new_belly.belly_data.liquid_fullness2_messages = FALSE
			if(new_liquid_fullness2_messages == 1)
				new_belly.belly_data.liquid_fullness2_messages = TRUE

		if(isnum(belly_data["liquid_fullness3_messages"]))
			var/new_liquid_fullness3_messages = belly_data["liquid_fullness3_messages"]
			if(new_liquid_fullness3_messages == 0)
				new_belly.belly_data.liquid_fullness3_messages = FALSE
			if(new_liquid_fullness3_messages == 1)
				new_belly.belly_data.liquid_fullness3_messages = TRUE

		if(isnum(belly_data["liquid_fullness4_messages"]))
			var/new_liquid_fullness4_messages = belly_data["liquid_fullness4_messages"]
			if(new_liquid_fullness4_messages == 0)
				new_belly.belly_data.liquid_fullness4_messages = FALSE
			if(new_liquid_fullness4_messages == 1)
				new_belly.belly_data.liquid_fullness4_messages = TRUE

		if(isnum(belly_data["liquid_fullness5_messages"]))
			var/new_liquid_fullness5_messages = belly_data["liquid_fullness5_messages"]
			if(new_liquid_fullness5_messages == 0)
				new_belly.belly_data.liquid_fullness5_messages = FALSE
			if(new_liquid_fullness5_messages == 1)
				new_belly.belly_data.liquid_fullness5_messages = TRUE

		if(islist(belly_data["fullness1_messages"]))
			var/new_fullness1_messages = sanitize(jointext(belly_data["fullness1_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_fullness1_messages)
				new_belly.set_messages(new_fullness1_messages,BELLY_LIQUID_MESSAGE1, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["fullness2_messages"]))
			var/new_fullness2_messages = sanitize(jointext(belly_data["fullness2_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_fullness2_messages)
				new_belly.set_messages(new_fullness2_messages,BELLY_LIQUID_MESSAGE2, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["fullness3_messages"]))
			var/new_fullness3_messages = sanitize(jointext(belly_data["fullness3_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_fullness3_messages)
				new_belly.set_messages(new_fullness3_messages,BELLY_LIQUID_MESSAGE3, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["fullness4_messages"]))
			var/new_fullness4_messages = sanitize(jointext(belly_data["fullness4_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_fullness4_messages)
				new_belly.set_messages(new_fullness4_messages,BELLY_LIQUID_MESSAGE4, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["fullness5_messages"]))
			var/new_fullness5_messages = sanitize(jointext(belly_data["fullness5_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_fullness5_messages)
				new_belly.set_messages(new_fullness5_messages,BELLY_LIQUID_MESSAGE5, limit = BELLIES_MESSAGE_MAX)

		// After import updates
		new_belly.items_preserved.Cut()
		new_belly.update_internal_overlay()

	host.updateVRPanel()
	unsaved_changes = TRUE
