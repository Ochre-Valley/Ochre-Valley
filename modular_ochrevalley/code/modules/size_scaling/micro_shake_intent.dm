// OV module: glimbo's gold rp


/obj/item/holder/micro
	possible_item_intents = list(/datum/intent/use, /datum/intent/shake_idiot)
	// Minimum time between two money shakes of the same handheld person.
	var/shake_cooldown = 1 SECONDS
	// How long the shaking itself takes.
	var/shake_time = 1 SECONDS
	// world.time gate written by shake_money().
	var/next_shake_time = 0
	// Prevents overlapping shake animations during do_after.
	var/shaking = FALSE

/datum/intent/shake_idiot
	name = "shake"
	desc = "rattle them until their coins come loose!"
	icon_state = "inshake"
	icon = 'modular_ochrevalley/icons/mob/ochreintents.dmi'
	attack_verb = list("shake", "rattle")
	chargetime = 0
	releasedrain = 0
	misscost = 0
	noaa = TRUE
	candodge = FALSE
	canparry = FALSE
	no_attack = TRUE
	blade_class = BCLASS_PUNCH

//hey! you! did you steal my buddy glimbo's gold?
/obj/item/holder/micro/proc/shake_money(mob/living/carbon/shaker)
	var/mob/living/victim = held_mob


	if(!victim || QDELETED(victim))
		to_chat(shaker, span_warning("what the fuck?"))
		return FALSE
	if(shaker.incapacitated())
		return FALSE
	if(shaking || world.time < next_shake_time)
		to_chat(shaker, span_warning("If I shake [victim] any more, i'm more likely to rattle their brains loose than coin!"))
		return FALSE

	var/mammons = get_mammons_in_atom(victim)
	if(!mammons)
		to_chat(shaker, span_notice("I shake [victim] about, there's not a jingle to be heard."))
	else
		to_chat(shaker, span_notice("I rattle [victim] about, feeling for coin."))

	shaking = TRUE
	playsound(src, "rustle", 50, TRUE, -5)

	//ugly matrix bs to do the shake nerd anim
	var/matrix/base_transform = transform ? matrix(transform) : matrix()
	var/matrix/half_flip = matrix(base_transform)
	half_flip.Turn(90)
	var/matrix/full_flip = matrix(base_transform)
	full_flip.Turn(180)
	var/matrix/shake_up = matrix(full_flip)
	shake_up.Translate(0, 3)
	var/matrix/shake_down = matrix(full_flip)
	shake_down.Translate(0, -3)
	var/shake_cycles = max(1, round(shake_time / (1 SECONDS)))

	// Rotate 180 degrees in two 90-degree steps so BYOND doesn't squish-invert the sprite.
	animate(src, transform = half_flip, time = 0.1 SECONDS)
	animate(transform = full_flip, time = 0.1 SECONDS)

	// Shake up and down
	var/shake_step_time = (1 SECONDS) / 6
	for(var/i in 1 to shake_cycles)
		animate(transform = shake_up, time = shake_step_time, easing = SINE_EASING)
		animate(transform = shake_down, time = shake_step_time, easing = SINE_EASING)
		animate(transform = shake_up, time = shake_step_time, easing = SINE_EASING)
		animate(transform = shake_down, time = shake_step_time, easing = SINE_EASING)
		animate(transform = shake_up, time = shake_step_time, easing = SINE_EASING)
		animate(transform = full_flip, time = shake_step_time, easing = SINE_EASING)

	var/do_after_ok = do_after(shaker, shake_time, TRUE, src, TRUE)
	shaking = FALSE

	// Rotate back to normal even if the shake was interrupted.
	if(!QDELETED(src))
		animate(src, transform = half_flip, time = 0.1 SECONDS)
		animate(transform = base_transform, time = 0.1 SECONDS)

	if(!do_after_ok)
		return FALSE

	if(QDELETED(src) || QDELETED(victim) || loc != shaker || victim.loc != src)
		return FALSE

	next_shake_time = world.time + shake_cooldown

	if(!victim.client)
		to_chat(shaker, span_warning("This person's not all there, I don't think they have any coin to shake loose."))
		return FALSE

	shake_camera(victim, 2, 1)

	var/turf/ground = get_turf(src)
	if(!ground)
		return FALSE

	var/list/coins = list()
	if(iscarbon(victim))
		var/mob/living/carbon/C = victim
		for(var/obj/item/roguecoin/coin in C.get_all_gear())
			coins += coin
	else
		for(var/obj/item/roguecoin/coin in victim.contents)
			coins += coin

	var/loose_count = 0
	for(var/obj/item/roguecoin/coin in coins)
		if(QDELETED(coin))
			continue
		if(coin.quantity > 1)
			var/obj/item/roguecoin/loose = new coin.type(ground)
			loose.set_quantity(1)
			loose.heads_tails = coin.last_merged_heads_tails
			coin.set_quantity(coin.quantity - 1)
			loose_count++
		else
			var/atom/movable/stored_in = coin.loc
			var/datum/component/storage/STR = null
			if(stored_in)
				STR = stored_in.GetComponent(/datum/component/storage)
			if(STR)
				STR.remove_from_storage(coin, ground)
			else if(coin.loc == victim)
				victim.dropItemToGround(coin, TRUE)
				if(coin.loc != ground)
					coin.forceMove(ground)
			else
				coin.forceMove(ground)
			loose_count++

	var/belly_loose_count = 0
	var/obj/belly/active_belly = victim.vore_selected
	if(active_belly)
		var/list/belly_coins = list()
		for(var/obj/item/roguecoin/coin in active_belly.contents)
			belly_coins += coin
		for(var/obj/item/roguecoin/coin in belly_coins)
			if(QDELETED(coin))
				continue
			if(coin.quantity > 1)
				var/obj/item/roguecoin/loose = new coin.type(ground)
				loose.set_quantity(1)
				loose.heads_tails = coin.last_merged_heads_tails
				coin.set_quantity(coin.quantity - 1)
				belly_loose_count++
			else
				active_belly.release_specific_contents(coin, silent = TRUE)
				if(coin.loc != ground)
					coin.forceMove(ground)
				belly_loose_count++

	var/list/boot_drops = list()
	var/datum/action/cooldown/spell/psydon/bootcheck/bootcheck = locate() in victim.actions
	if(bootcheck && ishuman(victim) && bootcheck.next_use_time <= world.time)
		var/mob/living/carbon/human/H = victim
		var/obj/item/boot_coin
		if(H.get_stress_amount() < 0 && H.STALUC > 10)
			boot_coin = new /obj/item/roguecoin/gold(ground)
		else if(H.STALUC >= 10)
			boot_coin = new /obj/item/roguecoin/silver(ground)
		else
			boot_coin = new /obj/item/roguecoin/copper(ground)
		boot_drops += boot_coin

		if(prob(H.STALUC + H.get_skill_level(bootcheck.associated_skill)))
			var/extra_path = pick(bootcheck.lootpool)
			var/obj/item/extra = new extra_path(ground)
			boot_drops += extra

		bootcheck.StartCooldown()

	if(!loose_count && !belly_loose_count && !length(boot_drops))
		return FALSE

	if(loose_count)
		var/loose_word = loose_count > 1 ? "coin" : "a coin"
		visible_message(span_warning("[shaker] shakes [victim] about, and [loose_word] clatters onto the ground!"), \
						span_notice("I shake [victim] about, and [loose_word] clatters onto the ground!"))
		to_chat(victim, span_danger("Something falls free of my pockets as [shaker] shakes me!"))

	if(belly_loose_count)
		var/belly_word = belly_loose_count > 1 ? "Slick coin tumbles" : "A slick coin tumbles"
		visible_message(span_warning("[belly_word] free from within [victim] and clatters onto the ground!"), \
						span_notice("[belly_word] free from within [victim] and clatters onto the ground!"))
		to_chat(victim, span_danger("Something slips loose as [shaker] shakes me!"))

	if(length(boot_drops)) //ENDURE THIS SHITHEAD
		var/mob/living/carbon/human/H = victim
		var/footwear = H.shoes ? H.shoes.name : "boots"
		if(length(boot_drops) > 1)
			visible_message(span_warning("\A [boot_drops[1]] and \a [boot_drops[2]] tumble out of [victim]'s [footwear] onto the ground!"), \
							span_notice("\A [boot_drops[1]] and \a [boot_drops[2]] tumble out of [victim]'s [footwear] onto the ground!"))
		else
			visible_message(span_warning("\A [boot_drops[1]] tumbles out of [victim]'s [footwear] onto the ground!"), \
							span_notice("\A [boot_drops[1]] tumbles out of [victim]'s [footwear] onto the ground!"))
		to_chat(victim, span_danger("Something tumbles out of my [footwear] as [shaker] shakes me!"))

	playsound(ground, 'sound/foley/coins1.ogg', 55, TRUE, -2)
	log_combat(shaker, victim, "shook coin loose from")
	return TRUE

/obj/item/holder/micro/attack_self(mob/living/carbon/user)
	. = ..(user)
	if(.)
		return TRUE
	if(user.used_intent && istype(user.used_intent, /datum/intent/shake_idiot))
		shake_money(user)
		return TRUE
	user.setClickCooldown(CLICK_CD_MELEE)
	for(var/L in contents)
		if(ishuman(L))
			var/mob/living/carbon/human/H = L
			H.help_shake_act(user)
		if(isanimal(L))
			var/mob/living/simple_animal/S = L
			user.visible_message(span_notice("[user] [S.response_help_continuous] \the [S]."))
