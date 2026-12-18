/// Sets up a person washed by a fresh bar. Consent and do_after are skipped: this tests the washing itself.
/datum/unit_test/proc/void_soap_setup(list/out)
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	var/obj/item/void_soap/bar = allocate(/obj/item/void_soap, run_loc_floor_bottom_left)
	var/datum/status_effect/washed_away/washed = person.apply_status_effect(/datum/status_effect/washed_away, bar)
	bar.washed_mobs += WEAKREF(person)
	out += person
	out += bar
	out += washed

/datum/unit_test/proc/void_soap_assert_unharmed(mob/living/carbon/human/person)
	TEST_ASSERT_EQUAL(person.getBruteLoss(), 0, "washing should never deal brute damage")
	TEST_ASSERT_EQUAL(person.getOrganLoss(ORGAN_SLOT_BRAIN), 0, "washing should never deal brain damage")
	var/obj/item/bodypart/chest = person.get_bodypart(BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(chest.wounds), 0, "washing should never leave wounds on the chest")
	TEST_ASSERT_EQUAL(person.stat, CONSCIOUS, "washing should never knock anyone out")

/// Hands, feet and limbs go into the bar; anything cut off falls off as a piece; senses and the head work; nothing is harmed
/datum/unit_test/void_soap

/datum/unit_test/void_soap/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/obj/item/void_soap/bar = parts[2]
	var/datum/status_effect/washed_away/washed = parts[3]
	TEST_ASSERT(washed && !QDELETED(washed), "the washed_away effect should apply")

	// Worn things stay on the part that wears them
	var/obj/item/clothing/gloves/roguetown/leather/gloves = allocate(/obj/item/clothing/gloves/roguetown/leather, run_loc_floor_bottom_left)
	var/obj/item/clothing/shoes/roguetown/boots/boots = allocate(/obj/item/clothing/shoes/roguetown/boots, run_loc_floor_bottom_left)
	TEST_ASSERT(person.equip_to_slot_if_possible(gloves, SLOT_GLOVES, disable_warning = TRUE), "the test person should be able to wear gloves")
	TEST_ASSERT(person.equip_to_slot_if_possible(boots, SLOT_SHOES, disable_warning = TRUE), "the test person should be able to wear boots")
	var/gloves_drawn = !!person.overlays_standing[GLOVES_LAYER]
	TEST_ASSERT(gloves_drawn, "the test person draws their gloves")

	// A hand alone: the arm stays, nothing can be held in that hand
	var/obj/item/bodypart/left_arm = person.get_bodypart(BODY_ZONE_L_ARM)
	var/left_index = left_arm.held_index
	washed.wash(BODY_ZONE_PRECISE_L_HAND)
	TEST_ASSERT_EQUAL(person.gloves, gloves, "the gloves stay on with a hand gone")
	if(gloves_drawn)
		TEST_ASSERT(person.overlays_standing[GLOVES_LAYER], "the body still draws the glove on the hand it has")
		var/list/glove_entries = washed.worn_looks["[GLOVES_LAYER]"]
		TEST_ASSERT(length(glove_entries) == 1 && glove_entries[1][1] == BODY_ZONE_PRECISE_L_HAND, "the other glove goes with the washed hand")
	TEST_ASSERT_EQUAL(person.get_num_arms(), 2, "washing a hand keeps the arm")
	TEST_ASSERT(istype(person.get_item_for_held_index(left_index), /obj/item/void_soap_stump), "a handless arm can't hold things")
	TEST_ASSERT_EQUAL(length(washed.pieces), 0, "a hand in the bar is not a piece")
	TEST_ASSERT(findtext(person.generate_icon_render_key(), "soap_l_hand"), "a washed hand should force a body redraw")

	// A foot alone: that leg can't hold you up
	washed.wash(BODY_ZONE_PRECISE_L_FOOT)
	TEST_ASSERT_EQUAL(person.get_num_legs(), 1, "a footless leg can't hold you up")
	TEST_ASSERT_EQUAL(person.shoes, boots, "the boots stay on with a foot gone")

	// Limbs whose hand or foot is already in the bar: nothing falls off
	washed.wash(BODY_ZONE_L_ARM)
	washed.wash(BODY_ZONE_L_LEG)
	TEST_ASSERT_NULL(person.get_bodypart(BODY_ZONE_L_ARM), "the left arm should be gone from the body")
	TEST_ASSERT_EQUAL(left_arm.loc, bar, "the washed arm should be inside the bar")
	TEST_ASSERT_NULL(person.get_item_for_held_index(left_index), "no blocker left once the arm is gone")
	TEST_ASSERT_EQUAL(length(washed.pieces), 0, "nothing left hanging off those limbs")

	// An arm whose hand is kept: the hand falls off as a piece that can hold things
	var/obj/item/bodypart/right_arm = person.get_bodypart(BODY_ZONE_R_ARM)
	washed.wash(BODY_ZONE_R_ARM)
	var/mob/living/simple_animal/void_soap_piece/hand_piece = washed.piece_with(BODY_ZONE_PRECISE_R_HAND)
	TEST_ASSERT_NOTNULL(hand_piece, "the kept hand should fall off as a piece")
	TEST_ASSERT(hand_piece.dextrous, "a hand piece can hold things")
	if(gloves_drawn)
		TEST_ASSERT_NULL(person.overlays_standing[GLOVES_LAYER], "no hands on the body: no gloves drawn on it")
		var/glove_on_hand = FALSE
		for(var/image/I as anything in hand_piece.build_images(washed))
			if(I.layer == -GLOVES_LAYER)
				glove_on_hand = TRUE
		TEST_ASSERT(glove_on_hand, "the loose hand draws its glove")

	// What a loose part wears comes off only by hands next to that part
	TEST_ASSERT_EQUAL(person.gloves, gloves, "the glove stays on the loose hand")
	var/turf/hand_home = hand_piece.loc
	var/turf/far_spot = locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)
	usr = person
	TEST_ASSERT(person.canUnEquip(gloves), "the body can take off the glove of a hand beside it")
	hand_piece.forceMove(far_spot)
	TEST_ASSERT(!person.canUnEquip(gloves), "but not from a hand across the room")
	TEST_ASSERT(!person.temporarilyRemoveItemFromInventory(gloves) && person.gloves == gloves, "not even by clicking it in the inventory")
	TEST_ASSERT(person.canUnEquip(boots), "the boots on its own foot still come off")
	var/mob/living/carbon/human/stranger = allocate(/mob/living/carbon/human/species/human/northern, far_spot)
	usr = stranger
	TEST_ASSERT(person.canUnEquip(gloves), "someone next to the loose hand can take its glove off")
	// Putting things on: the same reach, checked on an empty slot
	usr = null
	TEST_ASSERT(person.canUnEquip(gloves), "nobody acting (the soap itself) is never stopped")
	person.dropItemToGround(gloves, force = TRUE)
	usr = person
	TEST_ASSERT(!person.can_equip(gloves, SLOT_GLOVES, disable_warning = TRUE), "the body can't put a glove on a hand across the room")
	usr = stranger
	TEST_ASSERT(person.can_equip(gloves, SLOT_GLOVES, disable_warning = TRUE), "someone next to the loose hand can")
	usr = null
	TEST_ASSERT(person.equip_to_slot_if_possible(gloves, SLOT_GLOVES, disable_warning = TRUE), "the glove goes back on")
	hand_piece.void_soap_dragging = TRUE
	TEST_ASSERT(!hand_piece.can_be_held(stranger), "dragging a part opens its menu without scooping it up")
	hand_piece.void_soap_dragging = FALSE
	// One stamina and energy pool: a part spends the person's, and every part shows it
	var/stamina_before = person.stamina
	var/energy_before = person.energy
	hand_piece.stamina_add(10)
	TEST_ASSERT(person.stamina > stamina_before, "a part's effort tires the whole person: [stamina_before] -> [person.stamina]")
	TEST_ASSERT_EQUAL(hand_piece.stamina, person.stamina, "and the part shows the same stamina")
	hand_piece.energy_add(-50)
	TEST_ASSERT(person.energy < energy_before, "a part spends the person's energy")
	TEST_ASSERT_EQUAL(hand_piece.energy, person.energy, "and shows the same energy")
	// Spells: combat magic is cut off in pieces, scene and utility spells still work
	TEST_ASSERT(void_soap_spell_blocked(person, /datum/action/cooldown/spell/projectile/spitfire), "the body can't cast a combat spell")
	TEST_ASSERT(void_soap_spell_blocked(hand_piece, /datum/action/cooldown/spell/projectile/spitfire), "nor can a loose part")
	TEST_ASSERT(!void_soap_spell_blocked(person, /datum/action/cooldown/spell/hypnotic_gaze), "hypnotic command still works from the body")
	TEST_ASSERT(void_soap_spell_blocked(hand_piece, /datum/action/cooldown/spell/hypnotic_gaze), "but not from a loose part")
	TEST_ASSERT(!void_soap_spell_blocked(person, /obj/effect/proc_holder/spell/targeted/touch/sizespell), "and the size spell")
	TEST_ASSERT(!void_soap_spell_blocked(stranger, /datum/action/cooldown/spell/projectile/spitfire), "someone who isn't washed casts as normal")
	TEST_ASSERT(!void_soap_spell_blocked(hand_piece, /datum/action/cooldown/spell/murkling_shapeshift), "shapeshifting still works, to tear free")
	TEST_ASSERT(!void_soap_spell_blocked(person, /obj/effect/proc_holder/spell/targeted/shapeshift), "as do the witch's shapes")
	TEST_ASSERT(void_soap_spell_blocked(person, /datum/action/cooldown/spell/create_campfire), "a campfire isn't on the list")
	hand_piece.forceMove(hand_home)
	hand_piece.crawl_turn(EAST)
	TEST_ASSERT_EQUAL(hand_piece.lie_angle, -90, "crawling east: the hand lies down pointing east")
	TEST_ASSERT(hand_piece.transform.b != 0, "crawling east: the piece is turned")
	hand_piece.crawl_turn(NORTH)
	TEST_ASSERT_EQUAL(hand_piece.lie_angle, 180, "crawling north: the hand points up")
	hand_piece.crawl_turn(SOUTH)
	TEST_ASSERT_EQUAL(hand_piece.lie_angle, 0, "crawling south: the hand points down")
	var/list/hand_images = hand_piece.build_images(washed)
	var/hand_drawn = 0
	var/list/hand_debug = list()
	for(var/image/I as anything in hand_images)
		hand_debug += "[I.icon]/[I.icon_state]/[I.layer]"
		hand_drawn = max(hand_drawn, void_soap_image_bottom(I))
	TEST_ASSERT(hand_drawn, "a loose hand should draw something: [english_list(hand_debug, "nothing")]")
	TEST_ASSERT(findtext(hand_piece.name, person.real_name) == 0, "a loose hand shouldn't carry the character's real name")
	TEST_ASSERT(hand_piece.can_crawl(), "a hand can drag itself along")
	TEST_ASSERT_EQUAL(right_arm.loc, bar, "the arm itself goes into the bar")
	TEST_ASSERT(HAS_TRAIT(person, TRAIT_NOSSDINDICATOR), "the body should not show as asleep while there are pieces")

	// A leg whose foot is kept: the foot falls off
	washed.wash(BODY_ZONE_R_LEG)
	var/mob/living/simple_animal/void_soap_piece/foot_piece = washed.piece_with(BODY_ZONE_PRECISE_R_FOOT)
	TEST_ASSERT_NOTNULL(foot_piece, "the kept foot should fall off as a piece")
	TEST_ASSERT(!foot_piece.dextrous, "a foot can't hold things")
	TEST_ASSERT(foot_piece.can_crawl(), "a lone foot can squirm")
	TEST_ASSERT_EQUAL(foot_piece.crawl_speed(), 1, "a foot without its leg squirms at the slowest pace")
	TEST_ASSERT_EQUAL(person.get_num_arms(), 0, "no arms left")
	TEST_ASSERT_EQUAL(person.get_num_legs(), 0, "no legs left")
	person.set_resting(FALSE)
	person.update_mobility()
	TEST_ASSERT(person.mobility_flags & MOBILITY_MOVE, "a limbless body can wriggle")
	TEST_ASSERT(LAZYACCESS(person.movespeed_modification, MOVESPEED_ID_VOID_SOAP_WRIGGLE), "a limbless body wriggles slowly")
	TEST_ASSERT(!(person.mobility_flags & MOBILITY_STAND), "a limbless washed body should not stand")

	// A piece's hurts land on its real bodypart (a hand is part of its arm); the piece itself never dies
	hand_piece.adjustBruteLoss(10)
	TEST_ASSERT_EQUAL(right_arm.brute_dam, 10, "a hurt hand piece hurts its arm")
	TEST_ASSERT_EQUAL(hand_piece.stat, CONSCIOUS, "pieces never die")
	hand_piece.adjustBruteLoss(-10)
	TEST_ASSERT_EQUAL(right_arm.brute_dam, 0, "healing a piece heals its arm")
	TEST_ASSERT(hand_piece.can_be_held(person), "pieces can be picked up")
	void_soap_assert_unharmed(person)

	// Senses
	washed.wash(BODY_ZONE_PRECISE_L_EYE)
	TEST_ASSERT(HAS_TRAIT(person, TRAIT_CYCLOPS_LEFT), "left eye washed: left side dark")
	TEST_ASSERT(!HAS_TRAIT(person, TRAIT_BLIND), "one eye washed: not blind")
	washed.wash(BODY_ZONE_PRECISE_R_EYE)
	TEST_ASSERT(HAS_TRAIT(person, TRAIT_BLIND), "both eyes washed: blind")
	washed.wash(BODY_ZONE_PRECISE_EARS)
	TEST_ASSERT(HAS_TRAIT(person, TRAIT_DEAF), "ears washed: deaf")
	washed.wash(BODY_ZONE_PRECISE_NOSE)
	TEST_ASSERT(!person.can_smell(), "nose washed: can't smell")
	var/old_int = person.STAINT
	TEST_ASSERT_EQUAL(void_soap_zone_key(BODY_ZONE_PRECISE_SKULL), BODY_ZONE_PRECISE_SKULL, "the cranium is its own zone, not the whole head")
	washed.wash(BODY_ZONE_PRECISE_SKULL)
	TEST_ASSERT_EQUAL(person.STAINT, 1, "cranium washed: INT 1")
	TEST_ASSERT(!person.is_literate(), "cranium washed: can't read")
	TEST_ASSERT(!person.can_read(null, TRUE), "cranium washed: can_read refuses")
	TEST_ASSERT(person.get_bodypart(BODY_ZONE_HEAD), "cranium washed: the head stays on")
	washed.restore(BODY_ZONE_PRECISE_SKULL, person)
	TEST_ASSERT_EQUAL(person.STAINT, old_int, "cranium restored: INT back")
	washed.wash(BODY_ZONE_PRECISE_SKULL)
	var/mob/living/wits_piece = washed.piece_with(BODY_ZONE_PRECISE_R_HAND)
	TEST_ASSERT_NOTNULL(wits_piece, "the loose hand should still be a piece here")
	TEST_ASSERT_EQUAL(wits_piece.STAINT, 1, "cranium washed: loose parts have INT 1 too")
	washed.wash(BODY_ZONE_PRECISE_MOUTH)
	TEST_ASSERT(!HAS_TRAIT(person, TRAIT_MUTE), "mouth washed: still makes sound, not mute")
	TEST_ASSERT_EQUAL(washed.mumbling, person, "mouth washed: speech is muffled")
	var/obj/item/reagent_containers/drink = allocate(/obj/item/reagent_containers, run_loc_floor_bottom_left)
	TEST_ASSERT(!drink.canconsume(person, person, TRUE), "no mouth: can't eat or drink")
	TEST_ASSERT(!person.has_mouth(), "no mouth: nothing uses the mouth")
	var/obj/item/reagent_containers/powder/snuff = allocate(/obj/item/reagent_containers/powder, run_loc_floor_bottom_left)
	TEST_ASSERT(person.void_soap_lacks(BODY_ZONE_PRECISE_NOSE), "no nose: lacks a nose")
	TEST_ASSERT(!snuff.canconsume(person, person, TRUE), "no nose: can't snort")
	var/muffled = void_soap_mumble("where are my legs?")
	TEST_ASSERT(!findtext(muffled, "legs"), "muffled speech should not keep the words")
	TEST_ASSERT_EQUAL(copytext(muffled, -1), "?", "muffled speech keeps the final punctuation")
	TEST_ASSERT(findtext(person.generate_icon_render_key(), "soap_l_eye"), "washed eyes should force a body redraw")

	// Whole head into the bar: mute plus out-of-body view, overriding the targeted senses
	washed.wash(BODY_ZONE_HEAD)
	var/obj/item/bodypart/head/head = person.get_bodypart(BODY_ZONE_HEAD)
	TEST_ASSERT_NOTNULL(head, "the head must never really come off")
	TEST_ASSERT(HAS_TRAIT(person, TRAIT_MUTE), "head washed: really mute")
	TEST_ASSERT_NULL(washed.mumbling, "head washed: no mumbling, just silence")
	TEST_ASSERT_EQUAL(length(head.get_limb_icon(FALSE)), 0, "head washed: the head (hair included) draws nothing")
	TEST_ASSERT(!HAS_TRAIT(person, TRAIT_BLIND), "head washed: out-of-body view replaces blindness")
	TEST_ASSERT(!HAS_TRAIT(person, TRAIT_DEAF), "head washed: out-of-body view replaces deafness")
	TEST_ASSERT_NOTNULL(person.get_filter("void_soap_wash"), "head washed: worn things on the head hidden")
	TEST_ASSERT_NOTNULL(person.screens["void_soap"], "head washed: out-of-body overlay shown")

	// Head back on the neck: the targeted senses are still gone
	washed.restore(BODY_ZONE_HEAD, person)
	TEST_ASSERT(HAS_TRAIT(person, TRAIT_BLIND), "head restored: both eyes still washed, so blind again")
	TEST_ASSERT(HAS_TRAIT(person, TRAIT_DEAF), "head restored: ears still washed, so deaf again")
	TEST_ASSERT_NULL(person.get_filter("void_soap_wash"), "head restored: nothing hidden")
	TEST_ASSERT_EQUAL(washed.mumbling, person, "head restored: mouth still washed, so back to mumbling")
	TEST_ASSERT(length(head.get_limb_icon(FALSE)) > 0, "head restored: head draws again")

	// The right arm back onto the body, then the loose hand onto the arm
	washed.restore(BODY_ZONE_R_ARM, person)
	TEST_ASSERT_EQUAL(person.get_bodypart(BODY_ZONE_R_ARM), right_arm, "the same arm should come back")
	TEST_ASSERT(istype(person.get_item_for_held_index(right_arm.held_index), /obj/item/void_soap_stump), "arm back without its hand: still can't hold")
	TEST_ASSERT(washed.join(hand_piece, person), "the hand should fit back onto the arm")
	TEST_ASSERT(QDELETED(hand_piece), "the joined piece should be gone")
	TEST_ASSERT_NULL(person.get_item_for_held_index(right_arm.held_index), "hand back: can hold again")
	void_soap_assert_unharmed(person)

	// Destroying the bar gives everything back
	qdel(bar)
	for(var/zone in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
		TEST_ASSERT_NOTNULL(person.get_bodypart(zone), "[zone] should return when the bar is destroyed")
	TEST_ASSERT(QDELETED(foot_piece), "the loose foot should rejoin when the bar is destroyed")
	TEST_ASSERT_EQUAL(person.get_num_legs(), 2, "both feet back: standing on both legs")
	TEST_ASSERT_NULL(person.has_status_effect(/datum/status_effect/washed_away), "the effect should end when the bar is destroyed")
	for(var/trait in list(TRAIT_BLIND, TRAIT_DEAF, TRAIT_MUTE, TRAIT_NO_SMELL, TRAIT_CYCLOPS_LEFT, TRAIT_CYCLOPS_RIGHT))
		TEST_ASSERT(!HAS_TRAIT(person, trait), "[trait] should be cleared when the bar is destroyed")
	TEST_ASSERT(!HAS_TRAIT(person, TRAIT_WASHED_WRIGGLE), "wriggling should end with the effect")
	TEST_ASSERT(person.can_smell(), "smell should return")
	TEST_ASSERT_EQUAL(person.STAINT, old_int, "INT should return when the bar is destroyed")
	void_soap_assert_unharmed(person)

/// OOC Escape restores everything and ends the effect; the last restored part ends it too
/datum/unit_test/void_soap_escape

/datum/unit_test/void_soap_escape/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/obj/item/void_soap/bar = parts[2]
	var/datum/status_effect/washed_away/washed = parts[3]
	washed.wash(BODY_ZONE_R_ARM)
	washed.wash(BODY_ZONE_PRECISE_MOUTH)
	var/mob/living/simple_animal/void_soap_piece/hand_piece = washed.piece_with(BODY_ZONE_PRECISE_R_HAND)
	TEST_ASSERT(person.void_soap_ooc_escape(), "OOC Escape should report it handled the washed state")
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_R_ARM), "OOC Escape should return the arm")
	TEST_ASSERT(QDELETED(hand_piece), "OOC Escape should put the loose hand back")
	TEST_ASSERT_NULL(person.get_item_for_held_index(2), "OOC Escape should leave the hand free")
	TEST_ASSERT_NULL(person.has_status_effect(/datum/status_effect/washed_away), "OOC Escape should end the effect")
	TEST_ASSERT_EQUAL(length(bar.washed_mobs), 0, "the bar should forget the person")
	TEST_ASSERT(!person.void_soap_ooc_escape(), "OOC Escape with nothing washed should do nothing")

	// Restoring the last washed part ends the effect on its own
	var/datum/status_effect/washed_away/again = person.apply_status_effect(/datum/status_effect/washed_away, bar)
	again.wash(BODY_ZONE_PRECISE_L_HAND)
	again.restore(BODY_ZONE_PRECISE_L_HAND, person)
	TEST_ASSERT_NULL(person.has_status_effect(/datum/status_effect/washed_away), "restoring the last part should end the effect")
	void_soap_assert_unharmed(person)

/// The torso takes the body into the bar; pieces split, shift, rejoin; the neck drops the head; nearby actions are felt
/datum/unit_test/void_soap_pieces

/datum/unit_test/void_soap_pieces/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/obj/item/void_soap/bar = parts[2]
	var/datum/status_effect/washed_away/washed = parts[3]
	person.mind_initialize()
	var/datum/mind/player = person.mind
	TEST_ASSERT_NOTNULL(player, "test person should have a mind")

	// Torso into the bar: the body goes with it, everything else falls apart into joined groups
	washed.wash(BODY_ZONE_PRECISE_L_HAND)
	person.put_in_hands(bar)
	TEST_ASSERT_EQUAL(bar.loc, person, "washing your own torso: the bar starts in your hand")
	washed.wash(BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(person.loc, bar, "the body goes into the bar, clothes and all")
	TEST_ASSERT_EQUAL(bar.loc, run_loc_floor_bottom_left, "a bar washing its own holder falls to the floor first")
	TEST_ASSERT_EQUAL(length(washed.pieces), 4, "head, left arm, right arm with hand, and the lower half (waist, groin, legs, feet)")
	var/mob/living/simple_animal/void_soap_piece/head_piece = washed.piece_with(BODY_ZONE_HEAD)
	var/mob/living/simple_animal/void_soap_piece/left_arm_piece = washed.piece_with(BODY_ZONE_L_ARM)
	var/mob/living/simple_animal/void_soap_piece/right_arm_piece = washed.piece_with(BODY_ZONE_R_ARM)
	var/mob/living/simple_animal/void_soap_piece/right_leg_piece = washed.piece_with(BODY_ZONE_R_LEG)
	TEST_ASSERT_EQUAL(right_arm_piece, washed.piece_with(BODY_ZONE_PRECISE_R_HAND), "arm and hand stay one piece")
	TEST_ASSERT_EQUAL(right_leg_piece, washed.piece_with(BODY_ZONE_PRECISE_R_FOOT), "leg and foot stay one piece")
	TEST_ASSERT_EQUAL(right_leg_piece, washed.piece_with(BODY_ZONE_PRECISE_GROIN), "the legs hang off the groin")
	TEST_ASSERT_EQUAL(right_leg_piece, washed.piece_with(BODY_ZONE_PRECISE_STOMACH), "the waist joins the groin")
	// Standing legs lie down and get back up; a part that can't stand doesn't lie down
	TEST_ASSERT(right_leg_piece.can_stand(), "the lower half stands")
	right_leg_piece.set_resting(TRUE)
	TEST_ASSERT(right_leg_piece.resting && right_leg_piece.lie_angle != 0, "it lies down on its side")
	TEST_ASSERT(right_leg_piece.mobility_flags & MOBILITY_MOVE, "and can still shuffle along")
	right_leg_piece.set_resting(FALSE)
	TEST_ASSERT(!right_leg_piece.resting && right_leg_piece.lie_angle == 0, "and stands back up")
	head_piece.set_resting(TRUE)
	TEST_ASSERT(!head_piece.resting, "a head has nothing to lie down from")
	TEST_ASSERT_EQUAL(right_leg_piece, washed.piece_with(BODY_ZONE_L_LEG), "both legs on one lower half")
	TEST_ASSERT(BODY_ZONE_PRECISE_NECK in head_piece.segments, "the neck goes with the head")
	TEST_ASSERT(right_arm_piece.dextrous, "an arm with its hand can hold things")
	TEST_ASSERT(!left_arm_piece.dextrous, "an arm without its hand can't")
	TEST_ASSERT_EQUAL(player.current, head_piece, "the player follows the head out of the body")

	// A carried part can be thrown off the tile
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	right_leg_piece.forceMove(thrower.loc)
	var/obj/item/mob_item/carried = right_leg_piece.become_item()
	TEST_ASSERT(thrower.put_in_hands(carried), "the leg should be picked up")
	var/turf/start_turf = get_turf(thrower)
	var/turf/aim = get_step(get_step(get_step(start_turf, NORTH), NORTH), NORTH)
	thrower.throw_item(aim)
	var/waited = 0
	while(right_leg_piece.throwing && waited < 50)
		sleep(1)
		waited++
	TEST_ASSERT(isturf(right_leg_piece.loc) && right_leg_piece.loc != start_turf, "a thrown part should land off the thrower's tile")
	right_leg_piece.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT(!HAS_TRAIT(head_piece, TRAIT_MUTE), "a head piece can talk")
	TEST_ASSERT(findtext(head_piece.name, "head"), "a head with its neck is called a head: [head_piece.name]")
	TEST_ASSERT(findtext(head_piece.name, person.real_name), "a head is recognisable")
	TEST_ASSERT(head_piece.can_crawl(), "a head can squirm")
	TEST_ASSERT_EQUAL(head_piece.crawl_speed(), 1, "a head squirms at the slowest pace")
	head_piece.setDir(EAST)
	TEST_ASSERT_EQUAL(head_piece.dir, EAST, "a head can turn")
	// Biting: the loose head bites with its mouth, the body without one can't
	TEST_ASSERT(person.void_soap_lacks(BODY_ZONE_PRECISE_MOUTH), "the body has no mouth with its head off")
	TEST_ASSERT(head_piece.can_bite_with_mouth(), "a loose head with its mouth can bite")
	TEST_ASSERT(!right_leg_piece.can_bite_with_mouth(), "a lower half can't")
	head_piece.forceMove(thrower.loc)
	head_piece.zone_selected = BODY_ZONE_CHEST
	var/brute_before = thrower.getBruteLoss()
	head_piece.rog_intent_change(2)
	TEST_ASSERT_EQUAL(head_piece.used_intent?.type, INTENT_HARM, "the head can switch to harm intent")
	head_piece.next_move = 0
	head_piece.resolveAdjacentClick(thrower, null, list())
	TEST_ASSERT(thrower.getBruteLoss() > brute_before, "a harm click from the head bites: [brute_before] -> [thrower.getBruteLoss()]")
	brute_before = thrower.getBruteLoss()
	head_piece.next_move = 0
	TEST_ASSERT(head_piece.try_bite(thrower), "the head bites someone next to it")
	TEST_ASSERT(thrower.getBruteLoss() > brute_before, "and the bite hurts: [brute_before] -> [thrower.getBruteLoss()]")
	head_piece.rog_intent_change(1)
	head_piece.forceMove(run_loc_floor_bottom_left)
	// Damage on a loose part shows: on the doll, on examining the part, and on checking yourself
	var/obj/item/bodypart/loose_leg = right_leg_piece.damage_part()
	right_leg_piece.adjustBruteLoss(15)
	TEST_ASSERT(loose_leg.brute_dam >= 15, "a hit on the loose leg lands on the real leg: [loose_leg.brute_dam]")
	TEST_ASSERT_EQUAL(void_soap_doll_owner(person), person, "the body's doll shows the whole person")
	TEST_ASSERT_EQUAL(void_soap_doll_owner(right_leg_piece), person, "and so does a part's")
	var/list/leg_exam = right_leg_piece.examine(thrower)
	var/found_leg = FALSE
	for(var/line in leg_exam)
		if(findtext("[line]", capitalize(loose_leg.name)))
			found_leg = TRUE
	TEST_ASSERT(found_leg, "examining the loose leg shows its injuries")
	var/list/self_check = person.check_for_injuries(head_piece, silent = TRUE)
	var/missing_leg = FALSE
	var/shows_leg = FALSE
	for(var/line in self_check)
		if(findtext("[line]", capitalize(parse_zone(loose_leg.body_zone))) && findtext("[line]", "MISSING"))
			missing_leg = TRUE
		if(findtext("[line]", capitalize(loose_leg.name)))
			shows_leg = TRUE
	TEST_ASSERT(!missing_leg && shows_leg, "checking yourself from a part shows the loose leg's injuries, not missing")
	right_leg_piece.adjustBruteLoss(-15)
	// A hit aimed at one leg lands on that leg
	var/obj/item/bodypart/r_leg = washed.limbs[BODY_ZONE_R_LEG]
	var/obj/item/bodypart/l_leg = washed.limbs[BODY_ZONE_L_LEG]
	var/l_before = l_leg.brute_dam
	// The lather shows on what's washed, wherever it is
	right_leg_piece.forceMove(get_step(get_turf(thrower), NORTH))
	var/list/lather = void_soap_lather(thrower, right_leg_piece)
	TEST_ASSERT(length(lather) == 1 && istype(lather[1], /obj/effect/temp_visual/void_soap_lather) && get_turf(lather[1]) == get_turf(right_leg_piece), "the bubbles show on the part, and nothing else")
	QDEL_LIST(lather)
	TEST_ASSERT_EQUAL(right_leg_piece.simple_limb_hit(BODY_ZONE_R_LEG), r_leg.name, "the hit is named after the leg it lands on")
	right_leg_piece.apply_damage(10, BRUTE, "body")
	TEST_ASSERT(r_leg.brute_dam >= 10, "aimed at the right leg: the right leg is hurt: [r_leg.brute_dam]")
	TEST_ASSERT_EQUAL(l_leg.brute_dam, l_before, "and the left leg isn't")
	TEST_ASSERT_NULL(right_leg_piece.hit_zone, "the aim is used up by the hit")
	right_leg_piece.simple_limb_hit(BODY_ZONE_PRECISE_L_FOOT)
	TEST_ASSERT_EQUAL(right_leg_piece.damage_part(), l_leg, "aimed at a foot: its leg takes it")
	right_leg_piece.hit_zone = null
	var/list/missed_onto = list()
	for(var/swing in 1 to 40)
		missed_onto |= right_leg_piece.damage_part(BODY_ZONE_CHEST)
	TEST_ASSERT((r_leg in missed_onto) && (l_leg in missed_onto), "a missed aim (onto the chest) lands on either leg, not always the left")
	r_leg.brute_dam = 0
	// A real blade wounds a loose leg, and its bleeding drains the person
	var/obj/item/rogueweapon/sword/blade = allocate(/obj/item/rogueweapon/sword, get_turf(thrower))
	thrower.put_in_active_hand(blade)
	thrower.update_a_intents()
	thrower.used_intent = thrower.a_intent
	thrower.zone_selected = BODY_ZONE_R_LEG
	right_leg_piece.forceMove(get_turf(thrower))
	for(var/swing in 1 to 10)
		right_leg_piece.attacked_by(blade, thrower)
		if(length(r_leg.wounds) || length(l_leg.wounds))
			break
	TEST_ASSERT(length(r_leg.wounds) || length(l_leg.wounds), "a sword wounds a loose leg (r [r_leg.brute_dam], l [l_leg.brute_dam])")
	TEST_ASSERT(!HAS_TRAIT(right_leg_piece, TRAIT_SIMPLE_WOUNDS), "the part is only marked for wounds during the hit")
	thrower.dropItemToGround(blade)
	for(var/obj/item/bodypart/leg as anything in list(r_leg, l_leg))
		QDEL_LIST(leg.wounds)
		leg.wounds = null
		leg.brute_dam = 0
		leg.burn_dam = 0
	washed.update_loose_bleeding()
	// A loose wound bleeds from the person's blood, clots, can be sewn and healed, like one on the body
	var/datum/wound/cut = new /datum/wound()
	cut.bleed_rate = 3
	cut.clotting_rate = 0.5
	cut.clotting_threshold = 0
	cut.whp = 10
	cut.passive_healing = 0
	LAZYADD(r_leg.wounds, cut)
	washed.update_loose_bleeding()
	TEST_ASSERT_EQUAL(r_leg.bleeding, 3, "the loose leg shows its wound's bleeding")
	TEST_ASSERT(washed.loose_bleed[BODY_ZONE_R_LEG] > 0, "and it drains the person")
	TEST_ASSERT(person.get_bleed_rate() >= 3, "the person bleeds from it: [person.get_bleed_rate()]")
	washed.process_loose_wounds()
	TEST_ASSERT_EQUAL(cut.bleed_rate, 2.5, "a loose wound clots like one on the body")
	cut.set_bleed_rate(1) // as sewing does
	TEST_ASSERT_EQUAL(cut.bleed_rate, 1, "sewing a loose wound slows its bleeding")
	r_leg.brute_dam = 20
	person.heal_overall_damage(10, 0)
	TEST_ASSERT(r_leg.brute_dam < 20, "healing the person reaches the loose leg: [r_leg.brute_dam]")
	TEST_ASSERT(cut in person.get_wounds(), "a health potion sees the loose wound (it only heals wounds when there are any)")
	person.heal_wounds(100)
	TEST_ASSERT(QDELETED(cut) && !(cut in r_leg.wounds), "healing the person's wounds heals the loose one")
	TEST_ASSERT_NULL(washed.loose_bleed[BODY_ZONE_R_LEG], "and the leg stops bleeding")
	// A health potion heals a loose leg's damage and wounds, as it does the body's
	var/datum/wound/scrape = new /datum/wound()
	scrape.bleed_rate = 0
	scrape.whp = 30
	LAZYADD(r_leg.wounds, scrape)
	r_leg.brute_dam = 30
	person.reagents.add_reagent(/datum/reagent/medicine/healthpot, 30)
	var/datum/reagent/potion = person.reagents.get_reagent(/datum/reagent/medicine/healthpot)
	for(var/sip in 1 to 10)
		potion.on_mob_life(person)
	TEST_ASSERT(r_leg.brute_dam < 30, "a health potion heals the loose leg: [r_leg.brute_dam]")
	TEST_ASSERT(QDELETED(scrape) || scrape.whp < 30, "and its wound")
	person.reagents.clear_reagents()
	if(!QDELETED(scrape))
		qdel(scrape)
	washed.update_loose_bleeding()
	r_leg.brute_dam = 0
	var/obj/item/natural/cloth/wrap = allocate(/obj/item/natural/cloth, get_turf(thrower))
	thrower.put_in_active_hand(wrap)
	thrower.zone_selected = BODY_ZONE_R_LEG
	right_leg_piece.forceMove(get_turf(thrower))
	wrap.bandage_speed = 0
	wrap.attack(right_leg_piece, thrower)
	TEST_ASSERT_EQUAL(r_leg.bandage, wrap, "a loose leg can be bandaged")
	r_leg.bandage = null
	qdel(wrap)
	washed.loose_bleed.Cut()
	right_leg_piece.forceMove(run_loc_floor_bottom_left)
	// Running legs tire the person
	var/stam_before = person.stamina
	right_leg_piece.m_intent = MOVE_INTENT_RUN
	var/turf/run_from = get_turf(right_leg_piece)
	right_leg_piece.Move(get_step(run_from, EAST), EAST)
	if(get_turf(right_leg_piece) != run_from)
		TEST_ASSERT(person.stamina > stam_before, "running on loose legs tires the person: [stam_before] -> [person.stamina]")
	right_leg_piece.m_intent = MOVE_INTENT_WALK
	right_leg_piece.forceMove(run_loc_floor_bottom_left)
	right_arm_piece.setDir(EAST)
	TEST_ASSERT_EQUAL(right_arm_piece.dir, SOUTH, "limbs always face the front")
	TEST_ASSERT_EQUAL(right_arm_piece.get_move_base_delay(), void_soap_crawl_delay(right_arm_piece.STASPD), "pieces crawl at their own SPD")
	TEST_ASSERT(!person.has_mouth(), "no head on the body: no mouth")
	var/obj/item/reagent_containers/drug = allocate(/obj/item/reagent_containers, run_loc_floor_bottom_left)
	TEST_ASSERT(!drug.canconsume(person, person, TRUE), "no head on the body: nothing to eat, drink or snort with")
	// Reattaching needs the loose part aimed at; otherwise it's a pick-up
	person.zone_selected = BODY_ZONE_CHEST
	TEST_ASSERT(!washed.aimed_at_loose_part(person, right_arm_piece), "aiming at your own chest picks the arm up")
	person.zone_selected = BODY_ZONE_PRECISE_R_HAND
	TEST_ASSERT(washed.aimed_at_loose_part(person, right_arm_piece), "aiming at the hand reattaches the arm and hand")
	TEST_ASSERT(washed.aimed_at_loose_part(head_piece, person), "a handless piece always tries to reattach")
	TEST_ASSERT_NOTNULL(washed.soap_eye, "the body in the bar gets an eye to see out")
	TEST_ASSERT_EQUAL(get_turf(washed.soap_eye), get_turf(bar), "the eye sits where the bar is")
	TEST_ASSERT(HAS_TRAIT(right_arm_piece, TRAIT_MUTE), "an arm can't")
	var/obj/item/bodypart/right_arm = washed.limbs[BODY_ZONE_R_ARM]
	TEST_ASSERT_EQUAL(right_arm.loc, right_arm_piece, "the arm piece carries the real arm")

	// Giving the handless arm its hand back swaps it to a new mob with a hand slot; the real arm goes along
	var/obj/item/bodypart/left_arm = washed.limbs[BODY_ZONE_L_ARM]
	washed.restore(BODY_ZONE_PRECISE_L_HAND, left_arm_piece)
	TEST_ASSERT(QDELETED(left_arm_piece), "gaining a hand replaces the piece")
	left_arm_piece = washed.piece_with(BODY_ZONE_L_ARM)
	TEST_ASSERT(left_arm_piece.dextrous, "the arm can hold things again")
	TEST_ASSERT_EQUAL(left_arm.loc, left_arm_piece, "the real arm moves into the new piece, not onto the floor")

	// Washing the arm off the arm piece leaves the hand as the piece
	washed.wash(BODY_ZONE_R_ARM)
	TEST_ASSERT_EQUAL(right_arm.loc, bar, "the arm goes into the bar")
	TEST_ASSERT_EQUAL(washed.piece_with(BODY_ZONE_PRECISE_R_HAND), right_arm_piece, "the hand stays as that piece")
	TEST_ASSERT(right_arm_piece.dextrous, "still a hand: still holds things")

	// Shift into the hand, then the bar takes it: the player lands in the body (in the soap)
	washed.move_player(head_piece, right_arm_piece)
	TEST_ASSERT_EQUAL(player.current, right_arm_piece, "the player should now be the hand")
	TEST_ASSERT_EQUAL(washed.get_player(), right_arm_piece, "get_player should find the piece the player is in")
	washed.wash(BODY_ZONE_PRECISE_R_HAND)
	TEST_ASSERT(QDELETED(right_arm_piece), "an emptied piece goes away")
	TEST_ASSERT_EQUAL(player.current, person, "losing the controlled piece should put the player back in the body")

	// The head is a full sense relay while the player is elsewhere; washed senses block it
	TEST_ASSERT_EQUAL(washed.head_relay_target("hear"), person, "the loose head hears for the player in the body")
	TEST_ASSERT_EQUAL(washed.head_relay_target("see"), person, "the loose head sees for the player in the body")
	washed.wash(BODY_ZONE_PRECISE_EARS)
	TEST_ASSERT_NULL(washed.head_relay_target("hear"), "washed ears: the head hears nothing")
	TEST_ASSERT_EQUAL(washed.head_relay_target("see"), person, "washed ears: the head still sees")
	washed.wash(BODY_ZONE_PRECISE_L_EYE)
	washed.wash(BODY_ZONE_PRECISE_R_EYE)
	TEST_ASSERT(HAS_TRAIT(head_piece, TRAIT_BLIND), "both eyes washed: the loose head is blind")
	TEST_ASSERT_NULL(washed.head_relay_target("see"), "both eyes washed: the head sees nothing")
	washed.restore(BODY_ZONE_PRECISE_EARS, head_piece)
	washed.restore(BODY_ZONE_PRECISE_L_EYE, head_piece)
	washed.restore(BODY_ZONE_PRECISE_R_EYE, head_piece)
	TEST_ASSERT_EQUAL(washed.head_relay_target("hear"), person, "senses back: the head hears again")
	washed.move_player(person, head_piece)
	TEST_ASSERT_NULL(washed.head_relay_target("hear"), "no relay while the player is the head")
	washed.move_player(head_piece, person)

	// Vore: an empty part follows the player's prefs; any part can be the one doing the eating
	var/mob/living/carbon/human/pred = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	pred.init_vore(TRUE)
	person.devourable = FALSE
	TEST_ASSERT_EQUAL(void_soap_vore_check(pred, left_arm_piece, pred), FALSE, "an empty arm can't be eaten against its owner's prefs")
	TEST_ASSERT_NULL(void_soap_vore_check(left_arm_piece, pred, left_arm_piece), "an arm may eat too (normal checks decide)")
	TEST_ASSERT_NULL(void_soap_vore_check(head_piece, pred, head_piece), "a head may swallow (normal checks decide)")

	TEST_ASSERT_EQUAL(left_arm_piece.scene_player(), person, "an empty part answers through the part the player is in")
	TEST_ASSERT_EQUAL(person.scene_player(), person, "the player's own part answers for itself")

	// Nearby actions are felt by empty parts
	var/list/felt = washed.parts_near(get_turf(left_arm_piece), person)
	TEST_ASSERT(("left arm" in felt), "the player should feel what happens next to the left arm")

	// Someone in the loose head's stomach moves to the body's stomach when the head goes back on
	person.init_vore(TRUE)
	head_piece.init_vore(TRUE)
	TEST_ASSERT_NOTNULL(head_piece.vore_selected, "a head piece can have a belly")
	pred.forceMove(head_piece.vore_selected)

	// Torso out of the bar: nearby pieces snap back, the faraway leg stays loose
	right_leg_piece.moveToNullspace()
	washed.restore(BODY_ZONE_CHEST, bar)
	TEST_ASSERT_EQUAL(person.loc, run_loc_floor_bottom_left, "the body comes out where the bar is")
	TEST_ASSERT_NULL(washed.soap_eye, "body out: no eye needed")
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_L_ARM), "the nearby arm should snap back")
	TEST_ASSERT(QDELETED(head_piece), "the head should snap back")
	TEST_ASSERT(istype(pred.loc, /obj/belly) && (pred.loc in person.vore_organs), "the head's prey ends up in the body's belly")
	pred.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT(washed.on_body(BODY_ZONE_HEAD), "the head is on the body again")
	TEST_ASSERT_NULL(person.get_bodypart(BODY_ZONE_R_LEG), "the faraway leg should not snap back")
	TEST_ASSERT(right_leg_piece in washed.pieces, "the faraway leg should still be a loose piece")

	// Washing the neck drops the head off; it can't go back until the neck does
	var/obj/item/clothing/head/roguetown/strawhat/hat = allocate(/obj/item/clothing/head/roguetown/strawhat, run_loc_floor_bottom_left)
	TEST_ASSERT(person.equip_to_slot_if_possible(hat, SLOT_HEAD, disable_warning = TRUE), "the test person should be able to wear a hat")
	washed.wash(BODY_ZONE_PRECISE_NECK)
	var/mob/living/simple_animal/void_soap_piece/loose_head = washed.piece_with(BODY_ZONE_HEAD)
	TEST_ASSERT_NOTNULL(loose_head, "the head falls off as a piece")
	TEST_ASSERT_EQUAL(person.head, hat, "the hat stays on the loose head")
	TEST_ASSERT_NULL(person.overlays_standing[HEAD_LAYER], "the headless body doesn't draw the hat")
	var/list/hat_entries = washed.worn_looks["[HEAD_LAYER]"]
	TEST_ASSERT(length(hat_entries) && hat_entries[1][1] == BODY_ZONE_HEAD, "the loose head draws the hat")
	TEST_ASSERT((SLOT_NECK in washed.void_soap_missing_slots()) && (SLOT_BACK_R in washed.void_soap_missing_slots()), "no head: nothing on the neck or back")
	TEST_ASSERT(loose_head.has_facing(), "a loose head faces the way it goes")
	TEST_ASSERT_NULL(LAZYACCESS(loose_head.screens, "void_soap"), "the head sees normally")
	TEST_ASSERT(loose_head.head_only() && abs(loose_head.pose_center_y) < 1, "a lone head sits mid-tile: [loose_head.pose_center_y]")
	TEST_ASSERT_EQUAL(void_soap_doll_owner(loose_head), person, "the head's target doll is the person's")
	TEST_ASSERT_EQUAL(loose_head.gender, person.gender, "a part has its person's gender (pronouns, doll click areas)")
	// Someone carrying the loose head reaches the person through it, wherever the body is
	var/mob/living/carbon/human/carrier = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	loose_head.mob_pickup(carrier)
	carrier.forceMove(locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	TEST_ASSERT(void_soap_erp_involved(carrier), "carrying a part brings up the soap's ERP list")
	TEST_ASSERT(void_soap_erp_reach(carrier, person), "and reaches the person through it")
	carrier.dropItemToGround(loose_head.loc, force = TRUE)
	// Scooped up (size scaling's pickup) instead, the person is still in the carrier's ERP list
	loose_head.forceMove(get_turf(carrier))
	loose_head.holder_type = /obj/item/holder/micro
	var/obj/item/holder/scoop = loose_head.get_scooped(carrier)
	TEST_ASSERT(istype(scoop) && carrier.is_holding(scoop), "the head can be scooped up")
	TEST_ASSERT(loose_head in void_soap_held_pieces(carrier), "a scooped part counts as held")
	TEST_ASSERT(void_soap_erp_reach(carrier, person), "and reaches the person through it")
	carrier.dropItemToGround(scoop, force = TRUE)
	loose_head.forceMove(get_turf(person))
	// A loose taur lower body has sprites for every side, so it turns as it goes
	var/mob/living/simple_animal/void_soap_piece/taur_half = allocate(/mob/living/simple_animal/void_soap_piece, run_loc_floor_bottom_left)
	taur_half.segments = list(BODY_ZONE_TAUR)
	TEST_ASSERT(taur_half.has_facing(), "a lone taur half faces the way it goes")
	taur_half.setDir(EAST)
	TEST_ASSERT_EQUAL(taur_half.dir, EAST, "and turns")
	TEST_ASSERT_EQUAL(void_soap_voice_origin(person, "sound/vo/female/gen/se/sex (1).ogg"), loose_head, "the person's voice comes from the loose head")
	TEST_ASSERT(!void_soap_voice_muted(person, "sound/vo/female/gen/se/sex (1).ogg"), "and isn't silenced")
	TEST_ASSERT_NULL(void_soap_voice_origin(person, "sound/combat/hits/kick/kick.ogg"), "other sounds stay where they are")
	loose_head.forceMove(get_turf(person))
	var/obj/item/natural/stone/pebble = allocate(/obj/item/natural/stone, get_turf(loose_head))
	loose_head.mouth_pick_up(pebble)
	TEST_ASSERT_EQUAL(person.mouth, pebble, "the loose head carries things in its mouth")
	TEST_ASSERT_EQUAL(pebble.loc, person, "and it leaves the floor: [pebble.loc]")
	loose_head.mouth_drop()
	var/obj/item/void_soap/spare_bar = allocate(/obj/item/void_soap, get_turf(loose_head))
	loose_head.mouth_pick_up(spare_bar)
	TEST_ASSERT_EQUAL(person.mouth, spare_bar, "a bar of soap fits in the mouth")
	TEST_ASSERT(!isturf(spare_bar.loc), "and leaves the floor: [spare_bar.loc] [spare_bar.loc?.type]")
	loose_head.mouth_drop()
	loose_head.mouth_pick_up(pebble)
	TEST_ASSERT(loose_head.mouth_drop() && pebble.loc == get_turf(loose_head), "and drops them where the head is")
	TEST_ASSERT_NOTNULL(LAZYACCESS(person.screens, "void_soap"), "the headless body sees only a little way")
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_HEAD), "the head must never really come off")
	TEST_ASSERT(HAS_TRAIT(person, TRAIT_MUTE), "the headless body can't talk")
	TEST_ASSERT(!washed.can_join(loose_head, person), "a head with no neck can't go back on")
	washed.restore(BODY_ZONE_PRECISE_NECK, person)
	TEST_ASSERT(washed.can_join(loose_head, person), "neck back: the head fits again")
	washed.move_player(person, loose_head)
	TEST_ASSERT(HAS_TRAIT(person, TRAIT_NOSLEEP), "the body stays awake while the player is in the head")
	washed.update_part_buttons() // normally a moment later, on a timer
	TEST_ASSERT_EQUAL(length(washed.part_buttons), length(washed.pieces), "a button for every other part (the body and the other pieces)")
	var/datum/action/void_soap_part/body_button
	for(var/datum/action/void_soap_part/button as anything in washed.part_buttons)
		TEST_ASSERT_EQUAL(button.owner, loose_head, "the buttons are on the player's part")
		TEST_ASSERT(button.target != loose_head, "no button for the part the player is in")
		if(button.target == person)
			body_button = button
	TEST_ASSERT_NOTNULL(body_button, "there is a button for the body")
	body_button.Trigger()
	TEST_ASSERT_EQUAL(player.current, person, "the body's button shifts the player into the body")
	washed.move_player(person, loose_head)
	// A scene run from the head reaches whoever the head is touching
	var/mob/living/carbon/human/lover = allocate(/mob/living/carbon/human/species/human/northern, get_turf(loose_head))
	person.forceMove(get_step(get_step(get_step(get_turf(loose_head), NORTH), NORTH), NORTH))
	TEST_ASSERT(void_soap_erp_reach(person, lover), "the person reaches their partner through their loose head")
	TEST_ASSERT_EQUAL(void_soap_scene_body(loose_head), person, "a scene window on the head acts for the body")
	loose_head.forceMove(get_turf(person))
	TEST_ASSERT(!void_soap_erp_reach(person, lover), "nothing of theirs near the partner: out of reach")
	washed.join(loose_head, person)
	TEST_ASSERT_EQUAL(player.current, person, "joining the controlled piece puts the player back in the body")
	TEST_ASSERT(!HAS_TRAIT_FROM(person, TRAIT_NOSLEEP, VOID_SOAP_TRAIT), "back in the body: it can sleep again")
	TEST_ASSERT(!HAS_TRAIT(person, TRAIT_MUTE), "head back: can talk")
	var/obj/item/bodypart/head/rejoined_head = person.get_bodypart(BODY_ZONE_HEAD)
	TEST_ASSERT(washed.on_body(BODY_ZONE_HEAD), "head back on the body")
	TEST_ASSERT(length(rejoined_head.get_limb_icon(FALSE)), "the body draws its head again")
	var/mask_count = 0
	for(var/list/filter_info as anything in person.filter_data)
		if(filter_info["name"] == "void_soap_wash")
			mask_count++
	TEST_ASSERT(mask_count <= 1, "masks never pile up (an old neck cut would hide the head): [mask_count]")

	// The faraway leg, carried back and joined
	right_leg_piece.forceMove(run_loc_floor_bottom_left)
	washed.join(right_leg_piece, person)
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_R_LEG), "the leg should be back on")
	TEST_ASSERT(!HAS_TRAIT(person, TRAIT_NOSSDINDICATOR), "no pieces left: normal sleeping indicator again")

	// What's left is in the bar: destroying it brings everything home
	qdel(bar)
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_R_ARM), "right arm back from the bar")
	TEST_ASSERT_NULL(person.has_status_effect(/datum/status_effect/washed_away), "everything returned: effect over")
	void_soap_assert_unharmed(person)

/// OOC Escape from a faraway head piece pulls the body out of the soap and puts everything back
/datum/unit_test/void_soap_pieces_escape

/datum/unit_test/void_soap_pieces_escape/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/datum/status_effect/washed_away/washed = parts[3]
	person.mind_initialize()
	var/datum/mind/player = person.mind
	washed.wash(BODY_ZONE_PRECISE_NECK)
	washed.wash(BODY_ZONE_CHEST)
	var/mob/living/simple_animal/void_soap_piece/head_piece = washed.piece_with(BODY_ZONE_HEAD)
	TEST_ASSERT_EQUAL(player.current, head_piece, "the player follows the head")
	head_piece.moveToNullspace() // far away
	TEST_ASSERT(head_piece.void_soap_ooc_escape(), "OOC Escape from a piece should be handled")
	TEST_ASSERT_EQUAL(player.current, person, "the player should be back in the body")
	TEST_ASSERT(isturf(person.loc), "the body should be out of the soap")
	for(var/zone in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
		TEST_ASSERT_NOTNULL(person.get_bodypart(zone), "[zone] should be back, even from far away")
	TEST_ASSERT_NULL(person.has_status_effect(/datum/status_effect/washed_away), "effect over")
	TEST_ASSERT(!HAS_TRAIT(person, TRAIT_MUTE), "voice back")
	TEST_ASSERT_NULL(person.get_filter("void_soap_wash"), "nothing hidden")
	void_soap_assert_unharmed(person)

/// The bar used in hand dumps every part out loose; senses stay in
/datum/unit_test/void_soap_dump

/datum/unit_test/void_soap_dump/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/obj/item/void_soap/bar = parts[2]
	var/datum/status_effect/washed_away/washed = parts[3]
	person.mind_initialize()
	var/datum/mind/player = person.mind
	washed.wash(BODY_ZONE_PRECISE_EARS)
	washed.wash(BODY_ZONE_PRECISE_NECK)
	washed.wash(BODY_ZONE_PRECISE_L_HAND)
	washed.wash(BODY_ZONE_L_ARM)
	washed.wash(BODY_ZONE_CHEST)
	var/mob/living/simple_animal/void_soap_piece/head_piece = washed.piece_with(BODY_ZONE_HEAD)
	TEST_ASSERT_EQUAL(player.current, head_piece, "the player follows the head")
	TEST_ASSERT_EQUAL(length(bar.dumpable_effects()), 1, "the bar has parts to dump")
	var/obj/item/bodypart/left_arm = washed.limbs[BODY_ZONE_L_ARM]
	washed.dump_all(run_loc_floor_bottom_left, list(BODY_ZONE_PRECISE_L_HAND))
	TEST_ASSERT_NOTNULL(washed.piece_with(BODY_ZONE_PRECISE_L_HAND), "squeezing out one part: the hand comes out")
	TEST_ASSERT((BODY_ZONE_L_ARM in washed.zones) && (BODY_ZONE_CHEST in washed.zones), "and only the hand")
	washed.dump_all(run_loc_floor_bottom_left)
	TEST_ASSERT(isturf(person.loc), "the body is dumped out")
	TEST_ASSERT(washed.on_body(BODY_ZONE_PRECISE_NECK), "the neck goes back on the body")
	TEST_ASSERT_EQUAL(washed.piece_with(BODY_ZONE_HEAD), head_piece, "the head stays a loose piece")
	var/mob/living/simple_animal/void_soap_piece/arm_piece = washed.piece_with(BODY_ZONE_L_ARM)
	TEST_ASSERT_NOTNULL(arm_piece, "the arm comes out loose, not attached")
	TEST_ASSERT_NOTNULL(washed.piece_with(BODY_ZONE_PRECISE_L_HAND), "the hand comes out too")
	TEST_ASSERT(arm_piece != washed.piece_with(BODY_ZONE_PRECISE_L_HAND), "every part comes out on its own")
	TEST_ASSERT_NULL(person.get_bodypart(BODY_ZONE_L_ARM), "nothing attaches to the dumped body")
	TEST_ASSERT_EQUAL(left_arm.loc, arm_piece, "the real arm is in its piece")
	TEST_ASSERT(length(washed.zones) == 1 && (BODY_ZONE_PRECISE_EARS in washed.zones), "only the ears stay in the bar: [english_list(washed.zones)]")
	TEST_ASSERT_EQUAL(length(bar.dumpable_effects()), 0, "nothing left to dump")
	TEST_ASSERT(washed.can_join(head_piece, person), "the head can go back on the neck")
	void_soap_assert_unharmed(person)

/// Regrowth skips held limbs, species can't change, a real cut is let go, loose limbs still hurt and bleed
/datum/unit_test/void_soap_other_magic

/datum/unit_test/void_soap_other_magic/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/datum/status_effect/washed_away/washed = parts[3]
	person.mind_initialize()

	// Loose limbs still count: damage and bleeding
	var/obj/item/bodypart/right_arm = person.get_bodypart(BODY_ZONE_R_ARM)
	washed.wash(BODY_ZONE_R_ARM)
	var/mob/living/simple_animal/void_soap_piece/arm_piece = washed.piece_with(BODY_ZONE_PRECISE_R_HAND)
	TEST_ASSERT_NOTNULL(arm_piece, "the right hand should fall off as a piece")
	arm_piece.adjustBruteLoss(10)
	TEST_ASSERT_EQUAL(person.getBruteLoss(), 10, "a loose limb's damage still counts for the person")
	arm_piece.adjustBruteLoss(-10)
	TEST_ASSERT_EQUAL(person.getBruteLoss(), 0, "and heals")
	var/obj/item/bodypart/left_leg = person.get_bodypart(BODY_ZONE_L_LEG)
	var/datum/wound/gash = new /datum/wound()
	gash.bleed_rate = 5
	gash.clotting_threshold = null
	gash.apply_to_bodypart(left_leg, silent = TRUE)
	var/bleed_before = person.get_bleed_rate()
	TEST_ASSERT(bleed_before >= 5, "the leg bleeds before washing")
	washed.wash(BODY_ZONE_L_LEG)
	TEST_ASSERT(person.get_bleed_rate() >= 5, "washing a bleeding leg away doesn't stop the bleeding: [person.get_bleed_rate()]")
	TEST_ASSERT(gash in person.get_wounds(), "the loose leg's wound is still the person's")
	washed.restore(BODY_ZONE_L_LEG, person)
	TEST_ASSERT_NULL(washed.loose_bleed[BODY_ZONE_L_LEG], "a leg back on bleeds normally again")
	TEST_ASSERT_EQUAL(gash.bleed_rate, 5, "its wound comes back bleeding as it was")
	TEST_ASSERT(person.get_bleed_rate() >= 5, "and the person still bleeds from it")
	qdel(gash)

	// Regrowth leaves held limbs alone
	person.regenerate_limbs()
	TEST_ASSERT_NULL(person.get_bodypart(BODY_ZONE_R_ARM), "no second right arm grows while the soap holds it")
	TEST_ASSERT_EQUAL(right_arm.loc, washed.get_bar(), "the real arm is still in the bar")

	// Species change is held off
	var/old_species = person.dna.species.type
	person.set_species(/datum/species/elf/wood)
	TEST_ASSERT_EQUAL(person.dna.species.type, old_species, "the soap holds the person's shape")

	// A washed head can't be cut off
	washed.wash(BODY_ZONE_HEAD)
	var/obj/item/bodypart/head/head = person.get_bodypart(BODY_ZONE_HEAD)
	TEST_ASSERT(!head.dismember(BRUTE, BCLASS_CUT, null, BODY_ZONE_HEAD, 999, TRUE, TRUE), "nothing there to cut off")
	TEST_ASSERT_EQUAL(person.get_bodypart(BODY_ZONE_HEAD), head, "the head stays")
	washed.restore(BODY_ZONE_HEAD, person)

	// Hits on a loose piece wound the real limb; it bleeds into the person and is never cut off
	right_arm.brute_dam = right_arm.max_damage - 1 // low enough for crits
	for(var/i in 1 to 6)
		arm_piece.simple_woundcritroll(BCLASS_CHOP, 40, null, BODY_ZONE_R_ARM)
	TEST_ASSERT(length(right_arm.wounds), "the loose arm should carry its wounds")
	TEST_ASSERT_NULL(right_arm.owner, "the loose arm is loose again afterwards")
	TEST_ASSERT_EQUAL(right_arm.loc, washed.get_bar(), "a washed-away arm is never cut off")
	TEST_ASSERT(person.get_bleed_rate() > 0, "the wounds bleed into the person")
	TEST_ASSERT_NULL(washed.proxy_limb, "nothing left lent out")
	right_arm.brute_dam = 0

	// A real cut: the soap lets go of the arm and the hand in the bar
	washed.wash(BODY_ZONE_PRECISE_L_HAND)
	var/obj/item/bodypart/left_arm = person.get_bodypart(BODY_ZONE_L_ARM)
	left_arm.drop_limb()
	TEST_ASSERT(!(BODY_ZONE_L_ARM in washed.all_segments) && !(BODY_ZONE_PRECISE_L_HAND in washed.all_segments), "a cut-off arm is no longer the soap's")
	TEST_ASSERT(!(BODY_ZONE_PRECISE_L_HAND in washed.zones), "its hand is gone from the bar")
	washed.sync()
	TEST_ASSERT_NULL(person.get_bodypart(BODY_ZONE_L_ARM), "the soap doesn't stick a cut-off arm back on")
	TEST_ASSERT(isturf(left_arm.loc), "the cut-off arm stays on the floor")
	qdel(left_arm)

	person.void_soap_ooc_escape()
	TEST_ASSERT_EQUAL(person.get_bodypart(BODY_ZONE_R_ARM), right_arm, "OOC Escape gives the held arm back")

	// A druid's wildshape tears free of the soap
	var/list/more = list()
	void_soap_setup(more)
	var/mob/living/carbon/human/druid = more[1]
	var/datum/status_effect/washed_away/druid_washed = more[3]
	druid.mind_initialize()
	var/datum/mind/druid_mind = druid.mind
	druid_washed.wash(BODY_ZONE_L_LEG)
	druid_washed.wash(BODY_ZONE_CHEST)
	druid.wildshape_transformation(/mob/living/carbon/human/species/wildshape/cabbit)
	TEST_ASSERT(QDELETED(druid_washed), "wildshape ends the soap")
	TEST_ASSERT_NOTNULL(druid.get_bodypart(BODY_ZONE_L_LEG), "every part came back first")
	TEST_ASSERT(istype(druid_mind.current, /mob/living/carbon/human/species/wildshape/cabbit), "and the druid is in their new shape")

	// A head that swallows something keeps being drawn; it can't swallow its own body
	var/list/third = list()
	void_soap_setup(third)
	var/mob/living/carbon/human/eater = third[1]
	var/datum/status_effect/washed_away/eater_washed = third[3]
	eater_washed.wash(BODY_ZONE_PRECISE_NECK)
	var/mob/living/simple_animal/void_soap_piece/head_piece = eater_washed.piece_with(BODY_ZONE_HEAD)
	TEST_ASSERT_NOTNULL(head_piece, "the head should fall off")
	var/drawn = length(head_piece.overlays)
	TEST_ASSERT(drawn, "the head piece is drawn")
	head_piece.update_icon()
	TEST_ASSERT_EQUAL(length(head_piece.overlays), drawn, "an icon update (as after swallowing) keeps the head drawn")
	head_piece.void_soap_meant_vore = TRUE // the Vore Player verb: eating your own part on purpose
	TEST_ASSERT(void_soap_vore_check(head_piece, eater, head_piece) != FALSE, "the head may swallow its own body on purpose")
	head_piece.void_soap_meant_vore = FALSE
	// and the body may swallow its own head: the empty head carries the player's preferences
	eater.devourable = TRUE
	eater_washed.sync()
	TEST_ASSERT(head_piece.devourable, "the empty head shares the player's preferences")
	TEST_ASSERT(vore_pref_compat(eater, head_piece), "the head shows up as something the body can eat")
	eater.void_soap_meant_vore = TRUE
	TEST_ASSERT(void_soap_vore_check(eater, head_piece, eater) != FALSE, "the body may swallow its own head on purpose")
	eater.void_soap_meant_vore = FALSE
	head_piece.init_vore(TRUE) // a login would do this; test mobs never log in
	eater.forceMove(head_piece.vore_selected)
	TEST_ASSERT(!eater_washed.can_join(head_piece, eater), "nothing joins while one side is inside the other")
	// The head going back into the bar hands its stomach over to the body: the body can't go into its own stomach
	eater_washed.wash(BODY_ZONE_HEAD)
	TEST_ASSERT_EQUAL(eater.loc, third[2], "the body goes into the soap instead of into itself")
	TEST_ASSERT(eater_washed.body_in_soap(), "as a washed body")
	TEST_ASSERT_NULL(eater.get_bodypart(BODY_ZONE_R_ARM), "with its limbs in the bar too")
	eater.void_soap_ooc_escape()
	TEST_ASSERT(isturf(eater.loc), "OOC Escape brings it all back out")
	TEST_ASSERT_NOTNULL(eater.get_bodypart(BODY_ZONE_R_ARM), "whole")

	// The same with a head that has its neck: washing the head leaves no lone neck to be stuck in
	var/list/fourth = list()
	void_soap_setup(fourth)
	var/mob/living/carbon/human/necked = fourth[1]
	var/datum/status_effect/washed_away/necked_washed = fourth[3]
	necked.mind_initialize()
	var/datum/mind/necked_mind = necked.mind
	necked_washed.wash(BODY_ZONE_PRECISE_NECK)
	var/mob/living/simple_animal/void_soap_piece/necked_head = necked_washed.piece_with(BODY_ZONE_HEAD)
	necked_washed.restore(BODY_ZONE_PRECISE_NECK, necked_head)
	TEST_ASSERT(BODY_ZONE_PRECISE_NECK in necked_head.segments, "the neck went onto the loose head")
	necked_washed.move_player(necked, necked_head)
	necked_head.init_vore(TRUE) // a login would do this; test mobs never log in
	necked.forceMove(necked_head.vore_selected)
	necked_washed.wash(BODY_ZONE_HEAD)
	TEST_ASSERT_NULL(necked_washed.piece_with(BODY_ZONE_PRECISE_NECK), "no lone neck piece")
	TEST_ASSERT(BODY_ZONE_PRECISE_NECK in necked_washed.zones, "the neck went into the bar")
	TEST_ASSERT_EQUAL(necked_mind.current, necked, "the player is back in the body")
	TEST_ASSERT_EQUAL(necked.loc, fourth[2], "and the body went into the soap")
	necked.void_soap_ooc_escape()

/// Shapeshifting from a part, the body dying, and an animal form dying with its caster
/datum/unit_test/void_soap_death

/datum/unit_test/void_soap_death/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/obj/item/void_soap/bar = parts[2]
	var/datum/status_effect/washed_away/washed = parts[3]
	person.mind_initialize()
	var/datum/mind/player = person.mind
	var/obj/effect/proc_holder/spell/targeted/shapeshift/witch_spell = new
	witch_spell.shapeshift_type = /mob/living/simple_animal/hostile/retaliate/rogue/mudcrab/cabbit/witch_shifted
	witch_spell.do_gib = FALSE

	washed.wash(BODY_ZONE_R_ARM)
	var/mob/living/simple_animal/void_soap_piece/arm_piece = washed.piece_with(BODY_ZONE_PRECISE_R_HAND)
	TEST_ASSERT_NOTNULL(arm_piece, "the right hand should fall off as a piece")
	washed.move_player(person, arm_piece)
	arm_piece.init_vore(TRUE) // a login would do this; test mobs never log in
	person.init_vore(TRUE)

	// Changing shape from the arm ends the soap: everything comes back, then the whole body becomes the cabbit
	witch_spell.Shapeshift(arm_piece)
	TEST_ASSERT(QDELETED(washed) || !person.has_status_effect(/datum/status_effect/washed_away), "changing shape ends the soap")
	TEST_ASSERT(istype(player.current, /mob/living/simple_animal/hostile/retaliate/rogue/mudcrab/cabbit), "the player is a cabbit")
	TEST_ASSERT_EQUAL(void_soap_test_form(person), player.current, "the whole body is in the cabbit")
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_R_ARM), "the arm is back on")
	TEST_ASSERT(QDELETED(arm_piece), "the hand piece is gone")
	var/obj/shapeshift_holder/holder = person.loc
	holder.restore()
	TEST_ASSERT_EQUAL(player.current, person, "turned back into the person")

	// Washed again for the rest
	washed = person.apply_status_effect(/datum/status_effect/washed_away, bar)
	bar.washed_mobs |= WEAKREF(person)
	washed.wash(BODY_ZONE_R_ARM)
	arm_piece = washed.piece_with(BODY_ZONE_PRECISE_R_HAND)
	washed.move_player(person, arm_piece)

	// Broken records only affect this player: the soap rebuilds them from its parts
	washed.pieces = arm_piece
	TEST_ASSERT_EQUAL(washed.piece_with(BODY_ZONE_PRECISE_R_HAND), arm_piece, "the soap finds the arm again after its list breaks")
	TEST_ASSERT(islist(washed.pieces) && (arm_piece in washed.pieces), "and the list is whole again")
	TEST_ASSERT_EQUAL(washed.repairs, 1, "the rebuild is counted")

	// The body dies: the player dies with it, the arm is left lifeless
	person.death()
	TEST_ASSERT_EQUAL(player.current, person, "the player goes down with the body")
	TEST_ASSERT_EQUAL(person.stat, DEAD, "the body is dead")
	TEST_ASSERT(!QDELETED(arm_piece) && isturf(arm_piece.loc), "the arm is left lying there")

	// Revival doesn't regrow the arm the soap holds
	person.revive(full_heal = TRUE, admin_revive = TRUE)
	TEST_ASSERT_EQUAL(person.stat, CONSCIOUS, "revived")
	TEST_ASSERT_NULL(person.get_bodypart(BODY_ZONE_R_ARM), "no second arm on revival")

	// A piece killed outright kills the person
	washed.move_player(person, arm_piece)
	arm_piece.death()
	TEST_ASSERT_EQUAL(person.stat, DEAD, "a part dying for real kills the person")
	TEST_ASSERT_EQUAL(player.current, person, "and the player is in the body")
	person.revive(full_heal = TRUE, admin_revive = TRUE)


/// Hundreds of random actions on one washed person. After each one every part must be in exactly one place.
/// The seed is in any failure message; set it at the top of Run() to replay a failure exactly.
/datum/unit_test/void_soap_chaos
	var/list/vored = list()
	var/species_type

/datum/unit_test/void_soap_chaos/Run()
	for(var/round in 1 to 10)
		chaos_round(rand(1, 999999))
		if(!succeeded)
			return

/// One person, 400 random actions. Any failure is recorded with its seed.
/datum/unit_test/void_soap_chaos/proc/chaos_round(seed)
	rand_seed(seed)
	vored = list()
	log_world("void soap chaos: seed [seed]")
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/obj/item/void_soap/bar = parts[2]
	var/datum/status_effect/washed_away/washed = parts[3]
	person.mind_initialize()
	var/datum/mind/player = person.mind
	species_type = person.dna.species.type
	var/mob/living/carbon/human/pred = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	pred.init_vore(TRUE)
	var/obj/effect/proc_holder/spell/targeted/shapeshift/witch_spell = new
	witch_spell.shapeshift_type = /mob/living/simple_animal/hostile/retaliate/rogue/mudcrab/cabbit/witch_shifted
	witch_spell.do_gib = FALSE
	var/list/recent = list()
	for(var/step in 1 to 400)
		if(QDELETED(washed))
			if(void_soap_test_form(person)) // the bar can't reach a changed shape: turn back first
				var/obj/shapeshift_holder/holder = person.loc
				holder.restore()
			washed = person.apply_status_effect(/datum/status_effect/washed_away, bar)
			bar.washed_mobs |= WEAKREF(person)
			if(!washed)
				return TEST_FAIL("seed [seed], step [step]: couldn't wash the person again")
		recent += void_soap_chaos_step(washed, person, bar, pred, witch_spell)
		if(length(recent) > 10)
			recent.Cut(1, 2)
		var/problem = void_soap_chaos_problem(washed, person, bar, player)
		if(problem)
			return TEST_FAIL("seed [seed], step [step]: [problem]. Last actions: [jointext(recent, "; ")]")

	// Let go of anything swallowed, then OOC Escape from wherever the player is
	for(var/atom/movable/AM as anything in vored)
		if(!QDELETED(AM) && isbelly(AM.loc))
			AM.forceMove(run_loc_floor_bottom_left)
	if(QDELETED(washed) && void_soap_test_form(person))
		var/obj/shapeshift_holder/holder = person.loc
		holder.restore()
	var/list/held = list()
	if(!QDELETED(washed))
		for(var/key in washed.limbs)
			held += washed.limbs[key]
	player.current.void_soap_ooc_escape()
	TEST_ASSERT(QDELETED(washed) || !person.has_status_effect(/datum/status_effect/washed_away), "seed [seed]: OOC Escape should end the effect")
	TEST_ASSERT_EQUAL(player.current, person, "seed [seed]: the player should be back in the body")
	TEST_ASSERT(isturf(person.loc), "seed [seed]: the body should be out of the bar")
	for(var/obj/item/bodypart/BP as anything in held)
		TEST_ASSERT(QDELETED(BP) || BP.owner == person, "seed [seed]: [BP] should be back on the body")
	var/problem = void_soap_duplicate_limbs(person)
	TEST_ASSERT_NULL(problem, "seed [seed]: [problem]")
	for(var/mob/living/simple_animal/void_soap_piece/P in world)
		TEST_ASSERT(QDELETED(P), "seed [seed]: a piece was left behind")

/// One random action. Returns what it did, for the failure log.
/datum/unit_test/void_soap_chaos/proc/void_soap_chaos_step(datum/status_effect/washed_away/W, mob/living/carbon/human/person, obj/item/void_soap/bar, mob/living/carbon/human/pred, obj/effect/proc_holder/spell/targeted/shapeshift/witch_spell)
	var/list/reachable = list(person) + W.pieces
	for(var/mob/living/part as anything in reachable.Copy())
		if(isbelly(part.loc) || person.stat == DEAD)
			reachable -= part
	var/action = pickweight(list("wash" = 30, "restore" = 25, "join" = 15, "dump" = 3, "shift" = 8, "hurt" = 5, "bar" = 5, "vore" = 4, "regrow" = 2, "species" = 1, "form" = 3))
	switch(action)
		if("wash")
			if(!length(reachable))
				return "wash (nothing reachable)"
			var/mob/living/part = pick(reachable)
			var/list/keys = W.segments_of(part).Copy()
			if(W.head_mob() == part)
				keys += GLOB.void_soap_sense_zones - W.zones
			if(!length(keys))
				return "wash (nothing on [W.part_label(part)])"
			var/key = pick(keys)
			var/label = W.part_label(part)
			var/blocker = bar.wash_blocker(person, part, key)
			if(blocker)
				return "wash [key] off [label] (blocked: [blocker])"
			W.wash(key)
			return "wash [key] off [label]"
		if("restore")
			if(!length(W.zones))
				return "restore (bar empty)"
			var/key = pick(W.zones)
			var/atom/target = pick(reachable + bar)
			if(key == BODY_ZONE_PRECISE_NECK && !W.restore_target(key, target))
				return "restore neck (nothing to go on)"
			var/label = ismob(target) ? W.part_label(target) : "the floor"
			W.restore(key, target)
			return "restore [key] onto [label]"
		if("join")
			var/list/loose = W.pieces.Copy()
			if(!length(loose))
				return "join (no pieces)"
			var/mob/living/from = pick(loose)
			var/list/others = reachable - from
			if(!length(others) || isbelly(from.loc))
				return "join (nothing to join)"
			var/mob/living/into = pick(others)
			var/label = "[W.part_label(from)] to [W.part_label(into)]"
			if(!W.can_join(from, into))
				return "join [label] (doesn't fit)"
			W.join(from, into)
			return "join [label]"
		if("dump")
			W.dump_all(get_turf(bar))
			return "dump"
		if("shift")
			var/mob/living/current = W.get_player()
			if(person.stat == DEAD)
				return "shift (can't)"
			var/list/options = list(person) + W.pieces - current
			if(!length(options))
				return "shift (nowhere)"
			var/mob/living/destination = pick(options)
			var/label = W.part_label(destination)
			W.move_player(current, destination)
			return "shift into [label]"
		if("hurt")
			if(!length(W.pieces))
				return "hurt (no pieces)"
			var/mob/living/simple_animal/void_soap_piece/P = pick(W.pieces)
			var/label = W.part_label(P)
			P.adjustBruteLoss(4)
			P.adjustBruteLoss(-4)
			P.simple_woundcritroll(pick(BCLASS_CUT, BCLASS_BLUNT, BCLASS_CHOP, BCLASS_STAB), rand(5, 40), null, BODY_ZONE_CHEST)
			return "hurt, heal and wound [label]"
		if("bar")
			switch(rand(1, 3))
				if(1)
					bar.forceMove(run_loc_floor_bottom_left)
					return "bar to the floor"
				if(2)
					if(!isturf(person.loc) || !person.put_in_hands(bar))
						return "bar to the person (can't)"
					return "bar to the person's hand"
				if(3)
					pred.put_in_hands(bar)
					return "bar to someone else's hand"
		if("vore")
			if(length(vored))
				for(var/atom/movable/AM as anything in vored)
					if(!QDELETED(AM) && isbelly(AM.loc)) // a belly only lets go of what is still in it
						AM.forceMove(run_loc_floor_bottom_left)
				vored.Cut()
				return "release everything swallowed"
			var/list/edible = W.pieces.Copy()
			if(isturf(person.loc))
				edible += person
			if(!length(edible))
				return "vore (nothing)"
			var/mob/living/meal = pick(edible)
			var/label = W.part_label(meal)
			meal.forceMove(pred.vore_selected)
			vored += meal
			return "swallow [label]"
		if("regrow")
			person.regenerate_limbs()
			return "regrow limbs"
		if("species")
			person.set_species(/datum/species/elf/wood)
			return "change species"
		if("form")
			var/mob/living/caster = W.get_player()
			if(!(caster == person || (caster in W.pieces)) || isbelly(caster.loc))
				return "shapeshift (can't)"
			var/label = W.part_label(caster)
			if(!length(caster.vore_organs))
				caster.init_vore(TRUE) // a login would do this; test mobs never log in
			if(!length(person.vore_organs))
				person.init_vore(TRUE) // the whole body is what changes shape
			witch_spell.Shapeshift(caster)
			return "shapeshift [label]"

/// What is wrong with the washed state right now, or null.
/datum/unit_test/void_soap_chaos/proc/void_soap_chaos_problem(datum/status_effect/washed_away/W, mob/living/carbon/human/person, obj/item/void_soap/bar, datum/mind/player)
	var/problem = void_soap_duplicate_limbs(person)
	if(problem)
		return problem
	if(QDELETED(W))
		// When nothing is left washed the body keeps any form it has taken
		if(player.current != person && player.current != void_soap_test_form(person))
			return "the effect ended with the player outside the body (in [player.current])"
		if(!isturf(person.loc) && !isbelly(person.loc) && !void_soap_test_form(person))
			return "the effect ended with the body inside [person.loc]"
		return null
	if(person.dna.species.type != species_type)
		return "the species changed"
	if(W.repairs)
		return "the soap's records broke and had to be rebuilt"
	// Every segment in at most one of: the bar, a piece (anything in neither is on the body)
	for(var/seg in W.all_segments)
		var/places = (seg in W.zones) ? 1 : 0
		for(var/mob/living/simple_animal/void_soap_piece/P as anything in W.pieces)
			if(seg in P.segments)
				places++
		if(places > 1)
			return "[seg] is in [places] places"
	if(W.body_in_soap() != (person.loc == bar))
		return "body_in_soap is [W.body_in_soap()] but the body is in [person.loc]"
	// Pieces
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in W.pieces)
		if(QDELETED(P))
			return "a deleted piece is still listed"
		if(void_soap_lone_neck(P.segments))
			return "a lone neck piece"
		if(!length(P.segments))
			return "an empty piece is still around"
		if(void_soap_effect_of(P) != W)
			return "a piece lost track of its effect"
		if(length(P.segments - W.all_segments))
			return "a piece holds segments the person doesn't have"
	// Real limbs where their segment is
	for(var/key in W.limbs)
		var/obj/item/bodypart/BP = W.limbs[key]
		if(QDELETED(BP))
			return "the [key] limb was deleted"
		var/mob/living/holder = W.holder_of(key)
		if(holder == person)
			if(BP.owner != person)
				return "the [key] limb should be on the body"
		else if(holder)
			if(BP.loc != holder || BP.owner)
				return "the [key] limb should be in its piece, it's in [BP.loc]"
		else if(BP.loc != bar || BP.owner)
			return "the [key] limb should be in the bar, it's in [BP.loc]"
	// Hand blockers
	for(var/arm in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
		var/want = W.on_body(arm) && !W.on_body(void_soap_extremity_of(arm))
		var/obj/item/stump = W.stumps[arm]
		if(want != !!(stump && !QDELETED(stump)))
			return "the [arm] hand blocker is [stump ? "there" : "missing"] when it [want ? "should" : "shouldn't"] be"
	// The player is in exactly one part of the chain
	var/mob/living/expected = W.get_player()
	if(player.current != expected)
		return "the player is in [player.current] but get_player() says [expected]"
	var/minds = person.mind ? 1 : 0
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in W.pieces)
		if(P.mind)
			minds++
	if(minds != 1)
		return "[minds] parts hold the player"
	return null

/// The animal form a body is shapeshifted into, or null.
/datum/unit_test/proc/void_soap_test_form(mob/living/carbon/human/person)
	var/obj/shapeshift_holder/holder = person.loc
	return istype(holder) && holder.stored == person ? holder.shape : null

/// Two bodyparts in one zone, or null.
/datum/unit_test/proc/void_soap_duplicate_limbs(mob/living/carbon/human/person)
	var/list/seen = list()
	for(var/obj/item/bodypart/BP as anything in person.bodyparts)
		if(seen[BP.body_zone])
			return "two bodyparts in [BP.body_zone]"
		seen[BP.body_zone] = TRUE
	return null

/// Each part gets its share of the stats; joining parts back brings them up; outside changes stay on top
/datum/unit_test/void_soap_stats

/datum/unit_test/void_soap_stats/Run()
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	for(var/stat_var in GLOB.void_soap_stat_vars)
		person.vars[stat_var] = 10
	var/obj/item/void_soap/bar = allocate(/obj/item/void_soap, run_loc_floor_bottom_left)
	var/datum/status_effect/washed_away/washed = person.apply_status_effect(/datum/status_effect/washed_away, bar)
	bar.washed_mobs += WEAKREF(person)
	for(var/stat_var in GLOB.void_soap_stat_vars)
		var/total = 0
		for(var/seg in washed.all_segments)
			var/list/shares = GLOB.void_soap_stat_shares[seg]
			total += shares[stat_var]
		TEST_ASSERT_EQUAL(total, 100, "[stat_var] shares should add up to 100 over a whole body")
	TEST_ASSERT_EQUAL(person.STASTR, 10, "a whole body keeps its stats")

	washed.wash(BODY_ZONE_R_ARM)
	var/mob/living/simple_animal/void_soap_piece/hand = washed.piece_with(BODY_ZONE_PRECISE_R_HAND)
	TEST_ASSERT_EQUAL(hand.STASPD, 3, "a loose hand is quick")
	TEST_ASSERT_EQUAL(hand.STAWIL, 2, "a loose hand has some will")
	TEST_ASSERT_EQUAL(hand.STASTR, 1, "a loose hand is weak")
	TEST_ASSERT_EQUAL(person.STASTR, 9, "the body loses the arm's and hand's strength")

	person.change_stat(STATKEY_STR, 2)
	washed.sync()
	TEST_ASSERT_EQUAL(person.STASTR, 11, "a strength boost while washed stays on top")

	washed.wash(BODY_ZONE_L_LEG)
	var/mob/living/simple_animal/void_soap_piece/foot = washed.piece_with(BODY_ZONE_PRECISE_L_FOOT)
	TEST_ASSERT_EQUAL(foot.STASPD, 4, "a loose foot has plenty of SPD")
	TEST_ASSERT_EQUAL(foot.get_move_base_delay(), VOID_SOAP_CRAWL_SLOWEST, "but can't use it without the leg")
	washed.restore(BODY_ZONE_L_LEG, foot)
	foot = washed.piece_with(BODY_ZONE_PRECISE_L_FOOT)
	TEST_ASSERT(BODY_ZONE_L_LEG in foot.segments, "the leg joins its foot")
	TEST_ASSERT_EQUAL(foot.STASPD, 5, "leg and foot together are fast")
	TEST_ASSERT_EQUAL(foot.get_move_base_delay(), void_soap_crawl_delay(5), "and crawl at that speed")

	var/obj/item/rogueweapon = allocate(/obj/item, run_loc_floor_bottom_left)
	rogueweapon.throw_range = 7
	TEST_ASSERT_EQUAL(max(1, round(rogueweapon.throw_range * hand.STASTR / 10)), 1, "a weak hand barely throws")

	qdel(bar)
	TEST_ASSERT_EQUAL(person.STASTR, 12, "stats come back, with the boost still on")
	TEST_ASSERT_EQUAL(person.STASPD, 10, "speed comes back")

/// Digestion never kills a washed part: it dissolves into the soap. A player digested by a washed pred goes into
/// the pred's soap.
/datum/unit_test/void_soap_digest

/datum/unit_test/void_soap_digest/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/obj/item/void_soap/bar = parts[2]
	var/datum/status_effect/washed_away/washed = parts[3]
	var/datum/mind/player = new("soap_digest_player")
	player.transfer_to(person)
	washed.wash(BODY_ZONE_PRECISE_NECK)
	var/mob/living/simple_animal/void_soap_piece/head_piece = washed.piece_with(BODY_ZONE_HEAD)
	washed.wash(BODY_ZONE_L_ARM)
	var/mob/living/simple_animal/void_soap_piece/hand_piece = washed.piece_with(BODY_ZONE_PRECISE_L_HAND)
	washed.move_player(person, head_piece)
	head_piece.init_vore(TRUE)
	var/obj/belly/stomach = head_piece.vore_selected
	TEST_ASSERT_NOTNULL(stomach, "the head should have a belly")

	// The head eats its body: not worn out yet, nothing happens; worn out, it dissolves into the bar
	person.forceMove(stomach)
	TEST_ASSERT(!person.void_soap_digest(stomach), "a healthy body isn't finished yet")
	person.adjustBruteLoss(person.getActualFuckingHealth() + 50)
	TEST_ASSERT(person.getActualFuckingHealth() <= 0, "the body should be worn out: [person.getActualFuckingHealth()]")
	TEST_ASSERT(person.void_soap_digest(stomach), "a worn-out body dissolves")
	TEST_ASSERT_EQUAL(person.loc, bar, "the digested body is in the bar")
	TEST_ASSERT(person.getActualFuckingHealth() > 0, "dissolving heals the digestion damage")
	TEST_ASSERT(person.stat != DEAD, "nobody dies")
	TEST_ASSERT_EQUAL(player.current, head_piece, "the player stays in the head")

	// A loose hand is digested: it dissolves too
	hand_piece.forceMove(stomach)
	var/obj/item/bodypart/left_arm = washed.limbs[BODY_ZONE_L_ARM]
	TEST_ASSERT(!hand_piece.void_soap_digest(stomach), "an unhurt hand isn't finished")
	left_arm.receive_damage(left_arm.max_damage)
	TEST_ASSERT(hand_piece.void_soap_digest(stomach), "a ruined hand dissolves")
	TEST_ASSERT(QDELETED(hand_piece), "the hand piece is gone")
	TEST_ASSERT(BODY_ZONE_PRECISE_L_HAND in washed.zones, "the hand is in the bar")
	TEST_ASSERT_EQUAL(left_arm.brute_dam, 0, "the hand's arm is healed")

	// Another player digested by the washed head goes into the same bar
	var/mob/living/carbon/human/meal = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	var/datum/mind/meal_player = new("soap_digest_meal")
	meal_player.transfer_to(meal)
	meal.forceMove(stomach)
	// Void prey feed nobody (the vore code only feeds on prey with a player in it)
	stomach.digest_brute = 5
	stomach.nutrition_percent = 100
	meal.digestable = TRUE
	head_piece.nutrition = 100
	var/brute_before = meal.getBruteLoss()
	var/datum/digest_mode/digest_mode = new /datum/digest_mode/digest()
	digest_mode.process_mob(stomach, meal)
	TEST_ASSERT(meal.getBruteLoss() > brute_before, "the digestion tick should hurt the meal")
	TEST_ASSERT_EQUAL(head_piece.nutrition, 100, "digesting a void player gives no nutrition")
	meal.adjustBruteLoss(meal.getActualFuckingHealth() + 50)
	TEST_ASSERT(meal.void_soap_digest(stomach), "a player digested by a washed pred dissolves into the soap")
	var/datum/status_effect/washed_away/meal_washed = meal.has_status_effect(/datum/status_effect/washed_away)
	TEST_ASSERT_NOTNULL(meal_washed, "the meal is washed")
	TEST_ASSERT_EQUAL(meal_washed.get_bar(), bar, "by the pred's bar")
	TEST_ASSERT_EQUAL(meal.loc, bar, "the meal's body is in the bar")
	TEST_ASSERT(meal.stat != DEAD, "the meal doesn't die")

	// OOC Escape still brings everything back
	head_piece.void_soap_ooc_escape()
	TEST_ASSERT_NULL(person.has_status_effect(/datum/status_effect/washed_away), "OOC Escape ends it")
	TEST_ASSERT(isturf(person.loc), "the body is back out")
	meal.void_soap_ooc_escape()
	TEST_ASSERT(isturf(meal.loc), "the meal is back out")

/// The waist and groin: the legs hang off the groin, clothes come off, sex actions follow the parts
/datum/unit_test/void_soap_torso

/datum/unit_test/void_soap_torso/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/obj/item/void_soap/bar = parts[2]
	var/datum/status_effect/washed_away/washed = parts[3]
	washed.wash(BODY_ZONE_PRECISE_EARS) // keeps the effect going while parts come and go
	TEST_ASSERT(BODY_ZONE_PRECISE_GROIN in washed.all_segments, "a body has a groin")
	TEST_ASSERT(BODY_ZONE_PRECISE_STOMACH in washed.all_segments, "a body has a waist")
	TEST_ASSERT_EQUAL(void_soap_zone_key(BODY_ZONE_PRECISE_GROIN), BODY_ZONE_PRECISE_GROIN, "aiming at the groin means the groin")
	TEST_ASSERT_EQUAL(void_soap_zone_key(BODY_ZONE_PRECISE_STOMACH), BODY_ZONE_PRECISE_STOMACH, "aiming at the waist means the waist")
	var/list/bands = washed.torso_bands()
	TEST_ASSERT_NOTNULL(bands, "the torso sprite should have waist and groin rows")
	TEST_ASSERT(bands[BODY_ZONE_PRECISE_GROIN][2] < bands[BODY_ZONE_PRECISE_STOMACH][1], "the groin is below the waist")

	// Genitals: hidden on the body while the groin is gone, drawn on the loose groin
	var/obj/item/organ/penis/penis = person.getorganslot(ORGAN_SLOT_PENIS)
	if(!penis)
		penis = new /obj/item/organ/penis()
		penis.Insert(person)
	var/obj/item/bodypart/chest/chest = person.get_bodypart(BODY_ZONE_CHEST)
	TEST_ASSERT(length(penis.get_bodypart_overlay(chest)), "the penis draws on a whole body")
	var/obj/item/undies/briefs = allocate(/obj/item/undies, run_loc_floor_bottom_left)
	briefs.undies_feature = new /datum/bodypart_feature/underwear()
	briefs.undies_feature.set_accessory_type(briefs.sprite_acc, briefs.color, person)
	chest.add_bodypart_feature(briefs.undies_feature)
	briefs.forceMove(person)
	person.underwear = briefs
	var/obj/item/clothing/under/roguetown/trou/leathertights/pants = allocate(/obj/item/clothing/under/roguetown/trou/leathertights, run_loc_floor_bottom_left)
	TEST_ASSERT(person.equip_to_slot_if_possible(pants, SLOT_PANTS, disable_warning = TRUE), "the test person should be able to wear pants")

	// Groin: the legs fall off on their own, the pants come off, the groin is in the bar
	washed.wash(BODY_ZONE_PRECISE_GROIN)
	TEST_ASSERT_NULL(person.get_bodypart(BODY_ZONE_L_LEG), "no groin: the legs come off")
	var/mob/living/simple_animal/void_soap_piece/left_leg = washed.piece_with(BODY_ZONE_L_LEG)
	var/mob/living/simple_animal/void_soap_piece/right_leg = washed.piece_with(BODY_ZONE_R_LEG)
	TEST_ASSERT(left_leg && right_leg && left_leg != right_leg, "each leg is its own piece")
	TEST_ASSERT(!left_leg.can_stand(), "a leg alone can't stand")
	TEST_ASSERT(!left_leg.has_facing(), "a leg turns its whole sprite instead of facing")
	TEST_ASSERT(pants.loc != person, "the soap knocks the pants off")
	TEST_ASSERT_NULL(person.underwear, "and the underwear")
	TEST_ASSERT(isturf(briefs.loc), "the underwear lands on the floor")
	TEST_ASSERT(!(briefs.undies_feature in chest.bodypart_features), "the underwear stops drawing")
	TEST_ASSERT_NULL(penis.get_bodypart_overlay(chest), "no groin: the body doesn't draw the penis")
	TEST_ASSERT(!person.equip_to_slot_if_possible(pants, SLOT_PANTS, disable_warning = TRUE), "no pants without a groin")
	TEST_ASSERT(washed.on_body(BODY_ZONE_PRECISE_STOMACH), "the waist stays")
	TEST_ASSERT_EQUAL(void_soap_erp_location(person, person, BODY_ZONE_PRECISE_GROIN, null), FALSE, "a washed groin blocks groin actions")
	TEST_ASSERT_NULL(void_soap_erp_location(person, person, BODY_ZONE_PRECISE_MOUTH, null), "the mouth follows normal rules")
	TEST_ASSERT(length(person.filters), "the missing groin is masked off the body")

	// Groin back, then the waist: the groin and legs come off together as a lower half
	washed.restore(BODY_ZONE_PRECISE_GROIN, person)
	washed.join(left_leg, person)
	washed.join(right_leg, person)
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_L_LEG), "legs back on")
	TEST_ASSERT(person.equip_to_slot_if_possible(pants, SLOT_PANTS, disable_warning = TRUE), "groin back: pants fit again")
	var/obj/item/clothing/suit/roguetown/shirt/dress/funkydress/dress = allocate(/obj/item/clothing/suit/roguetown/shirt/dress/funkydress, run_loc_floor_bottom_left)
	TEST_ASSERT(person.equip_to_slot_if_possible(dress, SLOT_SHIRT, disable_warning = TRUE), "the body wears a padded dress")
	washed.wash(BODY_ZONE_PRECISE_STOMACH)
	var/mob/living/simple_animal/void_soap_piece/lower = washed.piece_with(BODY_ZONE_PRECISE_GROIN)
	TEST_ASSERT_NOTNULL(lower, "the groin falls off with the legs")
	TEST_ASSERT_EQUAL(lower, washed.piece_with(BODY_ZONE_L_LEG), "the legs stay on the groin")
	TEST_ASSERT_NULL(person.get_bodypart(BODY_ZONE_R_LEG), "the body has no legs")
	TEST_ASSERT_EQUAL(person.wear_pants, pants, "the groin and legs together keep their pants on")
	var/list/pants_entries = washed.worn_looks["[PANTS_LAYER]"]
	TEST_ASSERT(length(pants_entries) && pants_entries[1][1] == BODY_ZONE_PRECISE_GROIN, "the lower half draws the pants")
	person.dropItemToGround(pants, force = TRUE)
	TEST_ASSERT_NULL(washed.worn_looks["[PANTS_LAYER]"], "pants off: the lower half stops drawing them")

	// A belt on the loose lower half: its storage opens only within reach of that half
	var/obj/item/storage/belt/rogue/leather/belt = allocate(/obj/item/storage/belt/rogue/leather, run_loc_floor_bottom_left)
	TEST_ASSERT(person.equip_to_slot_if_possible(belt, SLOT_BELT, disable_warning = TRUE), "the lower half wears a belt")
	var/datum/component/storage/belt_storage = belt.GetComponent(/datum/component/storage)
	TEST_ASSERT(!void_soap_storage_out_of_reach(belt_storage, person), "the body can reach into a belt beside it")
	var/turf/lower_home = lower.loc
	lower.forceMove(locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	TEST_ASSERT(void_soap_storage_out_of_reach(belt_storage, person), "but not into one across the room")
	TEST_ASSERT(!belt_storage.can_be_inserted(allocate(/obj/item/natural/stone, run_loc_floor_bottom_left), TRUE, person), "nor put things in it")
	lower.forceMove(lower_home)
	person.dropItemToGround(belt, force = TRUE)

	// A dress worn before the wash is cut along the same rows: the lower half takes the skirt, the body keeps the top
	var/list/dress_entries = washed.worn_looks["[SHIRT_LAYER]"]
	var/list/entry_sections = list()
	for(var/list/entry as anything in dress_entries)
		entry_sections += entry[1]
	TEST_ASSERT((BODY_ZONE_PRECISE_GROIN in entry_sections) && (BODY_ZONE_PRECISE_STOMACH in entry_sections), "the washed waist and the loose groin each get their rows of the dress: [json_encode(entry_sections)]")
	var/list/body_dress = person.overlays_standing[SHIRT_LAYER]
	if(!islist(body_dress))
		body_dress = list(body_dress)
	var/mutable_appearance/body_dress_look = length(body_dress) ? body_dress[1] : null
	TEST_ASSERT(body_dress_look && body_dress_look.icon_state == "", "the body draws the dress cut: [body_dress_look?.icon] [body_dress_look?.icon_state]")
	person.dropItemToGround(dress, force = TRUE)
	TEST_ASSERT_NULL(washed.worn_looks["[SHIRT_LAYER]"], "dress off: the lower half stops drawing it")
	// Worn pictures with overlays (colour details, the bust) flatten and cut like plain ones
	var/mutable_appearance/layered = mutable_appearance('icons/roguetown/clothing/onmob/armor.dmi', "armordressalt_f", -ARMOR_LAYER)
	layered.overlays += mutable_appearance('icons/roguetown/clothing/onmob/armor.dmi', "armordressalt_f", -ARMOR_LAYER)
	var/icon/layered_flat = void_soap_flat(layered, SOUTH)
	TEST_ASSERT(layered_flat && layered_flat.Width() == 32 && layered_flat.Height() == 32, "a picture with overlays flattens to its real size: [layered_flat?.Width()]x[layered_flat?.Height()]")
	var/icon/layered_top = void_soap_band_icon(layered, list(1, 10), FALSE, FALSE, list(), "")
	TEST_ASSERT(layered_top && layered_flat.GetPixel(16, 5) && !layered_top.GetPixel(16, 5) && layered_top.GetPixel(16, 20), "cutting it removes the rows and keeps the rest")
	var/drawn_torso = FALSE
	for(var/image/I as anything in lower.build_images(washed))
		if(I.icon && !findtext("[I.icon_state]", "leg") && !findtext("[I.icon_state]", "foot")) // the cut slice is the only non-leg image
			drawn_torso = TRUE
	TEST_ASSERT(drawn_torso, "the loose groin draws a slice of the torso")
	TEST_ASSERT(length(washed.groin_overlays()), "the loose groin draws the penis")
	TEST_ASSERT_NULL(penis.get_bodypart_overlay(chest), "still hidden on the body")
	TEST_ASSERT(lower.STAWIL >= 2, "a loose lower half has some will of its own: [lower.STAWIL]")
	TEST_ASSERT(lower.can_stand(), "a groin on its legs stands")
	TEST_ASSERT(findtext(lower.name, "legs"), "a groin with legs on it is called legs: [lower.name]")
	TEST_ASSERT(!lower.top_first(), "standing legs face the way they go instead of turning over")
	TEST_ASSERT(!lower.attack_ui(SLOT_HEAD), "the body's slots can't be used from a part")
	var/icon/button_picture = void_soap_button_icon(lower)
	TEST_ASSERT(button_picture && button_picture.Width() == 32 && button_picture.Height() == 32, "a part's button picture is 32x32: [button_picture] [button_picture?.Width()]x[button_picture?.Height()] images=[length(lower.build_images(washed))]")
	TEST_ASSERT(lower.has_facing(), "a loose groin faces the way it goes")
	TEST_ASSERT(lower.get_move_base_delay() < void_soap_crawl_delay(lower.STASPD), "standing walks faster than crawling")

	// Sex actions: the loose groin is reached through its piece, the body's own parts aren't reached from there
	var/mob/living/carbon/human/partner = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	var/turf/far = get_step(get_step(get_step(run_loc_floor_bottom_left, NORTH), NORTH), NORTH)
	person.forceMove(far)
	lower.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT(void_soap_erp_reach(partner, person), "touching the loose groin reaches the person")
	TEST_ASSERT_EQUAL(void_soap_erp_location(partner, person, BODY_ZONE_PRECISE_GROIN, null), TRUE, "groin actions go through the piece")
	TEST_ASSERT_EQUAL(void_soap_erp_location(partner, person, BODY_ZONE_PRECISE_MOUTH, null), FALSE, "the faraway mouth is out of reach")
	TEST_ASSERT(void_soap_erp_involved(partner), "the partner's ERP verb knows a washed part is next to them")
	var/datum/sex_session/scene = new /datum/sex_session(partner, person)
	LAZYADD(GLOB.sex_sessions, scene)
	scene.current_action = /datum/sex_action/masturbate/other/anus
	TEST_ASSERT_EQUAL(void_soap_effect_spot(SEX_ACTION(/datum/sex_action/masturbate/other/anus), partner), lower, "the scene's hearts show on the loose groin being touched")
	void_soap_sound_spots_begin(SEX_ACTION(/datum/sex_action/masturbate/other/anus), partner, person)
	TEST_ASSERT_EQUAL(GLOB.void_soap_sound_spots?[person], lower, "the action's sounds at the person come from the loose groin")
	TEST_ASSERT_NULL(GLOB.void_soap_sound_spots?[partner], "the partner's own sounds stay with them")
	void_soap_sound_spots_end()
	TEST_ASSERT_NULL(GLOB.void_soap_sound_spots, "and only while the action runs")
	LAZYREMOVE(GLOB.sex_sessions, scene)
	qdel(scene)
	// A scene with yourself: a loose part works with the rest of you when it's touching another of your parts
	var/datum/sex_session/self_scene = new /datum/sex_session(person, person)
	LAZYADD(GLOB.sex_sessions, self_scene)
	TEST_ASSERT_EQUAL(void_soap_scene_partner(person, null), person, "in a scene with yourself, you're your own partner")
	TEST_ASSERT_EQUAL(void_soap_erp_location(person, person, BODY_ZONE_PRECISE_GROIN, null), FALSE, "your loose groin, far from the rest of you, is out of reach")
	lower.forceMove(get_turf(person))
	TEST_ASSERT_EQUAL(void_soap_erp_location(person, person, BODY_ZONE_PRECISE_GROIN, null), TRUE, "brought back to the body, it's yours to use")
	// Partner actions between your own parts: the body's mouth on the loose groin works, one mouth kissing itself doesn't
	var/datum/sex_action/self_suck = SEX_ACTION(/datum/sex_action/oral/blowjob)
	var/datum/sex_action/self_kiss = SEX_ACTION(/datum/sex_action/oral/kissing)
	TEST_ASSERT(self_suck.can_perform(person, person), "with the loose groin next to the body, you can suck yourself off")
	TEST_ASSERT(!self_kiss.can_perform(person, person), "a mouth can't kiss itself")
	var/datum/sex_action/self_feet = SEX_ACTION(/datum/sex_action/sex/footjob)
	TEST_ASSERT(!self_feet.can_perform(person, person), "the loose groin's own feet can't give it a footjob")
	var/datum/sex_action/self_lick = SEX_ACTION(/datum/sex_action/oral/foot_lick)
	TEST_ASSERT(self_lick.can_perform(person, person), "the body's mouth can lick the loose legs' feet")
	var/datum/sex_action/self_stomp = SEX_ACTION(/datum/sex_action/miscellaneous/stompjob)
	TEST_ASSERT(!self_stomp.can_perform(person, person), "the lower half can't stomp on its own groin")
	GLOB.void_soap_listing_menu = TRUE
	TEST_ASSERT(self_suck.shows_on_menu(person, person), "the panel lists it")
	GLOB.void_soap_listing_menu = FALSE
	lower.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT(!self_suck.can_perform(person, person), "not with the groin across the room")
	lower.forceMove(far)
	GLOB.void_soap_listing_menu = TRUE
	TEST_ASSERT_EQUAL(void_soap_erp_location(person, person, BODY_ZONE_PRECISE_GROIN, null), TRUE, "the panel lists actions for a part that's out of reach right now")
	GLOB.void_soap_listing_menu = FALSE
	LAZYREMOVE(GLOB.sex_sessions, self_scene)
	qdel(self_scene)
	TEST_ASSERT_EQUAL(void_soap_erp_location(person, person, BODY_ZONE_PRECISE_GROIN, null), FALSE, "with no scene, your own loose part isn't reached")
	lower.forceMove(run_loc_floor_bottom_left)
	lower.forceMove(far)
	TEST_ASSERT(!void_soap_erp_reach(partner, person), "nothing in reach")
	TEST_ASSERT_EQUAL(void_soap_erp_location(partner, person, BODY_ZONE_PRECISE_GROIN, null), FALSE, "the groin is out of reach too")

	// A groin with no legs drags itself along top first: up the screen upright, down it upside down
	washed.wash(BODY_ZONE_L_LEG)
	washed.wash(BODY_ZONE_R_LEG)
	var/mob/living/simple_animal/void_soap_piece/groin_piece = washed.piece_with(BODY_ZONE_PRECISE_GROIN)
	TEST_ASSERT(groin_piece && !groin_piece.can_stand(), "no legs: the groin can't stand")
	TEST_ASSERT(groin_piece.top_first(), "a legless groin leads with its top")
	groin_piece.crawl_turn(SOUTH)
	TEST_ASSERT_EQUAL(groin_piece.lie_angle, 180, "going down: upside down")
	groin_piece.crawl_turn(NORTH)
	TEST_ASSERT_EQUAL(groin_piece.lie_angle, 0, "going up: upright")
	groin_piece.crawl_turn(EAST)
	TEST_ASSERT_EQUAL(groin_piece.lie_angle, 90, "going right: top to the right")

	// Waist and groin back on the chest: drawn on the body again
	washed.restore(BODY_ZONE_PRECISE_STOMACH, person)
	TEST_ASSERT(washed.on_body(BODY_ZONE_PRECISE_STOMACH), "the waist is back")
	washed.join(groin_piece, person)
	TEST_ASSERT(washed.on_body(BODY_ZONE_PRECISE_GROIN), "the groin is back")
	TEST_ASSERT(!(groin_piece in washed.pieces), "the groin piece is used up")
	TEST_ASSERT_NULL(person.get_filter("void_soap_wash"), "nothing of the torso is masked off any more")
	TEST_ASSERT_NOTNULL(penis.get_bodypart_overlay(chest), "the body draws the groin again")

	qdel(bar)
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_L_LEG), "everything comes back")
	TEST_ASSERT(!length(person.filters), "no mask once whole")

/// A whole loose part washes away at once; squeezing everything out "put back together" reassembles what fits
/datum/unit_test/void_soap_squeeze

/datum/unit_test/void_soap_squeeze/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/datum/status_effect/washed_away/washed = parts[3]

	washed.wash(BODY_ZONE_R_LEG)
	var/mob/living/simple_animal/void_soap_piece/foot = washed.piece_with(BODY_ZONE_PRECISE_R_FOOT)
	TEST_ASSERT_NOTNULL(foot, "the kept foot falls off as a piece")
	washed.wash(BODY_ZONE_L_ARM)
	var/mob/living/simple_animal/void_soap_piece/hand = washed.piece_with(BODY_ZONE_PRECISE_L_HAND)
	washed.wash_piece(hand)
	TEST_ASSERT(QDELETED(hand) || !(hand in washed.pieces), "a loose part washes away whole")
	TEST_ASSERT(BODY_ZONE_PRECISE_L_HAND in washed.zones, "it is in the bar")

	washed.wash(BODY_ZONE_PRECISE_NECK)
	washed.wash(BODY_ZONE_CHEST)
	var/turf/T = get_turf(foot)
	washed.dump_all(T)
	washed.assemble_at(T)
	TEST_ASSERT(QDELETED(washed) || !length(washed.pieces), "everything fits back together")
	TEST_ASSERT_NULL(person.has_status_effect(/datum/status_effect/washed_away), "whole again: the soap lets go")
	TEST_ASSERT(person.get_bodypart(BODY_ZONE_HEAD) && person.get_bodypart(BODY_ZONE_L_ARM), "head and arm are back on")
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_R_LEG), "the leg is back on")

/// Using the bar on a loose part: something that fits that part comes back onto it; anything else washes the part away
/datum/unit_test/void_soap_aim

/datum/unit_test/void_soap_aim/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/obj/item/void_soap/bar = parts[2]
	var/datum/status_effect/washed_away/washed = parts[3]
	washed.wash(BODY_ZONE_PRECISE_NECK)
	washed.wash_piece(washed.piece_with(BODY_ZONE_HEAD))
	TEST_ASSERT(BODY_ZONE_HEAD in washed.zones, "the head is in the bar")
	washed.wash(BODY_ZONE_PRECISE_STOMACH)
	var/mob/living/simple_animal/void_soap_piece/legs = washed.piece_with(BODY_ZONE_PRECISE_GROIN)
	TEST_ASSERT_NOTNULL(legs, "the legs are loose")
	TEST_ASSERT(washed.restore_target(BODY_ZONE_HEAD, legs) != legs, "a head doesn't attach to legs")
	TEST_ASSERT(!bar.restores_here(washed, legs, BODY_ZONE_HEAD), "aiming at the head on the legs doesn't give the head back (the legs wash away instead)")
	TEST_ASSERT(bar.restores_here(washed, person, BODY_ZONE_HEAD), "on the body, the head comes back")
	washed.wash(BODY_ZONE_L_LEG)
	TEST_ASSERT(bar.restores_here(washed, legs, BODY_ZONE_L_LEG), "a leg comes back onto the legs it belongs to")

/// Your own parts meeting fit back together instead of swallowing each other, unless eating them is meant
/datum/unit_test/void_soap_no_accidental_vore

/datum/unit_test/void_soap_no_accidental_vore/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/datum/status_effect/washed_away/washed = parts[3]
	washed.wash(BODY_ZONE_L_ARM)
	var/mob/living/simple_animal/void_soap_piece/hand = washed.piece_with(BODY_ZONE_PRECISE_L_HAND)
	washed.restore(BODY_ZONE_L_ARM, hand) // the arm comes back onto the loose hand
	var/mob/living/simple_animal/void_soap_piece/arm = washed.piece_with(BODY_ZONE_L_ARM)
	TEST_ASSERT_NOTNULL(arm, "the arm is loose")
	person.void_soap_meant_vore = TRUE
	TEST_ASSERT(void_soap_vore_check(person, arm, person) != FALSE || !washed.on_body(BODY_ZONE_L_ARM), "eating on purpose isn't turned into joining")
	TEST_ASSERT(!washed.on_body(BODY_ZONE_L_ARM), "on purpose: the arm isn't put back")
	person.void_soap_meant_vore = FALSE
	TEST_ASSERT_EQUAL(void_soap_vore_check(person, arm, person), FALSE, "stumbling into your own part never eats it")
	TEST_ASSERT(washed.on_body(BODY_ZONE_L_ARM) || QDELETED(washed), "it fits back on instead")
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_L_ARM), "the arm is back")


/// Moving the player between the body and a carried head keeps the map's player tracking sound
/datum/unit_test/void_soap_grid

/datum/unit_test/void_soap_grid/proc/grid_bad(step)
	var/list/bad = list()
	for(var/k in SSspatial_grid.spatial_grid_categories)
		var/list/v = SSspatial_grid.spatial_grid_categories[k]
		for(var/x in v)
			if(!istext(x))
				bad += "[k]->[x]"
	if(length(bad))
		TEST_FAIL("[step]: [jointext(bad, ", ")]")
		return TRUE
	return FALSE

/datum/unit_test/void_soap_grid/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/datum/status_effect/washed_away/washed = parts[3]
	var/obj/item/rogueweapon/whip/whip = allocate(/obj/item/rogueweapon/whip, run_loc_floor_bottom_left)
	person.put_in_hands(whip)
	person.enable_client_mobs_in_contents()
	if(grid_bad("start"))
		return
	washed.wash(BODY_ZONE_PRECISE_NECK)
	var/mob/living/simple_animal/void_soap_piece/head = washed.piece_with(BODY_ZONE_HEAD)
	TEST_ASSERT_NOTNULL(head, "head piece")
	person.clear_important_client_contents()
	head.enable_client_mobs_in_contents()
	if(grid_bad("into head"))
		return
	person.drop_all_held_items()
	if(grid_bad("dropped whip"))
		return
	person.put_in_hands(whip)
	if(grid_bad("held whip again"))
		return
	person.swap_hand()
	head.mob_pickup(person)
	TEST_ASSERT(istype(head.loc, /obj/item/mob_item), "head scooped: [head.loc]")
	if(grid_bad("scooped"))
		return
	head.clear_important_client_contents()
	if(grid_bad("head logout"))
		return
	person.enable_client_mobs_in_contents()
	if(grid_bad("body login"))
		return
	TEST_ASSERT(SPATIAL_GRID_CONTENTS_TYPE_CLIENTS in SSspatial_grid.spatial_grid_categories[person.spatial_grid_key], "back in the body, the body is tracked as having a player")
	// The soap goes into a bag like any small item, even bound to pieces
	var/obj/item/storage/backpack/rogue/satchel/bag = allocate(/obj/item/storage/backpack/rogue/satchel, get_turf(person))
	var/obj/item/void_soap/bar = allocate(/obj/item/void_soap, get_turf(person))
	TEST_ASSERT(SEND_SIGNAL(bag, COMSIG_TRY_STORAGE_INSERT, bar, person, TRUE), "the soap fits in a satchel")
	TEST_ASSERT_EQUAL(bar.loc, bag, "and is inside it")
	var/datum/component/storage/bag_storage = bag.GetComponent(/datum/component/storage)
	var/obj/item/natural/cloth/rag = allocate(/obj/item/natural/cloth, get_turf(person))
	TEST_ASSERT(bag_storage.can_be_inserted(rag, TRUE, user = person, params = null), "insertion by named arguments still works")

	// A carried holder (a scooped micro or part) letting its creature go keeps the carrier's tracking clean
	person.drop_all_held_items()
	var/mob/living/carbon/human/tiny = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	var/obj/item/holder/micro/scoop = new(get_turf(person), tiny)
	if(tiny.loc != scoop)
		tiny.forceMove(scoop)
	person.put_in_hands(scoop)
	TEST_ASSERT_EQUAL(scoop.held_mob, tiny, "the holder holds the creature")
	TEST_ASSERT_EQUAL(scoop.loc, person, "and is carried")
	person.put_in_hands(whip)
	tiny.forceMove(get_turf(person))
	if(grid_bad("holder let go"))
		return

/// A taur's lower body comes off whole, turns as it goes, and sits on its own tile
/datum/unit_test/void_soap_taur

/datum/unit_test/void_soap_taur/Run()
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	person.Taurize(/obj/item/bodypart/taur/horse)
	TEST_ASSERT_NOTNULL(person.get_bodypart(BODY_ZONE_TAUR), "the test person is a taur")
	var/obj/item/void_soap/bar = allocate(/obj/item/void_soap, run_loc_floor_bottom_left)
	var/datum/status_effect/washed_away/washed = person.apply_status_effect(/datum/status_effect/washed_away, bar)
	bar.washed_mobs += WEAKREF(person)
	washed.wash(BODY_ZONE_PRECISE_GROIN)
	var/mob/living/simple_animal/void_soap_piece/taur_half = washed.piece_with(BODY_ZONE_TAUR)
	TEST_ASSERT_NOTNULL(taur_half, "the taur half falls off as a piece")
	TEST_ASSERT(taur_half.has_facing(), "it faces the way it goes")
	TEST_ASSERT(taur_half.pose_height > 0, "its drawing is measured for placement")
	var/bottom = taur_half.pose_center_y - taur_half.pose_height / 2 + world.icon_size / 2
	TEST_ASSERT(bottom >= 0, "it doesn't hang below its tile: lowest row [bottom]")
	TEST_ASSERT(bottom > 2 || taur_half.pose_height >= world.icon_size - 4, "a short part is lifted toward the middle: lowest row [bottom]")

	// Scooped up and used on its person, it's taken as putting it back, never as feeding it to them
	var/mob/living/carbon/human/carrier = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	taur_half.holder_type = /obj/item/holder/micro
	var/obj/item/holder/scoop = taur_half.get_scooped(carrier)
	TEST_ASSERT(istype(scoop), "the taur half can be scooped")
	TEST_ASSERT(person.vore_attackby(scoop, carrier), "using it on its person goes to putting it back")
	TEST_ASSERT(!isbelly(taur_half.loc), "and never feeds it to them")
	// Thrown from the scoop, it flies
	carrier.forceMove(get_turf(person))
	var/turf/throw_spot = locate(carrier.x + 3, carrier.y, carrier.z)
	carrier.throw_item(throw_spot)
	TEST_ASSERT(isturf(taur_half.loc), "a thrown scooped part leaves the hand: [taur_half.loc]")
	TEST_ASSERT(taur_half.throwing || get_turf(taur_half) != get_turf(carrier), "and flies instead of landing at the thrower's feet")
	taur_half.throwing?.finalize(FALSE)
	taur_half.forceMove(get_turf(person))

	// Thrown at its person: aimed at the wrong spot it just bounces off, aimed at the legs it lands back on
	washed.restore(BODY_ZONE_PRECISE_GROIN, person)
	TEST_ASSERT(washed.on_body(BODY_ZONE_PRECISE_GROIN), "the groin is back on the body")
	taur_half.thrown_aim = BODY_ZONE_HEAD
	taur_half.throw_impact(person)
	TEST_ASSERT(!washed.on_body(BODY_ZONE_TAUR), "aimed at the head, the taur half doesn't go on")
	taur_half.thrown_aim = BODY_ZONE_R_LEG
	taur_half.throw_impact(person)
	TEST_ASSERT(washed.on_body(BODY_ZONE_TAUR), "aimed at the legs, it lands back on")
	washed.restore_everything()

	// A second taur: their scooped lower half pressed back on by hand, with the hand's ordinary intent
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human/species/human/northern, run_loc_floor_bottom_left)
	other.Taurize(/obj/item/bodypart/taur/horse)
	var/obj/item/void_soap/other_bar = allocate(/obj/item/void_soap, run_loc_floor_bottom_left)
	var/datum/status_effect/washed_away/other_washed = other.apply_status_effect(/datum/status_effect/washed_away, other_bar)
	other_bar.washed_mobs += WEAKREF(other)
	other_washed.wash(BODY_ZONE_PRECISE_GROIN)
	var/mob/living/simple_animal/void_soap_piece/other_half = other_washed.piece_with(BODY_ZONE_TAUR)
	other_washed.restore(BODY_ZONE_PRECISE_GROIN, other)
	TEST_ASSERT(!other_washed.on_body(BODY_ZONE_TAUR), "the second taur's lower half is loose")
	carrier.forceMove(get_turf(other))
	other_half.forceMove(get_turf(other))
	other_half.holder_type = /obj/item/holder/micro
	scoop = other_half.get_scooped(carrier)
	TEST_ASSERT(carrier.is_holding(scoop), "the lower half is scooped up")
	carrier.update_a_intents()
	TEST_ASSERT(carrier.used_intent?.type in list(INTENT_HELP, /datum/intent/use), "holding a scoop gives a gentle intent: [carrier.used_intent?.type]")
	other.vore_attackby(scoop, carrier)
	TEST_ASSERT(other_washed.on_body(BODY_ZONE_TAUR), "pressed back on by hand, it goes on")
	other_washed.restore_everything()

/// Aiming the bar at a loose head's senses washes just that sense, through the real click
/datum/unit_test/void_soap_loose_head_senses

/datum/unit_test/void_soap_loose_head_senses/Run()
	var/list/parts = list()
	void_soap_setup(parts)
	var/mob/living/carbon/human/person = parts[1]
	var/obj/item/void_soap/bar = parts[2]
	var/datum/status_effect/washed_away/washed = parts[3]
	person.mind_initialize()
	bar.consented |= WEAKREF(person.mind)
	// On an attached head
	person.put_in_hands(bar)
	person.zone_selected = BODY_ZONE_PRECISE_R_EYE
	bar.attack(person, person)
	TEST_ASSERT(BODY_ZONE_PRECISE_R_EYE in washed.zones, "aiming at an attached head's eye washes the eye")
	TEST_ASSERT(washed.on_body(BODY_ZONE_HEAD), "and the head stays on")
	washed.wash(BODY_ZONE_PRECISE_NECK)
	var/mob/living/simple_animal/void_soap_piece/head = washed.piece_with(BODY_ZONE_HEAD)
	TEST_ASSERT_NOTNULL(head, "the head is loose")
	head.forceMove(get_turf(person))
	if(person.get_active_held_item() != bar)
		person.swap_hand()
	TEST_ASSERT_EQUAL(person.get_active_held_item(), bar, "the bar is in the active hand")
	for(var/sense in list(BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_PRECISE_EARS, BODY_ZONE_PRECISE_NOSE, BODY_ZONE_PRECISE_L_EYE))
		person.zone_selected = sense
		bar.attack(head, person)
		TEST_ASSERT(sense in washed.zones, "aiming at the loose head's [sense] washes it away")
		TEST_ASSERT_EQUAL(washed.piece_with(BODY_ZONE_HEAD), head, "and the head stays out: [english_list(washed.zones)]")
	// Aimed at the arm on the loose head, which isn't there, the whole head still goes
	person.zone_selected = BODY_ZONE_L_ARM
	bar.attack(head, person)
	TEST_ASSERT(BODY_ZONE_HEAD in washed.zones, "aiming off the head washes the whole head")
	washed.restore_everything()
