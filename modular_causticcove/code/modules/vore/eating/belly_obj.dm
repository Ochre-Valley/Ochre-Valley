#define MAX_ENTRY_MESSAAGES 20
#define ENTRY_MESSAGE_INTERVAL 1 SECONDS

//
//  Belly system 2.0, now using objects instead of datums because EH at datums.
//	How many times have I rewritten bellies and vore now? -Aro
//

// If you change what variables are on this, then you need to update the copy() proc.

//
// Parent type of all the various "belly" varieties.
//

/obj/belly
	name = "Belly"
	desc = "YOU SHOULD NOT SEE THIS DESC. PLEASE REPORT THIS TO THE DEVS."

	/// Holder that handles decode/encode/storage for our many many fields
	var/datum/belly_data/belly_data

	// Temporary processing variables
	/// When we're supposed to print our next emote, as a world.time
	var/tmp/next_emote = 0
	/// Prevents this belly from being deleted
	var/tmp/immutable = FALSE
	/// Has vorgan entrance made a wet slosh this cycle? Soundspam prevention for multiple items entered.
	var/tmp/cycle_sloshed = FALSE
	/// Process egg mode after 10 cycles.
	var/tmp/egg_cycles = 0
	/// AI controlled mobs with a number here will be weakened by the provided var when someone escapes, to prevent endless nom loops
	var/tmp/escape_stun = 0
	/// Selected reagent's color, for use in puddle system currently
	var/reagentcolor = "#0064C877"
	/// Normal color holder for ingested layer. Blended from existing reagent colors.
	var/tmp/ingested_color = "#664330"
	/// Sets a reagent as a beneficial one / healing reagents
	var/tmp/is_beneficial = FALSE
	/// Does not actually influence amount produced, but is used as a way to tell the system how much total reagent it has to take into account when filling a belly
	var/tmp/gen_amount = 1
	/// amount of nutrient taken from the host everytime nutrition is used to make reagents
	var/tmp/gen_cost = 1
	/// Interval in seconds for generating fluids, once it reaches the value of gen_time one cycle of reagents generation will occur
	var/tmp/gen_interval = 0
	/// Any number of reagents, the associated value is how many units are generated per process()
	var/tmp/list/generated_reagents = list(REAGENT_ID_WATER = 1)
	/// variable to store temporary nutrition gain from digestion and allow a seperate proc to ease up on the wall of code
	var/tmp/digest_nutri_gain = 0
	/// Prevent server message spam!
	var/tmp/last_transfer_log = 0
	/// Prevent server message spam!
	var/tmp/next_transfer_log = 0
	/// Entrance count before spawm
	var/tmp/entrance_log_count = 0

	var/tmp/list/autotransfer_queue = list()// Reserve for above things.
	//Auto-transfer flags for whitelist
	var/tmp/static/list/autotransfer_flags_list = list("Creatures" = AT_FLAG_CREATURES, "Absorbed" = AT_FLAG_ABSORBED, "Carbon" = AT_FLAG_CARBON, "Silicon" = AT_FLAG_SILICON, "Mobs" = AT_FLAG_MOBS, "Animals" = AT_FLAG_ANIMALS, "Mice" = AT_FLAG_MICE, "Dead" = AT_FLAG_DEAD, "Digestable Creatures" = AT_FLAG_CANDIGEST, "Absorbable Creatures" = AT_FLAG_CANABSORB, "Full Health" = AT_FLAG_HEALTHY)
	var/tmp/static/list/autotransfer_flags_list_items = list("Items" = AT_FLAG_ITEMS, "Trash" = AT_FLAG_TRASH, "Eggs" = AT_FLAG_EGGS, "Remains" = AT_FLAG_REMAINS, "Indigestible Items" = AT_FLAG_INDIGESTIBLE, "Recyclable Items" = AT_FLAG_RECYCLABLE, "Ores" = AT_FLAG_ORES, "Clothes and Bags" = AT_FLAG_CLOTHES, "Food" = AT_FLAG_FOOD)
	//I don't think we've ever altered these lists. making them static until someone actually overrides them somewhere.
	//Actual full digest modes
	var/tmp/static/list/digest_modes = list(DM_HOLD,DM_DIGEST,DM_ABSORB,DM_DRAIN,DM_SELECT,DM_UNABSORB,DM_HEAL,DM_SHRINK,DM_GROW,DM_SIZE_STEAL,DM_EGG)
	//Digest mode addon flags
	var/tmp/static/list/mode_flag_list = list(
		"Numbing" = DM_FLAG_NUMBING,
		"Stripping" = DM_FLAG_STRIPPING,
		"Leave Remains" = DM_FLAG_LEAVEREMAINS,
		// "Muffles" = DM_FLAG_THICKBELLY,
		"Affect Worn Items" = DM_FLAG_AFFECTWORN,
		// "Complete Absorb" = DM_FLAG_FORCEPSAY,
		"Spare Prosthetics" = DM_FLAG_SPARELIMB,
		"Slow Body Digestion" = DM_FLAG_SLOWBODY,
		// "Muffle Items" = DM_FLAG_MUFFLEITEMS,
		"TURBO MODE" = DM_FLAG_TURBOMODE,
		"Absorbed Prey Can Devour" = DM_FLAG_ABSORBEDVORE,
		"Makes Prey Wet" = DM_FLAG_WETTENS,
		"Strip Digest" = DM_FLAG_STRIP_DIGEST,
		"Lewd Struggles" = DM_FLAG_LEWD_STRUGGLES,
		"Mana Drain" = DM_FLAG_MANA_DRAIN)
	//Item related modes
	var/tmp/static/list/item_digest_modes = list(IM_HOLD,IM_DIGEST_FOOD,IM_DIGEST,IM_DIGEST_PARALLEL,IM_SMELTING)
	//drain modes
	var/tmp/static/list/drainmodes = list(DR_NORMAL,DR_SLEEP,DR_FAKE,DR_WEIGHT)

	var/tmp/mob/living/owner					// The mob whose belly this is.
	var/tmp/list/items_preserved = list()		// Stuff that wont digest so we shouldn't process it again.
	var/tmp/recent_sound = FALSE				// Prevent audio spam
	var/tmp/drainmode = DR_NORMAL				// Simply drains the prey then does nothing.
	var/tmp/digested_prey_count = 0				// Amount of prey that have been digested

	var/tmp/static/list/reagent_mode_flag_list= list(
		"Produce Liquids" = DM_FLAG_REAGENTSNUTRI,
		"Digestion Liquids" = DM_FLAG_REAGENTSDIGEST,
		"Absorption Liquids" = DM_FLAG_REAGENTSABSORB,
		"Draining Liquids" = DM_FLAG_REAGENTSDRAIN
		)

	var/tmp/static/list/reagent_choices = list(		// List of reagents people can choose
		REAGENT_WATER,
		REAGENT_WATER_BATH,
		REAGENT_WATER_SALT,
		REAGENT_WATER_HOLY,
		REAGENT_WATER_UNHOLY,
		REAGENT_MILK,
		REAGENT_COFFEE,
		REAGENT_TEA,
		REAGENT_TEA_ROSE,
		REAGENT_TEA_CALENDULA,
		REAGENT_TEA_VALERIAN,
		REAGENT_HONEY,
		REAGENT_PARAPOISON,
		REAGENT_SPACEDRUGS,
		REAGENT_PURE_MANA,
		REAGENT_JUICE_JACKBERRY,
		REAGENT_JUICE_TOMATO,
		REAGENT_JUICE_STRAWBERRY,
		REAGENT_JUICE_BLACKBERRY,
		REAGENT_JUICE_RASPBERRY,
		REAGENT_JUICE_PEAR,
		REAGENT_JUICE_LEMON,
		REAGENT_JUICE_LIME,
		REAGENT_JUICE_PLUM,
		REAGENT_ALCOHOL_BEER,
		REAGENT_ALCOHOL_RUM,
		REAGENT_ALCOHOL_CIDER_APPLE,
		REAGENT_ALCOHOL_CIDER_PEAR,
		REAGENT_ALCOHOL_CIDER_STRAWBERRY,
		REAGENT_ALCOHOL_BRANDY_APPLE,
		REAGENT_ALCOHOL_BRANDY_PEAR,
		REAGENT_ALCOHOL_BRANDY_STRAWBERRY,
		REAGENT_ALCOHOL_BRANDY_TANGERINE,
		REAGENT_ALCOHOL_BRANDY_PLUM,
		REAGENT_ALCOHOL_WINE,
		REAGENT_ALCOHOL_ALE,
		REAGENT_WATER_DIRTY,
		REAGENT_WATER_SEWAGE,
		REAGENT_TAINTED_BLOOD
	)

	var/tmp/list/belly_surrounding = list()		// A list of living mobs surrounded by this belly, including inside containers, food, on mobs, etc. Exclusing inside other bellies.

	// List of vis contents holders for our contents
	var/tmp/alist/contents_appearances = alist()

/obj/belly/Initialize(mapload)
	. = ..()
	belly_data = new()

	//If not, we're probably just in a prefs list or something.
	if(ismob(loc))
		owner = loc
		owner.vore_organs += src
		if(isliving(loc))
			if(belly_data.mode_flags & DM_FLAG_TURBOMODE)
				START_PROCESSING(SSobj, src)
			else
				START_PROCESSING(SSbellies, src)

	create_reagents(300)	// So we can have some liquids in bellies

/obj/belly/Destroy()
	if(belly_data.mode_flags & DM_FLAG_TURBOMODE)
		STOP_PROCESSING(SSobj, src)
	else
		STOP_PROCESSING(SSbellies, src)
	owner?.vore_organs?.Remove(src)
	owner = null
	for(var/mob/dead/observer/G in src)
		G.forceMove(get_turf(src)) //ported from CHOMPStation PR#7132
	QDEL_NULL(belly_data)
	return ..()

/obj/belly/Moved(atom/old_loc)
	. = ..()

	for(var/mob/living/L in src)
		if(L.ckey)
			log_admin("[key_name(owner)]'s belly `[get_belly_name()]` moved from [old_loc] ([old_loc?.x],[old_loc?.y],[old_loc?.z]) to [loc] ([loc?.x],[loc?.y],[loc?.z]) while containing [key_name(L)].")
			break

/obj/belly/proc/set_name(new_name)
	name = new_name
	belly_data.name = name

// Called whenever an atom enters this belly
/obj/belly/Entered(atom/movable/thing, atom/OldLoc)
	. = ..()
	if(!owner)
		thing.forceMove(get_turf(src))
		return
	thing.enter_belly(src) // Atom movable proc, does nothing by default. Overridden in children for special behavior.
	if(owner && istype(owner.loc,/turf/open) && !cycle_sloshed && reagents.total_volume > 0)
		var/S = pick(GLOB.slosh)
		if(S)
			playsound(owner.loc, S, belly_data.sound_volume * (reagents.total_volume / 100), FALSE, frequency = belly_data.noise_freq, pref_toggle = "digestion_noises")
			cycle_sloshed = TRUE
	thing.belly_cycles = 0 //reset cycle count
	if(istype(thing, /mob/dead/observer)) //Ports CHOMPStation PR#3072
		if(belly_data.desc) //Ports CHOMPStation PR#4772
			//Allow ghosts see where they are if they're still getting squished along inside.
			to_chat(thing, span_notice(span_bold("[belly_format_string(belly_data.desc, thing)]")))

	if(OldLoc in contents)
		return //Someone dropping something (or being stripdigested)
	if(istype(OldLoc, /mob/dead/observer)) // Prevent reforming causing a lot of log spam/sounds
		return //Someone getting reformed most likely (And if not, uh... shouldn't happen anyways?)

	//Generic entered message
	if(!owner.mute_entry && belly_data.entrance_logs)
		if(!istype(thing, /mob/dead/observer))	//Don't have ghosts announce they're reentering the belly on death
			if(world.time - last_transfer_log > ENTRY_MESSAGE_INTERVAL)
				last_transfer_log = world.time
				entrance_log_count = 0
			if(world.time >= next_transfer_log)
				to_chat(owner,span_notice("[thing] slides into your [get_belly_name()]."))
				entrance_log_count++
				if(entrance_log_count >= MAX_ENTRY_MESSAAGES)
					next_transfer_log = world.time + ENTRY_MESSAGE_INTERVAL
					last_transfer_log = world.time

	//Sound w/ antispam flag setting
	if(belly_data.vore_sound && !recent_sound && !istype(thing, /mob/dead/observer))
		var/soundfile
		if(!belly_data.fancy_vore)
			soundfile = GLOB.classic_vore_sounds[belly_data.vore_sound]
		else
			soundfile = GLOB.fancy_vore_sounds[belly_data.vore_sound]
		if(soundfile)
			playsound(src, soundfile, vol = belly_data.sound_volume, vary = 1, falloff = VORE_SOUND_FALLOFF, frequency = belly_data.noise_freq, pref_toggle = "eating_noises", channel = VOLUME_CHANNEL_VORE)
			recent_sound = TRUE

	if(reagents.total_volume >= 5 && !isliving(thing) && (belly_data.item_digest_mode == IM_DIGEST || belly_data.item_digest_mode == IM_DIGEST_PARALLEL))
		reagents.trans_to(thing, reagents.total_volume * 0.1, 1 / max(LAZYLEN(contents), 1), FALSE)
	//Messages if it's a mob
	// Include indirect viewers in seeing vorefx
	var/list/startfx = list()
	if(isliving(thing))
		var/mob/living/L = thing
		startfx.Add(L)
		startfx.Add(get_belly_surrounding(L.contents))
	if(istype(thing,/obj/item))
		var/obj/item/I = thing
		startfx.Add(get_belly_surrounding(I.contents))

	for(var/mob/living/living_mob in startfx) // End of indirect vorefx changes
		living_mob.updateVRPanel()
		var/raw_desc //Let's use this to avoid needing to write the reformat code twice
		if(belly_data.absorbed_desc && living_mob.absorbed)
			raw_desc = belly_data.absorbed_desc
		else if(desc)
			raw_desc = belly_data.desc

		//Was there a description text? If so, it's time to format it!
		if(raw_desc)
			//Replace placeholder vars
			to_chat(living_mob, span_notice(span_bold("[belly_format_string(raw_desc, living_mob)]")))

		var/taste
		if(belly_data.can_taste && living_mob.loc == src && (taste = living_mob.get_taste_message(FALSE))) // Prevent indirect tasting
			to_chat(owner, span_notice("[living_mob] tastes of [taste]."))
		vore_fx(living_mob)
		if(owner.previewing_belly == src)
			vore_fx(owner)
		//Stop AI processing in bellies
		//if(living_mob.ai_holder)
		//	living_mob.ai_holder.go_sleep()
		if(reagents.total_volume >= 5)
			if(belly_data.digest_mode == DM_DIGEST && living_mob.digestable)
				reagents.trans_to(thing, reagents.total_volume * 0.1, 1 / max(LAZYLEN(contents), 1), FALSE)
			to_chat(living_mob, span_warning(span_bold("You splash into a pool of [belly_data.reagent_name]!")))

// Called whenever an atom leaves this belly
/obj/belly/Exited(atom/movable/thing, atom/OldLoc)
	. = ..()
	if(QDELETED(owner))
		return
	thing.exit_belly(src) // atom movable proc, does nothing by default. Overridden in children for special behavior.
	if(isbelly(thing.loc))
		return

	// Remove vorefx from all those indirectly viewing as well
	var/list/endfx = list()
	if(isliving(thing))
		var/mob/living/L = thing
		endfx.Add(L)
		endfx.Add(get_belly_surrounding(L.contents))
	if(istype(thing,/obj/item))
		var/obj/item/I = thing
		endfx.Add(get_belly_surrounding(I.contents))
	if(!isbelly(thing.loc))
		for(var/mob/living/L in endfx)
			if(L.surrounding_belly()) continue
			L.clear_fullscreen("belly")
			if(L.hud_used)
				if(!L.hud_used.hud_shown)
					L.toggle_hud_vis()
			L.stop_sound_channel(CHANNEL_PREYLOOP) // This was on release_specific_contents proc, why is it not here on belly exit?
	// End of indirect vorefx changes
	if(isitem(thing) && !isbelly(thing.loc)) // Digest stage effects. Don't bother adding overlays to stuff that won't make it back out.
		var/obj/item/I = thing
		if(belly_data.contaminates)
			wash_obj(I, CLEAN_MEDIUM)
			I.gurgle_contaminate(src, belly_data.contamination_flavor, belly_data.contamination_color)
		//if(I.gurgled)
			//I.cut_overlay(GLOB.gurgled_overlays[I.gurgled_color]) //No double-overlay for worn items.
			//I.add_overlay(GLOB.gurgled_overlays[I.gurgled_color])
		/*if(I.d_mult < 1)
			if(I.d_stage_overlay)
				I.cut_overlay(I.d_stage_overlay)
			var/image/temp = new /image(GLOB.gurgled_overlays[I.gurgled_color ? I.gurgled_color : "green"])
			temp.filters += filter(type = "alpha", icon = icon(I.icon, I.icon_state))
			I.d_stage_overlay = temp
			for(var/count in I.d_mult to 1 step 0.25)
				// Note, this should be refactored to drop priority overlays
				I.add_overlay(I.d_stage_overlay, TRUE)*/

// Release all contents of this belly into the owning mob's location.
// If that location is another mob, contents are transferred into whichever of its bellies the owning mob is in.
// Returns the number of mobs so released.
/obj/belly/proc/release_all_contents(include_absorbed = FALSE, silent = FALSE)
	//Don't bother if we don't have contents
	if(!contents.len)
		return FALSE

	//Find where we should drop things into (certainly not the owner)
	var/count = 0

	//Iterate over contents and move them all
	for(var/atom/movable/AM as anything in contents)
		if(isliving(AM))
			var/mob/living/L = AM
			if(L.stat)
				L.SetSleeping(min(L.AmountSleeping(),20))
			if(L.absorbed && !include_absorbed)
				continue
		count += release_specific_contents(AM, silent = TRUE)

	//Clean up our own business
	items_preserved.Cut()

	//Determines privacy
	var/privacy_range = world.view
	//var/privacy_volume = 100
	switch(belly_data.eating_privacy_local) //Third case of if("loud") not defined, as it'd just leave privacy_range and volume untouched
		if("default")
			if(owner.eating_privacy_global)
				privacy_range = 1
				//privacy_volume = 25
		if("subtle")
			privacy_range = 1
			//privacy_volume = 25

	//Print notifications/sound if necessary
	if(!silent && count)
		owner.visible_message(span_notice(span_green(span_bold("[owner] [belly_data.release_verb] everything from their [get_belly_name()]!"))), vision_distance = privacy_range)
		var/soundfile
		if(!belly_data.fancy_vore)
			soundfile = GLOB.classic_release_sounds[belly_data.release_sound]
		else
			soundfile = GLOB.fancy_release_sounds[belly_data.release_sound]
		if(soundfile)
			playsound(src, soundfile, vol = belly_data.sound_volume, vary = 1, falloff = VORE_SOUND_FALLOFF, frequency = belly_data.noise_freq, pref_toggle = "eating_noises")

	return count

// Release a specific atom from the contents of this belly into the owning mob's location.
// If that location is another mob, the atom is transferred into whichever of its bellies the owning mob is in.
// Returns the number of atoms so released.
/obj/belly/proc/release_specific_contents(atom/movable/M, silent = FALSE)
	if (!(M in contents))
		return 0 // They weren't in this belly anyway

	// for(var/mob/living/L in M.contents)
	// 	L.muffled = FALSE
	// 	L.forced_psay = FALSE

	// for(var/obj/item/holder/H in M.contents)
	// 	H.held_mob.muffled = FALSE
	// 	H.held_mob.forced_psay = FALSE

	if(isliving(M))
		var/mob/living/slip = M
		slip.slip_protect = world.time + 25 // This is to prevent slipping back into your pred if they stand on soap or something.
	//Place them into our drop_location
	M.forceMove(drop_location())
	items_preserved -= M

	//Special treatment for absorbed prey
	if(isliving(M))
		var/mob/living/ML = M
		var/mob/living/OW = owner
		if(ML.client)
			ML.stop_sound_channel(CHANNEL_PREYLOOP) //Stop the internal loop, it'll restart if the isbelly check on next tick anyway
		// if(ML.muffled)
		// 	ML.muffled = FALSE
		/*if(ML.forced_psay)
			ML.forced_psay = FALSE*/
		if(ML.absorbed)
			ML.absorbed = FALSE
			//handle_absorb_langs(ML, owner)
			if(ishuman(M) && ishuman(OW))
				var/mob/living/carbon/human/Prey = M
				var/mob/living/carbon/human/Pred = OW
				var/absorbed_count = 2 //Prey that we were, plus the pred gets a portion
				for(var/mob/living/P in contents)
					if(P.absorbed)
						absorbed_count++
				Pred.reagents.trans_to(Prey, Pred.reagents.total_volume / absorbed_count)

	//Makes it so that if prey are heavily asleep, they will wake up shortly after release
	if(isliving(M))
		var/mob/living/ML = M
		if(ML.stat)
			ML.SetSleeping(min(ML.AmountSleeping(),20))


	//Determines privacy
	var/privacy_range = world.view
	//var/privacy_volume = 100
	switch(belly_data.eating_privacy_local) //Third case of if("loud") not defined, as it'd just leave privacy_range and volume untouched
		if("default")
			if(owner.eating_privacy_global)
				privacy_range = 1
				//privacy_volume = 25
		if("subtle")
			privacy_range = 1
			//privacy_volume = 25

	//Print notifications/sound if necessary
	if(isobserver(M))
		silent = TRUE
	if(!silent)
		if(isitem(M))
			owner.visible_message(span_notice(span_green(span_bold(belly_format_string(belly_data.trash_eater_out, M, item=M)))), vision_distance = privacy_range ) //double dip. prey = item, item = prey. sanity check in case they use %prey in the message.
		else
			owner.visible_message(span_notice(span_green(span_bold("[owner] [belly_data.release_verb] [M] from their [get_belly_name()]!"))), vision_distance = privacy_range )
		var/soundfile
		if(!belly_data.fancy_vore)
			soundfile = GLOB.classic_release_sounds[belly_data.release_sound]
		else
			soundfile = GLOB.fancy_release_sounds[belly_data.release_sound]
		if(soundfile)
			playsound(src, soundfile, vol = belly_data.sound_volume, vary = 1, falloff = VORE_SOUND_FALLOFF, frequency = belly_data.noise_freq, pref_toggle = "eating_noises")

	if(!owner.ckey && escape_stun)
		owner.Stun(escape_stun)

	return 1

// Actually perform the mechanics of devouring the tasty prey.
// The purpose of this method is to avoid duplicate code, and ensure that all necessary
// steps are taken.
/obj/belly/proc/nom_atom(atom/movable/prey, mob/user)
	if(ismob(prey))
		var/mob/mob_prey = prey
		if(owner.stat == DEAD)
			return
		if(mob_prey.buckled)
			mob_prey.buckled.unbuckle_mob()
		/*if(mob_prey.ckey)
			GLOB.prey_eaten_roundstat++
			if(owner.mind)
				owner.mind.vore_prey_eaten++*/

	prey.forceMove(src)
	owner.updateVRPanel()

	for(var/mob/living/M in contents)
		M.updateVRPanel()

// new procs for handling digestion damage as a total rather than per-type
// Returns the current total digestion damage per tick of a belly.
/obj/belly/proc/get_total_digestion_damage()
	return (belly_data.digest_brute + belly_data.digest_burn + belly_data.digest_oxy + belly_data.digest_tox + belly_data.digest_clone)

// Returns the remaining 'budget' of digestion damage between the current and the maximum.
/obj/belly/proc/get_unused_digestion_damage()
	return max(belly_data.digest_max - get_total_digestion_damage(), 0)

/obj/belly/proc/set_zero_digestion_damage()
	belly_data.digest_brute = 0
	belly_data.digest_burn = 0
	belly_data.digest_oxy = 0
	belly_data.digest_tox = 0
	belly_data.digest_clone = 0
	return

// Handle the death of a mob via digestion.
// Called from the process_Life() methods of bellies that digest prey.
// Default implementation calls M.death() and removes from internal contents.
// Indigestable items are removed, and M is deleted.
/obj/belly/proc/digestion_death(mob/living/M)
	digested_prey_count++
	log_attack("[key_name(owner)] digested [key_name(M)] in [get_belly_name()]") // OV Edit: JSON Logging

	// If digested prey is also a pred... anyone inside their bellies gets moved up.
	if(is_vore_predator(M))
		SSinventory_return.preserve_or_eject_belly_contents(M)	//OV EDIT - Preserve any unaccounted for belly contents before releasing things

	//Drop all items into the belly.
	//if(CONFIG_GET(flag/items_survive_digestion))
	if(belly_data.mode_flags & DM_FLAG_STRIP_DIGEST && M.client?.prefs_vr.strip_pref)		//OV ADD START - INVENTORY RETURN PORT FROM RS#1261
		SSinventory_return.catalogue_full_inventory(M)
	else
		SSinventory_return.digest_inventory_preserve(M)	//OV ADD END
	var/Itemlist = M.get_equipped_items(TRUE)
	Itemlist += M.held_items
	for(var/obj/item/W in Itemlist)
		M.dropItemToGround(W,TRUE)
		if(belly_data.contaminates)
			W.gurgle_contaminate(contents, belly_data.contamination_flavor, belly_data.contamination_color) //We do an initial contamination pass to get stuff ike IDs wet.
		if(belly_data.item_digest_mode == IM_HOLD)
			items_preserved |= W
		else if(belly_data.item_digest_mode == IM_DIGEST_FOOD && !(istype(W,/obj/item/reagent_containers/food) || istype(W,/obj/item/organ)))
			items_preserved |= W

	//Reagent transfer
	if(ishuman(owner))
		var/mob/living/carbon/human/Pred = owner
		if(ishuman(M))
			var/mob/living/carbon/human/Prey = M
			//Prey.reagents.del_reagent(REAGENT_ID_NUMBENZYME) //OV Edit - Not A Real Reagent Sire
			Prey.reagents.trans_to(Pred.reagents, Prey.reagents.total_volume, 0.5) // Copy=TRUE because we're deleted anyway
			Prey.reagents.trans_to(Pred.reagents, Prey.reagents.total_volume, 0.5) // Therefore don't bother spending cpu
			//Don't need this stuff in our reagentseam.
			Prey.reagents.del_reagent(REAGENT_ID_STOMACID)
			Prey.reagents.del_reagent(REAGENT_ID_DIETSTOMACID)
			Prey.reagents.trans_to(Pred.reagents, Prey.reagents.total_volume, 0.5) // On updating the prey's reagents
		else if(M.reagents)
			//Don't need this stuff in our reagentseam.
			M.reagents.del_reagent(REAGENT_ID_STOMACID)
			M.reagents.del_reagent(REAGENT_ID_DIETSTOMACID)
			M.reagents.trans_to(Pred.reagents, M.reagents.total_volume, 0.5)

	//Incase they have the loop going, let's double check to stop it.
	M.stop_sound_channel(CHANNEL_PREYLOOP)
	if(M.IsPetrified())
		M.petrification_statue_death("digested", owner)
	M.set_light(0)

	SEND_SIGNAL(M, COMSIG_LIVING_DEATH, FALSE) //Should smooth some things out, especially with summons and other things that take you out of your body.
	SEND_SIGNAL(M, COMSIG_MOB_DIGESTION_DEATH, src, owner)
	M.reset_view(null)
	M.clear_fullscreen("belly")
	M.previewing_belly = null

	var/sfx
	if(!belly_data.fancy_vore)
		sfx = sound(get_sfx("classic_death_sounds"))
	else
		sfx = sound(get_sfx("fancy_death_prey"))

	playsound(src, sfx, vary = 1, vol = 75, falloff = VORE_SOUND_FALLOFF, frequency = belly_data.noise_freq, pref_toggle = "digestion_noises")

	var/mob/dead/observer/G = M.ghostize(TRUE) // Make sure they're out, so we can copy attack logs and such.
	if(G)
		G.forceMove(owner)
		G.vore_death = TRUE //OV ADD
		M.forceMove(G)
		if(G.client && G.client.prefs.digestion_noises)
			SEND_SOUND(G, sfx)
	else
		qdel(M)


// Handle a mob being absorbed
/obj/belly/proc/absorb_living(mob/living/M)
	M.absorbed = TRUE
	if(M.ckey)
		handle_absorb_langs(M, owner)
		//GLOB.prey_absorbed_roundstat++

	to_chat(M, span_notice("[belly_format_string(belly_data.absorb_messages_prey, M, use_absorbed_count = TRUE)]"))
	to_chat(owner, span_notice("[belly_format_string(belly_data.absorb_messages_owner, M, use_absorbed_count = TRUE)]"))
	if(M.noisy) //Mute drained absorbee hunger if enabled.
		M.noisy = FALSE

	if(ishuman(M) && ishuman(owner))
		var/mob/living/carbon/human/Prey = M
		var/mob/living/carbon/human/Pred = owner
		//Reagent sharing for absorbed with pred - Copy so both pred and prey have these reagents.
		Prey.reagents.del_reagent(REAGENT_ID_STOMACID)
		Prey.reagents.del_reagent(REAGENT_ID_DIETSTOMACID)
		Prey.reagents.trans_to(Pred.reagents, Prey.reagents.total_volume)
		// TODO - Find a way to make the absorbed prey share the effects with the pred.
		// Currently this is infeasible because reagent containers are designed to have a single my_atom, and we get
		// problems when A absorbs B, and then C absorbs A,  resulting in B holding onto an invalid reagent container.
		//Pred.changeling_obtain_dna(Prey) //We don't have Changelings in Caustic!

	//This is probably already the case, but for sub-prey, it won't be.
	if(M.loc != src)
		M.forceMove(src)

	if(ismob(M)) //Not entirely sure what this is for? Was removed in recent Chomp Code. Or added here?
		var/mob/ourmob = M
		ourmob.reset_view(owner)

	//Seek out absorbed prey of the prey, absorb them too.
	//This in particular will recurse oddly because if there is absorbed prey of prey of prey...
	//it will just move them up one belly. This should never happen though since... when they were
	//absobred, they should have been absorbed as well!
	for(var/obj/belly/B as anything in M.vore_organs)
		for(var/mob/living/Mm in B)
			if(Mm.absorbed)
				absorb_living(Mm)

	if(belly_data.absorbed_desc)
		//Replace placeholder vars
		to_chat(M, span_notice(span_bold("[belly_format_string(belly_data.absorbed_desc, M)]")))

	//Update owner
	owner.updateVRPanel()
	// Finally, if they're to be sent to a special pudge belly, send them there
	if(belly_data.transferlocation_absorb)
		var/obj/belly/dest_belly
		for(var/obj/belly/B as anything in owner.vore_organs)
			if(B.belly_data.name == belly_data.transferlocation_absorb)
				dest_belly = B
				break
		if(!dest_belly)
			to_chat(owner, span_warning("Something went wrong with your belly transfer settings. Your <b>[get_belly_name()]</b> has had its transfer location cleared as a precaution."))
			belly_data.transferlocation_absorb = null
			return

		transfer_contents(M, dest_belly)

// Handle a mob being unabsorbed
/obj/belly/proc/unabsorb_living(mob/living/M)
	M.absorbed = FALSE
	handle_absorb_langs(M, owner)
	to_chat(M, span_notice(belly_format_string(belly_data.unabsorb_messages_prey, M, use_absorbed_count = TRUE)))
	to_chat(owner, span_notice(belly_format_string(belly_data.unabsorb_messages_owner, M, use_absorbed_count = TRUE)))

	if(belly_data.desc)
		to_chat(M, span_notice(span_bold("[belly_format_string(belly_data.desc, M)]")))

	//Update owner
	owner.updateVRPanel()

/////////////////////////////////////////////////////////////////////////
/obj/belly/proc/handle_absorb_langs()
	owner.absorb_langs()

////////////////////////////////////////////////////////////////////////


//Digest a single item
//Receives a return value from digest_act that's how much nutrition
//the item should be worth
/obj/belly/proc/digest_item(obj/item/item, touchable_amount)
	var/digested = item.digest_act(src, touchable_amount)
	if(digested == FALSE)
		items_preserved |= item
	else
		owner_adjust_nutrition((belly_data.nutrition_percent / 100) * 5 * digested * 10) //This * 10 at the end is only in our code, not Chomps?
		digested = TRUE
	return digested

//Determine where items should fall out of us into.
//Typically just to the owner's location.
/obj/belly/drop_location()
	return owner.drop_location()

//Yes, it's ""safe"" to drop items here
/obj/belly/AllowDrop()
	return TRUE

/obj/belly/onDropInto(atom/movable/AM)
	return null

/obj/belly/proc/get_mobs_and_objs_in_belly()
	var/list/see = list()
	var/list/belly_mobs = list()
	see["mobs"] = belly_mobs
	var/list/belly_objs = list()
	see["objs"] = belly_objs
	for(var/mob/living/L in loc.contents)
		belly_mobs |= L
	for(var/obj/O in loc.contents)
		belly_objs |= O

	return see

//Transfers contents from one belly to another
/obj/belly/proc/transfer_contents(atom/movable/content, obj/belly/target, silent = 0)
	if(!(content in src) || !istype(target))
		return
	content.belly_cycles = 0
	var/old_entrance_logs = target.belly_data.entrance_logs
	if(silent)
		target.belly_data.entrance_logs = FALSE
	content.forceMove(target)
	target.belly_data.entrance_logs = old_entrance_logs
	if(isitem(content))
		var/obj/item/I = content
		//if(istype(I,/obj/item/card/id))
		//	I.gurgle_contaminate(target.contents, target.contamination_flavor, target.contamination_color)
		if(I.gurgled && target.belly_data.contaminates)
			wash_obj(I, CLEAN_MEDIUM)
			I.gurgle_contaminate(target.contents, target.belly_data.contamination_flavor, target.belly_data.contamination_color)
	items_preserved -= content
	if(!silent)
		handle_visual_update()

/obj/belly/proc/handle_visual_update()
	owner.updateVRPanel()
	for(var/mob/living/M in contents)
		M.updateVRPanel()

//Autotransfer belly lookup
/obj/belly/proc/compile_autotransfer_bellies()
	var/list/primary_bellies = list()
	var/list/secondary_bellies = list()

	var/list/primary_locations = belly_data.autotransferextralocation.Copy()
	primary_locations += belly_data.autotransferlocation
	var/list/secondary_locations = belly_data.autotransferextralocation_secondary.Copy()
	secondary_locations += belly_data.autotransferlocation_secondary
	for(var/obj/belly/B in owner.vore_organs)
		if(B.belly_data.name in primary_locations)
			primary_bellies += B
		if(B.belly_data.name in secondary_locations)
			secondary_bellies += B

	if(!length(primary_bellies) && !length(secondary_bellies))
		return null

	return list("primary" = primary_bellies, "secondary" = secondary_bellies)

//Autotransfer callback
/obj/belly/proc/check_autotransfer(var/atom/movable/prey, var/list/transfer_locations)
	if(!(prey in contents) || !prey.autotransferable)
		return FALSE
	var/obj/belly/dest_belly
	if(length(transfer_locations["secondary"]))
		if(belly_data.autotransferlocation_secondary && prob(belly_data.autotransferchance_secondary))
			if(ismob(prey) && autotransfer_filter(prey, belly_data.autotransfer_secondary_whitelist, belly_data.autotransfer_secondary_blacklist))
				dest_belly = pick(transfer_locations["secondary"])
			if(isitem(prey) && autotransfer_filter(prey, belly_data.autotransfer_secondary_whitelist_items, belly_data.autotransfer_secondary_blacklist_items))
				dest_belly = pick(transfer_locations["secondary"])
	if(length(transfer_locations["primary"]))
		if(belly_data.autotransferlocation && prob(belly_data.autotransferchance))
			if(ismob(prey) && autotransfer_filter(prey, belly_data.autotransfer_whitelist, belly_data.autotransfer_blacklist))
				dest_belly = pick(transfer_locations["primary"])
			if(isitem(prey) && autotransfer_filter(prey, belly_data.autotransfer_whitelist_items, belly_data.autotransfer_blacklist_items))
				dest_belly = pick(transfer_locations["primary"])
	if(!dest_belly) // Didn't transfer, so wait before retrying
		prey.belly_cycles = 0
		return FALSE
	if(ismob(prey))
		var/autotransfer_owner_message
		var/autotransfer_prey_message
		var/dest_belly_name = dest_belly.belly_data.name
		if(dest_belly_name == belly_data.autotransferlocation)
			autotransfer_owner_message = span_warning(belly_format_string(belly_data.primary_autotransfer_messages_owner, prey, dest = dest_belly_name))
			autotransfer_prey_message = span_warning(belly_format_string(belly_data.primary_autotransfer_messages_prey, prey, dest = dest_belly_name))
		else
			autotransfer_owner_message =  span_warning(belly_format_string(belly_data.secondary_autotransfer_messages_owner, prey, dest = dest_belly_name))
			autotransfer_prey_message = span_warning(belly_format_string(belly_data.secondary_autotransfer_messages_prey, prey, dest = dest_belly_name))

		to_chat(prey, autotransfer_prey_message)
		if(belly_data.entrance_logs)
			to_chat(owner, autotransfer_owner_message)

	transfer_contents(prey, dest_belly, TRUE)
	return TRUE

//Autotransfer filter
/obj/belly/proc/autotransfer_filter(var/atom/movable/prey, var/whitelist, var/blacklist)
	if(ismob(prey))
		if(blacklist & autotransfer_flags_list["Absorbed"])
			if(isliving(prey))
				var/mob/living/L = prey
				if(L.absorbed) return FALSE
		if(blacklist != 2) // Default is 2 for Absorbed, if it's not 2, check everything else
			if(blacklist & autotransfer_flags_list["Creatures"])
				if(isliving(prey)) return FALSE
			if(blacklist & autotransfer_flags_list["Carbon"])
				if(iscarbon(prey)) return FALSE
			if(blacklist & autotransfer_flags_list["Mobs"])
				if(istype(prey, /mob/living/simple_animal)) return FALSE
			if(blacklist & autotransfer_flags_list["Mice"])
				if(ismouse(prey)) return FALSE
			if(blacklist & autotransfer_flags_list["Dead"])
				if(isliving(prey))
					var/mob/living/L = prey
					if(L.stat == DEAD) return FALSE
			if(blacklist & autotransfer_flags_list["Digestable Creatures"])
				if(isliving(prey))
					var/mob/living/L = prey
					if(L.digestable) return FALSE
			if(blacklist & autotransfer_flags_list["Absorbable Creatures"])
				if(isliving(prey))
					var/mob/living/L = prey
					if(L.absorbable) return FALSE
			if(blacklist & autotransfer_flags_list["Full Health"])
				if(isliving(prey))
					var/mob/living/L = prey
					if((L.getOxyLoss() + L.getToxLoss() + L.getFireLoss() + L.getBruteLoss() + L.getCloneLoss()) == 0) return FALSE
		if(whitelist == 0) return TRUE
		if(whitelist & autotransfer_flags_list["Creatures"])
			if(isliving(prey)) return TRUE
		if(whitelist & autotransfer_flags_list["Absorbed"])
			if(isliving(prey))
				var/mob/living/L = prey
				if(L.absorbed) return TRUE
		if(whitelist & autotransfer_flags_list["Carbon"])
			if(iscarbon(prey)) return TRUE
		if(whitelist & autotransfer_flags_list["Mobs"])
			if(istype(prey, /mob/living/simple_animal)) return TRUE
		if(whitelist & autotransfer_flags_list["Mice"])
			if(ismouse(prey)) return TRUE
		if(whitelist & autotransfer_flags_list["Dead"])
			if(isliving(prey))
				var/mob/living/L = prey
				if(L.stat == DEAD) return TRUE
		if(whitelist & autotransfer_flags_list["Digestable Creatures"])
			if(isliving(prey))
				var/mob/living/L = prey
				if(L.digestable) return TRUE
		if(whitelist & autotransfer_flags_list["Absorbable Creatures"])
			if(isliving(prey))
				var/mob/living/L = prey
				if(L.absorbable) return TRUE
		if(whitelist & autotransfer_flags_list["Full Health"])
			if(isliving(prey))
				var/mob/living/L = prey
				if((L.getOxyLoss() + L.getToxLoss() + L.getFireLoss() + L.getBruteLoss() + L.getCloneLoss()) == 0) return TRUE
	else
		if(blacklist & autotransfer_flags_list_items["Items"])
			if(isitem(prey)) return FALSE
		if(blacklist & autotransfer_flags_list_items["Trash"])
			if(istype(prey, /obj/item/trash)) return FALSE
		if(blacklist & autotransfer_flags_list_items["Eggs"])
			if(istype(prey, /obj/item/vore_egg)) return FALSE
		/*if(blacklist & autotransfer_flags_list_items["Remains"])
			if(istype(prey, /obj/item/digestion_remains)) return FALSE*/
		if(blacklist & autotransfer_flags_list_items["Indigestible Items"])
			if(prey in items_preserved) return FALSE
		/*if(blacklist & autotransfer_flags_list_items["Recyclable Items"])
			if(isitem(prey))
				var/obj/item/I = prey
				if(I.matter) return FALSE*/
		if(blacklist & autotransfer_flags_list_items["Ores"])
			if(istype(prey, /obj/item/rogueore)) return FALSE
		if(blacklist & autotransfer_flags_list_items["Clothes and Bags"])
			if(istype(prey, /obj/item/clothing) || istype(prey, /obj/item/storage)) return FALSE
		if(blacklist & autotransfer_flags_list_items["Food"])
			if(istype(prey, /obj/item/reagent_containers/food)) return FALSE
		if(whitelist == 0) return TRUE
		if(whitelist & autotransfer_flags_list_items["Items"])
			if(isitem(prey)) return TRUE
		if(whitelist & autotransfer_flags_list_items["Trash"])
			if(istype(prey, /obj/item/trash)) return TRUE
		if(whitelist & autotransfer_flags_list_items["Eggs"])
			if(istype(prey, /obj/item/vore_egg)) return TRUE
		/*if(whitelist & autotransfer_flags_list_items["Remains"])
			if(istype(prey, /obj/item/digestion_remains)) return TRUE*/
		if(whitelist & autotransfer_flags_list_items["Indigestible Items"])
			if(prey in items_preserved) return TRUE
		/*if(whitelist & autotransfer_flags_list_items["Recyclable Items"])
			if(isitem(prey))
				var/obj/item/I = prey
				if(I.matter) return TRUE*/
		if(whitelist & autotransfer_flags_list_items["Ores"])
			if(istype(prey, /obj/item/rogueore)) return TRUE
		if(whitelist & autotransfer_flags_list_items["Clothes and Bags"])
			if(istype(prey, /obj/item/clothing) || istype(prey, /obj/item/storage)) return TRUE
		if(whitelist & autotransfer_flags_list_items["Food"])
			if(istype(prey, /obj/item/reagent_containers/food)) return TRUE
	return FALSE

// Belly copies and then returns the copy
// Needs to be updated for any var changes
/obj/belly/proc/copy(mob/new_owner)
	var/obj/belly/dupe = new /obj/belly(new_owner)
	dupe.belly_data = belly_data.clone()
	return dupe

/obj/belly/container_resist(mob/M)
	return relay_resist(M)

/*/obj/item/debris_pack/digested
	name = "digested material"
	desc = "Some thoroughly digested mass of ... something. Might be useful for recycling."
	icon = 'icons/obj/recycling.dmi'
	icon_state = "matdust"
	color = "#664330"
	w_class = ITEMSIZE_SMALL*/

//Was commented out previously, will keep it this way for now
/obj/belly/proc/recycle(var/obj/item/O)/*
	if(!recycling || (!LAZYLEN(O.matter) && !istype(O, /obj/item/ore)))
		return FALSE
	if(istype(O, /obj/item/ore))
		var/obj/item/ore/ore = O
		for(var/obj/item/ore_chunk/C in contents)
			if(istype(C))
				C.stored_ore[ore.material]++
				return TRUE
		var/obj/item/ore_chunk/newchunk = new /obj/item/ore_chunk(src)
		newchunk.stored_ore[ore.material]++
		return TRUE
	else
		var/list/modified_mats = list()
		var/trash = 1
		if(istype(O,/obj/item/trash))
			trash = 5
		if(istype(O,/obj/item/stack))
			var/obj/item/stack/S = O
			trash = S.amount
		for(var/mat in O.matter)
			modified_mats[mat] = O.matter[mat] * trash
		for(var/obj/item/debris_pack/digested/D in contents)
			if(istype(D))
				for(var/mat in modified_mats)
					D.matter[mat] += modified_mats[mat]
				if(O.w_class > D.w_class)
					D.w_class = O.w_class
				if(O.possessed_voice && O.possessed_voice.len)
					for(var/mob/living/voice/V in O.possessed_voice)
						D.inhabit_item(V, null, V.tf_mob_holder)
						qdel(V)
					O.possessed_voice = list()
				return TRUE
		var/obj/item/debris_pack/digested/D = new /obj/item/debris_pack/digested(src, modified_mats)
		if(O.possessed_voice && O.possessed_voice.len)
			for(var/mob/living/voice/V in O.possessed_voice)
				D.inhabit_item(V, null, V.tf_mob_holder)
				qdel(V)
			O.possessed_voice = list()
	return TRUE
*/
/obj/belly/proc/owner_adjust_nutrition(var/amount = 0)
	/*if(storing_nutrition && amount > 0)
		for(var/obj/item/reagent_containers/food/rawnutrition/R in contents)
			if(istype(R))
				R.stored_nutrition += amount
				return
		var/obj/item/reagent_containers/food/rawnutrition/NR = new /obj/item/reagent_containers/food/rawnutrition(src)
		NR.stored_nutrition += amount
		return
	else*/
	owner.adjust_nutrition(amount)
/* //Similarly these were also commented out? Likely part of the recycling?
/obj/item/reagent_containers/food/rawnutrition
	name = "raw nutrition"
	desc = "A nutritious pile of converted mass ready for consumption."
	icon = 'icons/obj/recycling.dmi'
	icon_state = "matdust"
	color = "#664330"
	w_class = ITEMSIZE_SMALL
	var/stored_nutrition = 0

/obj/item/reagent_containers/food/rawnutrition/standard_feed_mob(var/mob/user, var/mob/target)
	if(isliving(target))
		var/mob/living/L = target
		L.nutrition += stored_nutrition
		stored_nutrition = 0
		qdel(src)
		return
	.=..()*/

// Updates the belly_surrounding list variable. Called in bellymodes_vr.dm
/obj/belly/proc/update_belly_surrounding()
	if(!contents.len)
		belly_surrounding = list()
		return
	belly_surrounding = get_belly_surrounding(contents)

// Recursive proc that returns all living mobs directly and indirectly inside a belly
// This can also be called more generically to get all living mobs not in bellies within any contents list
/obj/belly/proc/get_belly_surrounding(var/list/C)
	var/list/surrounding = list()
	for(var/thing in C)
		if(istype(thing,/mob/living))
			var/mob/living/L = thing
			surrounding.Add(L)
			surrounding.Add(get_belly_surrounding(L.contents))
		if(istype(thing,/obj/item))
			var/obj/item/I = thing
			surrounding.Add(get_belly_surrounding(I.contents))
	return surrounding

/obj/belly/proc/effective_emote_hearers()
	. = list(loc)
	for(var/atom/movable/AM as anything in contents)
		//if(AM.atom_flags & ATOM_HEAR)
		. += AM

/obj/belly/proc/get_belly_name(original)
	if(original)
		return belly_data.display_name ? belly_data.display_name : belly_data.name
	return belly_data.display_name ? lowertext(belly_data.display_name) : lowertext(belly_data.name)

/obj/belly/proc/toggle_displayed_message_flags(flags_to_set)
	belly_data.displayed_message_flags ^= flags_to_set

#undef MAX_ENTRY_MESSAAGES
#undef ENTRY_MESSAGE_INTERVAL
