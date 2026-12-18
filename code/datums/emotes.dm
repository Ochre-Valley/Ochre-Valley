/datum/emote
	var/key = "" //What calls the emote
	var/key_third_person = "" //This will also call the emote
	var/message = "" //Message displayed when emote is used
	var/message_mime = "" //Message displayed if the user is a mime
	var/message_simple = "" //Message to display if the user is a simple_animal
	var/message_param = "" //Message to display if a param was given
	var/message_muffled = null //Message to display if the user is muffled
	var/emote_type = EMOTE_VISIBLE //Whether the emote is visible or audible
	var/restraint_check = FALSE //Checks if the mob is restrained before performing the emote
	var/muzzle_ignore = FALSE //Will only work if the emote is EMOTE_AUDIBLE
	var/list/mob_type_allowed_typecache = /mob //Types that are allowed to use that emote
	var/list/mob_type_blacklist_typecache //Types that are NOT allowed to use that emote
	var/list/mob_type_ignore_stat_typecache
	var/stat_allowed = CONSCIOUS
	var/sound //Sound to play when emote is called
	var/vary = FALSE	//used for the honk borg emote
	var/only_forced_audio = FALSE //can only code call this event instead of the player.
	var/nomsg = FALSE
	var/soundping = TRUE
	var/ignore_silent = FALSE
	var/snd_vol = 100
	var/snd_range = -1
	var/mute_time = 30//time after where someone can't do another emote
	// Whether this should show on runechat
	var/show_runechat = TRUE
	// Explicitly defined runechat message, if it's not defined and `show_runechat` is TRUE then it will use `message` instaed
	var/runechat_msg = null
	// If this is true, we skip setting the base runechat message and instead use whatever our at-emote-runtime message is. Useful for things like kiss/lick which change message based on conditions.
	var/use_params_for_runechat = FALSE

	/// Whether this emote is filtered by our "hear animal noises" preference.
	var/is_animal = FALSE

	/// If true, emote will check for detached trait and not run if the user has it and the emote wasn't intentional. Used for emotes that require emotional investment to make sense, like crying or laughing.
	var/needs_emotion = FALSE

	/// For ranged targeted emotes, range of 2 is for adjacents
	var/targetrange = 2

	/// Whether this emote will ONLY go through a few walls on the same z-level.
	var/is_quiet = FALSE

/datum/emote/New()
	if(!runechat_msg && !use_params_for_runechat)
		//strip punctuation
		var/static/regex/regex = regex(@"[,.!?]", "g")
		runechat_msg = regex.Replace(message, "")
		runechat_msg = trim(runechat_msg, MAX_MESSAGE_LEN)

	if (ispath(mob_type_allowed_typecache))
		switch (mob_type_allowed_typecache)
			if (/mob)
				mob_type_allowed_typecache = GLOB.typecache_mob
			if (/mob/living)
				mob_type_allowed_typecache = GLOB.typecache_living
			else
				mob_type_allowed_typecache = typecacheof(mob_type_allowed_typecache)
	else
		mob_type_allowed_typecache = typecacheof(mob_type_allowed_typecache)
	mob_type_blacklist_typecache = typecacheof(mob_type_blacklist_typecache)
	mob_type_ignore_stat_typecache = typecacheof(mob_type_ignore_stat_typecache)

/datum/emote/proc/adjacentaction(mob/user, mob/target)
	return

/datum/emote/proc/get_env(mob/user)
	return null

/datum/emote/proc/run_emote(mob/user, params, type_override, intentional = FALSE, targetted = FALSE, animal = FALSE, quiet = FALSE)
	. = TRUE
	if(!can_run_emote(user, TRUE, intentional))
		return FALSE
	//OV Add Start
	var/atom/movable/message_origin = user.get_message_origin()
	if(!message_origin)
		message_origin = user
	//OV Add End
	if(only_forced_audio && intentional)
		return FALSE
	if(targetted)
		var/list/mobsadjacent = list()
		var/mob/chosenmob
		//OV Edit Start
		var/atom/target_origin = get_turf(message_origin) || message_origin
		for(var/mob/living/M in range(target_origin, targetrange))
		//OV Edit End
			if(M != user && !M.rogue_sneaking && (M.name != "Unknown"))
				mobsadjacent += M
		//OV Edit: Let held micros be targetable
		for(var/thing in user.contents)
			if(!istype(thing,/obj/item/holder/micro))
				continue
			var/obj/item/holder/micro/M = thing
			if(M.held_mob == src)
				continue
			mobsadjacent |= M.held_mob
		//OV Edit End
		if(mobsadjacent.len)
			chosenmob = tgui_input_list(user, "[key] who?", "make your choice", null|mobsadjacent)
			if(!chosenmob)
				return FALSE
		if(chosenmob)
			if(target_origin.Adjacent(chosenmob) || targetrange > 2) //OV Edit
				params = chosenmob.name
				adjacentaction(user, chosenmob)

	var/raw_msg = select_message_type(user, intentional)
	var/msg = raw_msg
	if(params && message_param)
		msg = select_param(user, params)

	msg = replace_pronoun(user, msg)

	if(!msg && nomsg == FALSE)
		return

	// A COMSIG here would be nice, in my attempts it sadly didn't work out well for the relay.
	var/atom/movable/emotelocation = message_origin //OV Edit
	var/mob/living/carbon/human/human
	if(ishuman(user))
		human = user

	var/obj/item/organ/dullahan_vision/vision
	var/datum/species/dullahan/dullahan
	if(isdullahan(user))
		dullahan = human.dna.species
		vision = human.getorganslot(ORGAN_SLOT_HUD)
		if(emotelocation == user && dullahan.headless && vision.viewing_head) //OV Edit
			emotelocation = dullahan.my_head


	var/pitch = 1 //bespoke vary system so deep voice/high voiced humans
	if(isliving(user))
		var/mob/living/L = user
		pitch = L.get_emote_pitch()

	var/sound/tmp_sound = get_sound(user)
	if(!istype(tmp_sound))
		tmp_sound = sound(get_sfx(tmp_sound))
	tmp_sound.frequency = pitch
	if(tmp_sound && tmp_sound.file && (!only_forced_audio || !intentional) && !void_soap_voice_muted(user, "[tmp_sound.file]")) // OV Edit - void soap: no voice with the head in the soap
		// Specifying what bodyparts are needed to run an emote is a desireable replacement.
		// Band-aid so emotes with sound aren't misplaced. You can still point with your head, for example.
		var/soundfile = tmp_sound.file
		if(dullahan && dullahan.headless)
			if(findtext("[soundfile]", @"sound/vo"))
				emotelocation = dullahan.my_head
			else// if(!vision.viewing_head)
				emotelocation = user
		var/sound_range = snd_range
		if(quiet)
			sound_range = -6

		//OV Add Start
		if(message_origin != user)
			emotelocation = message_origin
		// OV Edit Start - void soap: a voice comes from a loose head
		var/atom/soap_voice = void_soap_voice_origin(user, "[soundfile]")
		if(soap_voice)
			emotelocation = soap_voice
		// OV Edit End

		//do a quick belly check so we know to muffle it and notify what pref we should be using
		var/isinbelly = FALSE
		if(isbelly(user.loc))
			isinbelly = TRUE
			sound_range = -6 //always try to muffle this a bit even if it's not set to quiet
		//OV Add End

		//OV edit
		if(key == "burp" || key == "belch")
			playsound(emotelocation, tmp_sound, snd_vol, FALSE, sound_range, soundping = soundping, animal_pref = animal, quiet = is_quiet, pref_toggle = "belch_noises")
		else if(isinbelly && (key == "painmoan" || key == "painscream" || key == "superagony"))
			playsound(emotelocation, tmp_sound, snd_vol, FALSE, sound_range, ignore_walls = FALSE, soundping = soundping, animal_pref = animal, quiet = is_quiet)
		else
			playsound(emotelocation, tmp_sound, snd_vol, FALSE, sound_range, soundping = soundping, animal_pref = animal, quiet = is_quiet)
		//OV edit end
	if(!nomsg)
		if(user.key)
			user.log_message(msg, LOG_EMOTE)
		//OV Add Start
		var/emote_display_name = "[emotelocation]"
		if(message_origin != user)
			emote_display_name = user.GetVoice()
		//OV Add End
		var/pre_color_msg = msg
		if (use_params_for_runechat) // apply puncutation stripping here where appropriate
			var/static/regex/regex = regex(@"[,.!?]", "g")
			pre_color_msg = regex.Replace(pre_color_msg, "")
			pre_color_msg = trim(pre_color_msg, MAX_MESSAGE_LEN)
		// Build the styled name for chat
		var/styled_name
		if(human && human.voice_color)
			var/color_to_use = human.voice_color
			if(human.voicecolor_override)
				color_to_use = human.voicecolor_override
			styled_name = "<span style='color:[color_to_use];text-shadow:-1px -1px 0 #000,1px -1px 0 #000,-1px 1px 0 #000,1px 1px 0 #000;'><b>[emote_display_name]</b></span>" //OV Edit
		else
			styled_name = "<b>[emote_display_name]</b>" //OV Edit
		// If the message contains $n, substitute it with the name instead of prepending
		if(findtext(msg, "$n"))
			msg = trim(replacetext(msg, "$n", styled_name))
			pre_color_msg = trim(replacetext(pre_color_msg, "$n", "[emote_display_name]")) //OV Edit
		else
			msg = "[styled_name] [msg]"
		var/runechat_msg_to_use = null
		if(show_runechat)
			runechat_msg_to_use = (runechat_msg && !use_params_for_runechat) ? runechat_msg : pre_color_msg

		if(emote_type == EMOTE_AUDIBLE)
			emotelocation.audible_message(msg, runechat_message = runechat_msg_to_use, log_seen = SEEN_LOG_EMOTE, hearing_distance = (quiet ? 1 : DEFAULT_MESSAGE_RANGE))
		else
			emotelocation.visible_message(msg, runechat_message = runechat_msg_to_use, log_seen = SEEN_LOG_EMOTE, vision_distance = (quiet ? 1 : DEFAULT_MESSAGE_RANGE))

/mob/living/proc/get_emote_pitch()
	return clamp(voice_pitch, 0.5, 2)




/datum/emote/living/get_env(mob/living/user)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.head)
			var/obj/item/clothing/I = H.head
			if(I.emote_environment)
				return I.emote_environment

/datum/emote/proc/get_sound(mob/living/user)
	if(sound)
		return sound

/datum/emote/living/get_sound(mob/living/user)
	if(sound)
		return sound
	else
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			var/used_sound
			var/possible_sounds
			var/modifier
			if(H.age == AGE_OLD)
				modifier = "old"
			if((!ignore_silent && (H.silent)) || (!ignore_silent && !is_emote_muffled(H)) || (!ignore_silent && HAS_TRAIT(H, TRAIT_MUTE)) ||	(!ignore_silent && HAS_TRAIT(H, TRAIT_BAGGED)))
				modifier = "silenced"
			//OV Edit - Burp Sound Exception
			if((key != "burp" && key != "belch") || H.client.prefs.belch_noises)
				if(user.gender == FEMALE && H.dna.species.soundpack_f)
					possible_sounds = H.dna.species.soundpack_f.get_sound(key,modifier)
				else if(H.dna.species.soundpack_m)
					possible_sounds = H.dna.species.soundpack_m.get_sound(key,modifier)
					// LETHALSTONE ADDITION BEGIN: use preference-set voice types where possible
				if(H.voice_type)
					switch (H.voice_type)
						if (VOICE_TYPE_MASC)
							possible_sounds = H.dna.species.soundpack_m.get_sound(key, modifier)
						else
							if (H.dna.species.soundpack_f)
								possible_sounds = H.dna.species.soundpack_f.get_sound(key, modifier)
							else
								possible_sounds = H.dna.species.soundpack_m.get_sound(key, modifier)
			//OV Edit End
			// LETHALSTONE ADDITION END
			if(possible_sounds)
				if(islist(possible_sounds))
					var/list/PS = possible_sounds
					if(PS.len > 1)
						used_sound = pick_n_take(possible_sounds)
						if(used_sound == H.last_sound)
							used_sound = pick(possible_sounds)
					else
						used_sound = pick(possible_sounds)
				else //direct file
					used_sound = possible_sounds
				H.last_sound = used_sound
				return used_sound
		else if(user.mind && isanimal(user))
			var/mob/living/simple_animal/A = user
			var/datum/voicepack/VP = A.get_animal_voicepack()
			if(VP)
				var/possible_sounds = VP.get_sound(key)
				if(possible_sounds)
					if(islist(possible_sounds))
						return pick(possible_sounds)
					return possible_sounds

/mob/living/proc/get_sound(input)
	return

/datum/emote/proc/replace_pronoun(mob/user, msg)
	if(findtext(msg, "their"))
		msg = replacetext(msg, "their", user.p_their())
	if(findtext(msg, "them"))
		msg = replacetext(msg, "them", user.p_them())
	if(findtext(msg, "%s"))
		msg = replacetext(msg, "%s", user.p_s())
	if(findtext(msg, "themselves"))
		msg = replacetext(msg, "themselves", user.p_themselves())
	return msg

/datum/emote/proc/select_message_type(mob/user, intentional)
	. = message
	if(message_muffled && iscarbon(user))
		var/mob/living/carbon/C = user
		if(C.silent)
			. = message_muffled
		if(!muzzle_ignore && HAS_TRAIT(C, TRAIT_MUTE) && emote_type == EMOTE_AUDIBLE)
			. = message_muffled
		if(!muzzle_ignore && C.mouth?.muteinmouth && emote_type == EMOTE_AUDIBLE)
			. = message_muffled
		if(!muzzle_ignore && emote_type == EMOTE_AUDIBLE && HAS_TRAIT(C, TRAIT_BAGGED))
			. = message_muffled
	if(user.mind && user.mind.miming && message_mime)
		. = message_mime
	else if(isanimal(user) && message_simple)
		. = message_simple

/datum/emote/proc/select_param(mob/user, params)
	return replacetext(message_param, "%t", params)

/datum/emote/proc/can_run_emote(mob/user, status_check = TRUE, intentional = FALSE)
	. = TRUE
	if(!is_type_in_typecache(user, mob_type_allowed_typecache))
		return FALSE
	if(is_type_in_typecache(user, mob_type_blacklist_typecache))
		return FALSE
	if(status_check && !is_type_in_typecache(user, mob_type_ignore_stat_typecache))
		if(user.stat > stat_allowed)
			if(!intentional)
				return FALSE
/*			switch(user.stat)
				if(SOFT_CRIT)
					to_chat(user, span_warning("I cannot [key] while dying!"))
				if(UNCONSCIOUS)
					to_chat(user, span_warning("I cannot [key] while unconscious!"))
				if(DEAD)
					to_chat(user, span_warning("I cannot [key] while dead!"))*/
			return FALSE
		if(restraint_check)
			if(isliving(user))
				var/mob/living/L = user
				if(L.IsParalyzed() || L.IsStun())
					if(!intentional)
						return FALSE
//					to_chat(user, span_warning("I cannot [key] while stunned!"))
					return FALSE
		if(restraint_check && user.restrained())
			if(!intentional)
				return FALSE
//			to_chat(user, span_warning("I cannot [key] while restrained!"))
			return FALSE

	if(needs_emotion && HAS_TRAIT(user, TRAIT_DETACHED) && !intentional)
		return FALSE

	if(intentional && HAS_TRAIT(user, TRAIT_EMOTEMUTE))
		return FALSE

/datum/emote/proc/get_target(mob/user, list/params)
	if(!params.len)
		return null

	var/target_name = params[1]
	var/mob/target = null

	for(var/mob/M in view(user))
		if(M.name == target_name)
			target = M
			break
	return target

/datum/emote/proc/is_emote_muffled(mob/living/carbon/H) //ONLY for audible emote use
	if(H.mouth?.muteinmouth)
		return FALSE
	for(var/obj/item/grabbing/grab in H.grabbedby)
		if(grab.sublimb_grabbed == BODY_ZONE_PRECISE_MOUTH)
			return FALSE
	if(istype(H.loc, /turf/open/water) && !(H.mobility_flags & MOBILITY_STAND))
		return FALSE
	return TRUE
