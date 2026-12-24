///////CONSOLIDATION CONTINUITY
// Companion to item_tf.dm. When a consolidated object is turned into something else (cooking, crafting, smithing, weaving,
// brewing, farming, butchering, breaking into debris or ash), its players move into the result. When it is destroyed with
// nothing made from it (eaten, drunk, spilled, burned as fuel, sold, crop failure), they die, as before.
//
// How a result is found, in order (rescue_consolidated): the machine the object was being fed into; a new item or structure
// made on the same tile in the same tick; the item the object was being used on; the liquid in the container it was in; a
// bundle it was added to; failing all that, an invisible holder waits one tick for a result made just after the deletion.
//
// Occupants: an object can hold several consolidated players. mob_possession is the main one (what older code checks);
// consolidation_extras holds the rest. Everyone in an object moves together.
//
// Stock: some production absorbs an item into a quantity rather than a new item (liquid in a pot, thread on a loom, crops
// in a keg, compost, a planted crop, an animal's meal). The players then live in the object holding the stock and follow
// the next item made from it. A machine opts in by listing consolidation_stock_outputs and marking items fed to it with
// consolidation_mark_fed().
//
// Animals: an item fed to livestock becomes the animal's meal, which follows the animal as it grows up and passes into
// what the animal produces (eggs, milk, wool, butchered cuts). A player in a hatching egg goes into the chick.
//
// Upstream code is untouched apart from the existing OV hooks (speech, emotes, examine, OOC escape), which ask the object
// whether a mob is one of its occupants and what it is called. mob_possession moved from /obj/item to /obj so structures
// can hold players.
//
// Known gap: a dormancy flaw player whose bound item is processed moves into the result, but the flaw still points at the
// deleted item, so they cannot revert to their body afterwards.
// Known gap: dormancy only knows about the main occupant. A dormant player entering an item overwrites whoever was the
// main occupant there.
// Known gap: if two things are made on the same tile in the same tick, the players may follow the wrong one.

GLOBAL_LIST_EMPTY(consolidation_stock_holders)

/obj
	/// The main consolidated player living in this object, if any.
	var/mob/living/mob_possession = null
	/// Further consolidated players sharing this object.
	var/list/consolidation_extras
	/// world.time this object was created. Used to find what a consolidated object was just turned into.
	var/consolidation_birth = 0
	/// The main occupant at the time the occupants became this object's stock. Only counts while they are still the main
	/// occupant, so a stale value never applies to someone consolidated here later.
	var/mob/living/consolidation_stock
	/// Opt-in for objects that hold a stock: the item types made from it, which the occupants follow out.
	var/list/consolidation_stock_outputs
	/// What the occupants are called while they are a non-liquid stock in this object (thread, brew, crop).
	var/consolidation_stock_name
	/// TRUE if occupants released from this stock into a liquid container become the liquid (a keg filling bottles).
	var/consolidation_outputs_liquid = FALSE
	/// Object that receives this object's occupants if it is used up right now, such as a machine it is being fed into.
	var/obj/consolidation_fallback
	/// Weak reference to the container this object last left, and when. Cooking moves ingredients out of the pot just before deleting them.
	var/datum/weakref/consolidation_last_container
	var/consolidation_left_at = -1
	/// Set while a check for an emptied liquid stock is queued.
	var/consolidation_empty_pending = FALSE
	/// Item this item is being used on right now. If this item is used up with nothing new made, its players join that one.
	var/obj/item/consolidation_absorber
	/// How far from this stock holder a new output can be made and still take the players (0 = same tile).
	var/consolidation_stock_reach = 0

/obj/item/Initialize(mapload)
	. = ..()
	consolidation_birth = world.time
	if(!mapload && length(GLOB.consolidation_stock_holders))
		consolidation_take_from_stock()

/obj/structure/Initialize(mapload)
	. = ..()
	consolidation_birth = world.time

/obj/item/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(mob_possession && isobj(OldLoc))
		consolidation_last_container = WEAKREF(OldLoc)
		consolidation_left_at = world.time

///////Occupants

/// All consolidated players inside this object, main first. Drops anyone who has left, and promotes an extra if the main left.
/obj/proc/consolidation_occupants()
	for(var/mob/living/extra as anything in consolidation_extras?.Copy())
		if(QDELETED(extra) || extra.loc != src)
			consolidation_extras -= extra
	if(length(consolidation_extras) && (!mob_possession || QDELETED(mob_possession) || mob_possession.loc != src))
		var/carry_stock = consolidation_stock && consolidation_stock == mob_possession
		mob_possession = consolidation_extras[1]
		consolidation_extras -= mob_possession
		if(carry_stock)
			consolidation_stock = mob_possession
	if(!length(consolidation_extras))
		consolidation_extras = null
	. = list()
	if(mob_possession && !QDELETED(mob_possession) && mob_possession.loc == src)
		. += mob_possession
	if(consolidation_extras)
		. += consolidation_extras

/obj/proc/has_consolidation_occupants()
	return length(consolidation_occupants()) > 0

/// Used by the OV speech, emote and OOC escape hooks.
/obj/proc/is_consolidation_occupant(mob/living/the_mob)
	if(!the_mob)
		return FALSE
	return the_mob == mob_possession || (the_mob in consolidation_extras)

/obj/proc/add_consolidation_occupant(mob/living/the_mob)
	if(!mob_possession || QDELETED(mob_possession) || mob_possession.loc != src)
		mob_possession = the_mob
	else if(the_mob != mob_possession)
		LAZYOR(consolidation_extras, the_mob)

/obj/proc/remove_consolidation_occupant(mob/living/the_mob)
	var/was_stock = the_mob && consolidation_stock == the_mob
	if(the_mob == mob_possession)
		mob_possession = null
	else
		LAZYREMOVE(consolidation_extras, the_mob)
	if(!has_consolidation_occupants())
		clear_consolidation()
		return
	// The stock record follows whoever is the main occupant now, so it never points at someone who left.
	if(was_stock)
		consolidation_stock = mob_possession

/// Forgets every occupant without moving them.
/obj/proc/clear_consolidation()
	mob_possession = null
	consolidation_extras = null
	consolidation_stock = null
	GLOB.consolidation_stock_holders -= src

/// TRUE while this object's occupants are the stock it holds.
/obj/proc/is_stock_player()
	return mob_possession && consolidation_stock == mob_possession && has_consolidation_occupants()

/// Kills every occupant: the object was used up with nothing made from it.
/obj/proc/consolidation_kill_all()
	var/list/doomed = consolidation_occupants()
	clear_consolidation()
	for(var/mob/living/the_mob as anything in doomed)
		if(!QDELETED(the_mob))
			qdel(the_mob)

/// TRUE if this object, or anything inside it, holds a consolidated player.
/obj/proc/holds_consolidated_player()
	if(has_consolidation_occupants())
		return TRUE
	for(var/obj/thing in GetAllContents())
		if(thing != src && thing.has_consolidation_occupants())
			return TRUE
	return FALSE

/// Kills the occupants of this object and of anything inside it.
/obj/proc/consolidation_kill_everything_inside()
	for(var/obj/thing in GetAllContents())
		thing.consolidation_kill_all()

///////Presentation

/// What the stock is called (porridge, thread), or null if the occupants are not the stock.
/obj/proc/consolidation_stock_label()
	if(!is_stock_player())
		return
	if(consolidation_stock_name)
		return consolidation_stock_name
	var/liquid = reagents?.get_master_reagent_name()
	if(liquid)
		return lowertext(liquid)

/// Name used for speech, emotes and examine. Reads as the stock while the occupants are the stock.
/obj/proc/consolidation_display_name()
	var/label = consolidation_stock_label()
	if(label)
		return "the [label]"
	return "[src]"

/obj/proc/consolidation_alive_line()
	var/label = consolidation_stock_label()
	if(label)
		return "<br>There is something unusually <b>ALIVE</b> about this [label]."
	return "<br>There is something unusually <b>ALIVE</b> about this."

/obj/GetVoice()
	if(is_stock_player())
		return consolidation_display_name()
	return ..()

/obj/structure/examine(mob/user)
	. = ..()
	if(has_consolidation_occupants())
		. += consolidation_alive_line()

/obj/machinery/examine(mob/user)
	. = ..()
	if(has_consolidation_occupants())
		. += consolidation_alive_line()

///////Watching for deletion
// Each player listens for the object they are inside being deleted. The announcement comes before any of the object's own
// clean-up, so they are rescued before food dumps them on the floor or a hearth sets them alight.
// A separate listener object is used so this never replaces another listener the player has on that object.

/mob/living
	var/datum/consolidation_watch/consolidation_watch

/mob/living/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(isobj(loc))
		if(!consolidation_watch)
			consolidation_watch = new(src)
		consolidation_watch.watch(loc)
	else if(consolidation_watch)
		consolidation_watch.watch(null)

/mob/living/Destroy()
	QDEL_NULL(consolidation_watch)
	// Deleted while inside an object (admin delete, death by other means): leave no references behind in it.
	if(isobj(loc))
		var/obj/holder = loc
		holder.remove_consolidation_occupant(src)
	return ..()

/datum/consolidation_watch
	var/mob/living/owner
	var/obj/watched

/datum/consolidation_watch/New(mob/living/the_owner)
	owner = the_owner

/datum/consolidation_watch/Destroy()
	watch(null)
	owner = null
	return ..()

/datum/consolidation_watch/proc/watch(obj/target)
	if(watched == target)
		return
	if(watched)
		UnregisterSignal(watched, COMSIG_PARENT_QDELETING)
	watched = target
	if(watched)
		RegisterSignal(watched, COMSIG_PARENT_QDELETING, PROC_REF(on_watched_deleting))

/datum/consolidation_watch/proc/on_watched_deleting(obj/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	watched = null
	if(owner && owner.loc == source && source.is_consolidation_occupant(owner))
		source.rescue_consolidated()

///////Hand-off

/// Moves all occupants into target, joining anyone already there. Returns TRUE on success.
/obj/proc/pass_consolidation(obj/target, stock = FALSE)
	if(!istype(target) || target == src || QDELETED(target))
		return FALSE
	var/list/movers = consolidation_occupants()
	if(!length(movers))
		return FALSE
	var/target_was_empty = !target.has_consolidation_occupants()
	clear_consolidation()
	for(var/mob/living/the_mob as anything in movers)
		the_mob.forceMove(target)
		target.add_consolidation_occupant(the_mob)
	if(target_was_empty)
		var/make_stock = stock || length(target.consolidation_stock_outputs) || istype(target, /obj/item/natural/bundle)
		target.consolidation_stock = make_stock ? target.mob_possession : null
	if(target.is_stock_player() && length(target.consolidation_stock_outputs))
		GLOB.consolidation_stock_holders |= target
	var/message = target.consolidation_flow_message()
	for(var/mob/living/the_mob as anything in movers)
		to_chat(the_mob, span_notice(message))
	return TRUE

/// What players are told when they flow into this object.
/obj/proc/consolidation_flow_message()
	return "Your lux flows into [consolidation_display_name()]."

/// Called when a consolidated object is about to be deleted. Finds what it became, or holds the players for a tick to look again.
/obj/proc/rescue_consolidated()
	if(!has_consolidation_occupants())
		return
	var/obj/fallback = consolidation_fallback
	consolidation_fallback = null
	GLOB.consolidation_stock_holders -= src
	if(fallback && pass_consolidation(fallback, length(fallback.consolidation_stock_outputs)))
		return
	var/obj/item/absorber = consolidation_absorber
	consolidation_absorber = null
	var/turf/our_turf = get_turf(src)
	var/obj/container = (consolidation_left_at == world.time) ? consolidation_last_container?.resolve() : null
	var/obj/old_place = isobj(loc) ? loc : null
	if(our_turf && pass_consolidation(find_consolidation_successor(our_turf, world.time, src, list(container, old_place, absorber))))
		return
	// Used up on another item (butter on corn, an egg cracked into a bowl, herbs packed into a pipe): join that item,
	// as its liquid if it is a container holding liquid.
	if(absorber && !QDELETED(absorber))
		var/as_liquid = length(absorber.consolidation_stock_outputs) || (absorber.reagents?.total_volume && !istype(absorber, /obj/item/reagent_containers/food))
		if(pass_consolidation(absorber, as_liquid))
			return
	if(!our_turf)
		return
	// Cooked, ground or brewed down into a liquid: the players become the liquid in the pot, mortar or cauldron.
	for(var/obj/liquid_home in list(container, old_place))
		if(liquid_home.reagents?.total_volume && !length(liquid_home.consolidation_stock_outputs) && pass_consolidation(liquid_home, TRUE))
			return
	// Added to a bundle (a fiber onto a bundle of fibers, two bundles combined): the players become part of that bundle.
	if(isitem(src))
		var/obj/item/our_item = src
		if(pass_consolidation(our_item.find_consolidation_bundle(our_turf, list(container, old_place))))
			return
	var/list/movers = consolidation_occupants()
	clear_consolidation()
	new /obj/effect/abstract/consolidation_holder(our_turf, movers, world.time, old_place)

/// Everything a consolidated object may have turned into: inside the extra places, on the turf, one level inside anything
/// on it, and in held hands.
/proc/consolidation_candidates(turf/the_turf, list/extra_places)
	var/list/candidates = list()
	for(var/atom/place as anything in extra_places)
		if(place)
			candidates += place.contents
	if(the_turf)
		for(var/atom/movable/thing as anything in the_turf.contents)
			if(isobj(thing))
				candidates += thing
				candidates += thing.contents
			else if(ismob(thing))
				var/mob/holder = thing
				candidates += holder.held_items
	return candidates

/// Finds an item or structure created at or after `since`, never one of the places the object came from. Prefers an empty one, so
/// several players spread over several results; joins an occupied one only if nothing else was made.
/proc/find_consolidation_successor(turf/the_turf, since, obj/exclude, list/extra_places)
	var/obj/occupied_match
	for(var/obj/candidate in consolidation_candidates(the_turf, extra_places))
		if(candidate == exclude || QDELETED(candidate) || (candidate in extra_places))
			continue
		if(isitem(candidate))
			var/obj/item/candidate_item = candidate
			if(candidate_item.item_flags & ABSTRACT)
				continue
		else if(!isstructure(candidate))
			continue
		if(candidate.consolidation_birth < since)
			continue
		if(!candidate.has_consolidation_occupants())
			return candidate
		if(!occupied_match)
			occupied_match = candidate
	return occupied_match

/// A bundle nearby that this item could have just been added to: one of its kind, or of the same kind if it is a bundle.
/obj/item/proc/find_consolidation_bundle(turf/the_turf, list/extra_places)
	var/our_kind = type
	if(istype(src, /obj/item/natural/bundle))
		var/obj/item/natural/bundle/our_bundle = src
		our_kind = our_bundle.stacktype
	for(var/obj/item/natural/bundle/candidate in consolidation_candidates(the_turf, extra_places))
		if(candidate == src || QDELETED(candidate) || !candidate.stacktype)
			continue
		if(ispath(our_kind, candidate.stacktype))
			return candidate

///////Stock: absorbing and releasing

/// Points an item being fed to this object (and anything inside it, such as produce in a sack) at this object, so if it is
/// used up its occupants join this object's stock. Returns the marked items for consolidation_unmark_fed().
/obj/proc/consolidation_mark_fed(obj/item/fed)
	. = list()
	if(!fed)
		return
	for(var/obj/thing in list(fed) + fed.contents)
		if(!thing.consolidation_fallback && thing.has_consolidation_occupants())
			thing.consolidation_fallback = src
			. += thing

/obj/proc/consolidation_unmark_fed(list/marked)
	for(var/obj/thing in marked)
		if(!QDELETED(thing) && thing.consolidation_fallback == src)
			thing.consolidation_fallback = null

/// Called for every new item: if it was made from a stock players live in (cloth from a loom, a bottle from a keg, an egg
/// from a hen), move them into it.
/obj/item/proc/consolidation_take_from_stock()
	var/turf/our_turf = get_turf(src)
	for(var/obj/holder as anything in GLOB.consolidation_stock_holders)
		if(QDELETED(holder) || !holder.is_stock_player())
			GLOB.consolidation_stock_holders -= holder
			continue
		var/turf/holder_turf = get_turf(holder)
		if(!holder_turf || !our_turf || holder_turf.z != our_turf.z || get_dist(holder_turf, our_turf) > holder.consolidation_stock_reach)
			continue
		if(holder.consolidation_accepts_output(src))
			holder.pass_consolidation(src, holder.consolidation_outputs_liquid && istype(src, /obj/item/reagent_containers))
			return

/// TRUE if a newly made item counts as made from this object's stock.
/obj/proc/consolidation_accepts_output(obj/item/made)
	return is_type_in_list(made, consolidation_stock_outputs) || (istype(made, /obj/item/natural/bundle) && consolidation_outputs_include(made:stacktype))

/// TRUE if a type path counts as one of our outputs (used for bundles, which count as what they hold).
/obj/proc/consolidation_outputs_include(made_type)
	if(!ispath(made_type))
		return FALSE
	for(var/path in consolidation_stock_outputs)
		if(ispath(made_type, path))
			return TRUE
	return FALSE

///////Liquids

// Pouring: players who are the liquid follow the last of it into another container.
/datum/reagents/trans_to(obj/target, amount = 1, multiplier = 1, preserve_data = TRUE, no_react = FALSE, mob/transfered_by, remove_blacklisted = FALSE, method = null, show_message = TRUE, round_robin = FALSE, consume_source = TRUE)
	. = ..()
	if(total_volume || !isobj(my_atom))
		return
	var/obj/source = my_atom
	if(!source.is_stock_player() || length(source.consolidation_stock_outputs))
		return
	var/atom/target_atom = target
	if(istype(target, /datum/reagents))
		var/datum/reagents/target_reagents = target
		target_atom = target_reagents.my_atom
	if(isobj(target_atom))
		source.pass_consolidation(target_atom, TRUE)

// A liquid stock that runs out without going into another container (drunk, spilled, splashed, boiled away) kills its players.
// Checked a tick later so a refill or a pour in the same tick is seen first.
/datum/reagents/update_total()
	. = ..()
	if(total_volume || !isobj(my_atom))
		return
	var/obj/holder = my_atom
	if(holder.consolidation_empty_pending || length(holder.consolidation_stock_outputs) || !holder.is_stock_player())
		return
	holder.consolidation_empty_pending = TRUE
	addtimer(CALLBACK(holder, TYPE_PROC_REF(/obj, consolidation_check_empty)), 1)

/obj/proc/consolidation_check_empty()
	consolidation_empty_pending = FALSE
	if(!is_stock_player() || reagents?.total_volume)
		return
	consolidation_kill_all()

///////Crafting, smithing, bundles and stock machines

// Crafting moves ingredients into the finished item. Lift a consolidated ingredient's players up into the result.
/obj/item/CheckParts(list/parts_list, datum/crafting_recipe/R)
	. = ..()
	for(var/obj/item/part in contents)
		if(part.has_consolidation_occupants())
			part.pass_consolidation(src)

// Smithing: an extra bar fed into the workpiece is deleted with nothing new made. Point it at the workpiece for the duration.
/obj/machinery/anvil/attackby(obj/item/W, mob/living/user, params)
	var/obj/item/fed = W
	if(istype(W, /obj/item/rogueweapon/tongs))
		var/obj/item/rogueweapon/tongs/the_tongs = W
		fed = the_tongs.hingot
	var/obj/item/workpiece = hingot
	var/marked = FALSE
	if(fed && workpiece && fed != workpiece && !fed.consolidation_fallback && fed.has_consolidation_occupants())
		fed.consolidation_fallback = workpiece
		marked = TRUE
	. = ..()
	if(marked && !QDELETED(fed))
		fed.consolidation_fallback = null

// Bundles: players who are part of a bundle follow the next single item taken out of it.
/obj/item/natural/bundle/spawn_single(atom/where)
	. = ..()
	if(is_stock_player())
		pass_consolidation(.)

/obj/item/natural/bundle/consolidation_stock_label()
	if(is_stock_player())
		return stackname
	return ..()

// Loom: fiber strung on becomes the loom's thread; the next fiber pulled off or cloth woven takes the players.
/obj/machinery/loom
	consolidation_stock_outputs = list(/obj/item/natural/fibers, /obj/item/natural/cloth)
	consolidation_stock_name = "thread"

/obj/machinery/loom/attackby(obj/item/I, mob/user, params)
	var/list/marked = consolidation_mark_fed(I)
	. = ..()
	consolidation_unmark_fed(marked)

// Fermentation keg: crops loaded in become the brew. Bottling, brewed items or tapping the last of it into a container take
// the players. Dumping the keg kills them.
/obj/structure/fermentation_keg
	consolidation_stock_outputs = list(/obj/item)
	consolidation_stock_name = "brew"
	consolidation_outputs_liquid = TRUE
	/// Container (or keg) receiving the last of the brew right now, so clearing the keg hands the players over instead of
	/// killing them.
	var/obj/consolidation_tap_target

/obj/structure/fermentation_keg/attackby(obj/item/I, mob/user)
	var/list/marked = consolidation_mark_fed(I)
	. = ..()
	consolidation_unmark_fed(marked)

/obj/structure/fermentation_keg/try_filling(mob/user, obj/item/reagent_containers/container)
	consolidation_tap_target = container
	. = ..()
	consolidation_tap_target = null

/obj/structure/fermentation_keg/MouseDrop_T(atom/over, mob/living/user)
	var/obj/structure/fermentation_keg/source_keg = istype(over, /obj/structure/fermentation_keg) ? over : null
	if(source_keg)
		source_keg.consolidation_tap_target = src
	. = ..()
	if(source_keg)
		source_keg.consolidation_tap_target = null

/obj/structure/fermentation_keg/clear_keg(force = FALSE)
	. = ..()
	if(!. || !is_stock_player())
		return
	if(consolidation_tap_target)
		pass_consolidation(consolidation_tap_target, istype(consolidation_tap_target, /obj/item/reagent_containers))
	else
		consolidation_kill_all()

// Composter: produce added becomes compost; the next compost taken out takes the players.
/obj/structure/composter
	consolidation_stock_outputs = list(/obj/item/compost)
	consolidation_stock_name = "compost"

/obj/structure/composter/try_handle_adding_compost(obj/item/attacking_item, mob/user, batch_process)
	var/list/marked = consolidation_mark_fed(attacking_item)
	. = ..()
	consolidation_unmark_fed(marked)

// Cheese wheel: fresh cheese added becomes part of the wheel, which is replaced by cheddar when it matures.
/obj/item/reagent_containers/food/snacks/rogue/foodbase/cheesewheel/add_cheese(obj/item/I, mob/living/user)
	var/list/marked = consolidation_mark_fed(I)
	. = ..()
	consolidation_unmark_fed(marked)

///////Farming
// A planted seed or spread fertilizer becomes the crop in the soil; the first produce harvested takes the players.
// The crop dying, or being dug up before harvest, kills them. Herb seeds are not deleted when planted: they wait in the
// soil, the soil is replaced by a herb bush (normal hand-off), and the first herb picked from the bush takes the players.

/obj/structure/soil
	consolidation_stock_outputs = list(/obj/item)
	consolidation_stock_name = "crop"

/obj/item/seeds/try_plant_seed(mob/living/user, obj/structure/soil/soil)
	var/list/marked = soil?.consolidation_mark_fed(src)
	. = ..()
	soil?.consolidation_unmark_fed(marked)

// Compost, ash, manure or fertilizer spread on the soil joins the crop too, even before anything is planted.
/obj/structure/soil/try_handle_fertilizing(obj/item/attacking_item, mob/user, params)
	var/list/marked = consolidation_mark_fed(attacking_item)
	. = ..()
	consolidation_unmark_fed(marked)

/obj/structure/soil/adjust_plant_health(adjust_amount)
	. = ..()
	if(plant_dead && is_stock_player())
		consolidation_kill_all()

/obj/structure/soil/uproot()
	if(plant && is_stock_player())
		consolidation_kill_all()
	return ..()

/obj/structure/flora/roguegrass/herb/attack_hand(mob/user)
	var/was_harvested = harvested
	var/started = world.time
	. = ..()
	if(was_harvested || !harvested || !isliving(user) || !has_consolidation_occupants())
		return
	var/mob/living/picker = user
	for(var/obj/item/picked in picker.held_items)
		if(picked.consolidation_birth >= started && pass_consolidation(picked))
			return

///////Items used on other items
// One general rule: an item used on another item and used up with nothing new made (butter on corn, an egg into a bowl,
// salt into milk, a candle into a lantern, an upgrade kit onto armor) passes its players to the item it was used on.

/obj/item/melee_attack_chain(mob/user, atom/target, params)
	var/marked = FALSE
	if(isitem(target) && target != src && !consolidation_absorber && has_consolidation_occupants())
		consolidation_absorber = target
		marked = TRUE
	. = ..()
	if(marked && !QDELETED(src))
		consolidation_absorber = null

// Multi-step cooking parks each ingredient out of the world before deleting it. Its players join the dish.
/obj/item/reagent_containers/food/snacks/rogue/do_cooking_step(obj/item/I, mob/living/user, req_reagent, req_amt)
	var/list/marked = consolidation_mark_fed(I)
	. = ..()
	consolidation_unmark_fed(marked)

///////Coins
// Merging piles: players in a pile that runs out follow the coins into the pile they joined.
/obj/item/roguecoin/merge(obj/item/roguecoin/G, mob/user)
	var/marked = FALSE
	if(G && G != src && !G.consolidation_fallback && G.has_consolidation_occupants())
		G.consolidation_fallback = src
		marked = TRUE
	. = ..()
	if(marked && !QDELETED(G))
		G.consolidation_fallback = null

///////Smoking
// A pipe emptied out drops its contents as ash. Players who were the pipe's contents become the ash.
/obj/item/clothing/mask/cigarette/pipe/attack_self(mob/user)
	var/was_stock = is_stock_player()
	. = ..()
	if(was_stock)
		consolidation_follow_ash(get_turf(user))

/obj/item/clothing/mask/cigarette/pipe/attack_right(mob/user)
	var/was_stock = is_stock_player()
	. = ..()
	if(was_stock)
		consolidation_follow_ash(get_turf(user))

/obj/item/clothing/mask/cigarette/pipe/proc/consolidation_follow_ash(turf/where)
	if(!where || reagents?.total_volume || !is_stock_player())
		return
	for(var/obj/item/natural/ash/ash in where)
		if(ash.consolidation_birth == world.time)
			pass_consolidation(ash)
			return

///////Needle
// Fiber threaded onto a needle becomes its thread; the next garment or bag sewn takes the players. Thread used up on
// stitching kills them.
/obj/item/needle
	consolidation_stock_outputs = list(/obj/item/clothing, /obj/item/storage)
	consolidation_stock_name = "thread"
	consolidation_stock_reach = 1

/obj/item/needle/use(used)
	. = ..()
	if(stringamt <= 0 && is_stock_player())
		consolidation_kill_all()

///////Closets, crates, coffins, body bags
// Opening one dumps everything inside it; players living in it as the object stay put.

/// Takes the occupants out of contents for a moment, without moving them anywhere. Returns them for consolidation_unstash().
/obj/proc/consolidation_stash()
	. = consolidation_occupants()
	for(var/mob/living/the_mob as anything in .)
		the_mob.loc = null

/obj/proc/consolidation_unstash(list/stashed)
	for(var/mob/living/the_mob as anything in stashed)
		if(!QDELETED(the_mob) && !the_mob.loc)
			the_mob.loc = src

/obj/structure/closet/dump_contents()
	var/list/stashed = consolidation_stash()
	. = ..()
	consolidation_unstash(stashed)

// Unfolding a body bag or shroud tucks the folded item away; its players become the laid-out bag, and the folded one again
// when it is folded back up.
/obj/item/bodybag/deploy_bodybag(mob/user, atom/location)
	. = ..()
	consolidation_follow_unfolded(location)

/obj/item/burial_shroud/deploy_bodybag(mob/user, atom/location)
	. = ..()
	consolidation_follow_unfolded(location)

/obj/item/proc/consolidation_follow_unfolded(atom/location)
	if(!has_consolidation_occupants())
		return
	for(var/obj/structure/closet/laid_out in get_turf(location))
		if(laid_out.vars["foldedbag_instance"] == src)
			pass_consolidation(laid_out)
			return

/obj/structure/closet/body_bag/MouseDrop(over_object, src_location, over_location)
	var/list/stashed = consolidation_stash()
	var/obj/item/folded = foldedbag_instance
	var/mob/folder = usr
	. = ..()
	consolidation_follow_folded(stashed, folded, folder, foldedbag_path)

/obj/structure/closet/burial_shroud/MouseDrop(over_object, src_location, over_location)
	var/list/stashed = consolidation_stash()
	var/obj/item/folded = foldedbag_instance
	var/mob/folder = usr
	. = ..()
	consolidation_follow_folded(stashed, folded, folder, foldedbag_path)

/obj/structure/closet/proc/consolidation_follow_folded(list/stashed, obj/item/folded, mob/folder, folded_path)
	if(!QDELETED(src))
		consolidation_unstash(stashed)
		return
	if(!folded || QDELETED(folded))
		folded = null
		for(var/obj/item/held in folder?.held_items)
			if(istype(held, folded_path) && held.consolidation_birth == world.time)
				folded = held
				break
	for(var/mob/living/the_mob as anything in stashed)
		if(QDELETED(the_mob))
			continue
		if(!folded)
			qdel(the_mob)
			continue
		the_mob.forceMove(folded)
		folded.add_consolidation_occupant(the_mob)

///////Stock machines: baker's trough, autosmither, dirt pile

// Baker's trough: flour added becomes the dough in it; the next dough (or flour, if emptied) takes the players.
/obj/structure/bakers_trough
	consolidation_stock_outputs = list(/obj/item/reagent_containers/food/snacks/rogue/dough, /obj/item/reagent_containers/powder/flour)
	consolidation_stock_name = "dough"

/obj/structure/bakers_trough/add_flour(obj/item/reagent_containers/powder/flour/F, mob/living/user)
	var/list/marked = consolidation_mark_fed(F)
	. = ..()
	consolidation_unmark_fed(marked)

/obj/structure/bakers_trough/add_flour_from_sack(obj/item/storage/roguebag/sack, mob/living/user)
	var/list/marked = consolidation_mark_fed(sack)
	. = ..()
	consolidation_unmark_fed(marked)

// Autosmither: materials taken become its stock; the next thing it makes takes the players.
/obj/structure/autosmither
	consolidation_stock_outputs = list(/obj/item)
	consolidation_stock_name = "workings"

/obj/structure/autosmither/consume_recipe_materials(list/materials)
	var/list/marked = list()
	for(var/obj/item/material in materials)
		marked += consolidation_mark_fed(material)
	. = ..()
	consolidation_unmark_fed(marked)

// Dirt pile: a clod dropped on a pile joins it; the next clod dug out takes the players.
/obj/structure/fluff/clodpile
	consolidation_stock_outputs = list(/obj/item/natural/dirtclod)
	consolidation_stock_name = "dirt"
	consolidation_stock_reach = 1

/obj/item/natural/dirtclod/try_merge(turf/T)
	var/obj/structure/fluff/clodpile/pile = T ? locate() in T : null
	var/marked = FALSE
	if(pile && !consolidation_fallback && has_consolidation_occupants())
		consolidation_fallback = pile
		marked = TRUE
	. = ..()
	if(marked && !QDELETED(src))
		consolidation_fallback = null

/obj/structure/fluff/clodpile/attackby(obj/item/W, mob/user, params)
	var/list/marked
	if(istype(W, /obj/item/rogueweapon/shovel))
		var/obj/item/rogueweapon/shovel/the_shovel = W
		marked = consolidation_mark_fed(the_shovel.heldclod)
	. = ..()
	consolidation_unmark_fed(marked)

///////Fishing
// Bait taken by a fish passes its players into the fish caught.
/obj/item/fishingrod/on_reward_caught(atom/movable/reward, mob/user)
	var/obj/item/bait = baited
	var/marked = FALSE
	if(bait && isobj(reward) && !bait.consolidation_fallback && bait.has_consolidation_occupants())
		bait.consolidation_fallback = reward
		marked = TRUE
	. = ..()
	if(marked && !QDELETED(bait))
		bait.consolidation_fallback = null

///////Farm animals
// Food a farm animal eats becomes its meal, held in an invisible holder inside the animal. The first egg laid, milk drawn,
// wool shorn or cut butchered from it takes the players. An animal that dies keeps them until it is butchered; a corpse that
// is deleted without butchering takes them with it. Wild animals that are not livestock simply eat them.

/obj/effect/abstract/consolidation_meal
	name = "meal"
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	consolidation_stock_outputs = list(/obj/item)
	consolidation_stock_name = "meal"
	consolidation_stock_reach = 1

/proc/consolidation_meal_of(mob/living/animal, create = FALSE)
	if(!animal)
		return
	var/obj/effect/abstract/consolidation_meal/meal = locate() in animal
	if(!meal && create)
		meal = new(animal)
	return meal

// Only what the animal itself produces: eggs, its produce, and what butchering it yields. Never its manure.
/obj/effect/abstract/consolidation_meal/consolidation_accepts_output(obj/item/made)
	var/mob/living/simple_animal/animal = loc
	if(!istype(animal))
		return FALSE
	var/list/allowed = list()
	for(var/list/results in list(animal.butcher_results, animal.perfect_butcher_results, animal.botched_butcher_results))
		for(var/path in results)
			allowed += path
	if(animal.head_butcher)
		allowed += animal.head_butcher
	if(istype(animal, /mob/living/simple_animal/hostile/retaliate/rogue/chicken))
		var/mob/living/simple_animal/hostile/retaliate/rogue/chicken/hen = animal
		allowed += hen.egg_type
	var/datum/component/domestic_animal/domestic = animal.GetComponent(/datum/component/domestic_animal)
	var/datum/livestock_profile/profile = domestic?.profile
	if(profile)
		allowed += profile.produce_output
		for(var/task_type in profile.tasks)
			allowed += profile.task_output(task_type)
	// A bundle (several pieces of wool shorn at once) counts as what it holds.
	var/made_type = made.type
	if(istype(made, /obj/item/natural/bundle))
		var/obj/item/natural/bundle/made_bundle = made
		made_type = made_bundle.stacktype
	for(var/path in allowed)
		if(ispath(path, /obj/item) && ispath(made_type, path))
			return TRUE
	return FALSE

/obj/effect/abstract/consolidation_meal/consolidation_flow_message()
	return "My lux flows into \the [loc]."


// Dropped out of the animal (gibbed, or the animal deleted): delete the holder, and the normal rescue decides what happens
// next (the butchered cuts, or death).
/obj/effect/abstract/consolidation_meal/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(!ismob(loc) && !QDELETED(src))
		qdel(src)

/datum/component/domestic_animal/take_bites(obj/item/food, max_bites, room)
	var/obj/effect/abstract/consolidation_meal/meal
	var/list/marked
	if(food?.has_consolidation_occupants())
		meal = consolidation_meal_of(parent, TRUE)
		marked = meal.consolidation_mark_fed(food)
	. = ..()
	if(meal)
		meal.consolidation_unmark_fed(marked)
		if(!meal.has_consolidation_occupants())
			qdel(meal)

// Milking: the meal's players become the milk drawn.
/obj/item/udder/milkAnimal(obj/item/reagent_containers/glass/container, mob/user, mob/living/simple_animal/animal, pull_time = LIVESTOCK_MILK_PULL_TIME)
	var/before = container?.reagents?.total_volume
	. = ..()
	var/obj/effect/abstract/consolidation_meal/meal = consolidation_meal_of(animal)
	if(meal?.is_stock_player() && !QDELETED(container) && container.reagents?.total_volume > before)
		meal.pass_consolidation(container, TRUE)

// Herding: two animals joining into one herd keep both meals.
/datum/component/domestic_animal/absorb(datum/component/domestic_animal/other)
	var/obj/effect/abstract/consolidation_meal/their_meal = consolidation_meal_of(other?.parent)
	if(their_meal?.has_consolidation_occupants())
		var/obj/effect/abstract/consolidation_meal/our_meal = consolidation_meal_of(parent, TRUE)
		their_meal.pass_consolidation(our_meal, TRUE)
	. = ..()

// Growing up replaces the young animal with a new adult. The meal goes with it.
/mob/living/simple_animal/grow_up()
	var/obj/effect/abstract/consolidation_meal/meal = consolidation_meal_of(src)
	if(meal)
		meal.loc = null // Out of the young animal without a move, so it is not deleted along with it.
	. = ..()
	if(!meal)
		return
	var/mob/living/simple_animal/adult = .
	if(istype(adult) && !QDELETED(adult))
		meal.loc = adult
	else if(!QDELETED(src))
		meal.loc = src
	else
		qdel(meal)

// A fertile egg hatching becomes a chick, which is an animal rather than an item: its players go inside the chick.
/obj/item/reagent_containers/food/snacks/rogue/egg/rescue_consolidated()
	var/turf/here = get_turf(src)
	if(fertile && amount_grown >= 100 && here && has_consolidation_occupants())
		for(var/mob/living/simple_animal/hatchling in here)
			if(istype(hatchling, hatch_type) && !consolidation_meal_of(hatchling))
				consolidation_fallback = consolidation_meal_of(hatchling, TRUE)
				break
	return ..()

// Haybale: hay added becomes the bale's feed; the first animal to eat from it takes the players. Breaking the bale apart
// hands them to the first hay dropped.
/obj/structure/haybale
	consolidation_stock_outputs = list(/obj/item/natural/hay)
	consolidation_stock_name = "hay"

/obj/structure/haybale/add_hay(obj/item/natural/hay_item)
	var/list/marked = consolidation_mark_fed(hay_item)
	. = ..()
	consolidation_unmark_fed(marked)

/datum/component/domestic_animal/eat_from_ground(atom/target)
	var/obj/structure/haybale/bale = target
	var/obj/effect/abstract/consolidation_meal/meal
	if(istype(bale) && bale.is_stock_player())
		meal = consolidation_meal_of(parent, TRUE)
		bale.consolidation_fallback = meal
	. = ..()
	if(!meal)
		return
	if(!QDELETED(bale))
		bale.consolidation_fallback = null
		bale.pass_consolidation(meal, TRUE)
	if(!meal.has_consolidation_occupants())
		qdel(meal)

// Alchemy cauldron: a finished brew deletes its ingredients. On a failed brew the water is drained first, so there is no
// liquid to land in; marking the ingredients as fed makes their players the cauldron's brew (or sludge) either way.
/obj/machinery/light/rogue/cauldron/process()
	var/list/marked
	if(on && brewing == 20)
		marked = list()
		for(var/obj/item/ingredient in ingredients)
			marked += consolidation_mark_fed(ingredient)
	. = ..()
	if(!marked)
		return
	consolidation_unmark_fed(marked)
	if(has_consolidation_occupants() && !is_stock_player())
		consolidation_stock = mob_possession

// Hag cauldron: varnishing an item uses up the core in the cauldron. Its players go into the item that was varnished.
/obj/structure/roguemachine/hag_cauldron/handle_varnish(obj/item/I, mob/user)
	var/obj/item/core = stored_core
	var/marked = core?.has_consolidation_occupants() && !core.consolidation_fallback
	if(marked)
		core.consolidation_fallback = I
	. = ..()
	if(marked && !QDELETED(core) && core.consolidation_fallback == I)
		core.consolidation_fallback = null

// Sawmill: the log is deleted and the planks or dowels only come out after the feed animation, too late for the one-tick
// holder. The log's players wait in the sawmill as its lumber and follow the first output. If the output all merged
// into bundles already there, they join one of those.
/obj/structure/sawmill
	consolidation_stock_outputs = list(/obj/item/natural/wood/plank, /obj/item/grown/log/tree/stick/dowel)
	consolidation_stock_name = "lumber"

/obj/structure/sawmill/saw_current()
	var/list/marked = consolidation_mark_fed(current_item)
	. = ..()
	consolidation_unmark_fed(marked)

/obj/structure/sawmill/deposit_output(single_type, bundle_type, amount)
	. = ..()
	if(!is_stock_player())
		return
	for(var/obj/item/product in get_turf(src))
		if(istype(product, single_type) || istype(product, bundle_type))
			pass_consolidation(product)
			return

///////Vore
// The vore code checks only the main occupant's preferences. Check everyone inside before an item is eaten or digested.

/// TRUE if any occupant's preferences forbid being eaten (or digested, if `digesting`).
/obj/proc/consolidation_refuses_vore(digesting = FALSE)
	for(var/mob/living/the_mob as anything in consolidation_occupants())
		if(digesting ? !the_mob.digestable : !the_mob.devourable)
			return TRUE
	return FALSE

/mob/living/eat_trash()
	var/obj/item/held = get_active_held_item()
	if(held?.consolidation_refuses_vore())
		to_chat(src, span_notice("Their preferences do not allow them to be eaten."))
		return
	return ..()

/obj/item/digest_act(atom/movable/item_storage = null, touchable_amount, splashing = 0)
	if(consolidation_refuses_vore(TRUE))
		return FALSE
	return ..()

///////Global item pools
// Selling or depositing a consolidated item ends its players' round. Ask first, then kill them so nothing made in the
// exchange (coins) can take them.

/// TRUE if the item can go ahead. Asks the user to confirm if it holds a consolidated player; on yes, kills them.
/proc/consolidation_confirm_loss(mob/user, obj/item/the_item)
	if(!the_item || !the_item.holds_consolidated_player())
		return TRUE
	if(!user || tgui_alert(user, "Are you sure? They will be lost.", "[the_item]", list("Yes", "No")) != "Yes")
		return FALSE
	if(QDELETED(the_item) || get_dist(user, the_item) > 1)
		return FALSE
	the_item.consolidation_kill_everything_inside()
	return TRUE

/obj/structure/roguemachine/atm/attackby(obj/item/P, mob/user, params)
	if(!consolidation_confirm_loss(user, P))
		return
	return ..()

/obj/structure/roguemachine/vaultbank/attackby(obj/item/I, mob/living/user, params)
	if(!consolidation_confirm_loss(user, I))
		return
	return ..()

/obj/structure/roguemachine/stockpile/attemptsell(obj/item/I, mob/H, message = TRUE, sound = TRUE)
	if(!consolidation_confirm_loss(H, I))
		return FALSE
	return ..()

/obj/structure/feedinghole/attackby(obj/item/P, mob/user, params)
	if(!consolidation_confirm_loss(user, P))
		return
	return ..()

///////One-tick holder
/// Invisible stand-in that holds consolidated players for one tick, for code that deletes the old object before making the
/// new one. If nothing was made, the object was truly destroyed and the players die with it, as before.
/obj/effect/abstract/consolidation_holder
	name = ""
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	var/since
	var/datum/weakref/old_place

/obj/effect/abstract/consolidation_holder/Initialize(mapload, list/movers, destroyed_at, obj/the_old_place)
	. = ..()
	since = destroyed_at
	if(the_old_place)
		old_place = WEAKREF(the_old_place)
	for(var/mob/living/the_mob as anything in movers)
		the_mob.forceMove(src)
		add_consolidation_occupant(the_mob)
	addtimer(CALLBACK(src, PROC_REF(resolve)), 1)

/obj/effect/abstract/consolidation_holder/proc/resolve()
	if(has_consolidation_occupants())
		// Own tile and the old machine first, then neighbours: personal crafting puts its result on the tile the crafter faces.
		var/turf/our_turf = get_turf(src)
		var/obj/next = find_consolidation_successor(our_turf, since, null, list(old_place?.resolve()))
		if(!next)
			for(var/turf/nearby in orange(1, our_turf))
				next = find_consolidation_successor(nearby, since)
				if(next)
					break
		if(next)
			pass_consolidation(next)
	qdel(src)

// The holder is the last stop: if it is deleted, its players are not rescued from it again.
/obj/effect/abstract/consolidation_holder/rescue_consolidated()
	consolidation_kill_all()

/obj/effect/abstract/consolidation_holder/Destroy()
	consolidation_kill_all()
	return ..()
