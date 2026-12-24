// Consolidation continuity (modular_ochrevalley/.../mages/item_tf_continuity.dm).
// Each test consolidates a mob into an object the way the rune does, runs the game's own code, and checks where the mob ended up.

#define CONSOLIDATION_TEST_HUMAN /mob/living/carbon/human/species/human/northern

/datum/unit_test/proc/consolidate_new(obj/target)
	var/mob/living/the_mob = allocate(CONSOLIDATION_TEST_HUMAN, get_turf(target))
	the_mob.forceMove(target)
	target.add_consolidation_occupant(the_mob)
	return the_mob

/// Processing that makes the new item before deleting the old one (grinding, kneading).
/datum/unit_test/consolidation_replace

/datum/unit_test/consolidation_replace/Run()
	sleep(1)
	var/obj/item/grain = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(grain)
	var/obj/item/flour = allocate(/obj/item/natural/fibers, run_loc_floor_bottom_left)
	qdel(grain)
	TEST_ASSERT_EQUAL(the_mob.loc, flour, "mob should move into the item made in the same tick")
	TEST_ASSERT(flour.is_consolidation_occupant(the_mob), "result should know its occupant")
	TEST_ASSERT(!QDELETED(the_mob), "mob should survive")

/// Processing that deletes the old item before making the new one: held for a tick, then moved in.
/datum/unit_test/consolidation_delete_then_create

/datum/unit_test/consolidation_delete_then_create/Run()
	sleep(1)
	var/obj/item/grain = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(grain)
	qdel(grain)
	var/obj/item/result = allocate(/obj/item/natural/fibers, run_loc_floor_bottom_left)
	sleep(5)
	TEST_ASSERT(!QDELETED(the_mob), "mob should survive the wait")
	TEST_ASSERT_EQUAL(the_mob.loc, result, "mob should end up in the item made after the deletion")

/// Truly destroyed: nothing made, the mob dies.
/datum/unit_test/consolidation_destroyed_kills

/datum/unit_test/consolidation_destroyed_kills/Run()
	sleep(1)
	var/obj/item/egg = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(egg)
	qdel(egg)
	sleep(5)
	TEST_ASSERT(QDELETED(the_mob), "mob should die when nothing was made")

/// Unpossessed processing is untouched.
/datum/unit_test/consolidation_unpossessed

/datum/unit_test/consolidation_unpossessed/Run()
	sleep(1)
	var/obj/item/grain = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/obj/item/flour = allocate(/obj/item/natural/fibers, run_loc_floor_bottom_left)
	qdel(grain)
	sleep(5)
	TEST_ASSERT(!flour.has_consolidation_occupants(), "nothing should move")
	TEST_ASSERT_EQUAL(length(flour.contents), 0, "nothing should be put in the result")

/// Crafting moves parts into the result.
/datum/unit_test/consolidation_crafting

/datum/unit_test/consolidation_crafting/Run()
	sleep(1)
	var/obj/item/part = allocate(/obj/item/natural/fibers, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(part)
	var/obj/item/result = allocate(/obj/item/natural/cloth, run_loc_floor_bottom_left)
	part.forceMove(result)
	result.CheckParts(list(part))
	TEST_ASSERT_EQUAL(the_mob.loc, result, "mob should be lifted into the crafted item")

/// Liquids: the mob becomes the liquid in the container that took the item, follows the last pour, and dies when it runs out.
/datum/unit_test/consolidation_liquid

/datum/unit_test/consolidation_liquid/Run()
	sleep(1)
	var/obj/item/reagent_containers/pot = allocate(/obj/item/reagent_containers/glass/bucket, run_loc_floor_bottom_left)
	pot.reagents.add_reagent(/datum/reagent/water, 30)
	var/obj/item/grain = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(grain)
	grain.forceMove(pot)
	qdel(grain)
	TEST_ASSERT_EQUAL(the_mob.loc, pot, "mob should become the liquid in the pot")
	TEST_ASSERT(pot.is_stock_player(), "mob should be the pot's stock")
	TEST_ASSERT_EQUAL(pot.consolidation_display_name(), "the water", "should read as the liquid")

	var/obj/item/reagent_containers/cup = allocate(/obj/item/reagent_containers/glass/bucket, run_loc_floor_bottom_left)
	pot.reagents.trans_to(cup, 10)
	TEST_ASSERT_EQUAL(the_mob.loc, pot, "a partial pour should leave the mob in the pot")
	pot.reagents.trans_to(cup, 20)
	TEST_ASSERT_EQUAL(the_mob.loc, cup, "the last pour should carry the mob")
	sleep(5)
	TEST_ASSERT(!QDELETED(the_mob), "the emptied pot's check should not kill a mob who left")

	cup.reagents.clear_reagents()
	sleep(5)
	TEST_ASSERT(QDELETED(the_mob), "the liquid running out should kill")

/// A fiber added to a bundle becomes part of it, and follows the next fiber taken out.
/datum/unit_test/consolidation_bundle

/datum/unit_test/consolidation_bundle/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, run_loc_floor_bottom_left)
	var/obj/item/natural/bundle/bundle = allocate(/obj/item/natural/bundle/fibers, run_loc_floor_bottom_left)
	var/obj/item/fiber = allocate(/obj/item/natural/fibers, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(fiber)
	fiber.attackby(bundle, user)
	TEST_ASSERT(QDELETED(fiber), "the fiber should have been added")
	TEST_ASSERT_EQUAL(the_mob.loc, bundle, "mob should join the bundle")
	var/obj/item/single = bundle.spawn_single(run_loc_floor_bottom_left)
	TEST_ASSERT_EQUAL(the_mob.loc, single, "mob should follow the next single out")

/// Keg: loaded crop becomes the brew; bottling takes the mob; tapping the last into a cup takes the mob; dumping kills.
/datum/unit_test/consolidation_keg

/datum/unit_test/consolidation_keg/Run()
	sleep(1)
	var/obj/structure/fermentation_keg/keg = allocate(/obj/structure/fermentation_keg, run_loc_floor_bottom_left)

	var/obj/item/crop = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/bottled = consolidate_new(crop)
	var/list/marked = keg.consolidation_mark_fed(crop)
	qdel(crop)
	keg.consolidation_unmark_fed(marked)
	TEST_ASSERT_EQUAL(bottled.loc, keg, "crop should become the brew")
	TEST_ASSERT_EQUAL(keg.consolidation_display_name(), "the brew", "should read as the brew")
	var/obj/item/reagent_containers/bottle = new /obj/item/reagent_containers/glass/bottle/brewing_bottle(get_turf(keg))
	allocated += bottle
	bottle.reagents.add_reagent(/datum/reagent/water, 10)
	TEST_ASSERT_EQUAL(bottled.loc, bottle, "the bottle should take the mob")
	TEST_ASSERT(bottle.is_stock_player(), "mob should be the liquid in the bottle")

	crop = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/tapped = consolidate_new(crop)
	crop.consolidation_fallback = keg
	qdel(crop)
	var/obj/item/reagent_containers/cup = allocate(/obj/item/reagent_containers/glass/bucket, run_loc_floor_bottom_left)
	keg.consolidation_tap_target = cup
	keg.clear_keg(TRUE)
	keg.consolidation_tap_target = null
	TEST_ASSERT_EQUAL(tapped.loc, cup, "the last tap should take the mob")

	crop = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/dumped = consolidate_new(crop)
	crop.consolidation_fallback = keg
	qdel(crop)
	TEST_ASSERT_EQUAL(dumped.loc, keg, "crop should become the brew")
	keg.clear_keg(TRUE)
	TEST_ASSERT(QDELETED(dumped), "dumping the keg should kill")

/// Composter: produce added through the composter's own code becomes compost and follows the next compost out.
/datum/unit_test/consolidation_composter

/datum/unit_test/consolidation_composter/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, run_loc_floor_bottom_left)
	var/obj/structure/composter/composter = allocate(/obj/structure/composter, run_loc_floor_bottom_left)
	var/obj/item/crop = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(crop)
	TEST_ASSERT(composter.try_handle_adding_compost(crop, user, TRUE), "composter should take the crop")
	TEST_ASSERT_EQUAL(the_mob.loc, composter, "mob should become the compost")
	composter.ready_compost = 1000
	var/obj/item/compost = composter.take_out_compost()
	allocated += compost
	TEST_ASSERT_EQUAL(the_mob.loc, compost, "compost taken out should take the mob")

/// Cheese wheel: fresh cheese packed in joins the wheel and follows it into the cheddar.
/datum/unit_test/consolidation_cheese

/datum/unit_test/consolidation_cheese/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, run_loc_floor_bottom_left)
	user.mind_initialize()
	var/obj/item/reagent_containers/food/snacks/rogue/foodbase/cheesewheel/wheel = allocate(/obj/item/reagent_containers/food/snacks/rogue/foodbase/cheesewheel, run_loc_floor_bottom_left)
	var/obj/item/cheese = allocate(/obj/item/reagent_containers/food/snacks/rogue/cheese, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(cheese)
	TEST_ASSERT(wheel.add_cheese(cheese, user), "wheel should take the cheese")
	TEST_ASSERT_EQUAL(the_mob.loc, wheel, "mob should join the wheel")
	wheel.maturing_done()
	TEST_ASSERT(!QDELETED(the_mob), "mob should survive maturing")
	TEST_ASSERT(istype(the_mob.loc, /obj/item/reagent_containers/food/snacks/rogue/cheddar), "mob should be in the cheddar, not [the_mob.loc]")
	allocated += the_mob.loc

/// Farming: fertilizer and a seed both join the crop, both go to the first produce; digging up or crop death kills.
/datum/unit_test/consolidation_farming

/datum/unit_test/consolidation_farming/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, run_loc_floor_bottom_left)
	var/obj/structure/soil/soil = allocate(/obj/structure/soil, run_loc_floor_bottom_left)
	var/obj/item/compost = allocate(/obj/item/compost, run_loc_floor_bottom_left)
	var/mob/living/fertilizer_mob = consolidate_new(compost)
	TEST_ASSERT(soil.try_handle_fertilizing(compost, user), "soil should take the compost")
	TEST_ASSERT_EQUAL(fertilizer_mob.loc, soil, "compost should join the bare soil")
	TEST_ASSERT(!QDELETED(fertilizer_mob), "compost mob should survive")

	var/obj/item/seeds/seed = allocate(/obj/item/seeds/wheat, run_loc_floor_bottom_left)
	var/mob/living/seed_mob = consolidate_new(seed)
	seed.try_plant_seed(user, soil)
	TEST_ASSERT_EQUAL(seed_mob.loc, soil, "seed should join the crop")
	TEST_ASSERT(soil.is_consolidation_occupant(fertilizer_mob) && soil.is_consolidation_occupant(seed_mob), "both should live in the soil")

	var/obj/item/produce = new /obj/item/reagent_containers/food/snacks/grown/wheat(get_turf(soil))
	allocated += produce
	TEST_ASSERT_EQUAL(seed_mob.loc, produce, "harvest should take the seed mob")
	TEST_ASSERT_EQUAL(fertilizer_mob.loc, produce, "harvest should take the compost mob too")

	var/obj/structure/soil/second = allocate(/obj/structure/soil, run_loc_floor_top_right)
	seed = allocate(/obj/item/seeds/wheat, run_loc_floor_top_right)
	var/mob/living/dug_mob = consolidate_new(seed)
	seed.try_plant_seed(user, second)
	TEST_ASSERT_EQUAL(dug_mob.loc, second, "seed should join the crop")
	second.uproot()
	TEST_ASSERT(QDELETED(dug_mob), "digging up the crop should kill")

	seed = allocate(/obj/item/seeds/wheat, run_loc_floor_top_right)
	var/mob/living/blighted_mob = consolidate_new(seed)
	seed.try_plant_seed(user, second)
	TEST_ASSERT_EQUAL(blighted_mob.loc, second, "seed should join the crop")
	second.adjust_plant_health(-1000)
	TEST_ASSERT(QDELETED(blighted_mob), "the crop dying should kill")

/// Two players in one object move together, and die together.
/datum/unit_test/consolidation_multiple

/datum/unit_test/consolidation_multiple/Run()
	sleep(1)
	var/obj/item/grain = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/first = consolidate_new(grain)
	var/mob/living/second = consolidate_new(grain)
	TEST_ASSERT_EQUAL(length(grain.consolidation_occupants()), 2, "both should be inside")
	var/obj/item/flour = allocate(/obj/item/natural/fibers, run_loc_floor_bottom_left)
	qdel(grain)
	TEST_ASSERT_EQUAL(first.loc, flour, "first should move")
	TEST_ASSERT_EQUAL(second.loc, flour, "second should move")
	TEST_ASSERT(flour.is_consolidation_occupant(second), "second should count as an occupant")

	flour.remove_consolidation_occupant(first)
	first.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT_EQUAL(flour.mob_possession, second, "second should become the main occupant")

	var/mob/living/third = consolidate_new(flour)
	qdel(flour)
	sleep(5)
	TEST_ASSERT(QDELETED(second) && QDELETED(third), "both should die when nothing was made")
	TEST_ASSERT(!QDELETED(first), "the one who left should be untouched")

/// Selling: without an answer to the prompt, the sale is refused and the player lives.
/datum/unit_test/consolidation_sell_prompt

/datum/unit_test/consolidation_sell_prompt/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, run_loc_floor_bottom_left)
	var/obj/item/sack = allocate(/obj/item/reagent_containers/glass/bucket, run_loc_floor_bottom_left)
	var/obj/item/inner = allocate(/obj/item/natural/fibers, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(inner)
	inner.forceMove(sack)
	TEST_ASSERT(sack.holds_consolidated_player(), "a player inside something inside should count")
	TEST_ASSERT(!consolidation_confirm_loss(user, sack), "no answer should refuse")
	TEST_ASSERT(!QDELETED(the_mob), "refusing should not kill")
	var/obj/item/empty = allocate(/obj/item/natural/fibers, run_loc_floor_bottom_left)
	TEST_ASSERT(consolidation_confirm_loss(user, empty), "items with nobody inside go through without asking")

/// One item used up on another passes its players to it: butter onto corn, an egg cracked into a bucket (as the liquid).
/datum/unit_test/consolidation_used_on_item

/datum/unit_test/consolidation_used_on_item/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, run_loc_floor_bottom_left)
	user.mind_initialize()
	var/obj/item/corn = allocate(/obj/item/reagent_containers/food/snacks/rogue/grilledcorn, run_loc_floor_bottom_left)
	var/obj/item/butter = allocate(/obj/item/reagent_containers/food/snacks/butterslice, run_loc_floor_bottom_left)
	var/mob/living/buttered = consolidate_new(butter)
	butter.melee_attack_chain(user, corn)
	TEST_ASSERT(QDELETED(butter), "the butter should be used up")
	TEST_ASSERT_EQUAL(buttered.loc, corn, "the butter's player should join the corn")
	TEST_ASSERT(!corn.is_stock_player(), "food should hold them as itself, not as liquid")
	sleep(1)

	var/obj/item/bucket = allocate(/obj/item/reagent_containers/glass/bucket, run_loc_floor_bottom_left)
	var/obj/item/egg = allocate(/obj/item/reagent_containers/food/snacks/rogue/egg, run_loc_floor_bottom_left)
	var/mob/living/cracked = consolidate_new(egg)
	egg.melee_attack_chain(user, bucket)
	TEST_ASSERT(QDELETED(egg), "the egg should be cracked")
	TEST_ASSERT_EQUAL(cracked.loc, bucket, "the egg's player should go into the bucket")
	TEST_ASSERT(bucket.is_stock_player(), "and be the liquid")

/// Coin piles merging carry the player into the pile they joined.
/datum/unit_test/consolidation_coins

/datum/unit_test/consolidation_coins/Run()
	sleep(1)
	var/obj/item/roguecoin/pile = allocate(/obj/item/roguecoin/copper, run_loc_floor_bottom_left)
	var/obj/item/roguecoin/coin = allocate(/obj/item/roguecoin/copper, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(coin)
	pile.merge(coin)
	TEST_ASSERT(QDELETED(coin), "the merged pile should be gone")
	TEST_ASSERT_EQUAL(the_mob.loc, pile, "player should be in the combined pile")

/// A pipe packed with a possessed herb holds them as its contents; emptying it turns them to ash.
/datum/unit_test/consolidation_pipe

/datum/unit_test/consolidation_pipe/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, run_loc_floor_bottom_left)
	var/obj/item/clothing/mask/cigarette/pipe/pipe = allocate(/obj/item/clothing/mask/cigarette/pipe, run_loc_floor_bottom_left)
	var/obj/item/herb = allocate(/obj/item/reagent_containers/food/snacks/grown/rogue/pipeweeddry, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(herb)
	herb.melee_attack_chain(user, pipe)
	TEST_ASSERT(QDELETED(herb), "the herb should be packed in")
	TEST_ASSERT_EQUAL(the_mob.loc, pipe, "player should be in the pipe")
	TEST_ASSERT(pipe.is_stock_player(), "as its contents")
	pipe.attack_self(user)
	TEST_ASSERT(istype(the_mob.loc, /obj/item/natural/ash), "emptying should turn them to ash, not [the_mob.loc]")
	allocated += the_mob.loc
	sleep(5)
	TEST_ASSERT(!QDELETED(the_mob), "the emptied pipe should not kill them")

/// Needle: thread follows into the next garment sewn nearby; used up, it kills.
/datum/unit_test/consolidation_needle

/datum/unit_test/consolidation_needle/Run()
	sleep(1)
	var/obj/item/needle/needle = allocate(/obj/item/needle, run_loc_floor_bottom_left)
	needle.stringamt = 1
	var/obj/item/fiber = allocate(/obj/item/natural/fibers, run_loc_floor_bottom_left)
	var/mob/living/sewn = consolidate_new(fiber)
	needle.consolidation_absorber = null
	fiber.consolidation_absorber = needle
	qdel(fiber)
	TEST_ASSERT_EQUAL(sewn.loc, needle, "fiber should become the needle's thread")
	TEST_ASSERT(needle.is_stock_player(), "as its stock")
	sleep(1)
	var/obj/item/gloves = new /obj/item/clothing/gloves/roguetown/leather(run_loc_floor_bottom_left)
	allocated += gloves
	TEST_ASSERT_EQUAL(sewn.loc, gloves, "the next garment sewn should take them")
	sleep(1)

	fiber = allocate(/obj/item/natural/fibers, run_loc_floor_bottom_left)
	var/mob/living/stitched = consolidate_new(fiber)
	fiber.consolidation_absorber = needle
	qdel(fiber)
	TEST_ASSERT_EQUAL(stitched.loc, needle, "fiber should become the needle's thread")
	needle.use(5)
	TEST_ASSERT(QDELETED(stitched), "thread used up should kill")

/// Opening a chest a player lives in as the chest leaves them in it.
/datum/unit_test/consolidation_closet

/datum/unit_test/consolidation_closet/Run()
	sleep(1)
	var/obj/structure/closet/chest = allocate(/obj/structure/closet/crate/chest, run_loc_floor_bottom_left)
	chest.close()
	var/mob/living/the_mob = consolidate_new(chest)
	chest.open()
	TEST_ASSERT_EQUAL(the_mob.loc, chest, "opening should not dump the player")
	TEST_ASSERT(chest.is_consolidation_occupant(the_mob), "they should still be the chest")

/// Body bag: unfolding passes them to the laid-out bag, folding passes them back.
/datum/unit_test/consolidation_bodybag

/datum/unit_test/consolidation_bodybag/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, get_step(run_loc_floor_bottom_left, NORTH))
	var/obj/item/bodybag/folded = allocate(/obj/item/bodybag, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(folded)
	folded.deploy_bodybag(user, run_loc_floor_bottom_left)
	TEST_ASSERT(istype(the_mob.loc, /obj/structure/closet/body_bag), "unfolding should pass them to the bag, not [the_mob.loc]")
	var/obj/structure/closet/body_bag/laid_out = the_mob.loc
	allocated += laid_out
	laid_out.close()
	laid_out.open()
	TEST_ASSERT_EQUAL(the_mob.loc, laid_out, "opening the bag should not dump them")
	laid_out.close()
	usr = user
	laid_out.MouseDrop(user)
	usr = null
	TEST_ASSERT(QDELETED(laid_out), "the bag should fold even with them inside")
	TEST_ASSERT_EQUAL(the_mob.loc, folded, "folding should pass them back to the folded bag")
	TEST_ASSERT(!QDELETED(the_mob), "and they should live")

/// Baker's trough: flour added becomes its dough; emptying it hands them to the first dough or flour out.
/datum/unit_test/consolidation_trough

/datum/unit_test/consolidation_trough/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, run_loc_floor_bottom_left)
	var/obj/structure/bakers_trough/trough = allocate(/obj/structure/bakers_trough, run_loc_floor_bottom_left)
	var/obj/item/flour = allocate(/obj/item/reagent_containers/powder/flour, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(flour)
	trough.add_flour(flour, user)
	TEST_ASSERT(QDELETED(flour), "flour should go in")
	TEST_ASSERT_EQUAL(the_mob.loc, trough, "player should be in the trough")
	trough.empty_trough()
	TEST_ASSERT(istype(the_mob.loc, /obj/item/reagent_containers/powder/flour) || istype(the_mob.loc, /obj/item/reagent_containers/food/snacks/rogue/dough), "emptying should hand them on, not [the_mob.loc]")
	allocated += the_mob.loc

/// Dirt: a clod dropped onto a pile joins it; the next clod dug out next to it takes them.
/datum/unit_test/consolidation_dirt

/datum/unit_test/consolidation_dirt/Run()
	sleep(1)
	var/obj/structure/fluff/clodpile/pile = allocate(/obj/structure/fluff/clodpile, run_loc_floor_bottom_left)
	var/obj/item/clod = allocate(/obj/item/natural/dirtclod, run_loc_floor_top_right)
	var/mob/living/the_mob = consolidate_new(clod)
	clod.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT(QDELETED(clod), "the clod should merge into the pile")
	TEST_ASSERT_EQUAL(the_mob.loc, pile, "player should be in the pile")
	var/obj/item/dug = new /obj/item/natural/dirtclod(get_step(pile, NORTH))
	allocated += dug
	TEST_ASSERT_EQUAL(the_mob.loc, dug, "the next clod dug out should take them")

/// Farm animals: food eaten becomes the meal; an egg, milk or a butchered cut takes the players.
/datum/unit_test/consolidation_animals

/datum/unit_test/consolidation_animals/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, get_step(run_loc_floor_bottom_left, NORTH))
	user.mind_initialize()
	var/mob/living/simple_animal/hostile/retaliate/rogue/chicken/hen = allocate(/mob/living/simple_animal/hostile/retaliate/rogue/chicken, run_loc_floor_bottom_left)
	var/datum/component/domestic_animal/hen_herd = hen.GetComponent(/datum/component/domestic_animal)
	TEST_ASSERT_NOTNULL(hen_herd, "hens should be livestock")
	var/obj/item/grain = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/eaten = consolidate_new(grain)
	hen_herd.hand_feed(grain, user)
	TEST_ASSERT(QDELETED(grain), "the hen should eat the grain")
	TEST_ASSERT(istype(eaten.loc, /obj/effect/abstract/consolidation_meal), "player should be the hen's meal, not [eaten.loc]")
	TEST_ASSERT_EQUAL(eaten.loc.loc, hen, "inside the hen")
	sleep(1)
	var/obj/item/manure = new /obj/item/natural/poo/cow(run_loc_floor_bottom_left)
	allocated += manure
	TEST_ASSERT(istype(eaten.loc, /obj/effect/abstract/consolidation_meal), "manure dropped nearby should not take them")
	hen.lay_eggs(1, FALSE)
	TEST_ASSERT(istype(eaten.loc, /obj/item/reagent_containers/food/snacks/rogue/egg), "the egg laid should take them, not [eaten.loc]")
	allocated += eaten.loc
	sleep(1)

	var/mob/living/simple_animal/hostile/retaliate/rogue/cow/cow = allocate(/mob/living/simple_animal/hostile/retaliate/rogue/cow, run_loc_floor_top_right)
	var/datum/component/domestic_animal/cow_herd = cow.GetComponent(/datum/component/domestic_animal)
	TEST_ASSERT(cow_herd?.udder, "cows should have an udder")
	cow_herd.udder.reagents.add_reagent(/datum/reagent/consumable/milk, 50)
	var/mob/living/carbon/human/milker = allocate(CONSOLIDATION_TEST_HUMAN, get_step(run_loc_floor_top_right, SOUTH))
	var/obj/item/hay = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_top_right)
	var/mob/living/milked = consolidate_new(hay)
	cow_herd.hand_feed(hay, milker)
	TEST_ASSERT(istype(milked.loc, /obj/effect/abstract/consolidation_meal), "player should be the cow's meal")
	var/obj/item/reagent_containers/glass/bucket/pail = allocate(/obj/item/reagent_containers/glass/bucket, get_step(run_loc_floor_top_right, SOUTH))
	cow_herd.udder.milkAnimal(pail, milker, cow, 1)
	TEST_ASSERT_EQUAL(milked.loc, pail, "milking should draw them into the pail")
	TEST_ASSERT(pail.is_stock_player(), "as the milk")
	sleep(1)

	var/obj/item/meal = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/butchered = consolidate_new(meal)
	hen_herd.hand_feed(meal, user)
	TEST_ASSERT(istype(butchered.loc, /obj/effect/abstract/consolidation_meal), "player should be the hen's meal")
	hen.death()
	TEST_ASSERT(istype(butchered.loc, /obj/effect/abstract/consolidation_meal), "a dead hen should keep its meal")
	sleep(1)
	TEST_ASSERT(!isnull(hen.butcher_results) && length(hen.butcher_results), "hens should have butcher results")
	var/cut_type = hen.butcher_results[1]
	var/obj/item/first_cut = new cut_type(run_loc_floor_bottom_left)
	allocated += first_cut
	TEST_ASSERT_EQUAL(butchered.loc, first_cut, "the first cut butchered should take them")

/// Multi-step cooking: cheese put onto bread joins the dish, then the finished cheese bread.
/datum/unit_test/consolidation_dish_step

/datum/unit_test/consolidation_dish_step/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, get_step(run_loc_floor_bottom_left, NORTH))
	user.mind_initialize()
	allocate(/obj/structure/table/wood, run_loc_floor_bottom_left)
	var/obj/item/bread = allocate(/obj/item/reagent_containers/food/snacks/rogue/breadslice, run_loc_floor_bottom_left)
	var/obj/item/cheese = allocate(/obj/item/reagent_containers/food/snacks/rogue/cheddarslice, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(cheese)
	sleep(1)
	bread.attackby(cheese, user)
	TEST_ASSERT(QDELETED(cheese), "the cheese should be used")
	TEST_ASSERT(!QDELETED(the_mob), "the cheese's player should survive")
	TEST_ASSERT(istype(the_mob.loc, /obj/item/reagent_containers/food/snacks/rogue/sandwich), "player should be in the finished dish, not [the_mob.loc]")
	allocated += the_mob.loc

/// Fishing: bait taken by a fish passes its player into the fish.
/datum/unit_test/consolidation_fishing

/datum/unit_test/consolidation_fishing/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, run_loc_floor_bottom_left)
	user.mind_initialize()
	var/obj/item/fishingrod/rod = allocate(/obj/item/fishingrod, run_loc_floor_bottom_left)
	var/obj/item/worm = allocate(/obj/item/natural/worms, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(worm)
	worm.forceMove(rod)
	rod.baited = worm
	// Bait is only used up on most catches, so keep catching until it is.
	for(var/attempt in 1 to 30)
		if(QDELETED(worm))
			break
		var/obj/item/fish = new /obj/item/reagent_containers/food/snacks/fish/salmon(run_loc_floor_bottom_left)
		allocated += fish
		sleep(1)
		rod.on_reward_caught(fish, user)
	TEST_ASSERT(QDELETED(worm), "the bait should be used up within 30 catches")
	TEST_ASSERT(!QDELETED(the_mob), "the bait's player should survive")
	TEST_ASSERT(istype(the_mob.loc, /obj/item/reagent_containers/food/snacks/fish), "player should be in the fish, not [the_mob.loc]")

/// The rune frees every player inside an item at once.
/datum/unit_test/consolidation_rune_frees_all

/datum/unit_test/consolidation_rune_frees_all/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, get_step(run_loc_floor_bottom_left, NORTH))
	var/obj/effect/decal/cleanable/roguerune/arcyne/item_tf/rune = allocate(/obj/effect/decal/cleanable/roguerune/arcyne/item_tf, run_loc_floor_bottom_left)
	var/obj/item/bucket = allocate(/obj/item/reagent_containers/glass/bucket, run_loc_floor_bottom_left)
	var/mob/living/first = consolidate_new(bucket)
	var/mob/living/second = consolidate_new(bucket)
	rune.invoke(list(user), /datum/runeritual/item_tf)
	TEST_ASSERT_EQUAL(first.loc, run_loc_floor_bottom_left, "the first player should be freed onto the rune")
	TEST_ASSERT_EQUAL(second.loc, run_loc_floor_bottom_left, "the second player should be freed onto the rune")
	TEST_ASSERT(!bucket.has_consolidation_occupants(), "the bucket should be empty")

/// Smithing: an extra bar fed into the workpiece joins the workpiece.
/datum/unit_test/consolidation_extra_bar

/datum/unit_test/consolidation_extra_bar/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, get_step(run_loc_floor_bottom_left, NORTH))
	var/obj/machinery/anvil/anvil = allocate(/obj/machinery/anvil, run_loc_floor_bottom_left)
	var/obj/item/ingot/workpiece = allocate(/obj/item/ingot/iron, run_loc_floor_bottom_left)
	var/datum/anvil_recipe/recipe = new /datum/anvil_recipe/armor/iron/hauberk
	recipe.needed_item = /obj/item/ingot/iron
	workpiece.currecipe = recipe
	workpiece.forceMove(anvil)
	anvil.hingot = workpiece
	var/obj/item/rogueweapon/tongs/tongs = allocate(/obj/item/rogueweapon/tongs, run_loc_floor_bottom_left)
	var/obj/item/bar = allocate(/obj/item/ingot/iron, run_loc_floor_bottom_left)
	var/mob/living/the_mob = consolidate_new(bar)
	bar.forceMove(tongs)
	tongs.hingot = bar
	sleep(1)
	anvil.attackby(tongs, user)
	TEST_ASSERT(QDELETED(bar), "the extra bar should be worked in")
	TEST_ASSERT_EQUAL(the_mob.loc, workpiece, "its player should join the workpiece")

/// Husbandry: shorn wool dropped as a bundle, growing up, a fertile egg hatching, and eating from a haybale.
/datum/unit_test/consolidation_husbandry

/datum/unit_test/consolidation_husbandry/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, get_step(run_loc_floor_bottom_left, NORTH))
	user.mind_initialize()

	// Shearing drops a bundle of cloth.
	var/mob/living/simple_animal/hostile/retaliate/rogue/goat/goat = allocate(/mob/living/simple_animal/hostile/retaliate/rogue/goat, run_loc_floor_bottom_left)
	var/datum/component/domestic_animal/goat_herd = goat.GetComponent(/datum/component/domestic_animal)
	var/obj/item/grain = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_bottom_left)
	var/mob/living/shorn = consolidate_new(grain)
	goat_herd.hand_feed(grain, user)
	TEST_ASSERT(istype(shorn.loc, /obj/effect/abstract/consolidation_meal), "player should be the goat's meal, not [shorn.loc]")
	sleep(1)
	goat_herd.drop_produce(/obj/item/natural/cloth, 3)
	TEST_ASSERT(istype(shorn.loc, /obj/item/natural/bundle/cloth), "the shorn bundle of cloth should take them, not [shorn.loc]")
	allocated += shorn.loc
	sleep(1)

	// A chick growing up keeps its meal.
	var/mob/living/simple_animal/hostile/retaliate/rogue/chick/chick = new(run_loc_floor_top_right)
	var/datum/component/domestic_animal/chick_herd = chick.GetComponent(/datum/component/domestic_animal)
	var/obj/item/feed = allocate(/obj/item/reagent_containers/food/snacks/grown/wheat, run_loc_floor_top_right)
	var/mob/living/grown = consolidate_new(feed)
	chick_herd.hand_feed(feed, user)
	TEST_ASSERT(istype(grown.loc, /obj/effect/abstract/consolidation_meal), "player should be the chick's meal, not [grown.loc]")
	var/mob/living/simple_animal/adult = chick.grow_up()
	TEST_ASSERT(istype(adult), "the chick should grow up")
	allocated += adult
	TEST_ASSERT_EQUAL(grown.loc?.loc, adult, "the meal should move into the grown animal")
	sleep(1)

	// A fertile egg hatching puts its player inside the chick.
	var/obj/item/reagent_containers/food/snacks/rogue/egg/egg = new(run_loc_floor_bottom_left)
	var/mob/living/hatched = consolidate_new(egg)
	egg.fertile = TRUE
	egg.amount_grown = 200
	egg.process()
	TEST_ASSERT(QDELETED(egg), "the egg should hatch")
	TEST_ASSERT(!QDELETED(hatched), "the egg's player should survive hatching")
	TEST_ASSERT(istype(hatched.loc, /obj/effect/abstract/consolidation_meal), "player should be inside the chick, not [hatched.loc]")
	allocated += hatched.loc.loc
	sleep(1)

	// Hay added to a bale becomes its feed; the animal that eats it takes the player.
	var/obj/structure/haybale/bale = allocate(/obj/structure/haybale, run_loc_floor_top_right)
	bale.feed = 1
	var/obj/item/hay = allocate(/obj/item/natural/hay, run_loc_floor_top_right)
	var/mob/living/baled = consolidate_new(hay)
	bale.add_hay(hay)
	TEST_ASSERT_EQUAL(baled.loc, bale, "the hay's player should live in the bale")
	var/mob/living/simple_animal/hostile/retaliate/rogue/cow/cow = allocate(/mob/living/simple_animal/hostile/retaliate/rogue/cow, get_step(run_loc_floor_top_right, WEST))
	var/datum/component/domestic_animal/cow_herd = cow.GetComponent(/datum/component/domestic_animal)
	cow_herd.food_unit = 0
	cow_herd.eat_from_ground(bale)
	TEST_ASSERT(istype(baled.loc, /obj/effect/abstract/consolidation_meal), "the cow eating the hay should take them, not [baled.loc]")
	TEST_ASSERT_EQUAL(baled.loc.loc, cow, "inside the cow")

/// Alchemy cauldron: ingredients become the brew, and the sludge of a failed brew.
/datum/unit_test/consolidation_cauldron

/datum/unit_test/consolidation_cauldron/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, get_step(run_loc_floor_bottom_left, NORTH))
	user.mind_initialize()
	var/obj/machinery/light/rogue/cauldron/cauldron = allocate(/obj/machinery/light/rogue/cauldron, run_loc_floor_bottom_left)
	var/datum/alch_cauldron_recipe/recipe_path
	var/obj/item/alch/herb
	for(var/path in subtypesof(/obj/item/alch))
		var/obj/item/alch/candidate = path
		var/pot = initial(candidate.complete_pot)
		if(!pot || ispath(path, /obj/item/alch/hag_moss))
			continue
		var/datum/alch_cauldron_recipe/pot_recipe = pot
		if(initial(pot_recipe.skill_required) < 1)
			continue
		herb = new path(cauldron)
		recipe_path = pot
		break
	TEST_ASSERT_NOTNULL(herb, "need an ingredient whose recipe needs alchemy skill")
	allocated += herb
	var/mob/living/the_mob = consolidate_new(herb)
	herb.forceMove(cauldron)
	cauldron.ingredients = list(herb)
	cauldron.reagents.add_reagent(/datum/reagent/water, cauldron.waterneed)
	cauldron.lastuser = user // no alchemy skill, so the brew fails into sludge
	cauldron.on = TRUE
	cauldron.brewing = 20
	cauldron.process()
	TEST_ASSERT(QDELETED(herb), "the ingredient should be used up")
	TEST_ASSERT(!QDELETED(the_mob), "its player should survive the failed brew")
	TEST_ASSERT_EQUAL(the_mob.loc, cauldron, "player should be in the cauldron")
	TEST_ASSERT(cauldron.is_stock_player(), "as the sludge")
	TEST_ASSERT(cauldron.reagents.has_reagent(/datum/reagent/yuck), "the failed brew ([recipe_path]) should leave sludge")
	cauldron.on = FALSE

/// Vore: an item is not digested if any player inside refuses digestion, not just the main one.
/datum/unit_test/consolidation_vore_prefs

/datum/unit_test/consolidation_vore_prefs/Run()
	var/obj/item/bucket = allocate(/obj/item/reagent_containers/glass/bucket, run_loc_floor_bottom_left)
	var/mob/living/first = consolidate_new(bucket)
	var/mob/living/second = consolidate_new(bucket)
	first.digestable = TRUE
	second.digestable = FALSE
	TEST_ASSERT(!bucket.digest_act(null, 1, 1), "an extra player refusing digestion should stop it")
	TEST_ASSERT(!QDELETED(bucket), "the item should not be digested")
	second.digestable = TRUE
	TEST_ASSERT(!bucket.consolidation_refuses_vore(TRUE), "nobody refuses once both allow it")

/// Sawmill: the log's player waits in the sawmill and follows the planks that come out after the feed animation.
/datum/unit_test/consolidation_sawmill

/datum/unit_test/consolidation_sawmill/Run()
	sleep(1)
	var/obj/structure/sawmill/mill = allocate(/obj/structure/sawmill, run_loc_floor_bottom_left)
	var/obj/item/log
	for(var/log_type in mill.saw_recipes)
		log = new log_type(mill.tray)
		break
	TEST_ASSERT_NOTNULL(log, "the sawmill should have a recipe")
	allocated += log
	var/mob/living/the_mob = consolidate_new(log)
	log.forceMove(mill.tray)
	mill.current_item = log
	mill.saw_current()
	TEST_ASSERT(QDELETED(log), "the log should be sawn")
	TEST_ASSERT_EQUAL(the_mob.loc, mill, "the log's player should wait in the sawmill")
	sleep(2 SECONDS)
	TEST_ASSERT(!QDELETED(the_mob), "the player should survive")
	TEST_ASSERT(istype(the_mob.loc, /obj/item/natural/wood/plank) || istype(the_mob.loc, /obj/item/natural/bundle/plank), "player should be in the planks, not [the_mob.loc]")
	allocated += the_mob.loc

/// General rule cases: burning to ash, rotting, breaking into debris, a leftover core, and righting a chair carry the
/// player; eating food with no leftover kills them.
/datum/unit_test/consolidation_general_rule

/datum/unit_test/consolidation_general_rule/Run()
	sleep(1)
	var/mob/living/carbon/human/user = allocate(CONSOLIDATION_TEST_HUMAN, get_step(run_loc_floor_bottom_left, NORTH))
	user.mind_initialize()

	// Burned up: into the ash.
	var/obj/item/spectacles = allocate(/obj/item/clothing/mask/rogue/spectacles, run_loc_floor_bottom_left)
	var/mob/living/burned = consolidate_new(spectacles)
	spectacles.burn()
	TEST_ASSERT(!QDELETED(burned), "a burned item's player should survive")
	TEST_ASSERT(istype(burned.loc, /obj/item/natural/ash), "player should be in the ash, not [burned.loc]")
	allocated += burned.loc
	sleep(1)

	// Rotted: into the rotten food.
	var/obj/item/reagent_containers/food/snacks/steak = allocate(/obj/item/reagent_containers/food/snacks/rogue/meat/steak, run_loc_floor_top_right)
	steak.become_rot_type = /obj/item/reagent_containers/food/snacks/rogue/meat_rotten
	var/mob/living/rotted = consolidate_new(steak)
	steak.become_rotten()
	TEST_ASSERT(!QDELETED(rotted), "a rotted item's player should survive")
	TEST_ASSERT(istype(rotted.loc, /obj/item/reagent_containers/food/snacks/rogue/meat_rotten), "player should be in the rotten meat, not [rotted.loc]")
	allocated += rotted.loc
	sleep(1)

	// Broken apart: into the debris.
	var/obj/item/log = allocate(/obj/item/grown/log/tree, run_loc_floor_bottom_left)
	var/mob/living/broken = consolidate_new(log)
	log.deconstruct(FALSE)
	TEST_ASSERT(!QDELETED(broken), "a broken item's player should survive")
	TEST_ASSERT(istype(broken.loc, /obj/item/grown/log/tree/small), "player should be in the debris, not [broken.loc]")
	allocated += broken.loc
	sleep(1)

	// Eaten down to the core: into the core.
	var/obj/item/reagent_containers/food/snacks/apple = allocate(/obj/item/reagent_containers/food/snacks/grown/apple, run_loc_floor_bottom_left)
	var/mob/living/cored = consolidate_new(apple)
	user.put_in_hands(apple)
	apple.reagents.clear_reagents()
	apple.On_Consume(user)
	sleep(3) // The core is put in the eater's hand just after the apple is deleted, so the holder finds it a tick later.
	TEST_ASSERT(!QDELETED(cored), "an eaten apple's player should survive in the core")
	TEST_ASSERT(istype(cored.loc, /obj/item/trash/applecore), "player should be in the core, not [cored.loc]")
	allocated += cored.loc
	sleep(1)

	// Eaten with nothing left: dead.
	var/obj/item/reagent_containers/food/snacks/bread = allocate(/obj/item/reagent_containers/food/snacks/rogue/breadslice, run_loc_floor_bottom_left)
	var/mob/living/eaten = consolidate_new(bread)
	user.dropItemToGround(user.get_active_held_item())
	user.put_in_hands(bread)
	bread.reagents.clear_reagents()
	bread.On_Consume(user)
	sleep(3) // The holder waits a tick for a result before giving up.
	TEST_ASSERT(QDELETED(eaten), "food eaten with nothing left should kill its player")
	sleep(1)

	// A fallen chair set upright: into the chair.
	var/obj/item/chair/rogue/chair = allocate(/obj/item/chair/rogue, run_loc_floor_top_right)
	var/mob/living/seated = consolidate_new(chair)
	chair.plant(user)
	TEST_ASSERT(!QDELETED(seated), "a righted chair's player should survive")
	TEST_ASSERT(istype(seated.loc, /obj/structure/chair), "player should be in the chair, not [seated.loc]")
	allocated += seated.loc

/// A player deleted while inside an object (admin delete, any other death) leaves no references to them in it.
/datum/unit_test/consolidation_deleted_player

/datum/unit_test/consolidation_deleted_player/Run()
	var/obj/item/bucket = allocate(/obj/item/reagent_containers/glass/bucket, run_loc_floor_bottom_left)
	var/mob/living/first = consolidate_new(bucket)
	var/mob/living/second = consolidate_new(bucket)
	bucket.consolidation_stock = first
	qdel(first)
	TEST_ASSERT_EQUAL(bucket.mob_possession, second, "the remaining player should become the main occupant")
	TEST_ASSERT_EQUAL(bucket.consolidation_stock, second, "the stock record should move to the remaining player")
	TEST_ASSERT(!(first in bucket.consolidation_extras), "the deleted player should not be listed")
	qdel(second)
	TEST_ASSERT_NULL(bucket.mob_possession, "no main occupant should be left")
	TEST_ASSERT_NULL(bucket.consolidation_extras, "no extra occupants should be left")
	TEST_ASSERT_NULL(bucket.consolidation_stock, "no stock record should be left")

#undef CONSOLIDATION_TEST_HUMAN
