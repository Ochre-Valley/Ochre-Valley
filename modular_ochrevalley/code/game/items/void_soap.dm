// Void Soap: a consensual scene tool. The body is a chain of segments:
//   head - neck - chest, chest - arm - hand (each side), chest - waist - groin,
//   groin - leg - foot (each side), or groin - taur.
// Washing a segment puts it in the bar. Anything cut off from the body falls off as a loose piece
// (a small mob the player can shift into); segments still joined to each other stay one piece.
// With the chest gone the body itself goes into the bar. Only the bar that washed a segment can give it
// back. Help-intent clicks between your own parts join them again. Destroying the bar or OOC Escape
// restores everything. Never deals damage.

#define VOID_SOAP_FILTER "void_soap_wash"
#define VOID_SOAP_FULLSCREEN "void_soap"
/// Trait source for sense traits on whichever mob carries the head.
#define VOID_SOAP_SENSE_TRAIT "void_soap_senses"
/// Side of the square alpha mask, in pixels. Big enough to cover taur and scaled sprites.
#define VOID_SOAP_MASK_SIZE 160
/// Filter masks are centred on the 32x32 icon, so mask row = icon row + this.
#define VOID_SOAP_MASK_OFFSET ((VOID_SOAP_MASK_SIZE - 32) / 2)
/// Pieces this close to the body snap back when the torso is restored.
#define VOID_SOAP_SNAP_RANGE 7
/// Parts you aren't in still feel actions this close to them.
#define VOID_SOAP_FEEL_RANGE 1
/// How many pixel rows at the bottom of a leg sprite count as the foot.
#define VOID_SOAP_FOOT_ROWS 3
/// How many pixel rows at the bottom of an arm sprite (seen from the front) count as the hand.
#define VOID_SOAP_HAND_ROWS 3

/// Senses: nothing is removed, a sense is taken away. They belong to the head. The skull (cranium) takes the wits: INT 1.
GLOBAL_LIST_INIT(void_soap_sense_zones, list(BODY_ZONE_PRECISE_L_EYE, BODY_ZONE_PRECISE_R_EYE, BODY_ZONE_PRECISE_EARS, BODY_ZONE_PRECISE_NOSE, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_PRECISE_SKULL))
/// Stat vars that are split between the parts.
GLOBAL_LIST_INIT(void_soap_stat_vars, list("STASTR", "STAPER", "STAINT", "STACON", "STAWIL", "STASPD", "STALUC"))
/// Share (percent) of each stat a segment carries. Every stat adds up to 100 over a whole body (a taur lower body is
/// both legs and both feet).
GLOBAL_LIST_INIT(void_soap_stat_shares, list(
	BODY_ZONE_HEAD = list("STASTR" = 2, "STAPER" = 60, "STAINT" = 90, "STACON" = 8, "STAWIL" = 16, "STASPD" = 0, "STALUC" = 20),
	BODY_ZONE_PRECISE_NECK = list("STASTR" = 2, "STAPER" = 0, "STAINT" = 0, "STACON" = 4, "STAWIL" = 2, "STASPD" = 0, "STALUC" = 2),
	BODY_ZONE_CHEST = list("STASTR" = 14, "STAPER" = 8, "STAINT" = 10, "STACON" = 16, "STAWIL" = 14, "STASPD" = 1, "STALUC" = 8),
	BODY_ZONE_PRECISE_STOMACH = list("STASTR" = 8, "STAPER" = 2, "STAINT" = 0, "STACON" = 10, "STAWIL" = 10, "STASPD" = 1, "STALUC" = 6),
	BODY_ZONE_PRECISE_GROIN = list("STASTR" = 6, "STAPER" = 2, "STAINT" = 0, "STACON" = 8, "STAWIL" = 6, "STASPD" = 2, "STALUC" = 6),
	BODY_ZONE_L_ARM = list("STASTR" = 12, "STAPER" = 2, "STAINT" = 0, "STACON" = 12, "STAWIL" = 4, "STASPD" = 2, "STALUC" = 5),
	BODY_ZONE_R_ARM = list("STASTR" = 12, "STAPER" = 2, "STAINT" = 0, "STACON" = 12, "STAWIL" = 4, "STASPD" = 2, "STALUC" = 5),
	BODY_ZONE_PRECISE_L_HAND = list("STASTR" = 3, "STAPER" = 8, "STAINT" = 0, "STACON" = 2, "STAWIL" = 10, "STASPD" = 12, "STALUC" = 10),
	BODY_ZONE_PRECISE_R_HAND = list("STASTR" = 3, "STAPER" = 8, "STAINT" = 0, "STACON" = 2, "STAWIL" = 10, "STASPD" = 12, "STALUC" = 10),
	BODY_ZONE_L_LEG = list("STASTR" = 10, "STAPER" = 2, "STAINT" = 0, "STACON" = 10, "STAWIL" = 6, "STASPD" = 11, "STALUC" = 5),
	BODY_ZONE_R_LEG = list("STASTR" = 10, "STAPER" = 2, "STAINT" = 0, "STACON" = 10, "STAWIL" = 6, "STASPD" = 11, "STALUC" = 5),
	BODY_ZONE_PRECISE_L_FOOT = list("STASTR" = 9, "STAPER" = 2, "STAINT" = 0, "STACON" = 3, "STAWIL" = 6, "STASPD" = 23, "STALUC" = 9),
	BODY_ZONE_PRECISE_R_FOOT = list("STASTR" = 9, "STAPER" = 2, "STAINT" = 0, "STACON" = 3, "STAWIL" = 6, "STASPD" = 23, "STALUC" = 9),
	BODY_ZONE_TAUR = list("STASTR" = 38, "STAPER" = 8, "STAINT" = 0, "STACON" = 26, "STAWIL" = 24, "STASPD" = 68, "STALUC" = 28),
))
/// Flat bonus a segment adds to a loose piece (never to the body).
GLOBAL_LIST_INIT(void_soap_stat_flats, list(
	BODY_ZONE_HEAD = list("STAPER" = 1, "STAINT" = 1),
	BODY_ZONE_PRECISE_STOMACH = list("STACON" = 1),
	BODY_ZONE_PRECISE_GROIN = list("STAWIL" = 1),
	BODY_ZONE_L_ARM = list("STASTR" = 1, "STACON" = 1),
	BODY_ZONE_R_ARM = list("STASTR" = 1, "STACON" = 1),
	BODY_ZONE_PRECISE_L_HAND = list("STAPER" = 1, "STAWIL" = 1, "STASPD" = 1),
	BODY_ZONE_PRECISE_R_HAND = list("STAPER" = 1, "STAWIL" = 1, "STASPD" = 1),
	BODY_ZONE_L_LEG = list("STACON" = 1),
	BODY_ZONE_R_LEG = list("STACON" = 1),
	BODY_ZONE_PRECISE_L_FOOT = list("STASPD" = 1),
	BODY_ZONE_PRECISE_R_FOOT = list("STASPD" = 1),
	BODY_ZONE_TAUR = list("STACON" = 1, "STASPD" = 1),
))

/// Seconds per tile for a part crawling with this SPD.
/proc/void_soap_crawl_delay(spd)
	return clamp(VOID_SOAP_CRAWL_FACTOR / max(spd, 1), VOID_SOAP_CRAWL_FASTEST, VOID_SOAP_CRAWL_SLOWEST)

/// Segments that carry a real limb bodypart.
GLOBAL_LIST_INIT(void_soap_limb_zones, list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAUR))
/// Which segment of a group stays with the existing mob when it splits: earlier wins.
GLOBAL_LIST_INIT(void_soap_segment_order, list(BODY_ZONE_CHEST, BODY_ZONE_HEAD, BODY_ZONE_PRECISE_NECK, BODY_ZONE_PRECISE_STOMACH, BODY_ZONE_PRECISE_GROIN, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAUR, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT))
/// Which segments join which.
GLOBAL_LIST_INIT(void_soap_joins, list(
	BODY_ZONE_CHEST = list(BODY_ZONE_PRECISE_NECK, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_STOMACH),
	BODY_ZONE_PRECISE_STOMACH = list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_GROIN),
	BODY_ZONE_PRECISE_GROIN = list(BODY_ZONE_PRECISE_STOMACH, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAUR),
	BODY_ZONE_PRECISE_NECK = list(BODY_ZONE_CHEST, BODY_ZONE_HEAD),
	BODY_ZONE_HEAD = list(BODY_ZONE_PRECISE_NECK),
	BODY_ZONE_L_ARM = list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_L_HAND),
	BODY_ZONE_R_ARM = list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_R_HAND),
	BODY_ZONE_PRECISE_L_HAND = list(BODY_ZONE_L_ARM),
	BODY_ZONE_PRECISE_R_HAND = list(BODY_ZONE_R_ARM),
	BODY_ZONE_L_LEG = list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_L_FOOT),
	BODY_ZONE_R_LEG = list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_R_FOOT),
	BODY_ZONE_PRECISE_L_FOOT = list(BODY_ZONE_L_LEG),
	BODY_ZONE_PRECISE_R_FOOT = list(BODY_ZONE_R_LEG),
	BODY_ZONE_TAUR = list(BODY_ZONE_PRECISE_GROIN),
))
/// The torso sections cut from the chest sprite (the chest bodypart itself never leaves the body).
GLOBAL_LIST_INIT(void_soap_torso_sections, list(BODY_ZONE_PRECISE_STOMACH, BODY_ZONE_PRECISE_GROIN))
/// Every active washed_away effect, for the feel relay.
GLOBAL_LIST_EMPTY(void_soap_effects)

/proc/void_soap_zone_name(zone)
	switch(zone)
		if(BODY_ZONE_L_ARM)
			return "left arm"
		if(BODY_ZONE_R_ARM)
			return "right arm"
		if(BODY_ZONE_PRECISE_L_HAND)
			return "left hand"
		if(BODY_ZONE_PRECISE_R_HAND)
			return "right hand"
		if(BODY_ZONE_L_LEG)
			return "left leg"
		if(BODY_ZONE_R_LEG)
			return "right leg"
		if(BODY_ZONE_PRECISE_L_FOOT)
			return "left foot"
		if(BODY_ZONE_PRECISE_R_FOOT)
			return "right foot"
		if(BODY_ZONE_TAUR)
			return "lower body"
		if(BODY_ZONE_PRECISE_L_EYE)
			return "left eye"
		if(BODY_ZONE_PRECISE_R_EYE)
			return "right eye"
		if(BODY_ZONE_PRECISE_EARS)
			return "ears"
		if(BODY_ZONE_PRECISE_NOSE)
			return "nose"
		if(BODY_ZONE_PRECISE_MOUTH)
			return "mouth"
		if(BODY_ZONE_PRECISE_SKULL)
			return "cranium"
		if(BODY_ZONE_PRECISE_NECK)
			return "neck"
		if(BODY_ZONE_HEAD)
			return "head"
		if(BODY_ZONE_CHEST)
			return "torso"
		if(BODY_ZONE_PRECISE_STOMACH)
			return "waist"
		if(BODY_ZONE_PRECISE_GROIN)
			return "groin"
	return zone

/// Turns the selected target zone into a segment or sense key.
/proc/void_soap_zone_key(selected)
	switch(selected)
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT, BODY_ZONE_PRECISE_NECK)
			return selected
		if(BODY_ZONE_PRECISE_L_EYE, BODY_ZONE_PRECISE_R_EYE, BODY_ZONE_PRECISE_EARS, BODY_ZONE_PRECISE_NOSE, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_PRECISE_SKULL)
			return selected
		if(BODY_ZONE_HEAD)
			return BODY_ZONE_HEAD
		if(BODY_ZONE_PRECISE_STOMACH, BODY_ZONE_PRECISE_GROIN)
			return selected
		if(BODY_ZONE_CHEST)
			return BODY_ZONE_CHEST
	return null

/// The limb segment an extremity hangs from, or null.
/proc/void_soap_limb_of(seg)
	switch(seg)
		if(BODY_ZONE_PRECISE_L_HAND)
			return BODY_ZONE_L_ARM
		if(BODY_ZONE_PRECISE_R_HAND)
			return BODY_ZONE_R_ARM
		if(BODY_ZONE_PRECISE_L_FOOT)
			return BODY_ZONE_L_LEG
		if(BODY_ZONE_PRECISE_R_FOOT)
			return BODY_ZONE_R_LEG
	return null

/// The extremity hanging from a limb segment, or null.
/proc/void_soap_extremity_of(seg)
	switch(seg)
		if(BODY_ZONE_L_ARM)
			return BODY_ZONE_PRECISE_L_HAND
		if(BODY_ZONE_R_ARM)
			return BODY_ZONE_PRECISE_R_HAND
		if(BODY_ZONE_L_LEG)
			return BODY_ZONE_PRECISE_L_FOOT
		if(BODY_ZONE_R_LEG)
			return BODY_ZONE_PRECISE_R_FOOT
	return null

/// Every segment this human has right now, and the bodypart behind each limb segment.
/proc/void_soap_segments_of(mob/living/carbon/human/H, list/limbs_out)
	. = list()
	for(var/obj/item/bodypart/BP as anything in H.bodyparts)
		switch(BP.body_zone)
			if(BODY_ZONE_CHEST)
				. += list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_STOMACH, BODY_ZONE_PRECISE_GROIN)
			if(BODY_ZONE_HEAD)
				. += list(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_NECK)
			if(BODY_ZONE_TAUR)
				. += BODY_ZONE_TAUR
			if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
				. += list(BP.body_zone, void_soap_extremity_of(BP.body_zone))
			else
				continue
		if(!isnull(limbs_out) && (BP.body_zone in GLOB.void_soap_limb_zones))
			limbs_out[BP.body_zone] = BP

/// Splits a set of segments into the groups that are still joined to each other.
/proc/void_soap_components(list/segs)
	. = list()
	var/list/left = segs.Copy()
	while(length(left))
		var/list/group = list(left[1])
		left -= group[1]
		var/i = 1
		while(i <= length(group))
			for(var/next in GLOB.void_soap_joins[group[i]])
				if(next in left)
					group += next
					left -= next
			i++
		. += list(group)

/proc/void_soap_first_in_order(list/group)
	. = INFINITY
	for(var/seg in group)
		. = min(., GLOB.void_soap_segment_order.Find(seg))

/// Lowest pixel row (1 = bottom) with anything drawn, or 0.
/proc/void_soap_lowest_row(icon/I)
	for(var/y in 1 to I.Height())
		for(var/x in 1 to I.Width())
			if(I.GetPixel(x, y))
				return y
	return 0

/// Drawn pixel box of an icon: list(min_x, min_y, max_x, max_y), 1-based, or null if it is empty.
/proc/void_soap_icon_bounds(icon/I)
	var/min_x = 0
	var/min_y = 0
	var/max_x = 0
	var/max_y = 0
	for(var/y in 1 to I.Height())
		for(var/x in 1 to I.Width())
			if(!I.GetPixel(x, y))
				continue
			if(!min_x || x < min_x)
				min_x = x
			if(x > max_x)
				max_x = x
			if(!min_y)
				min_y = y
			max_y = y
	return min_x ? list(min_x, min_y, max_x, max_y) : null

/// Drawn pixel box of an image's front-facing frame, cached like void_soap_image_bottom.
/proc/void_soap_image_bounds(image/I)
	var/static/list/cache = list()
	if(!I?.icon)
		return null
	if(istype(I.icon, /icon))
		return void_soap_icon_bounds(icon(I.icon, I.icon_state, SOUTH, 1))
	var/cache_key = "[I.icon]|[I.icon_state]"
	if(!(cache_key in cache))
		cache[cache_key] = void_soap_icon_bounds(icon(I.icon, I.icon_state, SOUTH, 1))
	return cache[cache_key]

/// Lowest drawn pixel row of an image's front-facing frame, cached.
/proc/void_soap_image_bottom(image/I)
	var/static/list/cache = list()
	if(!I?.icon)
		return 0
	if(istype(I.icon, /icon))
		return void_soap_lowest_row(icon(I.icon, I.icon_state, SOUTH, 1))
	var/cache_key = "[I.icon]|[I.icon_state]"
	if(isnull(cache[cache_key]))
		cache[cache_key] = void_soap_lowest_row(icon(I.icon, I.icon_state, SOUTH, 1))
	return cache[cache_key]

/// Lowest pixel row (1 = bottom) of the mob's head sprite. Everything from this row up counts as head.
/proc/void_soap_neck_row(mob/living/carbon/human/H)
	var/static/list/cache = list()
	var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
	if(!head)
		return 24
	// Organic greyscale heads (nearly every species) draw from species_icon, state "head".
	if(!head.should_draw_greyscale || !head.is_organic_limb() || !head.species_icon)
		return 24
	var/cache_key = "[head.species_icon]"
	if(cache[cache_key])
		return cache[cache_key]
	var/row = void_soap_lowest_row(icon(head.species_icon, "head", SOUTH, 1)) || 24
	cache[cache_key] = row
	return row

/// Cuts a limb image at the wrist or ankle, in place. keep = "limb" keeps everything above the hand or foot, "end" only the hand or foot.
/proc/void_soap_cut_limb_image(image/I, keep, end_rows)
	var/static/list/cache = list()
	if(!I?.icon)
		return
	var/cache_key = "[I.icon]|[I.icon_state]|[keep]|[end_rows]"
	var/icon/cut = cache[cache_key]
	if(!cut)
		cut = icon(I.icon, I.icon_state)
		var/bottom = void_soap_lowest_row(icon(I.icon, I.icon_state, SOUTH, 1))
		if(bottom)
			var/ankle = bottom + end_rows - 1
			if(keep == "limb")
				cut.DrawBox(null, 1, 1, cut.Width(), ankle)
			else
				cut.DrawBox(null, 1, ankle + 1, cut.Width(), cut.Height())
		cache[cache_key] = cut
	I.icon = cut
	var/list/states = icon_states(cut)
	I.icon_state = length(states) ? states[1] : null

/// Where the waist and groin sit on a torso sprite (front frame), cached: section -> list(lowest row, highest row,
/// list of row -> list(leftmost, rightmost) drawn pixel). Groin is the bottom ~22% of the torso, waist the ~30% above.
/proc/void_soap_torso_bands(icon_file, icon_state)
	var/static/list/cache = list()
	var/cache_key = "[icon_file]|[icon_state]"
	if(cache_key in cache)
		return cache[cache_key]
	var/icon/front = icon(icon_file, icon_state, SOUTH, 1)
	var/list/box = void_soap_icon_bounds(front)
	var/list/result = null
	if(box)
		var/bottom = box[2]
		var/height = box[4] - box[2] + 1
		var/groin_rows = max(1, round(height * 0.22))
		var/waist_rows = max(1, round(height * 0.3))
		result = list(
			BODY_ZONE_PRECISE_GROIN = list(bottom, bottom + groin_rows - 1),
			BODY_ZONE_PRECISE_STOMACH = list(bottom + groin_rows, bottom + groin_rows + waist_rows - 1),
		)
		var/list/spans = list()
		for(var/y in bottom to bottom + groin_rows + waist_rows - 1)
			var/left = 0
			var/right = 0
			for(var/x in 1 to front.Width())
				if(front.GetPixel(x, y))
					if(!left)
						left = x
					right = x
			spans["[y]"] = left ? list(left, right) : null
		result["spans"] = spans
	cache[cache_key] = result
	return result

/// Keeps only rows low..high of an image, in place.
/proc/void_soap_cut_rows(image/I, low, high)
	var/static/list/cache = list()
	if(!I?.icon)
		return
	var/cache_key = "[I.icon]|[I.icon_state]|[low]|[high]"
	var/icon/cut = cache[cache_key]
	if(!cut)
		cut = icon(I.icon, I.icon_state)
		if(low > 1)
			cut.DrawBox(null, 1, 1, cut.Width(), low - 1)
		if(high < cut.Height())
			cut.DrawBox(null, 1, high + 1, cut.Width(), cut.Height())
		cache[cache_key] = cut
	I.icon = cut
	var/list/states = icon_states(cut)
	I.icon_state = length(states) ? states[1] : null

/// Alpha mask (used with MASK_INVERSE) hiding everything from neck_row up (0 = keep the head) and the torso rows of
/// the given sections, only across the torso's own width so arms beside it stay.
/proc/void_soap_body_mask(neck_row, list/bands, list/sections)
	var/static/list/cache = list()
	var/cache_key = "[neck_row]|[json_encode(bands)]|[jointext(sections, ",")]"
	if(cache[cache_key])
		return cache[cache_key]
	var/icon/mask = icon('icons/effects/alphacolors.dmi', "white")
	mask.Scale(VOID_SOAP_MASK_SIZE, VOID_SOAP_MASK_SIZE)
	mask.DrawBox(null, 1, 1, VOID_SOAP_MASK_SIZE, VOID_SOAP_MASK_SIZE)
	if(neck_row)
		mask.DrawBox(rgb(255, 255, 255), 1, neck_row + VOID_SOAP_MASK_OFFSET, VOID_SOAP_MASK_SIZE, VOID_SOAP_MASK_SIZE)
	if(bands)
		var/list/spans = bands["spans"]
		for(var/section in sections)
			var/list/rows = bands[section]
			if(!rows)
				continue
			for(var/y in rows[1] to rows[2])
				var/list/span = spans["[y]"]
				if(span)
					mask.DrawBox(rgb(255, 255, 255), span[1] + VOID_SOAP_MASK_OFFSET, y + VOID_SOAP_MASK_OFFSET, span[2] + VOID_SOAP_MASK_OFFSET, y + VOID_SOAP_MASK_OFFSET)
	cache[cache_key] = mask
	return mask

/// Turns speech into muffled noises, one per word, keeping the final punctuation.
/proc/void_soap_mumble(message)
	var/static/list/sounds = list("mmph", "mmf", "mmmph", "hmmph", "mph", "mmmf", "nngh", "mmh")
	var/list/words = splittext(trim(message), " ")
	var/count = clamp(length(words), 1, 12)
	var/list/out = list()
	for(var/i in 1 to count)
		out += pick(sounds)
	var/ending = copytext(message, -1)
	if(!(ending in list("!", "?", ".")))
		ending = "!"
	return capitalize(jointext(out, " ")) + ending

/// Passes actions and emotes to wherever the player is: everything the head sees or hears, and whatever happens
/// within a tile of their other empty parts. Called from visible/audible messages with the list of mobs that got them.
/proc/void_soap_relay(atom/source, message, list/hearers, audible = FALSE)
	if(!message || !length(GLOB.void_soap_effects))
		return
	var/turf/T = get_turf(source)
	if(!T)
		return
	for(var/datum/status_effect/washed_away/W as anything in GLOB.void_soap_effects)
		var/mob/living/player = W.get_player()
		if(!player?.client || (player in hearers))
			continue
		var/mob/living/head = W.head_mob()
		if(head && (head in hearers) && W.head_relay_target(audible ? "hear" : "see") == player)
			to_chat(player, "<i>(head)</i> [message]")
			continue
		var/list/felt_by = W.parts_near(T, player)
		if(length(felt_by))
			to_chat(player, "<i>([english_list(felt_by)])</i> [message]")

/// The client of whoever plays this mob: its own, or for a washed-away part, its player's wherever they are in the
/// chain. Scene features use this so a part you aren't in doesn't count as you being disconnected.
/mob/proc/scene_client()
	return client

/mob/living/scene_client()
	if(client)
		return client
	var/datum/status_effect/washed_away/W = void_soap_effect_of(src)
	return W?.get_player()?.client

/// The mob that answers for this one (consent prompts, prefs): itself, or for a washed-away part, the part the player is in.
/mob/proc/scene_player()
	return src

/mob/living/scene_player()
	var/datum/status_effect/washed_away/W = void_soap_effect_of(src)
	return W ? W.get_player() : src

/// Why this mob can't change shape right now because of the soap, or null.
/// TRUE if these segments are just a neck, which never makes a piece of its own.
/proc/void_soap_lone_neck(list/segs)
	return length(segs) == 1 && (BODY_ZONE_PRECISE_NECK in segs)

/// The washed_away effect a part mob (body or piece) belongs to, if any.
/proc/void_soap_effect_of(mob/living/M)
	if(istype(M, /mob/living/simple_animal/void_soap_piece))
		var/mob/living/simple_animal/void_soap_piece/P = M
		return P.get_effect()
	return M?.has_status_effect(/datum/status_effect/washed_away)

/// Darkness past a few tiles (severity = tiles seen) for a part without eyes. Drawn to the client's own view size,
/// so the clear circle stays round on a wide screen.
/atom/movable/screen/fullscreen/void_soap_sight
	icon = null
	icon_state = null
	screen_loc = "1,1"
	layer = BLIND_LAYER

/atom/movable/screen/fullscreen/void_soap_sight/update_for_view(client_view)
	var/list/size = getviewsize(client_view)
	icon = void_soap_sight_icon(size[1], size[2], severity)
	icon_state = null

/// A black screen of width x height tiles with a clear circle of radius tiles in the middle and a soft edge.
/proc/void_soap_sight_icon(width, height, radius)
	var/static/list/cache = list()
	var/cache_key = "[width]x[height]r[radius]"
	if(cache[cache_key])
		return cache[cache_key]
	var/pixel_w = width * world.icon_size
	var/pixel_h = height * world.icon_size
	var/icon/dark = icon('icons/effects/alphacolors.dmi', "white")
	dark.Scale(pixel_w, pixel_h)
	dark.DrawBox(rgb(0, 0, 0), 1, 1, pixel_w, pixel_h)
	var/center_x = pixel_w / 2
	var/center_y = pixel_h / 2
	var/inner = (radius + 0.5) * world.icon_size
	var/outer = inner + world.icon_size / 2
	for(var/y in 1 to pixel_h)
		var/dy = abs(y - 0.5 - center_y)
		if(dy < outer)
			var/half = sqrt(outer * outer - dy * dy)
			dark.DrawBox(rgb(0, 0, 0, 140), max(1, round(center_x - half)), y, min(pixel_w, round(center_x + half)), y)
		if(dy < inner)
			var/half = sqrt(inner * inner - dy * dy)
			dark.DrawBox(null, max(1, round(center_x - half)), y, min(pixel_w, round(center_x + half)), y)
	cache[cache_key] = dark
	return dark

// ---------------------------------------------------------------------------
// The bar
// ---------------------------------------------------------------------------

/obj/item/void_soap
	name = "Void Soap"
	desc = "An inky black bar of soap. A gentle pulling draw comes from its strange magical core. You feel like you could lose yourself in it."
	icon = 'icons/roguetown/items/soaps.dmi'
	icon_state = "soap_ink"
	throwforce = 0
	force = 0
	w_class = WEIGHT_CLASS_TINY
	/// Weakrefs to every mob this bar has washed parts of.
	var/list/datum/weakref/washed_mobs = list()
	/// Weakrefs to the minds that have agreed to this bar. Asked once; OOC Escape takes it back.
	var/list/datum/weakref/consented = list()

/obj/item/void_soap/examine(mob/user)
	. = ..()
	var/list/names = list()
	for(var/datum/weakref/ref as anything in washed_mobs)
		var/mob/living/M = ref.resolve()
		if(M)
			names += "[M.real_name]"
	if(length(names))
		. += span_notice("It is bound to the pieces of [english_list(names)].")

/obj/item/void_soap/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Use it on someone while targeting a body part, which you will \"wash away\" into the void.")
	. += span_info("Use it again on a spot to bring it back.")
	. += span_info("Squeeze it in your hand to drop a part back onto the floor.")
	. += span_info("Loose body parts fit back together when pressed against adjoining pieces on help intent, aiming at where it's supposed to go. If you're split, you can reconnect your own parts by pressing against your connecting parts.")
	. += span_info("Split players can swap between their parts, each with their own abilities related to that part's use.")

/obj/item/void_soap/Destroy()
	restore_all("the bar was destroyed")
	return ..()

/// Gives everything back to everyone this bar has washed.
/obj/item/void_soap/proc/restore_all(reason)
	for(var/datum/weakref/ref as anything in washed_mobs.Copy())
		var/mob/living/M = ref.resolve()
		var/datum/status_effect/washed_away/W = M?.has_status_effect(/datum/status_effect/washed_away)
		if(W && W.belongs_to(src))
			if(reason)
				log_admin("[key_name(M)] was restored from void soap: [reason].")
			W.restore_everything()
	washed_mobs.Cut()
	// Anything left behind (owner gone) drops out rather than being deleted with the bar.
	var/turf/T = get_turf(src)
	for(var/atom/movable/AM in contents)
		if(T)
			AM.forceMove(T)

/obj/item/void_soap/proc/forget_mob(mob/living/M)
	washed_mobs -= WEAKREF(M)

/obj/item/void_soap/attack(mob/living/M, mob/living/user)
	var/is_piece = istype(M, /mob/living/simple_animal/void_soap_piece)
	if(!ishuman(M) && !is_piece)
		to_chat(user, span_warning("[src] won't lather on [M]."))
		return
	var/datum/status_effect/washed_away/W = void_soap_effect_of(M)
	if(is_piece && !W)
		return
	if(W && W.get_bar() != src)
		to_chat(user, span_warning("[W.owner.real_name] is already bound to another bar of soap."))
		return
	var/mob/living/carbon/human/H = W ? W.owner : M
	var/key = void_soap_zone_key(user.zone_selected)
	if(!key)
		to_chat(user, span_warning("There's nothing there for [src] to wash away."))
		return
	key = taur_key(H, W, key)
	var/mob/living/simple_animal/void_soap_piece/P = M
	if(restores_here(W, M, key))
		try_restore(W, M, user, key)
		return
	// On a loose part, aiming anywhere that isn't on it (and isn't something to give back to it) washes the whole part away.
	// (Eyes, ears, nose, mouth and cranium are on whatever carries the head.)
	if(is_piece && W.holder_of((key in GLOB.void_soap_sense_zones) ? BODY_ZONE_HEAD : key) != P)
		try_wash(H, P, user, P.main_segment(), TRUE)
		return
	try_wash(H, M, user, key)

/// TRUE if using the bar on M aimed at key gives that part back. On a loose part, only something that would attach
/// to that part comes back (aiming at the head on the legs must not put the head on the body).
/obj/item/void_soap/proc/restores_here(datum/status_effect/washed_away/W, mob/living/M, key)
	if(!W || !(key in W.zones))
		return FALSE
	if(!istype(M, /mob/living/simple_animal/void_soap_piece))
		return TRUE
	return W.restore_target(key, M) == M

/// Legs and feet are one lower body on a taur.
/obj/item/void_soap/proc/taur_key(mob/living/carbon/human/H, datum/status_effect/washed_away/W, key)
	if(!(key in list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)))
		return key
	var/list/segs = W ? W.all_segments : void_soap_segments_of(H)
	return (BODY_ZONE_TAUR in segs) ? BODY_ZONE_TAUR : key

/// Using the bar in hand squeezes out one part it holds, or all of them, loose onto the floor. Senses stay in the bar.
/obj/item/void_soap/attack_self(mob/living/user)
	if(!length(dumpable_effects()))
		to_chat(user, span_warning("[src] holds no parts."))
		return
	var/list/options = list("Everything, in pieces" = null, "Everything, put back together" = null)
	for(var/datum/status_effect/washed_away/W as anything in dumpable_effects())
		for(var/seg in W.zones - GLOB.void_soap_sense_zones)
			options["[W.owner.real_name]'s [void_soap_zone_name(seg)]"] = list(W, seg)
	var/pick = tgui_input_list(user, "What do you squeeze out?", "Void Soap", options)
	if(!pick || QDELETED(src) || !user.is_holding(src))
		return
	user.visible_message(span_warning("[user] turns [src] over and starts squeezing the soap..."), span_warning("I turn [src] over and start squeezing the soap..."), vision_distance = 3)
	if(!do_after(user, 2 SECONDS, target = src))
		return
	var/turf/T = get_turf(user)
	var/list/chosen = options[pick]
	if(chosen)
		var/datum/status_effect/washed_away/W = chosen[1]
		if(QDELETED(W) || !(W in dumpable_effects()) || !(chosen[2] in W.zones))
			return
		log_admin("[key_name(user)] squeezed [key_name(W.owner)]'s [chosen[2]] out of void soap.")
		W.dump_all(T, list(chosen[2]))
		user.visible_message(span_warning("[capitalize(pick)] slips out of [src] onto the floor!"), vision_distance = 5)
		return
	var/together = (pick == "Everything, put back together")
	for(var/datum/status_effect/washed_away/W as anything in dumpable_effects())
		log_admin("[key_name(user)] dumped every part of [key_name(W.owner)] out of void soap[together ? ", put back together" : ""].")
		W.dump_all(T)
		if(together && !QDELETED(W))
			W.assemble_at(T)
	if(together)
		user.visible_message(span_warning("Everything slides out of [src] and settles back together!"), vision_distance = 5)
	else
		user.visible_message(span_warning("Pieces spill out of [src] and scatter across the floor!"), vision_distance = 5)

/// The washed effects of this bar that have parts (not just senses) inside it.
/obj/item/void_soap/proc/dumpable_effects()
	. = list()
	for(var/datum/weakref/ref as anything in washed_mobs)
		var/mob/living/M = ref.resolve()
		var/datum/status_effect/washed_away/W = M?.has_status_effect(/datum/status_effect/washed_away)
		if(W && W.belongs_to(src) && length(W.zones - GLOB.void_soap_sense_zones))
			. += W

/// Asks the washed player once per bar. Returns TRUE if they have agreed (now or before).
/obj/item/void_soap/proc/get_consent(mob/living/consenter, mob/living/user, what)
	var/datum/mind/M = consenter.mind
	if(M && (WEAKREF(M) in consented))
		return TRUE
	to_chat(consenter, span_notice("<b>Void Soap:</b> Consenting agrees to further actions from this Void Soap without asking again, and can be used to split your character harmlessly into multiple body parts with significantly reduced stats. Your pieces will be absorbed into the soap until they are squeezed out. OOC Escape will fully restore you, and take your consent back."))
	if(tgui_alert(consenter, "[user == consenter ? "You are about to wash away" : "[user] is about to wash away"] your [what] with Void Soap. This harmlessly splits you into parts with reduced stats, and allows more washing without asking. OOC Escape restores you and takes your consent back.", "Void Soap", list("No", "Yes")) != "Yes")
		if(user != consenter)
			to_chat(user, span_warning("[consenter] doesn't want that."))
		return FALSE
	M = consenter.mind
	if(M)
		consented |= WEAKREF(M)
	return TRUE

/obj/item/void_soap/proc/forget_consent(datum/mind/M)
	if(M)
		consented -= WEAKREF(M)

/// Returns a reason the key can't be washed off the target mob, or null if it can.
/obj/item/void_soap/proc/wash_blocker(mob/living/carbon/human/H, mob/living/target, key)
	var/datum/status_effect/washed_away/W = H.has_status_effect(/datum/status_effect/washed_away)
	if(W && W.get_bar() != src)
		return "[H.real_name] is already bound to another bar of soap."
	if(W && (key in W.zones))
		return "That's already washed away."
	if(H.IsPetrified())
		return "[src] refuses the stone offering."
	if(H.stored_mob)
		return "[src] won't lather onto a changed shape."
	if(key in GLOB.void_soap_sense_zones)
		var/head_here = W ? (W.holder_of(BODY_ZONE_HEAD) == target) : (target == H && H.get_bodypart(BODY_ZONE_HEAD))
		return head_here ? null : "There's no head here for [src] to work on."
	if(W)
		if(W.holder_of(key) != target)
			return "There's no [void_soap_zone_name(key)] here."
	else if(target != H || !(key in void_soap_segments_of(H)))
		return "[H.real_name] has no [void_soap_zone_name(key)] to wash away."
	// Limbs that delete themselves when they come off can't be washed loose.
	var/list/at_risk = list()
	if(key == BODY_ZONE_CHEST)
		at_risk = GLOB.void_soap_limb_zones
	else if(key in GLOB.void_soap_torso_sections)
		at_risk = list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAUR) // the legs come off with them
	else if(key in GLOB.void_soap_limb_zones)
		at_risk = list(key)
	for(var/obj/item/bodypart/BP as anything in H.bodyparts)
		if(!(BP.body_zone in at_risk))
			continue
		if(BP.is_pseudopart || (isooze(H) && !BP.is_prosthetic_limb()))
			return "[H.real_name]'s [BP.name] would just dissolve. [src] won't touch it."
	return null

/obj/item/void_soap/proc/try_wash(mob/living/carbon/human/H, mob/living/target, mob/living/user, key, whole_piece = FALSE)
	var/blocker = wash_blocker(H, target, key)
	if(blocker)
		to_chat(user, span_warning(blocker))
		return
	var/mob/living/simple_animal/void_soap_piece/piece = target
	var/part_name = whole_piece ? piece.part_name() : void_soap_zone_name(key)
	var/datum/status_effect/washed_away/W = H.has_status_effect(/datum/status_effect/washed_away)
	var/mob/living/consenter = W ? W.get_player() : H
	if(!get_consent(consenter, user, part_name))
		return
	// The mind is asked about every time, with what it means spelled out.
	if(key == BODY_ZONE_PRECISE_SKULL && tgui_alert(consenter, "[user == consenter ? "You are about to wash out your own brain." : "[user] wants to wash out your brain."] Your INT drops to 1 until it is scrubbed back in, the soap is destroyed, or you use OOC Escape. Allow it?", "Void Soap: Your Mind", list("No", "Yes")) != "Yes")
		if(user != consenter)
			to_chat(user, span_warning("[consenter] doesn't want that."))
		return
	if(!user.Adjacent(target) || user.get_active_held_item() != src)
		return
	user.visible_message(span_warning("[user] works the [src] into an inky lather over [target]'s [part_name]..."), span_warning("I work the [src] into a black lather over [target]'s [part_name]..."), vision_distance = 1)
	var/list/lather = void_soap_lather(user, target)
	if(!do_after(user, 5 SECONDS, target = target))
		QDEL_LIST(lather)
		return
	blocker = wash_blocker(H, target, key)
	if(blocker)
		to_chat(user, span_warning(blocker))
		return
	W = H.has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		W = H.apply_status_effect(/datum/status_effect/washed_away, src)
	if(!W || QDELETED(W))
		return
	washed_mobs |= WEAKREF(H)
	user.visible_message(span_warning("[H.real_name]'s [part_name] washes away into the [src]!"), span_warning("[H.real_name]'s [part_name] washes away into the [src]."), vision_distance = 1)
	log_admin("[key_name(user)] washed away [key_name(H)]'s [part_name] with void soap.")
	if(whole_piece)
		if(!QDELETED(piece) && (piece in W.pieces))
			W.wash_piece(piece)
		return
	W.wash(key)
	if(key == BODY_ZONE_PRECISE_SKULL)
		to_chat(W.get_player(), span_userdanger("My head drains, and every thought I had with it. Just a soft, empty hum where my mind used to be..."))

/// Inky black bubbles on what's being washed or restored, for the 5 seconds of lather. Returns what was made, to take
/// away if the lather is stopped.
/proc/void_soap_lather(mob/living/user, atom/target)
	. = list()
	var/turf/spot = get_turf(target)
	if(spot)
		. += new /obj/effect/temp_visual/void_soap_lather(spot)

/obj/effect/temp_visual/void_soap_lather
	name = "inky lather"
	icon = 'icons/effects/miracle-healing.dmi'
	icon_state = "bubbles"
	duration = 5 SECONDS
	plane = GAME_PLANE_UPPER
	layer = ABOVE_ALL_MOB_LAYER
	color = "#1a1420"
	alpha = 235
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/// Gives back one part. target is the body or piece it was aimed at.
/obj/item/void_soap/proc/try_restore(datum/status_effect/washed_away/W, atom/target, mob/living/user, key)
	var/part_name = void_soap_zone_name(key)
	user.visible_message(span_notice("[user] squeezes the [src] out over [target]..."), span_notice("I squeeze the [src] out over [target]..."), vision_distance = 1)
	var/list/lather = void_soap_lather(user, target)
	if(!do_after(user, 5 SECONDS, target = target))
		QDEL_LIST(lather)
		return
	if(QDELETED(W) || W.get_bar() != src || !(key in W.zones))
		return
	if(key == BODY_ZONE_PRECISE_NECK && !W.restore_target(key, target))
		to_chat(user, span_warning("There's nothing for the neck to go on."))
		return
	log_admin("[key_name(user)] restored [key_name(W.owner)]'s [part_name] with void soap.")
	user.visible_message(span_notice("[W.owner.real_name]'s [part_name] flows back out of [src]."), vision_distance = 1)
	W.restore(key, target)

// ---------------------------------------------------------------------------
// The washed person
// ---------------------------------------------------------------------------

/datum/status_effect/washed_away
	id = "washed_away"
	duration = -1
	tick_interval = -1
	needs_processing = FALSE
	alert_type = null
	examine_text = "SUBJECTPRONOUN is missing pieces."
	/// The bar that holds this mob's parts.
	var/datum/weakref/bar_ref
	/// Segment and sense keys currently in the bar.
	var/list/zones = list()
	/// Every segment this body had when first washed.
	var/list/all_segments = list()
	/// Limb segment key -> its real bodypart, wherever it is (body, piece or bar).
	var/list/limbs = list()
	/// Loose pieces.
	var/list/pieces = list()
	/// Set while records_ok() rebuilds the lists, so the rebuild can't loop into itself.
	var/repairing = FALSE
	/// How many times records_ok() had to rebuild (the chaos test treats any as a failure).
	var/repairs = 0
	/// One button per part the player isn't in, on the player's screen (see update_part_buttons).
	var/list/part_buttons = list()
	/// Clothes pictures the body handed to its loose parts: overlay layer = list(list(segment wearing it, pictures), ...).
	var/list/worn_looks = list()
	/// A redraw of the pieces is due after clothes moved between body and parts.
	var/worn_dirty = FALSE
	/// Hand blockers on the body, by arm key, while the arm is on and the hand isn't.
	var/list/stumps = list()
	/// The mob whose speech is being muffled, if any.
	var/mob/living/mumbling
	/// Set while many changes happen at once, so nothing ends the effect midway.
	var/busy = FALSE
	/// While the body is in the bar: an invisible eye on the bar's turf, so the player can see out.
	var/atom/movable/void_soap_eye/soap_eye
	var/datum/movement_detector/eye_tracker
	/// Set while something is fed to the loose head, so the headless body may swallow it.
	var/feeding_head = FALSE
	/// Set while the soap itself takes a limb off the body (anything else taking one off is a real loss).
	var/moving_limbs = FALSE
	/// A loose limb briefly lent its owner while the wound rules for a hit on its piece run.
	var/obj/item/bodypart/proxy_limb
	/// Limb segment -> how fast its wounds bleed while it is off the body (see update_loose_bleeding).
	var/list/loose_bleed = list()
	/// How fast the body bled from its own wounds, last counted (see get_bleed_rate), to split the drips.
	var/body_bleed = 0
	/// Display-only copies of the body's equipment slots and worn items, shown while the player is in another part.
	var/list/hud_mirror = list()
	/// The body's own fatigue and energy meters, borrowed onto the player's screen while they're in a part.
	var/datum/weakref/hud_mirror_client
	/// Limb zone -> next time regrowth magic may mention it, so the message doesn't repeat every tick.
	var/list/regrow_notices = list()
	/// The body's stats when it was first washed: stat var -> value. Parts get shares of these.
	var/list/base_stats = list()
	/// Weakref to a part (body or piece) -> list(stat var -> the value the soap last set).
	var/list/stats_set = list()
	/// Weakref to a part -> list(stat var -> changes other things made to it meanwhile; kept on top of the share).
	var/list/stats_drift = list()

/datum/status_effect/washed_away/on_creation(mob/living/new_owner, obj/item/void_soap/bar)
	bar_ref = WEAKREF(bar)
	return ..()

/datum/status_effect/washed_away/on_apply()
	if(!ishuman(owner) || !bar_ref?.resolve())
		return FALSE
	all_segments = void_soap_segments_of(owner, limbs)
	for(var/stat_var in GLOB.void_soap_stat_vars)
		base_stats[stat_var] = owner.vars[stat_var]
	ADD_TRAIT(owner, TRAIT_WASHED_WRIGGLE, VOID_SOAP_TRAIT)
	RegisterSignal(owner, COMSIG_LIVING_DEATH, PROC_REF(on_owner_death))
	RegisterSignal(owner, COMSIG_HUMAN_LIFE, PROC_REF(on_owner_life))
	RegisterSignals(owner, list(COMSIG_MOB_EQUIPPED_ITEM, COMSIG_MOB_UNEQUIPPED_ITEM), PROC_REF(on_owner_equipment))
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_owner_moved))
	GLOB.void_soap_effects += src
	return ..()

/datum/status_effect/washed_away/on_remove()
	restore_everything(ending = TRUE)
	GLOB.void_soap_effects -= src
	UnregisterSignal(owner, list(COMSIG_LIVING_DEATH, COMSIG_HUMAN_LIFE, COMSIG_MOB_EQUIPPED_ITEM, COMSIG_MOB_UNEQUIPPED_ITEM, COMSIG_MOVABLE_MOVED))
	REMOVE_TRAIT(owner, TRAIT_WASHED_WRIGGLE, VOID_SOAP_TRAIT)
	REMOVE_TRAIT(owner, TRAIT_NOSLEEP, VOID_SOAP_TRAIT)
	clear_hud_mirror()
	QDEL_LIST(part_buttons)
	owner.remove_movespeed_modifier(MOVESPEED_ID_VOID_SOAP_WRIGGLE)
	set_mumbling(null)
	update_soap_eye()
	var/obj/item/void_soap/bar = get_bar()
	bar?.forget_mob(owner)
	return ..()

/// The body died: wherever the player is, they die with it. Loose parts stay where they are, lifeless.
/datum/status_effect/washed_away/proc/on_owner_death(datum/source, gibbed)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(body_died))

/datum/status_effect/washed_away/proc/body_died()
	if(QDELETED(owner) || owner.stat != DEAD)
		return
	var/mob/living/player = get_player()
	if(player in pieces)
		move_player(player, owner)

/// The body only runs the player's werewolf curse while the player is in it. Hiding in a loose part doesn't dodge the
/// moon: the body keeps running it, and the change pulls every part back (see void_soap_tear_free).
/datum/status_effect/washed_away/proc/on_owner_life(datum/source)
	SIGNAL_HANDLER
	sync_pools()
	process_loose_wounds()
	if(owner.mind)
		return
	var/datum/mind/player_mind = get_player()?.mind
	var/datum/antagonist/werewolf/curse = player_mind?.has_antag_datum(/datum/antagonist/werewolf)
	if(curse)
		INVOKE_ASYNC(curse, TYPE_PROC_REF(/datum/antagonist, on_life), owner)

/datum/status_effect/washed_away/proc/get_bar()
	return bar_ref?.resolve()

/// Like get_bar() == bar, but still true while the bar is being deleted (resolve() returns null then).
/datum/status_effect/washed_away/proc/belongs_to(obj/item/void_soap/bar)
	return bar_ref && bar_ref == bar.weak_reference

// --- Where things are ---

/datum/status_effect/washed_away/proc/body_in_soap()
	return BODY_ZONE_CHEST in zones

/datum/status_effect/washed_away/proc/piece_with(seg)
	if(!records_ok())
		return null
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces)
		if(seg in P.segments)
			return P
	return null

/// TRUE if the soap's own lists are whole. If something unforeseen broke them, they are rebuilt from the parts
/// themselves; if even that fails, the soap lets go and puts the player back together. Either way only this one
/// player is affected, and the error is logged for admins.
/datum/status_effect/washed_away/proc/records_ok()
	if(islist(pieces) && islist(zones) && islist(all_segments))
		var/clean = TRUE
		for(var/P in pieces)
			if(!istype(P, /mob/living/simple_animal/void_soap_piece) || !islist(P:segments))
				clean = FALSE
				break
		if(clean)
			return TRUE
	if(repairing)
		return FALSE
	repairing = TRUE
	repairs++
	log_runtime("Void Soap records broke for [key_name(owner)]: pieces=[pieces] zones=[zones] all_segments=[all_segments]. Rebuilding.")
	message_admins("Void Soap had to rebuild its records for [ADMIN_LOOKUPFLW(owner)] (see the runtime log).")
	var/list/found = list()
	for(var/mob/living/simple_animal/void_soap_piece/P in GLOB.mob_living_list)
		if(!QDELETED(P) && P.get_effect() == src && islist(P.segments))
			found += P
	pieces = found
	if(!islist(zones))
		zones = list()
	if(!islist(all_segments) && !QDELETED(owner))
		all_segments = void_soap_segments_of(owner, limbs)
	var/fixed = islist(all_segments) && !QDELETED(owner)
	repairing = FALSE
	if(!fixed)
		message_admins("Void Soap could not repair [ADMIN_LOOKUPFLW(owner)] and is letting go of them.")
		qdel(src)
		return FALSE
	addtimer(CALLBACK(src, PROC_REF(sync)), 1) // not from in here: this can be deep inside anything that asked
	return TRUE

/// Segments on the body itself.
/datum/status_effect/washed_away/proc/body_segments()
	if(body_in_soap())
		return list()
	. = all_segments - zones
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces)
		. -= P.segments

/datum/status_effect/washed_away/proc/on_body(seg)
	return (seg in all_segments) && !(seg in zones) && !body_in_soap() && !piece_with(seg)

/// The body or piece carrying this segment, or null (in the bar, or never had it).
/datum/status_effect/washed_away/proc/holder_of(seg)
	if(!(seg in all_segments) || (seg in zones))
		return null
	return piece_with(seg) || (body_in_soap() ? null : owner)

/datum/status_effect/washed_away/proc/segments_of(mob/living/part)
	if(part == owner)
		return body_segments()
	if(istype(part, /mob/living/simple_animal/void_soap_piece))
		var/mob/living/simple_animal/void_soap_piece/P = part
		return P.segments
	return list()

/// The mob the washed player is currently playing: the body or one of its pieces.
/datum/status_effect/washed_away/proc/get_player()
	if(!records_ok())
		return owner
	for(var/mob/living/P as anything in pieces)
		if(P.mind || P.key)
			return P
	return owner

/datum/status_effect/washed_away/proc/part_label(mob/living/part)
	if(part == owner)
		return body_in_soap() ? "body, in the soap" : "body"
	if(!istype(part, /mob/living/simple_animal/void_soap_piece))
		return "[part]"
	var/mob/living/simple_animal/void_soap_piece/P = part
	return P.part_name()

/// Labels of this player's empty parts within feeling range of a turf.
/datum/status_effect/washed_away/proc/parts_near(turf/T, mob/living/player)
	. = list()
	for(var/mob/living/part as anything in list(owner) + pieces)
		if(part == player || QDELETED(part))
			continue
		var/turf/PT = get_turf(part)
		if(PT && PT.z == T.z && get_dist(PT, T) <= VOID_SOAP_FEEL_RANGE)
			. += part_label(part)

// --- Moving the player ---

/datum/status_effect/washed_away/proc/move_player(mob/living/from, mob/living/destination)
	if(!from || !destination || from == destination || QDELETED(destination))
		return
	if(from.mind)
		from.mind.transfer_to(destination, TRUE)
	else if(from.key)
		destination.key = from.key
	if(destination == owner)
		owner.reset_perspective()
	update_anchor()

/// Lets the player pick another of their parts to move into.
/// Moves the player into one of their other parts (the part buttons).
/datum/status_effect/washed_away/proc/shift_to(mob/living/destination)
	var/mob/living/current = get_player()
	if(!current || QDELETED(destination) || destination == current || QDELETED(owner))
		return
	if(owner.stat == DEAD)
		to_chat(current, span_warning("My body is dead. My other parts won't answer."))
		return
	if(destination != owner && !(destination in pieces))
		return
	var/label = part_label(destination)
	move_player(current, destination)
	to_chat(destination, span_notice("I shift my focus onto my [label]."))

// --- Changes ---

/// Washes a segment or sense into the bar.
/datum/status_effect/washed_away/proc/wash(key)
	if(key in GLOB.void_soap_sense_zones)
		zones[key] = TRUE
		sync()
		return
	var/mob/living/holder = holder_of(key)
	if(!holder)
		return
	var/player_was_in_body = (get_player() == owner)
	zones[key] = TRUE
	busy = TRUE
	if(holder == owner)
		var/turf/T = get_turf(owner)
		var/list/rest = all_segments - zones
		for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces)
			rest -= P.segments
		for(var/list/group as anything in void_soap_components(rest))
			if(!(BODY_ZONE_CHEST in group))
				make_piece(group, T)
		if(key == BODY_ZONE_CHEST && player_was_in_body)
			var/mob/living/head_piece = piece_with(BODY_ZONE_HEAD)
			if(head_piece)
				move_player(owner, head_piece)
	else
		var/mob/living/simple_animal/void_soap_piece/P = holder
		P.segments -= key
		split_piece(P)
	busy = FALSE
	sync()

/// Washes a whole loose part into the bar at once.
/datum/status_effect/washed_away/proc/wash_piece(mob/living/simple_animal/void_soap_piece/P)
	busy = TRUE
	for(var/seg in P.segments)
		zones[seg] = TRUE
	P.segments = list()
	split_piece(P)
	busy = FALSE
	sync()

/// Fits together every part lying on or next to T (where squeezed-out parts land) that can join, until nothing more fits.
/datum/status_effect/washed_away/proc/assemble_at(turf/T)
	for(var/round in 1 to 30)
		if(QDELETED(src) || QDELETED(owner)) // the last join makes them whole and ends the effect
			return
		var/list/parts = list()
		if(!body_in_soap() && isturf(owner.loc) && get_dist(owner, T) <= 1)
			parts += owner
		for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces)
			if(isturf(P.loc) && get_dist(P, T) <= 1)
				parts += P
		var/mob/living/from
		var/mob/living/into
		for(var/mob/living/a as anything in parts)
			for(var/mob/living/b as anything in parts)
				if(a != b && can_join(a, b))
					from = a
					into = b
					break
			if(from)
				break
		if(!from || !join(from, into))
			return

/// After a piece lost a segment: the main group stays on the piece, the rest fall off as new pieces.
/datum/status_effect/washed_away/proc/split_piece(mob/living/simple_animal/void_soap_piece/P)
	var/list/groups = void_soap_components(P.segments)
	if(!length(groups))
		remove_piece(P)
		return
	var/list/keep = groups[1]
	for(var/list/group as anything in groups)
		if(void_soap_first_in_order(group) < void_soap_first_in_order(keep))
			keep = group
	for(var/list/group as anything in groups)
		if(group != keep)
			make_piece(group, get_turf(P))
	P.segments = keep
	if(void_soap_lone_neck(keep))
		// A neck on its own is nothing to be: it goes into the bar, and whoever was in it slips back into the body.
		zones[BODY_ZONE_PRECISE_NECK] = TRUE
		remove_piece(P)

/// Gives back one segment or sense. at = the body or piece the bar was used on, or a mob to drop it beside.
/datum/status_effect/washed_away/proc/restore(key, atom/at)
	if(!(key in zones))
		return
	zones -= key
	if(key in GLOB.void_soap_sense_zones)
		sync()
		return
	busy = TRUE
	var/turf/T = get_turf(at) || get_turf(owner)
	if(key == BODY_ZONE_CHEST)
		// The body comes back out where the bar was used, then nearby pieces snap on.
		owner.forceMove(T)
		owner.reset_perspective()
		snap_back()
	else
		var/mob/living/joined_to = restore_target(key, at)
		if(joined_to && joined_to != owner)
			var/mob/living/simple_animal/void_soap_piece/P = joined_to
			P.segments += key
		else if(!joined_to)
			make_piece(list(key), T)
	busy = FALSE
	sync()

/// What a restored segment attaches to: the part the bar was used on, else the body. Null if neither joins it.
/datum/status_effect/washed_away/proc/restore_target(key, atom/at)
	if(isliving(at) && ((at == owner && !owner.IsPetrified()) || (at in pieces)))
		for(var/next in GLOB.void_soap_joins[key])
			if(next in segments_of(at))
				return at
	if(owner.IsPetrified())
		return null // a part restored next to stone comes out loose
	for(var/next in GLOB.void_soap_joins[key])
		if(on_body(next))
			return owner
	return null

/// Everything in the bar except senses comes out at T, every part on its own; nothing attaches to anything (the player
/// has to put themselves back together). The torso brings the body out. A lone neck has nothing to draw, so it goes
/// onto the body, else the loose head, else stays in the bar.
/datum/status_effect/washed_away/proc/dump_all(turf/T, list/only)
	var/list/out = zones - GLOB.void_soap_sense_zones
	if(only)
		out &= only
	if(!length(out) || !T)
		return FALSE
	busy = TRUE
	zones -= out
	if(BODY_ZONE_CHEST in out)
		owner.forceMove(T)
	for(var/seg in out - list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_NECK))
		make_piece(list(seg), T)
	// Left unclaimed, the neck is simply on the body.
	if((BODY_ZONE_PRECISE_NECK in out) && !on_body(BODY_ZONE_CHEST))
		var/mob/living/simple_animal/void_soap_piece/head_piece = piece_with(BODY_ZONE_HEAD)
		if(head_piece)
			head_piece.segments += BODY_ZONE_PRECISE_NECK
		else
			zones[BODY_ZONE_PRECISE_NECK] = TRUE
	busy = FALSE
	sync()
	return TRUE

/// TRUE if any segment of a joins any segment of b.
/datum/status_effect/washed_away/proc/can_join(mob/living/a, mob/living/b)
	if(a == b || ((a == owner || b == owner) && (body_in_soap() || owner.IsPetrified())))
		return FALSE // nothing sticks to a body in the soap, or to stone
	if(isbelly(a.loc) || isbelly(b.loc))
		return FALSE // a swallowed part has to get out first
	var/list/other = segments_of(b)
	for(var/seg in segments_of(a))
		for(var/next in GLOB.void_soap_joins[seg])
			if(next in other)
				return TRUE
	return FALSE

/// Joins two parts. The body always absorbs a piece; between pieces, into absorbs from.
/datum/status_effect/washed_away/proc/join(mob/living/from, mob/living/into)
	if(!can_join(from, into))
		return FALSE
	if(from == owner)
		var/swap = from
		from = into
		into = swap
	var/mob/living/simple_animal/void_soap_piece/P = from
	var/player_moves = (P.mind || P.key)
	if(void_soap_carrier_item(P))
		qdel(P.loc)
	if(into != owner)
		var/mob/living/simple_animal/void_soap_piece/target = into
		target.segments |= P.segments
	pieces -= P
	P.effect_ref = null
	P.segments = list()
	if(player_moves)
		move_player(P, into)
	void_soap_hand_over_bellies(P, into)
	qdel(P)
	if(!busy)
		sync()
	return TRUE

/// Torso is back: every piece close enough that joins the body (directly or through another) snaps on.
/datum/status_effect/washed_away/proc/snap_back()
	var/turf/body_turf = get_turf(owner)
	var/changed = TRUE
	while(changed)
		changed = FALSE
		for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces)
			var/turf/piece_turf = get_turf(P)
			if(!body_turf || !piece_turf || piece_turf.z != body_turf.z || get_dist(piece_turf, body_turf) > VOID_SOAP_SNAP_RANGE)
				continue
			if(join(P, owner))
				changed = TRUE
				break

/datum/status_effect/washed_away/proc/make_piece(list/segs, turf/T)
	if(void_soap_lone_neck(segs))
		zones[BODY_ZONE_PRECISE_NECK] = TRUE // nothing to draw or play: it stays in the bar
		return null
	var/list/spots = list(T)
	for(var/dir in GLOB.cardinals)
		var/turf/spot = get_step(T, dir)
		if(spot && !spot.is_blocked_turf(TRUE))
			spots += spot
	var/mob/living/simple_animal/void_soap_piece/P = new(pick(spots))
	pieces += P
	P.setup(src, segs.Copy())
	return P

/// A piece with nothing left in it goes away; a player inside it goes back to the body.
/datum/status_effect/washed_away/proc/remove_piece(mob/living/simple_animal/void_soap_piece/P)
	pieces -= P
	P.effect_ref = null
	if(void_soap_carrier_item(P))
		qdel(P.loc)
	if((P.mind || P.key) && !QDELETED(owner))
		move_player(P, owner)
		to_chat(owner, span_warning("That part of me is gone, and I slip back into my body."))
	body_into_bar_from(P)
	void_soap_hand_over_bellies(P, owner)
	P.segments = list()
	qdel(P)

/// A piece going away with the body in its stomach: the body can't go into its own stomach, so it goes into the
/// soap, whole, as if every part still on it were washed (sync moves it there).
/datum/status_effect/washed_away/proc/body_into_bar_from(mob/living/P)
	if(QDELETED(owner) || !get_bar() || !void_soap_inside(owner, P))
		return
	for(var/seg in body_segments())
		zones[seg] = TRUE

/// A piece is being deleted by something else (digested, admin-deleted...). Its segments go safely into the bar.
/datum/status_effect/washed_away/proc/piece_lost(mob/living/simple_animal/void_soap_piece/P)
	pieces -= P
	P.effect_ref = null
	for(var/seg in P.segments)
		zones[seg] = TRUE
	if((P.mind || P.key) && !QDELETED(owner))
		move_player(P, owner)
	body_into_bar_from(P)
	void_soap_hand_over_bellies(P, owner)
	P.segments = list()
	sync()

/// The limb segment a real bodypart belongs to, or null.
/datum/status_effect/washed_away/proc/limb_key_of(obj/item/bodypart/BP)
	for(var/limb_key in limbs)
		if(limbs[limb_key] == BP)
			return limb_key
	return null

/// A hit on a piece wounds its real bodypart, as a hit on the body would. The head is still on the body, so it is
/// wounded directly. A loose limb is lent its owner for the wound rules, then its new wounds are put away like the
/// wounds of any limb off the body (they come back when it is reattached) and their bleeding keeps draining the person.
/// A loose limb is never cut off: there's nothing to cut it from.
/datum/status_effect/washed_away/proc/wound_part(obj/item/bodypart/BP, bclass, dam, mob/living/user, obj/item/weapon, mob/living/piece)
	if(QDELETED(owner) || QDELETED(BP) || proxy_limb)
		return null
	// A piece wears nothing. Any non-zero armor value stops the wound code from using the body's worn armor.
	var/no_armor = 0.001
	var/list/body_msgs = owner.next_attack_msg
	var/msgs_before = length(body_msgs)
	if(BP.owner == owner)
		. = BP.bodypart_attacked_by(bclass, dam, user, BP.body_zone, crit_message = TRUE, armor = no_armor, weapon = weapon)
	else if(!BP.owner)
		var/key = limb_key_of(BP)
		// Wounds stored on a loose limb aren't on anything; the wound code can't grow them, so they sit this hit out.
		var/list/stored_wounds = BP.wounds
		BP.wounds = null
		BP.owner = owner
		proxy_limb = BP
		. = BP.bodypart_attacked_by(bclass, dam, user, BP.body_zone, crit_message = TRUE, armor = no_armor, weapon = weapon)
		var/list/new_wounds = BP.wounds ? BP.wounds.Copy() : list()
		for(var/datum/wound/wound as anything in new_wounds)
			var/rate = wound.bleed_rate
			wound.remove_from_bodypart()
			if(wound.qdel_on_droplimb)
				qdel(wound)
				new_wounds -= wound
			else
				wound.bleed_rate = rate // a loose wound bleeds on (see update_loose_bleeding)
		BP.wounds = (stored_wounds || list()) + new_wounds
		if(!length(BP.wounds))
			BP.wounds = null
		proxy_limb = null
		BP.owner = null
		if(key)
			update_loose_bleeding()
		owner.updatehealth()
	// Crit messages the wound code left on the body belong to the piece's attack message
	if(piece && length(body_msgs) > msgs_before)
		piece.next_attack_msg += body_msgs.Copy(msgs_before + 1)
		body_msgs.Cut(msgs_before + 1)

/// A limb on the body was really cut off (combat, surgery...). The soap lets go of it, and of the hand or foot
/// that hangs from it, wherever that is.
/datum/status_effect/washed_away/proc/limb_cut_off(obj/item/bodypart/BP)
	if(QDELETED(owner))
		return
	var/key = limb_key_of(BP)
	if(!key)
		return
	var/list/gone = list(key)
	var/extremity = void_soap_extremity_of(key)
	if(extremity)
		gone += extremity
	limbs -= key
	loose_bleed -= key
	all_segments -= gone
	zones -= gone
	busy = TRUE
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces.Copy())
		if(!length(P.segments & gone))
			continue
		P.segments -= gone
		if(length(P.segments))
			split_piece(P)
		else
			remove_piece(P)
	busy = FALSE
	sync()

/// TRUE if the soap has this limb off the body (in the bar or a piece): it still exists, so nothing regrows it.
/datum/status_effect/washed_away/proc/holds_limb(limb_zone)
	for(var/limb_key in limbs)
		var/obj/item/bodypart/BP = limbs[limb_key]
		if(!QDELETED(BP) && BP.body_zone == limb_zone && BP.owner != owner)
			return TRUE
	return FALSE

/// Every limb the soap has off the body.
/datum/status_effect/washed_away/proc/loose_limbs()
	. = list()
	for(var/limb_key in limbs)
		var/obj/item/bodypart/BP = limbs[limb_key]
		if(!QDELETED(BP) && BP.owner != owner)
			. += BP

/// A piece can't grow or lose its hand slot after its HUD exists: swap in a fresh mob.
/datum/status_effect/washed_away/proc/replace_piece(mob/living/simple_animal/void_soap_piece/P)
	var/turf/T = get_turf(P)
	if(void_soap_carrier_item(P))
		qdel(P.loc)
	var/mob/living/simple_animal/void_soap_piece/fresh = new(T)
	pieces += fresh
	// Hand the real limbs straight over, so none is left lying on the floor.
	for(var/obj/item/bodypart/BP in P.contents)
		BP.forceMove(fresh)
	fresh.setup(src, P.segments.Copy())
	pieces -= P
	P.effect_ref = null
	P.segments = list()
	if(P.mind || P.key)
		move_player(P, fresh)
	void_soap_hand_over_bellies(P, fresh)
	qdel(P)
	return fresh

/// Gives back everything. ending = TRUE when called from on_remove (the effect is already going away).
/datum/status_effect/washed_away/proc/restore_everything(ending = FALSE)
	if(QDELETED(owner))
		for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces.Copy())
			pieces -= P
			P.effect_ref = null
			P.ghostize(FALSE)
			qdel(P)
		return
	var/mob/living/player = get_player()
	if(body_in_soap())
		owner.forceMove(get_turf(player) || get_turf(get_bar()) || get_turf(owner))
		owner.reset_perspective()
	zones.Cut()
	busy = TRUE
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces.Copy())
		if(P.mind || P.key)
			move_player(P, owner)
		void_soap_hand_over_bellies(P, owner)
		pieces -= P
		P.effect_ref = null
		P.segments = list()
		if(void_soap_carrier_item(P))
			qdel(P.loc)
		qdel(P)
	busy = FALSE
	sync(ending = TRUE)
	if(!ending)
		qdel(src)

/datum/status_effect/washed_away/proc/check_end()
	if(busy)
		return
	if(!length(zones) && !length(pieces))
		qdel(src)

// --- Making the world match the state ---

/// Puts every real bodypart, the body itself, hand blockers, senses and sprites where the state says.
/datum/status_effect/washed_away/proc/sync(ending = FALSE)
	var/mob/living/carbon/human/H = owner
	if(QDELETED(H))
		return
	if(!records_ok())
		return
	var/obj/item/void_soap/bar = get_bar()
	// The body itself
	if(body_in_soap() && bar && H.loc != bar)
		// Washing your own torso: the bar can't hold a body that is holding (or carrying) the bar.
		for(var/atom/A = bar.loc; A && !isturf(A); A = A.loc)
			if(A == H)
				bar.forceMove(get_turf(H))
				break
		H.forceMove(bar)
	update_soap_eye()
	place_limbs()
	sync_hands_and_feet()
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces.Copy())
		P.rebuild()
	place_limbs() // a rebuilt piece may be a new mob
	share_vore_prefs()
	refresh_senses()
	update_visibility()
	H.update_body()
	H.regenerate_icons()
	redraw_worn()
	sync_pools()
	H.update_mobility()
	update_anchor()
	if(!ending)
		check_end()

/// Every part carries the player's vore preferences, so the parts they aren't in can be eaten (or not) as they would
/// be: an empty head by the body, the empty body by the head, and so on.
/datum/status_effect/washed_away/proc/share_vore_prefs()
	var/mob/living/source = get_player()
	if(QDELETED(source))
		return
	for(var/mob/living/part as anything in list(owner) + pieces)
		if(part != source && !QDELETED(part))
			VORE_PREF_TRANSFER(part, source)

/// Real limbs follow their limb segment: attached to the body, inside a piece, or in the bar.
/datum/status_effect/washed_away/proc/place_limbs()
	var/mob/living/carbon/human/H = owner
	var/obj/item/void_soap/bar = get_bar()
	for(var/limb_key in limbs.Copy())
		var/obj/item/bodypart/BP = limbs[limb_key]
		if(QDELETED(BP))
			limbs -= limb_key
			loose_bleed -= limb_key
			continue
		var/atom/holder = holder_of(limb_key)
		if(holder == H)
			if(BP.owner != H)
				if(H.get_bodypart(BP.body_zone))
					// Something else grew there in the meantime: hand the old one back loose.
					BP.forceMove(H.drop_location())
					limbs -= limb_key
					loose_bleed -= limb_key
					continue
				BP.bleeding = 0 // its wounds bring their own bleeding back as they're put on again
				BP.attach_limb(H, TRUE)
			loose_bleed -= limb_key
		else
			if(BP.owner == H)
				// Taking a limb off clears its wounds' bleeding; a washed limb keeps bleeding into you while it's away.
				var/list/rates = list()
				for(var/datum/wound/wound as anything in BP.wounds)
					rates[wound] = wound.bleed_rate
				moving_limbs = TRUE
				BP.drop_limb(TRUE)
				moving_limbs = FALSE
				for(var/datum/wound/wound as anything in BP.wounds)
					if(!QDELETED(wound) && rates[wound])
						wound.bleed_rate = rates[wound]
				update_loose_bleeding()
			var/atom/destination = holder || bar || H.drop_location()
			if(BP.loc != destination)
				BP.forceMove(destination)

/// Hand blockers while an arm is on but its hand isn't; gloves and shoes fall off missing hands and feet.
/datum/status_effect/washed_away/proc/sync_hands_and_feet()
	var/mob/living/carbon/human/H = owner
	for(var/arm in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
		var/want_stump = on_body(arm) && !on_body(void_soap_extremity_of(arm))
		var/obj/item/void_soap_stump/stump = stumps[arm]
		if(want_stump && QDELETED(stump))
			var/obj/item/bodypart/BP = H.get_bodypart(arm)
			if(!BP?.held_index)
				continue
			var/obj/item/held = H.get_item_for_held_index(BP.held_index)
			if(held)
				H.dropItemToGround(held, force = TRUE)
			stump = new(H)
			stumps[arm] = stump
			H.put_in_hand(stump, BP.held_index, forced = TRUE)
		else if(!want_stump && stump)
			stumps -= arm
			if(!QDELETED(stump))
				qdel(stump)
	if(body_in_soap())
		return
	// Worn things stay on whatever part wears them (hats, gloves, bracers, boots, a belt on the groin, pants on a groin
	// with its legs) and are drawn there. Only what would hang off nothing or be torn between parts comes off.
	if(H.mouth && H.void_soap_mouth_gone())
		H.dropItemToGround(H.mouth, force = TRUE)
	for(var/slot in void_soap_missing_slots())
		var/obj/item/worn = H.get_item_by_slot(slot)
		if(worn && !(worn.item_flags & ABSTRACT) && !HAS_TRAIT(worn, TRAIT_NODROP))
			H.dropItemToGround(worn, force = TRUE)
	if(H.wear_pants && !pants_fit() && !HAS_TRAIT(H.wear_pants, TRAIT_NODROP))
		H.dropItemToGround(H.wear_pants, force = TRUE)
	// The soap knocks you out of whatever was worn over a waist or groin that isn't there.
	var/covered = void_soap_missing_cover()
	if(covered)
		for(var/obj/item/I as anything in H.get_equipped_items(include_pockets = FALSE))
			if((I.item_flags & ABSTRACT) || HAS_TRAIT(I, TRAIT_NODROP) || (I in list(H.belt, H.wear_pants, H.wear_shirt, H.wear_armor)))
				continue
			if((I.body_parts_covered | I.body_parts_covered_dynamic) & covered)
				H.dropItemToGround(I, force = TRUE)
		if((covered & GROIN) && H.underwear)
			var/obj/item/undies/undies = H.underwear
			var/obj/item/bodypart/chest = H.get_bodypart(BODY_ZONE_CHEST)
			chest?.remove_bodypart_feature(undies.undies_feature)
			undies.forceMove(get_turf(H))
			SEND_SIGNAL(undies, COMSIG_ITEM_UNDERWEAR_REMOVE, H)
			H.underwear = null

/// Worn slots with nothing to sit on: the neck and back without the head, the neck without the neck.
/datum/status_effect/washed_away/proc/void_soap_missing_slots()
	. = list()
	if(body_in_soap())
		return
	if(!on_body(BODY_ZONE_HEAD))
		. |= list(SLOT_NECK, SLOT_BACK_L, SLOT_BACK_R)
	if(!on_body(BODY_ZONE_PRECISE_NECK))
		. |= SLOT_NECK

/// Pants fit while the groin and its legs (or taur half) are all on the same part.
/datum/status_effect/washed_away/proc/pants_fit()
	if(body_in_soap())
		return TRUE
	var/holder = holder_of(BODY_ZONE_PRECISE_GROIN)
	if(!holder)
		return FALSE
	for(var/seg in list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAUR))
		if((seg in all_segments) && holder_of(seg) != holder)
			return FALSE
	return TRUE

/// Body coverage flags for the torso sections that aren't on the body (VITALS = waist, GROIN = groin), or NONE.
/datum/status_effect/washed_away/proc/void_soap_missing_cover()
	. = NONE
	if(body_in_soap())
		return
	if((BODY_ZONE_PRECISE_STOMACH in all_segments) && !on_body(BODY_ZONE_PRECISE_STOMACH))
		. |= VITALS
	if((BODY_ZONE_PRECISE_GROIN in all_segments) && !on_body(BODY_ZONE_PRECISE_GROIN))
		. |= GROIN

/// The segment a selected target zone means on this person (legs and feet are one lower body on a taur).
/datum/status_effect/washed_away/proc/target_key(selected)
	var/key = void_soap_zone_key(selected)
	if((key in list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)) && (BODY_ZONE_TAUR in all_segments))
		return BODY_ZONE_TAUR
	return key

/// Joining needs the loose part targeted, else a click picks it up. A piece with no hand has no target doll and
/// nothing to pick up with: it is the part being reattached, so it always counts as aimed.
/datum/status_effect/washed_away/proc/aimed_at_loose_part(mob/living/reaching, mob/living/target)
	var/mob/living/simple_animal/void_soap_piece/reaching_piece = reaching
	if(istype(reaching_piece) && !reaching_piece.dextrous)
		return TRUE
	var/list/loose = list()
	if(reaching != owner)
		loose += segments_of(reaching)
	if(target != owner)
		loose += segments_of(target)
	return target_key(reaching.zone_selected) in loose

/// The body or piece that has the head, or null if it is in the bar.
/datum/status_effect/washed_away/proc/head_mob()
	return on_body(BODY_ZONE_HEAD) ? owner : piece_with(BODY_ZONE_HEAD)

/// The player, if they are somewhere other than the head and the head still has that sense ("hear" or "see").
/datum/status_effect/washed_away/proc/head_relay_target(sense)
	var/mob/living/head = head_mob()
	var/mob/living/player = get_player()
	if(!head || !player || head == player)
		return null
	if(sense == "hear" && (HAS_TRAIT(head, TRAIT_DEAF) || !head.can_hear()))
		return null
	if(sense == "see" && HAS_TRAIT(head, TRAIT_BLIND))
		return null
	return player

/// The head heard speech while the player is elsewhere: pass it on, unless the player heard it themselves.
/datum/status_effect/washed_away/proc/head_heard(atom/movable/speaker, datum/language/message_language, raw_message, list/spans, message_mode)
	var/mob/living/player = head_relay_target("hear")
	if(!player?.client)
		return
	// Composed for the whole person, who knows their languages (a piece on its own doesn't).
	var/heard = owner.compose_message(speaker, message_language, raw_message, null, spans, message_mode)
	// Wait a tick, so we can tell whether the player's own part heard it too.
	addtimer(CALLBACK(src, PROC_REF(relay_heard), heard, raw_message), 1)

/datum/status_effect/washed_away/proc/relay_heard(heard, raw_message)
	var/mob/living/player = head_relay_target("hear")
	if(!player?.client || player.last_heard_raw_message == raw_message)
		return
	to_chat(player, "<i>(head)</i> [heard]")

/// Keeps an eye on the bar's turf while the body is inside the bar (a view from inside a held bar shows nothing).
/datum/status_effect/washed_away/proc/update_soap_eye()
	var/obj/item/void_soap/bar = get_bar()
	var/want = body_in_soap() && bar && !QDELETED(owner) && owner.loc == bar
	if(want && !soap_eye)
		soap_eye = new(get_turf(bar))
		eye_tracker = new(bar, CALLBACK(src, PROC_REF(follow_bar)))
	else if(!want && soap_eye)
		QDEL_NULL(eye_tracker)
		QDEL_NULL(soap_eye)
	if(!QDELETED(owner))
		owner.reset_perspective()

/datum/status_effect/washed_away/proc/follow_bar(atom/movable/tracked, atom/movable/mover, atom/oldloc, direction)
	var/turf/T = get_turf(tracked)
	if(soap_eye && T)
		soap_eye.forceMove(T)

/// Senses follow the head: on the body, on a loose head piece, or (head gone) an out-of-body view.
/datum/status_effect/washed_away/proc/refresh_senses()
	var/mob/living/carbon/human/H = owner
	var/head_on_body = on_body(BODY_ZONE_HEAD)
	var/mob/living/head_mob = head_mob()
	for(var/mob/living/M as anything in list(H) + pieces)
		var/is_head = (M == head_mob)
		set_trait(M, TRAIT_DEAF, is_head && (BODY_ZONE_PRECISE_EARS in zones))
		set_trait(M, TRAIT_NO_SMELL, is_head && (BODY_ZONE_PRECISE_NOSE in zones))
		var/left_eye = is_head && (BODY_ZONE_PRECISE_L_EYE in zones)
		var/right_eye = is_head && (BODY_ZONE_PRECISE_R_EYE in zones)
		set_trait(M, TRAIT_CYCLOPS_LEFT, left_eye)
		set_trait(M, TRAIT_CYCLOPS_RIGHT, right_eye)
		if(left_eye && right_eye)
			M.become_blind(VOID_SOAP_SENSE_TRAIT)
		else
			M.cure_blind(VOID_SOAP_SENSE_TRAIT)
		M.update_fov_angles()
	// The body without its head is mute.
	set_trait(H, TRAIT_MUTE, !head_on_body)
	set_mumbling((BODY_ZONE_PRECISE_MOUTH in zones) ? head_mob : null)
	update_stats()
	update_sight()

/// Parts without the head have no eyes: they only make out what's within a few tiles, as many as their PER.
/datum/status_effect/washed_away/proc/update_sight()
	var/mob/living/head_mob = head_mob()
	for(var/mob/living/M as anything in list(owner) + pieces)
		if(QDELETED(M))
			continue
		if(M == head_mob)
			M.clear_fullscreen(VOID_SOAP_FULLSCREEN, FALSE)
		else
			M.overlay_fullscreen(VOID_SOAP_FULLSCREEN, /atom/movable/screen/fullscreen/void_soap_sight, clamp(M.STAPER, 1, 7))

/// What a part's stat should be: its share of the body's stats, rounded up, plus flat bonuses on a loose piece.
/// Never below 1 or above the body's own value. A washed cranium makes INT 1 everywhere.
/datum/status_effect/washed_away/proc/part_stat(mob/living/M, stat_var)
	var/base = base_stats[stat_var] || 10
	if(stat_var == "STAINT" && (BODY_ZONE_PRECISE_SKULL in zones))
		return 1
	var/list/segs = (M == owner) ? body_segments() : segments_of(M)
	var/share = 0
	var/flat = 0
	for(var/seg in segs)
		var/list/shares = GLOB.void_soap_stat_shares[seg]
		share += shares?[stat_var]
		if(M != owner)
			var/list/flats = GLOB.void_soap_stat_flats[seg]
			flat += flats?[stat_var]
	var/value = round(base * share / 100, 0.001) // so 10 * 30% is 3, not 3.0000001
	value = -round(-value) + flat // round up
	return clamp(value, 1, max(base, 1))

/// Gives every part its stats. Changes other things made to a part meanwhile stay on top.
/datum/status_effect/washed_away/proc/update_stats()
	for(var/datum/weakref/ref as anything in stats_set.Copy())
		if(QDELETED(ref.resolve()))
			stats_set -= ref
			stats_drift -= ref
	for(var/mob/living/M as anything in list(owner) + pieces)
		if(QDELETED(M))
			continue
		var/datum/weakref/ref = WEAKREF(M)
		var/list/last = stats_set[ref]
		if(!last)
			last = list()
			stats_set[ref] = last
		var/list/drift = stats_drift[ref]
		if(!drift)
			drift = list()
			stats_drift[ref] = drift
		var/changed = FALSE
		for(var/stat_var in GLOB.void_soap_stat_vars)
			if(!isnull(last[stat_var]))
				drift[stat_var] += M.vars[stat_var] - last[stat_var]
			var/target = part_stat(M, stat_var)
			if(!(stat_var == "STAINT" && (BODY_ZONE_PRECISE_SKULL in zones)))
				target = clamp(target + drift[stat_var], 1, 20)
			if(M.vars[stat_var] != target)
				M.vars[stat_var] = target
				changed = TRUE
			last[stat_var] = target
		if(changed)
			M.update_fov_angles()
			M.update_move_intent_slowdown()
	// A body with no arms or legs can still wriggle along, terribly slowly.
	var/mob/living/carbon/human/H = owner
	if(!H.get_num_arms() && !H.get_num_legs())
		H.add_movespeed_modifier(MOVESPEED_ID_VOID_SOAP_WRIGGLE, TRUE, 100, override = TRUE, multiplicative_slowdown = void_soap_crawl_delay(H.STASPD))
	else
		H.remove_movespeed_modifier(MOVESPEED_ID_VOID_SOAP_WRIGGLE)

/datum/status_effect/washed_away/proc/set_trait(mob/living/M, trait, enabled)
	if(enabled)
		ADD_TRAIT(M, trait, VOID_SOAP_SENSE_TRAIT)
	else
		REMOVE_TRAIT(M, trait, VOID_SOAP_SENSE_TRAIT)

/datum/status_effect/washed_away/proc/set_mumbling(mob/living/M)
	if(M == mumbling)
		return
	if(mumbling && !QDELETED(mumbling))
		UnregisterSignal(mumbling, COMSIG_MOB_SAY)
	mumbling = M
	if(M)
		RegisterSignal(M, COMSIG_MOB_SAY, PROC_REF(mumble_speech))

/datum/status_effect/washed_away/proc/mumble_speech(mob/living/source, list/speech_args)
	SIGNAL_HANDLER
	speech_args[SPEECH_MESSAGE] = void_soap_mumble(speech_args[SPEECH_MESSAGE])

/// Hides a head that isn't on the body (and whatever is worn on it), and the torso rows of a waist or groin that isn't.
/datum/status_effect/washed_away/proc/update_visibility()
	var/mob/living/carbon/human/H = owner
	var/list/sections = list()
	for(var/section in GLOB.void_soap_torso_sections)
		if((section in all_segments) && !on_body(section))
			sections += section
	var/head_gone = !on_body(BODY_ZONE_HEAD)
	if(body_in_soap() || (!head_gone && !length(sections)))
		H.remove_filter(VOID_SOAP_FILTER)
		return
	var/list/bands = length(sections) ? torso_bands() : null
	var/icon/mask = void_soap_body_mask(head_gone ? void_soap_neck_row(H) : 0, bands, sections)
	H.add_filter(VOID_SOAP_FILTER, 1, alpha_mask_filter(icon = mask, flags = MASK_INVERSE))

/// The main image of the body's torso sprite, or null.
/datum/status_effect/washed_away/proc/torso_image()
	var/mob/living/carbon/human/H = owner
	var/obj/item/bodypart/chest/chest = H.get_bodypart(BODY_ZONE_CHEST)
	if(!chest)
		return null
	chest.void_soap_force_draw = TRUE
	var/list/images = chest.get_limb_icon(FALSE)
	chest.void_soap_force_draw = FALSE
	for(var/image/I as anything in images)
		if(I?.icon)
			return I
	return null

/// The genitals and pubic hair, drawn whole, for a loose groin (the body stops drawing them; see below).
/datum/status_effect/washed_away/proc/groin_overlays()
	. = list()
	var/mob/living/carbon/human/H = owner
	var/obj/item/bodypart/chest/chest = H.get_bodypart(BODY_ZONE_CHEST)
	if(!chest)
		return
	chest.void_soap_force_draw = TRUE
	for(var/obj/item/organ/organ as anything in H.visible_organs)
		if(organ.zone != BODY_ZONE_PRECISE_GROIN)
			continue
		var/list/appearances = organ.get_bodypart_overlay(chest)
		if(appearances)
			. += appearances
	for(var/datum/bodypart_feature/pubes/pubes in chest.bodypart_features)
		var/list/appearances = pubes.get_bodypart_overlay(chest)
		if(appearances)
			. += appearances
	chest.void_soap_force_draw = FALSE

/// TRUE if this torso section (waist or groin) isn't on the body right now.
/mob/living/proc/void_soap_section_missing(section)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	return W && (section in W.all_segments) && !W.on_body(section)

// Genitals and pubic hair belong to the groin: the body doesn't draw them while the groin isn't on it (they're drawn
// on the loose groin instead). Hiding them outright works from every side, where a mask would only fit the front.
/obj/item/organ/get_bodypart_overlay(obj/item/bodypart/bodypart)
	if(zone == BODY_ZONE_PRECISE_GROIN && bodypart && !bodypart.void_soap_force_draw && owner?.void_soap_section_missing(BODY_ZONE_PRECISE_GROIN))
		return null
	return ..()

/datum/bodypart_feature/pubes/get_bodypart_overlay(obj/item/bodypart/bodypart)
	if(bodypart && !bodypart.void_soap_force_draw && bodypart.owner?.void_soap_section_missing(BODY_ZONE_PRECISE_GROIN))
		return null
	return ..()

// No underwear on a groin that isn't there.
/obj/item/undies/attack(mob/M, mob/user, def_zone)
	var/mob/living/L = M
	if(istype(L) && L.void_soap_section_missing(BODY_ZONE_PRECISE_GROIN))
		to_chat(user, span_warning("There's nothing there for [src] to go on."))
		return
	return ..()

/// Where the waist and groin are on this body's torso sprite (see void_soap_torso_bands).
/datum/status_effect/washed_away/proc/torso_bands()
	var/image/I = torso_image()
	return I ? void_soap_torso_bands(I.icon, I.icon_state) : null

/// While there are pieces, the body gets the shift button and no sleeping indicator.
/datum/status_effect/washed_away/proc/update_anchor()
	if(QDELETED(owner))
		return
	// The body doesn't doze off while the player is busy in another part.
	if(get_player() != owner)
		if(!HAS_TRAIT_FROM(owner, TRAIT_NOSLEEP, VOID_SOAP_TRAIT))
			ADD_TRAIT(owner, TRAIT_NOSLEEP, VOID_SOAP_TRAIT)
			owner.mob_timers["slo"] = null
			owner.SetSleeping(0)
	else
		REMOVE_TRAIT(owner, TRAIT_NOSLEEP, VOID_SOAP_TRAIT)
	update_hud_mirror()
	if(length(pieces))
		ADD_TRAIT(owner, TRAIT_NOSSDINDICATOR, VOID_SOAP_TRAIT)
	else
		REMOVE_TRAIT(owner, TRAIT_NOSSDINDICATOR, VOID_SOAP_TRAIT)
	// Many parts can change in one go (put back together), so the buttons are remade once, a moment later.
	addtimer(CALLBACK(src, PROC_REF(update_part_buttons)), 1, TIMER_UNIQUE | TIMER_OVERRIDE)

/// Gives the player a button for each of their other parts, showing that part, to shift into it.
/datum/status_effect/washed_away/proc/update_part_buttons()
	QDEL_LIST(part_buttons)
	var/mob/living/player = get_player()
	if(QDELETED(player) || QDELETED(owner))
		return
	for(var/mob/living/part as anything in list(owner) + pieces)
		if(part == player || QDELETED(part) || (part == owner && body_in_soap()))
			continue
		var/datum/action/void_soap_part/button = new(part, src)
		button.Grant(player)
		part_buttons += button
/datum/status_effect/washed_away/proc/on_owner_equipment(datum/source)
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(update_hud_mirror)), 1, TIMER_UNIQUE | TIMER_OVERRIDE)

/datum/status_effect/washed_away/proc/clear_hud_mirror()
	var/client/C = hud_mirror_client?.resolve()
	if(C)
		C.screen -= hud_mirror
	QDEL_LIST(hud_mirror)
	hud_mirror_client = null

/// While the player is in another part, their screen keeps showing the body's equipment slots and what is worn in
/// them, as it would in the body. Display only: nothing there can be clicked.
/datum/status_effect/washed_away/proc/update_hud_mirror()
	clear_hud_mirror()
	var/mob/living/player = get_player()
	var/client/C = player?.client
	var/datum/hud/human/body_hud = owner?.hud_used
	if(!C || player == owner || !istype(body_hud))
		return
	for(var/atom/movable/screen/inventory/box in body_hud.static_inventory + body_hud.toggleable_inventory)
		if(istype(box, /atom/movable/screen/inventory/hand) || !box.screen_loc)
			continue
		var/obj/item/worn = owner.get_item_by_slot(box.slot_id)
		if(worn)
			hud_mirror += new /atom/movable/screen/void_soap_mirror(null, worn, box.screen_loc, ABOVE_HUD_PLANE, ABOVE_HUD_LAYER)
	C.screen += hud_mirror
	hud_mirror_client = WEAKREF(C)
	sync_pools()

/atom/movable/screen/void_soap_mirror
	name = ""
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/void_soap_mirror/Initialize(mapload, atom/source, where, new_plane, new_layer)
	. = ..()
	if(source)
		appearance = source.appearance
	screen_loc = where
	plane = new_plane
	layer = new_layer
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	transform = matrix()
	pixel_x = 0
	pixel_y = 0

// Logging back into a part (or into the body) refreshes what the screen shows.
/mob/living/simple_animal/void_soap_piece/Login()
	. = ..()
	var/datum/status_effect/washed_away/W = get_effect()
	W?.update_anchor()

/// Invisible stand-in for the camera while the body is inside the bar.
/atom/movable/void_soap_eye
	name = ""
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	density = FALSE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

// The body inside the bar looks out from the bar's spot (with the dream tint from having no head on).
/mob/living/carbon/human/reset_perspective(atom/A)
	if(!A || A == loc)
		var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
		if(W?.soap_eye && loc == W.get_bar())
			return ..(W.soap_eye)
	return ..()

// Whatever has the head hears for the whole person.
/mob/living/Hear(message, atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, message_mode, original_message)
	. = ..()
	if(radio_freq || !length(GLOB.void_soap_effects))
		return
	var/datum/status_effect/washed_away/W = void_soap_effect_of(src)
	if(W && W.head_mob() == src)
		W.head_heard(speaker, message_language, raw_message, spans, message_mode)

// Speech from any part comes out of the head, wherever the head is. Emotes stay where they are.
/mob/living/say(message, bubble_type, list/spans = list(), sanitize = TRUE, datum/language/language = null, ignore_spam = FALSE, forced = null, message_mode = null, npc_speech = FALSE)
	if(!forced && message && copytext(trim_left(message), 1, 2) != "*")
		var/datum/status_effect/washed_away/W = void_soap_effect_of(src)
		var/mob/living/head = W?.head_mob()
		if(head && head != src)
			return head.say(message, bubble_type, spans, sanitize, language, ignore_spam, forced, message_mode, npc_speech)
	return ..()

/// TRUE if the soap has taken this person's mouth or nose (or the whole head) off their body. While the loose head is
/// being fed, the body counts as having the head.
/mob/living/proc/void_soap_lacks(part)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		return FALSE
	if(!W.feeding_head && !W.on_body(BODY_ZONE_HEAD))
		return TRUE
	return (part in W.zones)

// A washed-away nose smells nothing.
/mob/living/can_smell()
	if(HAS_TRAIT(src, TRAIT_NO_SMELL))
		return FALSE
	return ..()

// Washed parts are out of reach for scene actions; loose ones are reached through their piece.
/datum/sex_action/check_location_accessible(mob/living/carbon/human/user, mob/living/carbon/human/target, location = BODY_ZONE_CHEST, grabs = FALSE, skipundies = TRUE)
	var/soap_reach = void_soap_erp_location(user, target, location, src)
	if(!isnull(soap_reach))
		return soap_reach
	return ..()

// A washed part that would be digested dissolves into the soap instead.
/datum/digest_mode/digest/process_mob(obj/belly/B, mob/living/L)
	if(L.digestable && !L.absorbed && L.void_soap_digest(B))
		return list("to_update" = TRUE)
	return ..()

/obj/belly/handle_digestion_death(mob/living/M, instant = FALSE)
	if(M?.void_soap_digest(src, TRUE))
		return
	return ..()

// Can't do something without the part for it: eating and drinking need a mouth, snorting a nose.
/obj/item/reagent_containers/canconsume(mob/eater, mob/user, silent = FALSE)
	var/needed = istype(src, /obj/item/reagent_containers/powder) ? BODY_ZONE_PRECISE_NOSE : BODY_ZONE_PRECISE_MOUTH
	var/mob/living/L = eater
	if(istype(L) && L.void_soap_lacks(needed))
		if(!silent && user)
			to_chat(user, span_warning("There's no [void_soap_zone_name(needed)] there to take that."))
		return FALSE
	return ..()

/obj/item/magic/infernal/ash/attack(mob/living/target, mob/living/user)
	if(istype(user.used_intent, /datum/intent/food) && user.void_soap_lacks(BODY_ZONE_PRECISE_NOSE))
		to_chat(user, span_warning("I have no nose to sniff [src] with."))
		return
	return ..()

/obj/item/magic/fae/fairydust/attack(mob/living/target, mob/living/user)
	if(istype(user.used_intent, /datum/intent/food) && user.void_soap_lacks(BODY_ZONE_PRECISE_NOSE))
		to_chat(user, span_warning("I have no nose to sniff [src] with."))
		return
	return ..()

/mob/living/carbon/human/has_mouth()
	if(void_soap_lacks(BODY_ZONE_PRECISE_MOUTH))
		return FALSE
	return ..()

// Nothing goes in a mouth that isn't there (pipes, gags, things held in the teeth).
/mob/living/carbon/human/can_equip(obj/item/I, slot, disable_warning = FALSE, bypass_equip_delay_self = FALSE)
	if(slot == SLOT_MOUTH && void_soap_mouth_gone())
		if(!disable_warning)
			to_chat(src, span_warning("There's no mouth to put [I] in."))
		return FALSE
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W && (slot in W.void_soap_missing_slots()))
		if(!disable_warning)
			to_chat(src, span_warning("There's nothing there for [I] to go on."))
		return FALSE
	if(W && slot == SLOT_PANTS && !W.pants_fit())
		if(!disable_warning)
			to_chat(src, span_warning("There's nothing there for [I] to go on."))
		return FALSE
	var/covered = W?.void_soap_missing_cover()
	if(covered && !(slot in list(SLOT_PANTS, SLOT_BELT, SLOT_SHIRT, SLOT_ARMOR)) && ((I.body_parts_covered | I.body_parts_covered_dynamic) & covered))
		if(!disable_warning)
			to_chat(src, span_warning("There's nothing there for [I] to go on."))
		return FALSE
	if(W && !W.reaches_slot(usr, slot))
		if(!disable_warning)
			to_chat(usr, span_warning("That part is too far away to put [I] on."))
		return FALSE
	if(!W || !length(W.slot_wearers(slot)))
		return ..()
	// Worn by a loose part: the species rules count that part's limbs too (gloves need a hand, boots a foot). The delay
	// is waited out separately, so the count is back to normal before anything can sleep.
	void_soap_count_loose = TRUE
	var/fits = dna.species.can_equip(I, slot, disable_warning, src, TRUE)
	void_soap_count_loose = FALSE
	if(!fits)
		return FALSE
	return dna.species.equip_delay_self_check(I, src, bypass_equip_delay_self)

/mob/living/carbon/human
	/// Set only while checking whether something fits a loose part: limb counts include loose limbs.
	var/void_soap_count_loose = FALSE

/// How many limbs on loose pieces count for the given sides (each side counts once, by its limb or its hand/foot).
/mob/living/carbon/human/proc/void_soap_loose_limbs(list/limbs)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	. = 0
	if(!W)
		return
	for(var/limb in limbs)
		if(W.piece_with(limb) || W.piece_with(void_soap_extremity_of(limb)))
			.++

/mob/living/carbon/human/get_num_arms(check_disabled = TRUE)
	. = ..()
	if(void_soap_count_loose)
		. += void_soap_loose_limbs(list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))

// Things worn on a loose part come off only by hands next to that part, not from across the room. Checked in
// doUnEquip, which every way of taking something off goes through, and in canUnEquip for code that asks first.
/mob/living/carbon/human/canUnEquip(obj/item/I, force)
	. = ..()
	if(. && !force && !void_soap_reaches_worn(I))
		return FALSE

/mob/living/carbon/human/doUnEquip(obj/item/I, force, newloc, no_move, invdrop = TRUE, silent = FALSE)
	if(I && !force && !void_soap_reaches_worn(I))
		return FALSE
	return ..()

/// FALSE (with a message) if usr is taking I off a loose part they aren't next to.
/mob/living/carbon/human/proc/void_soap_reaches_worn(obj/item/I)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		return TRUE
	for(var/slot in GLOB.void_soap_part_slots)
		if(get_item_by_slot(slot) == I && !W.reaches_slot(usr, slot))
			to_chat(usr, span_warning("The part wearing [I] is too far away."))
			return FALSE
	return TRUE

/// Puts what stripper holds on this loose part, into the body's slot.
/mob/living/simple_animal/void_soap_piece/proc/dress_from_menu(mob/living/stripper, datum/status_effect/washed_away/W, slot)
	var/obj/item/what = stripper.get_active_held_item()
	if(!what)
		to_chat(stripper, span_warning("I'm not holding anything to put on [src]."))
		return
	if(!what.mob_can_equip(W.owner, stripper, slot, FALSE, TRUE))
		return
	visible_message(span_notice("[stripper] tries to put [what] on [src]."), null, null, null, stripper)
	if(!do_after(stripper, what.equip_delay_other, TRUE, src))
		return
	if(QDELETED(what) || stripper.get_active_held_item() != what || W.owner.get_item_by_slot(slot) || !(src in W.slot_wearers(slot)) || !stripper.Adjacent(src))
		return
	if(!what.mob_can_equip(W.owner, stripper, slot, FALSE, TRUE) || !stripper.temporarilyRemoveItemFromInventory(what))
		return
	if(!W.owner.equip_to_slot_if_possible(what, slot, disable_warning = TRUE, bypass_equip_delay_self = TRUE))
		stripper.put_in_hands(what)
		return
	log_combat(stripper, W.owner, "put [what] on their loose [name]")
	if(stripper.Adjacent(src))
		show_inv(stripper)

/// Slot names for a loose part's menu.
GLOBAL_LIST_INIT(void_soap_slot_names, list(
	"[SLOT_SHOES]" = "Shoes", "[SLOT_GLOVES]" = "Gloves", "[SLOT_RING]" = "Ring", "[SLOT_WRISTS]" = "Wrists",
	"[SLOT_HEAD]" = "Head", "[SLOT_WEAR_MASK]" = "Mask", "[SLOT_MOUTH]" = "Mouth", "[SLOT_PANTS]" = "Legs",
	"[SLOT_BELT]" = "Belt", "[SLOT_BELT_L]" = "Left hip", "[SLOT_BELT_R]" = "Right hip"))

// Storage worn by a loose part (a belt's pouches, a hip bag) opens, takes and gives only within reach of that part.
/datum/component/storage/show_to(mob/M)
	if(void_soap_storage_out_of_reach(src, M))
		to_chat(M, span_warning("[parent] is on a part that's too far away."))
		return FALSE
	return ..()

/datum/component/storage/can_be_inserted(obj/item/storing, stop_messages, mob/user, worn_check = FALSE, params, storage_click = FALSE)
	if(void_soap_storage_out_of_reach(src, user || usr))
		if(!stop_messages)
			to_chat(user || usr, span_warning("[parent] is on a part that's too far away."))
		return FALSE
	return ..()

/datum/component/storage/on_alt_click(datum/source, mob/user)
	if(void_soap_storage_out_of_reach(src, user))
		to_chat(user, span_warning("[parent] is on a part that's too far away."))
		return
	return ..()

/datum/component/storage/mousedrop_onto(datum/source, atom/over_object, mob/M)
	if(void_soap_storage_out_of_reach(src, M))
		return COMPONENT_NO_MOUSEDROP
	return ..()

/// TRUE if S is (in something) worn by a loose part of a washed person that M isn't next to.
/proc/void_soap_storage_out_of_reach(datum/component/storage/S, mob/M)
	if(!ismob(M) || !GLOB.void_soap_effects.len)
		return FALSE
	var/atom/movable/worn = S.parent
	while(istype(worn) && !ishuman(worn.loc))
		if(!ismovable(worn.loc))
			return FALSE
		worn = worn.loc
	if(!istype(worn))
		return FALSE
	var/mob/living/carbon/human/H = worn.loc
	var/datum/status_effect/washed_away/W = H.has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		return FALSE
	for(var/slot in GLOB.void_soap_part_slots)
		if(H.get_item_by_slot(slot) == worn)
			return !W.reaches_slot(M, slot)
	return FALSE

/datum/status_effect/washed_away/proc/on_owner_moved(datum/source)
	SIGNAL_HANDLER
	close_far_storage()

/// Closes storage windows on things worn by loose parts for anyone who is no longer next to that part.
/datum/status_effect/washed_away/proc/close_far_storage()
	if(!length(pieces) || QDELETED(owner))
		return
	for(var/slot in GLOB.void_soap_part_slots)
		var/obj/item/worn = owner.get_item_by_slot(slot)
		if(!worn || !length(slot_wearers(slot)))
			continue
		for(var/atom/A as anything in worn.GetAllContents())
			var/datum/component/storage/S = A.GetComponent(/datum/component/storage)
			for(var/mob/M as anything in S?.is_using?.Copy())
				if(!reaches_slot(M, slot))
					S.close(M)

// One person, one stamina and energy pool. It lives on the body, which regenerates it; the loose parts spend from it
// and show the same numbers.
/datum/status_effect/washed_away/proc/sync_pools()
	if(QDELETED(owner))
		return
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces)
		if(QDELETED(P))
			continue
		P.max_stamina = owner.max_stamina
		P.stamina = owner.stamina
		P.max_energy = owner.max_energy
		P.energy = owner.energy
		// A part's screen shows the person's state: fatigue, energy, blood and pain, and every buff and debuff.
		var/datum/hud/part_hud = P.hud_used
		if(!P.client || !part_hud)
			continue
		part_hud.stamina?.set_meter_fill(owner.max_stamina ? 1 - owner.stamina / owner.max_stamina : 0)
		part_hud.energy?.set_meter_fill(owner.max_energy ? owner.energy / owner.max_energy : 0)
		void_soap_draw_blood_orb(part_hud.bloods, owner)
		P.mirror_alerts(owner)

/// Alerts copied from the body onto this part's screen (category -> alert), so they can be taken off again.
/mob/living/simple_animal/void_soap_piece
	var/list/mirrored_alerts = list()

/// Shows the body's buffs, debuffs and other alerts on this part's screen, and drops the ones the body lost.
/mob/living/simple_animal/void_soap_piece/proc/mirror_alerts(mob/living/body)
	for(var/category in mirrored_alerts)
		var/atom/movable/screen/alert/body_alert = body.alerts[category]
		if(!body_alert || body_alert.type != mirrored_alerts[category])
			mirrored_alerts -= category
			clear_alert(category, TRUE)
	for(var/category in body.alerts)
		var/atom/movable/screen/alert/body_alert = body.alerts[category]
		var/atom/movable/screen/alert/shown = alerts[category]
		if(shown && shown.type == body_alert.type && shown.severity == body_alert.severity)
			shown.name = body_alert.name
			shown.desc = body_alert.desc
			continue
		if(shown)
			clear_alert(category, TRUE)
		shown = throw_alert(category, body_alert.type, body_alert.severity, no_anim = TRUE)
		if(!shown)
			continue
		shown.timeout = 0 // it goes when the body's does
		if(istype(shown, /atom/movable/screen/alert/status_effect))
			var/atom/movable/screen/alert/status_effect/effect_alert = shown
			var/atom/movable/screen/alert/status_effect/body_effect_alert = body_alert
			effect_alert.attached_effect = body_effect_alert.attached_effect
		shown.icon = body_alert.icon
		shown.icon_state = body_alert.icon_state
		shown.name = body_alert.name
		shown.desc = body_alert.desc
		mirrored_alerts[category] = body_alert.type

/// The blood orb (blood loss, with toxin, breath and pain marks), drawn for a person onto any screen's orb.
/// The same picture the body's own orb shows (human/update_health_hud), which only draws for a body with a player in it.
/proc/void_soap_draw_blood_orb(atom/movable/screen/orb, mob/living/carbon/human/H)
	if(!orb || !istype(H))
		return
	orb.cut_overlays()
	var/bloodloss = ((BLOOD_VOLUME_NORMAL - H.blood_volume) / BLOOD_VOLUME_NORMAL) * 100
	if(bloodloss <= 0)
		orb.icon_state = "dam0"
		var/tox = void_soap_orb_step(H.getToxLoss())
		if(tox)
			orb.add_overlay("toxloss[tox]")
		var/oxy = void_soap_orb_step(H.getOxyLoss())
		if(oxy)
			orb.add_overlay("oxyloss[oxy]")
	else
		var/used = round(bloodloss, 10)
		orb.icon_state = used <= 80 ? "dam[used]" : "damelse"
	var/pain = H.pain_threshold ? void_soap_orb_step(H.get_complex_pain() / H.pain_threshold * 100) : 0
	if(pain)
		orb.add_overlay("painloss[pain]")

/// Which mark (20, 40, 60, 80, 100) the blood orb shows for an amount, or 0 for none.
/proc/void_soap_orb_step(amount)
	if(amount < 1)
		return 0
	if(amount < 21)
		return 20
	if(amount < 50)
		return 40
	if(amount < 80)
		return 60
	if(amount < 100)
		return 80
	return 100

/mob/living/simple_animal/void_soap_piece/stamina_add(added as num, emote_override, force_emote = TRUE)
	var/datum/status_effect/washed_away/W = get_effect()
	if(!W || QDELETED(W.owner))
		return ..()
	. = W.owner.stamina_add(added, emote_override, force_emote)
	W.sync_pools()

/mob/living/simple_animal/void_soap_piece/energy_add(added as num)
	var/datum/status_effect/washed_away/W = get_effect()
	if(!W || QDELETED(W.owner))
		return ..()
	. = W.owner.energy_add(added)
	W.sync_pools()

// The pool is the whole person's, sized by their own willpower, not by the share the body has left.
/mob/living/carbon/human/calculate_stamina()
	. = ..()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W && W.base_stats["STAWIL"])
		max_stamina = WILLPOWER_STARTING_STAMINA + ((W.base_stats["STAWIL"] - 10) * WILLPOWER_MODIFIER)

/mob/living/carbon/human/calculate_energy()
	. = ..()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W && W.base_stats["STAWIL"])
		max_energy = (W.base_stats["STAWIL"] + (get_skill_level(/datum/skill/misc/athletics) / 2)) * 100

// In pieces, the void eats the flow of mana: only the gentle, scene and utility spells below still work, and only
// cast through the body (they're made for a person casting them). Shapeshifts work from any part: they end the soap.
GLOBAL_LIST_INIT(void_soap_allowed_spells, typecacheof(list(
	// Scene spells
	/datum/action/cooldown/spell/hypnotic_gaze,
	/datum/action/cooldown/spell/self_tf,
	/datum/action/cooldown/spell/conjure_summon/servant,
	/obj/effect/proc_holder/spell/targeted/touch/sizespell,
	// Mirror transform and the appearance changer (instant transform)
	/datum/action/cooldown/spell/mirror_transform_ov,
	/datum/action/cooldown/spell/instant_transform_ov,
	/obj/effect/proc_holder/spell/invoked/mirror_transform,
	// Minor utility magic
	/datum/action/cooldown/spell/light,
	/datum/action/cooldown/spell/touch/prestidigitation,
	/datum/action/cooldown/spell/mending,
	/datum/action/cooldown/spell/message,
	/datum/action/cooldown/spell/mindlink,
	/datum/action/cooldown/spell/sprout_flowers,
)))

/// Shapeshifting tears you free of the soap (see void_soap_tear_free), so it works from any part.
GLOBAL_LIST_INIT(void_soap_freeing_spells, typecacheof(list(
	/obj/effect/proc_holder/spell/targeted/shapeshift,
	/obj/effect/proc_holder/spell/self/wildshape,
	/datum/action/cooldown/spell/murkling_shapeshift,
)))

/// Why caster can't cast this spell while washed, or null if they can.
/proc/void_soap_spell_refusal(mob/caster, spell)
	if(!void_soap_effect_of(caster) || is_type_in_typecache(spell, GLOB.void_soap_freeing_spells))
		return null
	if(!is_type_in_typecache(spell, GLOB.void_soap_allowed_spells))
		return "The void consumes my energy. I'm in pieces. I <i>can't</i>."
	if(istype(caster, /mob/living/simple_animal/void_soap_piece))
		return "My magic only flows through my body. I can't cast from here."
	return null

/// TRUE if caster is washed and can't cast this spell.
/proc/void_soap_spell_blocked(mob/caster, spell)
	return !isnull(void_soap_spell_refusal(caster, spell))

/datum/action/cooldown/spell/can_cast_spell(feedback = TRUE)
	var/refusal = void_soap_spell_refusal(owner, src)
	if(refusal)
		if(feedback)
			to_chat(owner, span_warning(refusal))
		return FALSE
	return ..()

/obj/effect/proc_holder/spell/cast_check(skipcharge, mob/user = usr)
	var/refusal = void_soap_spell_refusal(user, src)
	if(refusal)
		to_chat(user, span_warning(refusal))
		return FALSE
	return ..()

// ---------------------------------------------------------------------------
// Wounds on loose limbs. The person is still one body: a loose limb's wounds bleed from the shared blood, clot and heal
// as they would on the body, can be bandaged, sewn and healed, and come back onto the body with the limb.
// Off the body, a wound is on no one (no owner), so its bleed_rate is kept here and summed per limb into loose_bleed.
// ---------------------------------------------------------------------------

/// Recounts how fast each loose limb bleeds from its wounds (and the bandage on it), for blood loss and the doll.
/datum/status_effect/washed_away/proc/update_loose_bleeding()
	for(var/limb_key in limbs)
		var/obj/item/bodypart/BP = limbs[limb_key]
		if(QDELETED(BP) || BP.owner == owner)
			continue
		var/total = 0
		for(var/datum/wound/wound as anything in BP.wounds)
			if(QDELETED(wound))
				BP.wounds -= wound
				continue
			total += wound.bleed_rate || 0
		if(!length(BP.wounds))
			BP.wounds = null
		BP.bleeding = total
		var/rate = BP.get_bleed_rate()
		if(rate > 0)
			loose_bleed[limb_key] = rate
		else
			loose_bleed -= limb_key
	refresh_dolls()

/// One life tick for the wounds on loose limbs: clotting, slow healing, and medicine bandages, as on the body.
/datum/status_effect/washed_away/proc/process_loose_wounds()
	if(QDELETED(owner))
		return
	var/alive = owner.stat != DEAD
	for(var/obj/item/bodypart/BP as anything in loose_limbs())
		for(var/datum/wound/wound as anything in BP.wounds)
			if(QDELETED(wound))
				continue
			if(!isnull(wound.clotting_threshold) && wound.clotting_rate && wound.bleed_rate > wound.clotting_threshold)
				wound.bleed_rate = max(wound.clotting_threshold, wound.bleed_rate - wound.clotting_rate)
			if(alive && wound.passive_healing)
				wound.heal_wound(wound.passive_healing)
		process_loose_bandage(BP)
	update_loose_bleeding()

/// A bandage on a loose limb: its medicine heals the limb, and bleeding soaks through it, as on the body.
/datum/status_effect/washed_away/proc/process_loose_bandage(obj/item/bodypart/BP)
	var/obj/item/natural/cloth/cloth = BP.bandage
	if(!istype(cloth) || HAS_BLOOD_DNA(cloth))
		return
	if(cloth.medicine_quality && cloth.medicine_amount >= 0)
		for(var/datum/wound/wound as anything in BP.wounds)
			if(!QDELETED(wound))
				wound.heal_wound(cloth.medicine_quality)
		void_soap_heal_loose_limb(BP, cloth.medicine_quality, cloth.medicine_quality)
		cloth.medicine_amount -= 0.25
	if(BP.bleeding > 0)
		cloth.bandage_health -= BP.bleeding
		if(cloth.bandage_health <= 0)
			cloth.add_mob_blood(owner)
			to_chat(get_player(), span_warning("Blood soaks through the bandage on my [BP.name]."))

/// Heals a limb that's off the body (heal_damage() needs one it's attached to).
/proc/void_soap_heal_loose_limb(obj/item/bodypart/BP, brute, burn)
	var/healed_brute = min(BP.brute_dam, max(brute, 0))
	var/healed_burn = min(BP.burn_dam, max(burn, 0))
	BP.brute_dam = round(BP.brute_dam - healed_brute, DAMAGE_PRECISION)
	BP.burn_dam = round(BP.burn_dam - healed_burn, DAMAGE_PRECISION)
	BP.update_bodypart_damage_state()
	return list(healed_brute, healed_burn)

/// TRUE if this wound is on a limb the soap has off the body.
/proc/void_soap_loose_wound(datum/wound/wound)
	for(var/datum/status_effect/washed_away/W as anything in GLOB.void_soap_effects)
		for(var/obj/item/bodypart/BP as anything in W.loose_limbs())
			if(wound in BP.wounds)
				return TRUE
	return FALSE

// Off the body a wound has no one to bleed into; sewing, cauterizing and clotting still change how fast it bleeds.
/datum/wound/set_bleed_rate(amount)
	if(!owner && !bodypart_owner && void_soap_loose_wound(src))
		bleed_rate = amount
		return
	return ..()

// The person's wounds include those on loose limbs, so every healing (potions, miracles, rest, revival) reaches them.
/mob/living/carbon/human/get_wounds()
	. = ..()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	for(var/obj/item/bodypart/BP as anything in W?.loose_limbs())
		for(var/datum/wound/wound as anything in BP.wounds)
			if(!QDELETED(wound))
				. += wound

/mob/living/carbon/human/heal_wounds(heal_amount, list/specific_types, psydonite = FALSE, maxsev, list/excluded_types)
	. = ..()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	W?.update_loose_bleeding()

// A loose wound is ticked by the soap (process_loose_wounds); the wound's own tick would drop it for having no owner.
/datum/wound/on_life()
	if(!owner && void_soap_loose_wound(src))
		return TRUE
	return ..()

// Healing the whole body (potions, miracles, rest) reaches loose limbs too: each damaged part, attached or loose, gets
// an even share, the attached ones through the normal healing.
/mob/living/carbon/human/heal_overall_damage(brute = 0, burn = 0, stamina = 0, required_status, updating_health = TRUE)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W && (brute > 0 || burn > 0))
		var/list/loose = list()
		for(var/obj/item/bodypart/BP as anything in W.loose_limbs())
			if((brute > 0 && BP.brute_dam) || (burn > 0 && BP.burn_dam))
				loose += BP
		if(length(loose))
			var/count = length(loose) + length(get_damaged_bodyparts(brute, burn, stamina, required_status))
			var/brute_each = brute / count
			var/burn_each = burn / count
			for(var/obj/item/bodypart/BP as anything in loose)
				var/list/healed = void_soap_heal_loose_limb(BP, brute_each, burn_each)
				brute = max(brute - healed[1], 0)
				burn = max(burn - healed[2], 0)
			refresh_washed_dolls()
	return ..(brute, burn, stamina, required_status, updating_health)

/mob/living/carbon/human/proc/refresh_washed_dolls()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	W?.refresh_dolls()

// A loose part's own wounds: those of its limbs, and of its head (which is still on the body).
/mob/living/simple_animal/void_soap_piece/get_wounds()
	. = ..()
	for(var/obj/item/bodypart/BP as anything in injury_parts())
		for(var/datum/wound/wound as anything in BP.wounds)
			if(!QDELETED(wound))
				. += wound

// Bandaging a loose part bandages the limb aimed at (or the part's own limb).
/obj/item/natural/cloth/attack(mob/living/M, mob/user)
	var/mob/living/simple_animal/void_soap_piece/P = M
	if(istype(P) && P.get_effect())
		return void_soap_bandage_part(P, user)
	return ..()

/obj/item/natural/cloth/proc/void_soap_bandage_part(mob/living/simple_animal/void_soap_piece/P, mob/user)
	var/datum/status_effect/washed_away/W = P.get_effect()
	var/obj/item/bodypart/affecting = P.damage_part(user.zone_selected)
	if(!affecting)
		return
	if(affecting.bandage)
		to_chat(user, span_warning("There is already a bandage."))
		return
	var/used_time = bandage_speed
	if(ishuman(user))
		var/mob/living/carbon/human/human_user = user
		used_time -= ((human_user.get_skill_level(/datum/skill/misc/medicine) * 10) + (human_user.STASPD / 2))
	playsound(loc, 'sound/foley/bandage.ogg', 100, FALSE)
	if(!move_after(user, used_time, target = P))
		return
	if(affecting.bandage || QDELETED(P))
		return
	playsound(loc, 'sound/foley/bandage.ogg', 100, FALSE)
	user.dropItemToGround(src)
	affecting.try_bandage(src)
	W.update_loose_bleeding()
	user.visible_message(span_notice("[user] bandages [P]'s [affecting.name]."), span_notice("I bandage [P]'s [affecting.name]."))

// Sewing a loose part's wound (see get_wounds above): recount its bleeding after.
/obj/item/needle/sew(mob/living/target, mob/living/user)
	. = ..()
	var/datum/status_effect/washed_away/W = void_soap_effect_of(target)
	W?.update_loose_bleeding()

// The blood a washed person loses drips where it's bleeding from: under the body for its own wounds, under each loose
// part for that part's. Limbs in the bar bleed into the soap.
// Crawling smears a trail only from the body's own wounds; loose parts bleed where they are.
/mob/living/carbon/human/makeTrail(turf/T)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W && W.body_bleed <= 0)
		return
	return ..()

/mob/living/carbon/human/add_drip_floor(turf/T, amt)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(!W || !length(W.loose_bleed) || T != loc)
		return ..()
	var/loose_total = 0
	for(var/limb_key in W.loose_bleed)
		loose_total += W.loose_bleed[limb_key]
	var/total = max(W.body_bleed + loose_total, 0.01)
	if(W.body_bleed > 0)
		..(T, amt * W.body_bleed / total)
	for(var/limb_key in W.loose_bleed)
		var/mob/living/part = W.piece_with(limb_key)
		if(part && isturf(part.loc))
			..(part.loc, amt * W.loose_bleed[limb_key] / total)

/// Slots whose things are worn by one part of the body (see washed_away/slot_segments).
GLOBAL_LIST_INIT(void_soap_part_slots, list(SLOT_SHOES, SLOT_GLOVES, SLOT_RING, SLOT_WRISTS, SLOT_HEAD, SLOT_WEAR_MASK, SLOT_MOUTH, SLOT_PANTS, SLOT_BELT, SLOT_BELT_L, SLOT_BELT_R))

/// The segments that wear what is in this slot.
/datum/status_effect/washed_away/proc/slot_segments(slot)
	switch(slot)
		if(SLOT_SHOES)
			return list(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
		if(SLOT_GLOVES, SLOT_RING)
			return list(BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
		if(SLOT_WRISTS)
			return list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
		if(SLOT_HEAD, SLOT_WEAR_MASK, SLOT_MOUTH)
			return list(BODY_ZONE_HEAD)
		if(SLOT_PANTS, SLOT_BELT, SLOT_BELT_L, SLOT_BELT_R)
			return list(BODY_ZONE_PRECISE_GROIN)
	return list()

/// The loose pieces wearing what is in this slot.
/datum/status_effect/washed_away/proc/slot_wearers(slot)
	. = list()
	if(body_in_soap())
		return
	for(var/seg in slot_segments(slot))
		var/mob/living/simple_animal/void_soap_piece/P = piece_with(seg)
		if(P)
			. |= P

/// TRUE if actor can reach what is worn in this slot: they are next to every loose piece wearing it. Anything that isn't
/// a person acting (no actor) always can.
/datum/status_effect/washed_away/proc/reaches_slot(mob/actor, slot)
	if(!ismob(actor))
		return TRUE
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in slot_wearers(slot))
		if(P != actor && !actor.Adjacent(P))
			return FALSE
	return TRUE

// Dragging a loose part onto yourself shows what it wears, to take off or put on, as with a person.
/mob/living/simple_animal/void_soap_piece/show_inv(mob/user)
	var/datum/status_effect/washed_away/W = get_effect()
	if(!W || QDELETED(W.owner))
		return ..()
	var/list/dat = list()
	for(var/slot in GLOB.void_soap_part_slots)
		if(!(src in W.slot_wearers(slot)))
			continue
		var/obj/item/worn = W.owner.get_item_by_slot(slot)
		if(worn && (worn.item_flags & ABSTRACT))
			continue
		dat += "[GLOB.void_soap_slot_names["[slot]"]]: <a href='?src=[REF(src)];void_soap_strip=[slot]'>[worn ? worn.name : "<font color=grey>Empty</font>"]</a><br>"
	if(!length(dat))
		dat += "Nothing to wear here."
	var/datum/browser/popup = new(user, "mob[REF(src)]", "[name]", 300, 250)
	popup.set_content(dat.Join())
	popup.open()

/mob/living/simple_animal/void_soap_piece/Topic(href, href_list)
	. = ..()
	if(!href_list["void_soap_strip"])
		return
	var/mob/living/stripper = usr
	var/datum/status_effect/washed_away/W = get_effect()
	if(!istype(stripper) || !W || QDELETED(W.owner) || stripper.incapacitated() || !stripper.Adjacent(src))
		return
	var/slot = text2num(href_list["void_soap_strip"])
	if(!(slot in GLOB.void_soap_part_slots))
		return
	if(!(src in W.slot_wearers(slot)))
		return
	if(!stripper.has_active_hand())
		to_chat(stripper, span_warning("I lack working hands."))
		return
	var/obj/item/what = W.owner.get_item_by_slot(slot)
	if(!what)
		dress_from_menu(stripper, W, slot)
		return
	if(!what.canStrip(W.owner))
		to_chat(stripper, span_warning("I can't remove \the [what.name], it appears to be stuck!"))
		return
	visible_message(span_warning("[stripper] tries to remove [what] from [src]."), null, null, null, stripper)
	to_chat(stripper, span_danger("I try to remove [what] from [src]..."))
	if(!do_after(stripper, what.strip_delay, TRUE, src))
		return
	if(QDELETED(what) || W.owner.get_item_by_slot(slot) != what || !(src in W.slot_wearers(slot)) || !stripper.Adjacent(src))
		return
	// Taken off here, by the part, not at the body.
	if(W.owner.dropItemToGround(what))
		what.forceMove(get_turf(src))
		stripper.put_in_hands(what)
		log_combat(stripper, W.owner, "stripped [what] off their loose [name]")
	if(stripper.Adjacent(src))
		show_inv(stripper)

/// The name strangers know this person by, from their descriptors ("Lanky Brawny"), for parts nobody could recognise.
/mob/living/carbon/human/proc/void_soap_anon_name()
	var/list/d_list = get_mob_descriptors()
	var/trait_desc = "[capitalize(build_coalesce_description_nofluff(d_list, src, list(MOB_DESCRIPTOR_SLOT_TRAIT), "%DESC1%"))]"
	var/stature_desc = "[capitalize(build_coalesce_description_nofluff(d_list, src, list(MOB_DESCRIPTOR_SLOT_STATURE), "%DESC1%"))]"
	var/descriptor_name = trim("[trait_desc] [stature_desc]")
	return descriptor_name || "Unknown [(gender == FEMALE) ? "Woman" : "Man"]"

// ---------------------------------------------------------------------------
// Drawing the body
// ---------------------------------------------------------------------------

// Clothes worn on a loose part stay in the body's slots but are drawn on that part. After the body builds a slot's
// pictures, they are taken off the body for the part to draw. Gloves, bracers and boots are split down the middle
// when only one side is loose.
/mob/living/carbon/human/update_inv_head(hide_nonstandard = FALSE)
	. = ..()
	void_soap_claim_worn(list(HEAD_LAYER), BODY_ZONE_HEAD)

/mob/living/carbon/human/update_inv_wear_mask()
	. = ..()
	void_soap_claim_worn(list(MASK_LAYER), BODY_ZONE_HEAD)

/mob/living/carbon/human/update_inv_mouth()
	. = ..()
	// Things a loose head picked up that aren't made for mouths: drawn small, held at the mouth.
	if(mouth && !(mouth.slot_flags & ITEM_SLOT_MOUTH) && has_status_effect(/datum/status_effect/washed_away))
		remove_overlay(MOUTH_LAYER)
		var/mutable_appearance/held = mutable_appearance(mouth.icon, mouth.icon_state, -MOUTH_LAYER)
		held.color = mouth.color
		var/matrix/M = matrix()
		M.Scale(0.5)
		M.Translate(0, 7)
		held.transform = M
		overlays_standing[MOUTH_LAYER] = held
		apply_overlay(MOUTH_LAYER)
	void_soap_claim_worn(list(MOUTH_LAYER), BODY_ZONE_HEAD)

/// TRUE while there's no mouth anywhere to hold things: it is washed away, or the head is in the bar.
/mob/living/carbon/human/proc/void_soap_mouth_gone()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		return FALSE
	return (BODY_ZONE_PRECISE_MOUTH in W.zones) || !W.holder_of(BODY_ZONE_HEAD)

/mob/living/carbon/human/update_inv_gloves()
	. = ..()
	void_soap_claim_worn(list(GLOVES_LAYER, GLOVESLEEVE_LAYER), null, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)

/mob/living/carbon/human/update_inv_wrists()
	. = ..()
	void_soap_claim_worn(list(WRISTS_LAYER, WRISTSLEEVE_LAYER), null, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)

/mob/living/carbon/human/update_inv_shoes()
	. = ..()
	void_soap_claim_worn(list(SHOES_LAYER, SHOESLEEVE_LAYER), null, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)

/mob/living/carbon/human/update_inv_pants()
	. = ..()
	void_soap_claim_worn(list(PANTS_LAYER, LEGSLEEVE_LAYER), BODY_ZONE_PRECISE_GROIN)

/mob/living/carbon/human/update_inv_belt(hide_experimental = FALSE)
	. = ..()
	void_soap_claim_worn(list(BELT_LAYER, BELT_BEHIND_LAYER), BODY_ZONE_PRECISE_GROIN)

/mob/living/carbon/human/update_inv_shirt()
	. = ..()
	void_soap_claim_torso_worn(list(SHIRT_LAYER))

/mob/living/carbon/human/update_inv_armor()
	. = ..()
	void_soap_claim_torso_worn(list(ARMOR_LAYER))

/mob/living/carbon/human/update_inv_cloak()
	. = ..()
	void_soap_claim_torso_worn(list(TABARD_LAYER, CLOAK_BEHIND_LAYER, CLOAK_LAYER))

/mob/living/carbon/human/proc/void_soap_claim_torso_worn(list/layers)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	W?.claim_torso_worn(layers)

/mob/living/carbon/human/proc/void_soap_claim_worn(list/layers, whole, left, right)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	W?.claim_worn(layers, whole, left, right)

/// Moves the body's pictures on these overlay layers to the loose part that wears them: all of them to the part with
/// segment whole, or each half to the part with the left or right segment.
/datum/status_effect/washed_away/proc/claim_worn(list/layers, whole, left, right)
	var/mob/living/carbon/human/H = owner
	for(var/layer in layers)
		var/key = "[layer]"
		var/list/entries = list()
		var/list/looks = H.overlays_standing[layer]
		if(looks && !islist(looks))
			looks = list(looks)
		if(length(looks) && !body_in_soap())
			if(whole)
				if((whole in all_segments) && !on_body(whole))
					entries += list(list(whole, looks))
					H.remove_overlay(layer)
			else
				var/left_off = (left in all_segments) && !on_body(left)
				var/right_off = (right in all_segments) && !on_body(right)
				if(left_off || right_off)
					if(left_off)
						entries += list(list(left, void_soap_side_looks(looks, "left", FALSE)))
					if(right_off)
						entries += list(list(right, void_soap_side_looks(looks, "right", FALSE)))
					H.remove_overlay(layer)
					if(!(left_off && right_off))
						H.overlays_standing[layer] = void_soap_side_looks(looks, left_off ? "right" : "left", TRUE)
						H.apply_overlay(layer)
		set_worn_entries(key, entries)

/// Records which loose parts wear the pictures of one layer, and redraws them a moment later if that changed.
/datum/status_effect/washed_away/proc/set_worn_entries(key, list/entries)
	if(!length(entries) && !worn_looks[key])
		return
	if(length(entries))
		worn_looks[key] = entries
	else
		worn_looks -= key
	if(!worn_dirty)
		worn_dirty = TRUE
		addtimer(CALLBACK(src, PROC_REF(redraw_worn)), 1)

/// Clothes on the torso (shirt, armor, cloak) are cut along the same rows as the skin: a loose waist or groin takes
/// its rows of them, and the body keeps the rest. A loose groin takes everything below its band too, so a skirt hangs
/// from it. Arms still on the body keep their sleeves.
/datum/status_effect/washed_away/proc/claim_torso_worn(list/layers)
	var/mob/living/carbon/human/H = owner
	var/list/missing = list()
	for(var/section in GLOB.void_soap_torso_sections)
		if((section in all_segments) && !on_body(section))
			missing += section
	var/list/bands = length(missing) && !body_in_soap() ? torso_bands() : null
	var/list/section_rows = list()
	var/list/all_rows = list()
	for(var/section in missing)
		var/list/band = bands?[section]
		if(!band)
			continue
		var/list/rows = list(section == BODY_ZONE_PRECISE_GROIN ? 1 : band[1], band[2])
		section_rows[section] = rows
		all_rows += rows
	var/list/protect = list()
	if(length(all_rows))
		for(var/arm in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
			var/obj/item/bodypart/BP = H.get_bodypart(arm)
			if(!BP || !on_body(arm))
				continue
			BP.void_soap_force_draw = TRUE
			protect += BP.get_limb_icon(FALSE)
			BP.void_soap_force_draw = FALSE
	for(var/layer in layers)
		var/key = "[layer]"
		var/list/entries = list()
		var/list/looks = H.overlays_standing[layer]
		if(looks && !islist(looks))
			looks = list(looks)
		if(length(looks) && length(all_rows))
			for(var/section in section_rows)
				entries += list(list(section, void_soap_band_looks(looks, section_rows[section], TRUE, FALSE, protect)))
			H.remove_overlay(layer)
			H.overlays_standing[layer] = void_soap_band_looks(looks, all_rows, FALSE, TRUE, protect)
			H.apply_overlay(layer)
		set_worn_entries(key, entries)

/// Redraws the pieces after the clothes they wear changed.
/datum/status_effect/washed_away/proc/redraw_worn()
	if(!worn_dirty)
		return
	worn_dirty = FALSE
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in pieces)
		if(!QDELETED(P))
			P.update_icon()

/// One side of each picture: "left" or "right" is the wearer's side. Facing pictures for the body, or front-only for a piece.
/proc/void_soap_side_looks(list/looks, side, all_dirs)
	. = list()
	for(var/mutable_appearance/look as anything in looks)
		var/icon/cut = void_soap_side_icon(look, side, all_dirs)
		if(!cut)
			continue
		var/mutable_appearance/half = new()
		half.icon = cut
		half.icon_state = ""
		half.layer = look.layer
		half.plane = look.plane
		half.pixel_x = look.pixel_x
		half.pixel_y = look.pixel_y
		half.alpha = look.alpha
		half.appearance_flags = look.appearance_flags
		. += half

/proc/void_soap_side_icon(mutable_appearance/look, side, all_dirs)
	var/static/list/cache = list()
	var/cache_key = "[side]|[all_dirs]|[void_soap_look_key(look)]"
	if(cache_key in cache)
		return cache[cache_key]
	var/icon/out
	for(var/dir in (all_dirs ? GLOB.cardinals : list(SOUTH)))
		var/icon/frame = void_soap_flat(look, dir)
		if(!frame)
			continue
		var/width = frame.Width()
		var/height = frame.Height()
		var/half = round(width / 2)
		// Seen from the front the wearer's right is on the left of the picture; from the back, the other way.
		// From the side only the near half shows: the right facing east, the left facing west.
		switch(dir)
			if(SOUTH)
				if(side == "right")
					frame.DrawBox(null, half + 1, 1, width, height)
				else
					frame.DrawBox(null, 1, 1, half, height)
			if(NORTH)
				if(side == "right")
					frame.DrawBox(null, 1, 1, half, height)
				else
					frame.DrawBox(null, half + 1, 1, width, height)
			if(EAST)
				if(side == "left")
					frame.DrawBox(null, 1, 1, width, height)
			if(WEST)
				if(side == "right")
					frame.DrawBox(null, 1, 1, width, height)
		if(!out)
			out = icon(frame)
			if(all_dirs)
				out.Insert(frame, "", dir)
		else
			out.Insert(frame, "", dir)
	cache[cache_key] = out
	return out

/// Pictures cut to rows (flat list of low, high pairs, 1 = bottom). keep = TRUE keeps only those rows, FALSE everything
/// but them. Pixels of the protect pictures (the arms) count as outside the rows. Facing pictures, or front-only.
/proc/void_soap_band_looks(list/looks, list/rows, keep, all_dirs, list/protect)
	. = list()
	var/protect_key = ""
	for(var/image/arm as anything in protect)
		protect_key += "([void_soap_look_key(arm)])"
	for(var/mutable_appearance/look as anything in looks)
		var/icon/cut = void_soap_band_icon(look, rows, keep, all_dirs, protect, protect_key)
		if(!cut)
			continue
		var/mutable_appearance/part = new()
		part.icon = cut
		part.icon_state = ""
		part.layer = look.layer
		part.plane = look.plane
		part.pixel_x = look.pixel_x
		part.pixel_y = look.pixel_y
		part.alpha = look.alpha
		part.appearance_flags = look.appearance_flags
		. += part

/proc/void_soap_band_icon(mutable_appearance/look, list/rows, keep, all_dirs, list/protect, protect_key)
	var/static/list/cache = list()
	var/cache_key = "[keep]|[all_dirs]|[jointext(rows, ",")]|[protect_key]|[void_soap_look_key(look)]"
	if(cache_key in cache)
		return cache[cache_key]
	var/icon/out
	for(var/dir in (all_dirs ? GLOB.cardinals : list(SOUTH)))
		var/icon/frame = void_soap_flat(look, dir)
		// Some worn pictures flatten to nothing (0x0); there is nothing of them to cut.
		if(!frame || frame.Width() < 1 || frame.Height() < 1)
			continue
		frame.AddAlphaMask(void_soap_band_mask(rows, keep, dir, frame.Width(), frame.Height(), protect, protect_key))
		if(!out)
			out = icon(frame)
			if(all_dirs)
				out.Insert(frame, "", dir)
		else
			out.Insert(frame, "", dir)
	cache[cache_key] = out
	return out

/// White where a picture is kept, clear where it is cut (see void_soap_band_looks).
/proc/void_soap_band_mask(list/rows, keep, dir, width, height, list/protect, protect_key)
	var/static/list/cache = list()
	var/cache_key = "[keep]|[dir]|[width]x[height]|[jointext(rows, ",")]|[protect_key]"
	if(cache_key in cache)
		return cache[cache_key]
	var/icon/mask = icon('icons/effects/alphacolors.dmi', "white")
	mask.Scale(width, height)
	if(keep)
		mask.DrawBox(null, 1, 1, width, height)
	var/list/arm_frames = list()
	for(var/image/arm as anything in protect)
		var/icon/arm_frame = void_soap_flat(arm, dir)
		if(arm_frame && arm_frame.Width() == width && arm_frame.Height() == height)
			arm_frames += arm_frame
	for(var/i in 1 to length(rows) step 2)
		var/low = max(1, rows[i])
		var/high = min(height, rows[i + 1])
		if(low > high)
			continue
		mask.DrawBox(keep ? "#ffffff" : null, 1, low, width, high)
		// Only the cut rows can hold arm pixels that need putting back.
		for(var/icon/arm_frame as anything in arm_frames)
			for(var/y in low to high)
				for(var/x in 1 to width)
					if(arm_frame.GetPixel(x, y))
						mask.DrawBox(keep ? null : "#ffffff", x, y)
	cache[cache_key] = mask
	return mask

/// A picture flattened for one facing, first frame only. getFlatIcon's no_anim result reports a size of 0x0 when the
/// picture has overlays (its pixels are fine), so anything that measures the result uses this instead.
/proc/void_soap_flat(image/look, dir)
	var/icon/flat = getFlatIcon(look, dir)
	return flat ? icon(flat, "", SOUTH, 1) : null

/// Text standing for what a picture looks like, to cache work on it.
/proc/void_soap_look_key(mutable_appearance/look)
	. = "[look.icon]~[look.icon_state]~[islist(look.color) ? json_encode(look.color) : look.color]~[look.alpha]~[look.blend_mode]"
	for(var/mutable_appearance/over as anything in look.overlays)
		. += "+([void_soap_look_key(over)])"
	for(var/mutable_appearance/under as anything in look.underlays)
		. += "-([void_soap_look_key(under)])"

/obj/item/bodypart
	/// Set while a loose piece borrows this part's sprites, so washed-state hiding doesn't apply.
	var/void_soap_force_draw = FALSE

/// TRUE if the soap has this sense or segment of the mob in the bar.
/mob/living/proc/void_soap_washed(zone)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	return W && (zone in W.zones)

// Body sprites are cached by a key; the soap's state must change it so the body redraws.
/mob/living/carbon/human/generate_icon_render_key()
	. = ..()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		return
	for(var/seg in list(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT, BODY_ZONE_PRECISE_STOMACH, BODY_ZONE_PRECISE_GROIN))
		if((seg in W.all_segments) && !W.on_body(seg))
			. += "-soap_[seg]"
	for(var/sense in list(BODY_ZONE_PRECISE_L_EYE, BODY_ZONE_PRECISE_R_EYE))
		if(sense in W.zones)
			. += "-soap_[sense]"

// Arms without their hand are cut at the wrist (the side-view hand is a separate image); legs without their foot at the ankle.
/obj/item/bodypart/get_limb_icon(dropped, hideaux = FALSE)
	var/datum/status_effect/washed_away/W
	if(!dropped && owner && !void_soap_force_draw)
		W = owner.has_status_effect(/datum/status_effect/washed_away)
	var/extremity = W ? void_soap_extremity_of(body_zone) : null
	var/extremity_gone = extremity && !W.on_body(extremity)
	if(extremity_gone && (body_zone in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)))
		hideaux = TRUE
	. = ..(dropped, hideaux)
	var/list/images = .
	if(extremity_gone && length(images))
		var/is_arm = (body_zone in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
		void_soap_cut_limb_image(images[1], "limb", is_arm ? VOID_SOAP_HAND_ROWS : VOID_SOAP_FOOT_ROWS)

// A head that isn't on the body draws nothing there: skin, hair, ears, horns and the rest go with it.
/obj/item/bodypart/head/get_limb_icon(dropped, hideaux = FALSE)
	. = ..()
	if(!dropped && !void_soap_force_draw)
		var/datum/status_effect/washed_away/W = owner?.has_status_effect(/datum/status_effect/washed_away)
		if(W && !W.on_body(BODY_ZONE_HEAD))
			return list()

// Each eye is its own image: "_1" is the right eye, "_2" the left. Leave out the washed ones.
/obj/item/organ/eyes/get_bodypart_overlay(obj/item/bodypart/bodypart)
	. = ..()
	if(!islist(.) || !owner)
		return
	var/hide_right = owner.void_soap_washed(BODY_ZONE_PRECISE_R_EYE)
	var/hide_left = owner.void_soap_washed(BODY_ZONE_PRECISE_L_EYE)
	if(!hide_right && !hide_left)
		return
	var/list/kept = list()
	for(var/mutable_appearance/eye as anything in .)
		var/suffix = copytext("[eye.icon_state]", -2)
		if((hide_right && suffix == "_1") || (hide_left && suffix == "_2"))
			continue
		kept += eye
	return kept

// A foot that isn't on the body can't hold you up.
/mob/living/carbon/human/get_num_legs(check_disabled = TRUE)
	. = ..()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		return
	for(var/leg in list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
		if(W.on_body(leg) && !W.on_body(void_soap_extremity_of(leg)))
			. = max(. - 1, 0)
	if(void_soap_count_loose)
		. += void_soap_loose_limbs(list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))

/// Fills the hand slot of an arm whose hand is gone, so nothing can be held there.
/obj/item/void_soap_stump
	name = "washed-away hand"
	desc = "There's no hand here to hold anything with."
	icon = null
	icon_state = null
	item_flags = ABSTRACT | DROPDEL
	w_class = WEIGHT_CLASS_HUGE

/obj/item/void_soap_stump/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, VOID_SOAP_TRAIT)

/obj/item/void_soap_stump/melee_attack_chain(mob/user, atom/target, params)
	return

/obj/item/void_soap_stump/attack_self(mob/user)
	return

// ---------------------------------------------------------------------------
// Pieces
// ---------------------------------------------------------------------------

/// A loose part of a washed body that moves on its own. Its damage and wounds land on the real bodypart it carries.
/mob/living/simple_animal/void_soap_piece
	name = "loose limb"
	var/datum/intent/kick/kick_intent
	/// The zone the hit landing right now was aimed at (see simple_limb_hit), so it lands on that limb.
	var/hit_zone
	/// The limb that hit landed on, chosen once so its damage, wound and message agree (a missed aim picks at random).
	var/obj/item/bodypart/hit_limb
	var/hit_limb_zone
	var/hit_limb_time = -1
	/// The thrower's aimed zone while this part flies (set by a carrier's throw); aimed at itself, it lands back on.
	var/thrown_aim
	desc = "A disembodied part, moving about on its own."
	icon = null
	icon_state = null
	mob_size = MOB_SIZE_TINY
	density = FALSE
	cmode = 0 // simple mobs start in combat mode; a part never is (scene tools skip anyone in combat mode)
	health = 100
	maxHealth = 100
	healable = FALSE
	harm_intent_damage = 0
	melee_damage_lower = 0
	melee_damage_upper = 0
	base_intents = list(INTENT_HELP, INTENT_HARM)
	run_multiplier = 1
	response_harm_continuous = "pokes"
	response_harm_simple = "poke"
	/// Segment keys this piece is made of.
	var/list/segments = list()
	var/datum/weakref/effect_ref
	/// Crawl pose: the angle the piece rests at, hand/foot first (0 south, 180 north, -90 east, 90 west).
	var/lie_angle = 0
	/// Middle of the drawn sprite, in pixels from the middle of the tile, and its width and height. Set by build_images.
	var/pose_center_x = 0
	var/pose_center_y = 0
	var/pose_width = 0
	var/pose_height = 0
	/// Size changes (resize) kept separately so the pose can be rebuilt from scratch.
	var/pose_scale = 1

/mob/living/simple_animal/void_soap_piece/proc/setup(datum/status_effect/washed_away/W, list/segs)
	effect_ref = WEAKREF(W)
	segments = segs
	if(has_hand())
		dextrous = TRUE
		held_items = list(null)
	ADD_TRAIT(src, TRAIT_NOSSDINDICATOR, VOID_SOAP_TRAIT)
	ADD_TRAIT(src, TRAIT_PACIFISM, VOID_SOAP_TRAIT)
	rebuild()

// A part's target doll is the person's doll, showing all of them (loose limbs included).
/atom/movable/screen/zone_sel/update_icon_state()
	var/mob/living/carbon/human/H = void_soap_doll_owner(hud?.mymob)
	if(!H)
		return ..()
	icon_state = "[H.gender == "male" ? "m" : "f"]-zone_sel"

/atom/movable/screen/zone_sel/rebuild_limbs()
	var/mob/living/carbon/human/H = void_soap_doll_owner(hud?.mymob)
	if(!H)
		return ..()
	var/datum/status_effect/washed_away/W = void_soap_effect_of(H)
	var/gender_prefix = H.gender == "male" ? "m" : "f"
	var/nopain = HAS_TRAIT(H, TRAIT_NOPAIN)
	limb_cache.Cut()
	var/list/needed_zones = list()
	for(var/obj/item/bodypart/BP as anything in H.bodyparts)
		needed_zones[BP.body_zone] = BP
	for(var/limb_key in W.limbs)
		var/obj/item/bodypart/BP = W.limbs[limb_key]
		if(!QDELETED(BP))
			needed_zones[BP.body_zone] = BP
	for(var/zone in H.get_missing_limbs())
		if(!(zone in needed_zones))
			needed_zones[zone] = null
	for(var/zone in limb_vis)
		if(!(zone in needed_zones))
			_cleanup_limb_vis(zone)
	for(var/zone in needed_zones)
		_ensure_limb_vis(zone, gender_prefix)
		var/obj/item/bodypart/BP = needed_zones[zone]
		if(!BP)
			_apply_limb_state(zone, "#2f002f", 0, FALSE)
			continue
		var/damage = min(BP.burn_dam + BP.brute_dam, BP.max_damage)
		var/wound_alpha = clamp(round((damage / BP.max_damage) * 510), 0, 255)
		var/has_bleed = _has_visible_bleed(BP)
		if(nopain)
			_apply_limb_state(zone, (damage || has_bleed) ? "#78a8ba" : null, 0, has_bleed)
			continue
		_apply_limb_state(zone, null, wound_alpha, has_bleed)

/// The washed person whose whole doll (loose limbs included) M sees: M is that person's body or one of their parts.
/// Null for anyone else, and for the dead (the normal doll handles them).
/proc/void_soap_doll_owner(mob/M)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(M)
	if(!W || QDELETED(W.owner) || W.owner.stat == DEAD || M.stat == DEAD)
		return null
	return W.owner

// One limb changed: with limbs scattered about, redraw the whole doll.
/atom/movable/screen/zone_sel/update_limb(zone)
	if(void_soap_doll_owner(hud?.mymob))
		rebuild_limbs()
		return
	return ..()

/// Redraws the doll of the body and every part (next tick, once): a hurt part shows on whichever one the player is in.
/datum/status_effect/washed_away/proc/refresh_dolls()
	addtimer(CALLBACK(src, PROC_REF(do_refresh_dolls)), 1, TIMER_UNIQUE)

/datum/status_effect/washed_away/proc/do_refresh_dolls()
	for(var/mob/living/M as anything in list(owner) + pieces)
		if(!QDELETED(M))
			M.hud_used?.zone_select?.update_icon()

/mob/living/carbon/human/updatehealth()
	. = ..()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	W?.refresh_dolls()

/// The real bodyparts this piece is made of, for examining: its head, and its arms and legs (hands and feet included).
/mob/living/simple_animal/void_soap_piece/proc/injury_parts()
	. = list()
	var/datum/status_effect/washed_away/W = get_effect()
	if(!W || QDELETED(W.owner))
		return
	if(BODY_ZONE_HEAD in segments)
		var/obj/item/bodypart/head = W.owner.get_bodypart(BODY_ZONE_HEAD)
		if(head)
			. += head
	for(var/limb_key in W.limbs)
		var/obj/item/bodypart/BP = W.limbs[limb_key]
		if(!QDELETED(BP) && (limb_key in segments))
			. += BP

/mob/living/simple_animal/void_soap_piece/examine(mob/user)
	. = ..()
	for(var/obj/item/bodypart/BP as anything in injury_parts())
		. += BP.check_for_injuries(user)

// Checking yourself while in pieces: any part of you checks as you, and loose limbs show their injuries rather than
// coming up missing. Limbs in the bar are washed away.
/mob/living/carbon/human/check_for_injuries(mob/user = src, advanced = FALSE, silent = FALSE)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		return ..()
	var/mob/viewer = user
	if(void_soap_effect_of(user) == W)
		user = src
	var/deep = advanced || (user == src ? HAS_TRAIT(src, TRAIT_SELF_AWARE) : viewer?.has_empath_for(src))
	var/list/examination = ..(user, advanced, TRUE)
	for(var/obj/item/bodypart/BP as anything in W.loose_limbs())
		var/index = examination.Find(span_info("☼ [capitalize(parse_zone(BP.body_zone))]: <span class='deadsay'><b>MISSING</b></span>"))
		if(index)
			examination[index] = void_soap_loose_injuries(BP, viewer, deep)
	if(!silent)
		to_chat(viewer, examination.Join("\n"))
	return examination

/mob/living/carbon/human/check_limb_for_injuries(mob/user = src, choice = BODY_ZONE_CHEST, advanced = FALSE, silent = FALSE)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		return ..()
	var/mob/viewer = user
	if(void_soap_effect_of(user) == W)
		user = src
	var/deep = advanced || (user == src ? HAS_TRAIT(src, TRAIT_SELF_AWARE) : viewer?.has_empath_for(src))
	var/list/examination = ..(user, choice, advanced, TRUE)
	var/zone = check_zone(choice)
	for(var/obj/item/bodypart/BP as anything in W.loose_limbs())
		if(BP.body_zone != zone)
			continue
		var/index = examination.Find(span_info("☼ [capitalize(parse_zone(zone))]: <span class='deadsay'><B>MISSING</B></span>"))
		if(index)
			examination[index] = void_soap_loose_injuries(BP, viewer, deep)
	if(!silent)
		to_chat(viewer, examination.Join("\n"))
	return examination

/// A loose limb's line on an injury check: its injuries, or washed away if it's in the bar.
/mob/living/carbon/human/proc/void_soap_loose_injuries(obj/item/bodypart/BP, mob/viewer, deep)
	if(istype(BP.loc, /obj/item/void_soap))
		return span_info("☼ [capitalize(parse_zone(BP.body_zone))]: <span class='deadsay'><b>WASHED AWAY</b></span>")
	return BP.check_for_injuries(viewer, deep)

// A part right-clicking its doll checks that limb, as a person would.
/atom/movable/screen/zone_sel/Click(location, control, params)
	var/list/PL = params2list(params)
	var/mob/living/carbon/human/H = void_soap_doll_owner(hud?.mymob)
	if(!PL["right"] || !H || hud.mymob == H || isobserver(usr))
		return ..()
	var/choice = get_zone_at(text2num(PL["icon-x"]), text2num(PL["icon-y"]), H.gender == FEMALE ? FEMALE : MALE)
	if(!choice)
		return TRUE
	return H.check_limb_for_injuries(hud.mymob, choice = check_zone(choice))

// The body's slots on a part's panel can't be used from here, except a head's own mouth.
/mob/living/simple_animal/void_soap_piece/attack_ui(slot)
	if(slot == SLOT_MOUTH && (BODY_ZONE_HEAD in segments))
		mouth_drop()
		return FALSE
	to_chat(src, span_warning("Because of the Void Soap things are sliding right off my [part_name()]."))
	return FALSE

/// A loose head carries things in the body's mouth slot (drawn on the head). Anything small fits.
/mob/living/simple_animal/void_soap_piece/proc/mouth_pick_up(obj/item/I)
	var/datum/status_effect/washed_away/W = get_effect()
	var/mob/living/carbon/human/H = W?.owner
	if(!H || !Adjacent(I))
		return
	if(H.void_soap_mouth_gone())
		to_chat(src, span_warning("I have no mouth to carry [I] in."))
		return
	if(H.mouth)
		to_chat(src, span_warning("My mouth is full."))
		return
	if(I.anchored || (I.w_class > WEIGHT_CLASS_SMALL && !(I.slot_flags & ITEM_SLOT_MOUTH)))
		to_chat(src, span_warning("[I] is too big to carry in my mouth."))
		return
	if(!H.equip_to_slot_if_possible(I, SLOT_MOUTH, disable_warning = TRUE, bypass_equip_delay_self = TRUE) && !H.equip_to_slot(I, SLOT_MOUTH))
		return
	visible_message(span_notice("[src] picks up [I] in [p_their()] mouth."), vision_distance = 3)

/// Lets go of whatever the loose head carries in its mouth, onto the head's tile.
/mob/living/simple_animal/void_soap_piece/proc/mouth_drop()
	var/datum/status_effect/washed_away/W = get_effect()
	var/mob/living/carbon/human/H = W?.owner
	var/obj/item/I = H?.mouth
	if(!I || HAS_TRAIT(I, TRAIT_NODROP))
		return FALSE
	H.transferItemToLoc(I, drop_location(), force = TRUE)
	visible_message(span_notice("[src] drops [I] from [p_their()] mouth."), vision_distance = 3)
	return TRUE

// The drop key lets a loose head spit out what it carries.
/datum/keybinding/living/drop_item/down(client/user)
	var/mob/living/simple_animal/void_soap_piece/P = user.mob
	if(istype(P) && !P.dextrous && (BODY_ZONE_HEAD in P.segments) && P.mouth_drop())
		return TRUE
	return ..()

// Every part gets the full left-hand panel (the one animals with hands use), hand or not.
/mob/living/simple_animal/void_soap_piece/create_mob_hud()
	dextrous_hud_type = /datum/hud/dextrous
	var/had_hands = dextrous
	dextrous = TRUE
	. = ..()
	dextrous = had_hands

/mob/living/simple_animal/void_soap_piece/proc/get_effect()
	return effect_ref?.resolve()

/mob/living/simple_animal/void_soap_piece/proc/has_hand()
	return (BODY_ZONE_PRECISE_L_HAND in segments) || (BODY_ZONE_PRECISE_R_HAND in segments)

/// What this piece is called: its main segment, except a groin with a leg on it is the legs.
/mob/living/simple_animal/void_soap_piece/proc/part_name()
	if((BODY_ZONE_PRECISE_GROIN in segments) && ((BODY_ZONE_L_LEG in segments) || (BODY_ZONE_R_LEG in segments)))
		return "legs"
	return void_soap_zone_name(main_segment())

/mob/living/simple_animal/void_soap_piece/proc/main_segment()
	var/best
	for(var/seg in segments)
		if(!best || GLOB.void_soap_segment_order.Find(seg) < GLOB.void_soap_segment_order.Find(best))
			best = seg
	return best

/// Updates looks, name and abilities after the segments changed. Returns the mob that now stands for this piece.
/mob/living/simple_animal/void_soap_piece/proc/rebuild()
	var/datum/status_effect/washed_away/W = get_effect()
	if(!W)
		return src
	if(has_hand() != dextrous)
		return W.replace_piece(src)
	// Only a face can be recognised.
	var/mob/living/carbon/human/H = W.owner
	var/whose = (BODY_ZONE_HEAD in segments) ? H.real_name : H.void_soap_anon_name()
	name = "[whose]'s [part_name()]"
	real_name = name
	gender = H.gender // pronouns, and the target doll's click areas
	var/list/names = list()
	for(var/seg in segments)
		names += void_soap_zone_name(seg)
	desc = "[whose]'s disembodied [english_list(names)][can_crawl() ? ", moving about on its own" : ""]."
	// Only a head can talk.
	if(BODY_ZONE_HEAD in segments)
		REMOVE_TRAIT(src, TRAIT_MUTE, VOID_SOAP_TRAIT)
	else
		ADD_TRAIT(src, TRAIT_MUTE, VOID_SOAP_TRAIT)
	update_icon()
	return src

// A piece is drawn entirely from overlays, and the simple mob icon update wipes them (vore calls it after a swallow,
// so does resting and more). Always redraw the borrowed bodypart sprites instead.
/mob/living/simple_animal/void_soap_piece/update_icon()
	cut_overlays()
	var/datum/status_effect/washed_away/W = get_effect()
	if(W && !QDELETED(W.owner))
		var/old_box = "[pose_center_x],[pose_center_y],[pose_width],[pose_height]"
		add_overlay(build_images(W))
		if(old_box != "[pose_center_x],[pose_center_y],[pose_width],[pose_height]")
			transform = crawl_pose(lie_angle)

/// Borrows the real bodyparts' sprites for the segments this piece is made of.
/mob/living/simple_animal/void_soap_piece/proc/build_images(datum/status_effect/washed_away/W)
	. = list()
	if(BODY_ZONE_HEAD in segments)
		var/obj/item/bodypart/head/head = W.owner.get_bodypart(BODY_ZONE_HEAD)
		if(head)
			head.void_soap_force_draw = TRUE
			. += head.get_limb_icon(FALSE)
			head.void_soap_force_draw = FALSE
	// A loose waist or groin is cut from the body's torso sprite.
	var/low = 0
	var/high = 0
	var/list/bands
	for(var/section in GLOB.void_soap_torso_sections)
		if(!(section in segments))
			continue
		bands = bands || W.torso_bands()
		var/list/rows = bands?[section]
		if(rows)
			low = low ? min(low, rows[1]) : rows[1]
			high = max(high, rows[2])
	if(low)
		var/image/torso = W.torso_image()
		if(torso)
			void_soap_cut_rows(torso, low, high)
			. += torso
	if(BODY_ZONE_PRECISE_GROIN in segments)
		. += W.groin_overlays()
	// Whatever the body wears on this part (copies: the pictures below get moved about).
	for(var/key in W.worn_looks)
		for(var/list/entry as anything in W.worn_looks[key])
			if(entry[1] in segments)
				for(var/mutable_appearance/look as anything in entry[2])
					. += new /mutable_appearance(look)
	// A taur lower body is drawn on a higher layer than other skin, but counts as skin for placement.
	var/list/taur_images = list()
	for(var/limb_key in W.limbs)
		var/extremity = void_soap_extremity_of(limb_key)
		var/has_limb = (limb_key in segments)
		var/has_extremity = extremity && (extremity in segments)
		if(!has_limb && !has_extremity)
			continue
		var/obj/item/bodypart/BP = W.limbs[limb_key]
		if(QDELETED(BP))
			continue
		BP.void_soap_force_draw = TRUE
		var/list/images = BP.get_limb_icon(FALSE)
		BP.void_soap_force_draw = FALSE
		if(!length(images))
			continue
		if(istype(BP, /obj/item/bodypart/taur))
			taur_images += images
		if(!extremity || (has_limb && has_extremity))
			. += images
			continue
		// Pieces always face the front, where the hand or foot is the bottom of the limb sprite.
		var/is_arm = (limb_key in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
		var/end_rows = is_arm ? VOID_SOAP_HAND_ROWS : VOID_SOAP_FOOT_ROWS
		if(has_limb)
			void_soap_cut_limb_image(images[1], "limb", end_rows)
			for(var/image/I as anything in images)
				if(!is_arm || I.layer != -BP.aux_layer)
					. += I
		else
			void_soap_cut_limb_image(images[1], "end", end_rows)
			. += images[1]
	// Rest on the floor: shift everything so the lowest skin pixel sits near the bottom of the tile.
	var/lowest = 0
	for(var/image/I as anything in .)
		I.dir = SOUTH
		if(!(I.layer in list(-BODYPARTS_LAYER, -HANDS_PART_LAYER, -LEG_PART_LAYER)) && !(I in taur_images))
			continue
		var/row = void_soap_image_bottom(I)
		if(row && (!lowest || row < lowest))
			lowest = row
	if(lowest > 2)
		for(var/image/I as anything in .)
			I.pixel_y -= lowest - 2
	// Remember the drawn box, so the crawl pose can turn the piece about its own middle.
	var/left = 0
	var/bottom = 0
	var/right = 0
	var/top = 0
	var/found = FALSE
	for(var/image/I as anything in .)
		if(!(I.layer in list(-BODYPARTS_LAYER, -HANDS_PART_LAYER, -LEG_PART_LAYER)) && !(I in taur_images))
			continue
		var/list/box = void_soap_image_bounds(I)
		if(!box)
			continue
		var/l = box[1] - 1 + I.pixel_x
		var/b = box[2] - 1 + I.pixel_y
		var/r = box[3] + I.pixel_x
		var/t = box[4] + I.pixel_y
		if(!found)
			left = l
			bottom = b
			right = r
			top = t
			found = TRUE
		else
			left = min(left, l)
			bottom = min(bottom, b)
			right = max(right, r)
			top = max(top, t)
	pose_center_x = found ? ((left + right) / 2 - world.icon_size / 2) : 0
	pose_center_y = found ? ((bottom + top) / 2 - world.icon_size / 2) : 0
	pose_width = right - left
	pose_height = top - bottom
	// Parts that don't stand lean toward the middle of their tile instead of lying on its edge: a head with nothing
	// below it sits right in the middle, anything else goes halfway there.
	if(found && !can_stand())
		var/share = head_only() ? 1 : 0.5
		var/rise = -round(pose_center_y * share)
		if(share < 1)
			rise = max(rise, 0) // a part taller than its tile stays resting on the floor
		var/slide = -round(pose_center_x * share)
		for(var/image/I as anything in .)
			I.pixel_y += rise
			I.pixel_x += slide
		pose_center_y += rise
		pose_center_x += slide

/// TRUE for a head (with its neck, at most) and nothing else.
/mob/living/simple_animal/void_soap_piece/proc/head_only()
	if(!(BODY_ZONE_HEAD in segments))
		return FALSE
	for(var/seg in segments)
		if(!(seg in list(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_NECK)))
			return FALSE
	return TRUE

/// Every part can wiggle and squirm along.
/mob/living/simple_animal/void_soap_piece/proc/can_crawl()
	return TRUE

/// The SPD a piece crawls with. Speed needs something to pull or push with: a head or a foot without its leg only
/// squirms at the slowest pace, however much SPD it has.
/mob/living/simple_animal/void_soap_piece/proc/crawl_speed()
	if(can_stand())
		return STASPD
	for(var/seg in segments)
		if(seg in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAUR))
			return STASPD
	return 1

/mob/living/simple_animal/void_soap_piece/get_move_base_delay()
	if(can_stand() && !resting)
		// Walks like a person: the normal walk or run pace, slowed or sped by SPD.
		var/pace = (m_intent == MOVE_INTENT_RUN) ? CONFIG_GET(number/movedelay/run_delay) : CONFIG_GET(number/movedelay/walk_delay)
		return max(pace + (10 - STASPD) * SPEED_MOVSPD_MOD, world.tick_lag)
	return void_soap_crawl_delay(crawl_speed())

// Standing legs can lie down and get back up, as a person does (V, or the rest verbs). Nothing else stands, so nothing
// else lies down.
/mob/living/simple_animal/void_soap_piece/set_resting(rest, silent = TRUE)
	if(rest && !can_stand())
		return
	. = ..()
	update_move_intent_slowdown()
	var/new_angle = (resting && can_stand()) ? -90 : 0
	if(new_angle != lie_angle)
		lie_angle = new_angle
		animate(src, transform = crawl_pose(lie_angle), time = 2, easing = EASE_IN|EASE_OUT)

/mob/living/simple_animal/void_soap_piece/update_mobility(value_otherwise = TRUE)
	if(resting && !can_stand())
		resting = FALSE // lost what it stood on
	. = ..()
	// Lying legs still shuffle along, as a person crawls.
	if(resting && !stat && !IsUnconscious() && !IsParalyzed() && !IsStun() && !IsKnockdown() && !buckled)
		mobility_flags = MOBILITY_FLAGS_DEFAULT & ~MOBILITY_STAND

// Crawl speed comes only from the piece's own SPD (no extra simple mob penalty, running doesn't help).
/mob/living/simple_animal/void_soap_piece/update_move_intent_slowdown()
	add_movespeed_modifier(MOVESPEED_ID_MOB_WALK_RUN_CONFIG_SPEED, TRUE, 100, override = TRUE, multiplicative_slowdown = get_move_base_delay())

/// A groin on both legs (each with its foot), or on a taur lower body, stands and walks instead of dragging itself.
/mob/living/simple_animal/void_soap_piece/proc/can_stand()
	if(!(BODY_ZONE_PRECISE_GROIN in segments))
		return FALSE
	if(BODY_ZONE_TAUR in segments)
		return TRUE
	for(var/seg in list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT))
		if(!(seg in segments))
			return FALSE
	return TRUE

/// Pieces with a head, a torso section or a taur lower body have proper sprites for every side, so they face the way they go (players
/// will want to see the back). Limbs only look right from the front and turn their whole sprite instead.
/mob/living/simple_animal/void_soap_piece/proc/has_facing()
	return (BODY_ZONE_HEAD in segments) || (BODY_ZONE_TAUR in segments) || can_stand()

/// A waist or groin dragging itself along (not standing on legs): it turns to lead with its top.
/mob/living/simple_animal/void_soap_piece/proc/top_first()
	if(has_facing())
		return FALSE
	for(var/section in GLOB.void_soap_torso_sections)
		if(section in segments)
			return TRUE
	return FALSE

/// The piece turned by angle about its own middle. Lying sideways it drops to rest on the floor.
/mob/living/simple_animal/void_soap_piece/proc/crawl_pose(angle)
	var/matrix/M = matrix()
	M.Translate(-pose_center_x, -pose_center_y)
	M.Turn(angle)
	var/lying = (abs(angle) % 180 == 90) ? (pose_height - pose_width) / 2 : 0
	M.Translate(pose_center_x, pose_center_y - lying)
	if(pose_scale != 1)
		M.Scale(pose_scale)
	return M

/// Limb pieces point the way they crawl, hand or foot first (a taur lower body stays upright).
/mob/living/simple_animal/void_soap_piece/proc/crawl_turn(direction)
	if(BODY_ZONE_TAUR in segments)
		return
	var/new_angle = lie_angle
	if(direction & EAST)
		new_angle = -90
	else if(direction & WEST)
		new_angle = 90
	else if(direction & NORTH)
		new_angle = 180
	else if(direction & SOUTH)
		new_angle = 0
	if(top_first()) // drawn top up, where a limb is drawn hand or foot down
		new_angle = (new_angle == 180) ? 0 : (new_angle == 0 ? 180 : -new_angle)
	if(new_angle == lie_angle)
		return
	// Turn the short way, in small steps: a matrix animated straight through a half turn squeezes to nothing.
	var/turn = new_angle - lie_angle
	if(turn > 180)
		turn -= 360
	else if(turn <= -180)
		turn += 360
	var/steps = max(1, round(abs(turn) / 45))
	var/start = lie_angle
	lie_angle = new_angle
	for(var/i in 1 to steps)
		var/angle = start + turn * i / steps
		if(i == 1)
			animate(src, transform = crawl_pose(angle), time = 1, flags = ANIMATION_PARALLEL)
		else
			animate(transform = crawl_pose(angle), time = 1)

/mob/living/simple_animal/void_soap_piece/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(!isturf(loc))
		// Carried or swallowed: back upright.
		if(lie_angle)
			lie_angle = 0
			transform = crawl_pose(0)
		return
	if(isturf(OldLoc) && !pulledby && !throwing && can_crawl() && !has_facing())
		crawl_turn(get_dir(OldLoc, loc))
	// Running legs tire the person, as a person's sprint does; spent, they slow to a walk.
	var/datum/status_effect/washed_away/W = get_effect()
	if(W && !Forced && isturf(OldLoc) && !pulledby && !throwing && m_intent == MOVE_INTENT_RUN && can_stand() && !QDELETED(W.owner))
		stamina_add(2)
		if(W.owner.stamina >= W.owner.max_stamina || W.owner.energy <= 0)
			toggle_rogmove_intent(MOVE_INTENT_WALK)
	W?.close_far_storage()

// Pieces build their transform from scratch, so keep size changes as a separate scale.
/mob/living/simple_animal/void_soap_piece/update_transform(forcepixel, animate_offsets = FALSE, offset_time)
	if(resize == RESIZE_DEFAULT_SIZE)
		return
	pose_scale *= resize
	resize = RESIZE_DEFAULT_SIZE
	animate(src, transform = crawl_pose(lie_angle), time = 2, easing = EASE_IN|EASE_OUT)

// Limb sprites only look right from the front. A head has proper sprites for every side.
/mob/living/simple_animal/void_soap_piece/setDir(newdir)
	if(has_facing())
		return ..()
	return ..(SOUTH)

// A hand can still throw what it holds (R or the throw button).
/mob/living/simple_animal/void_soap_piece/proc/toggle_throw()
	if(!dextrous || stat)
		return
	in_throw_mode = !in_throw_mode
	if(hud_used?.throw_icon)
		hud_used.throw_icon.throwy = in_throw_mode
		hud_used.throw_icon.update_icon()
	to_chat(src, span_notice(in_throw_mode ? "I get ready to throw." : "I relax my grip."))

/mob/living/simple_animal/void_soap_piece/throw_item(atom/target, offhand = FALSE)
	. = ..()
	if(in_throw_mode)
		toggle_throw()
	if(!target || !isturf(loc) || istype(target, /atom/movable/screen))
		return
	var/obj/item/I = get_active_held_item()
	if(!I || (I.item_flags & ABSTRACT) || HAS_TRAIT(I, TRAIT_NODROP))
		return
	dropItemToGround(I, silent = TRUE)
	do_attack_animation(target, no_effect = TRUE)
	visible_message(span_danger("[src] flings [I]."), span_danger("I fling [I]."))
	log_message("has thrown [I]", LOG_ATTACK)
	// A part throws as far as its strength allows.
	I.safe_throw_at(target, max(1, round(I.throw_range * STASTR / 10)), I.throw_speed, src, spin = TRUE)
	changeNext_move(CLICK_CD_MELEE)
	playsound(get_turf(src), pick(PUNCHWOOSH), 60, FALSE)

/datum/keybinding/carbon/toggle_throw_mode/down(client/user)
	var/mob/living/simple_animal/void_soap_piece/P = user.mob
	if(istype(P))
		P.toggle_throw()
		return TRUE
	return ..()

/atom/movable/screen/throw_catch/Click()
	var/mob/living/simple_animal/void_soap_piece/P = usr
	if(istype(P))
		P.toggle_throw()
		return
	return ..()

// Food, drink and drugs given to a loose head go to the person (who has the stomach and blood).
/mob/living/simple_animal/void_soap_piece/attackby(obj/item/I, mob/living/user, params)
	var/datum/status_effect/washed_away/W = get_effect()
	if(W && (BODY_ZONE_HEAD in segments) && istype(I, /obj/item/reagent_containers) && user.used_intent?.type == INTENT_HELP)
		W.feeding_head = TRUE
		I.attack(W.owner, user)
		W.feeding_head = FALSE
		return TRUE
	return ..()

/mob/living/simple_animal/void_soap_piece/Destroy()
	QDEL_NULL(kick_intent)
	// Merged into an object by a consolidation rune: let the object go of us.
	if(isitem(loc))
		var/obj/item/merged_into = loc
		if(merged_into.mob_possession == src)
			merged_into.mob_possession = null
	var/datum/status_effect/washed_away/W = get_effect()
	// Real limbs and held things drop out first; the effect puts the limbs where they belong.
	var/turf/T = get_turf(src)
	for(var/obj/item/I in held_items)
		dropItemToGround(I, TRUE)
	for(var/obj/item/bodypart/BP in contents)
		if(T)
			BP.forceMove(T)
		else
			BP.moveToNullspace()
	if(W)
		W.piece_lost(src)
	return ..()

// A piece is part of the person: its hurts land on the real bodypart (the head is still on the body, so head
// wounds hurt the person directly; a loose limb carries its damage back when it is reattached). The piece itself
// never dies, so no part is ever lost through it.
/mob/living/simple_animal/void_soap_piece/adjustHealth(amount, updating_health = TRUE, forced = FALSE)
	return FALSE

/mob/living/simple_animal/void_soap_piece/adjustBruteLoss(amount, updating_health = TRUE, forced = FALSE)
	return hurt_part(amount, 0)

/mob/living/simple_animal/void_soap_piece/adjustFireLoss(amount, updating_health = TRUE, forced = FALSE)
	return hurt_part(0, amount)

/// The real bodypart this piece's damage lands on: the limb aimed at, if this piece has it; else the head, else its
/// first arm or leg (a hand or foot is part of its limb).
/mob/living/simple_animal/void_soap_piece/proc/damage_part(zone = hit_zone)
	var/datum/status_effect/washed_away/W = get_effect()
	if(!W)
		return null
	// The limb this hit already landed on (simple_limb_hit), for its damage and wound.
	if(zone && hit_limb && zone == hit_limb_zone && world.time == hit_limb_time && !QDELETED(hit_limb))
		return hit_limb
	if(zone)
		var/aimed = check_zone(zone)
		var/limb_key = (aimed in GLOB.void_soap_limb_zones) ? aimed : void_soap_limb_of(zone)
		if(limb_key && W.limbs[limb_key] && ((limb_key in segments) || (void_soap_extremity_of(limb_key) in segments)))
			return W.limbs[limb_key]
	if(BODY_ZONE_HEAD in segments)
		return W.owner.get_bodypart(BODY_ZONE_HEAD)
	var/list/held = list()
	for(var/seg in GLOB.void_soap_segment_order)
		if(!(seg in segments))
			continue
		var/limb_key = (seg in GLOB.void_soap_limb_zones) ? seg : void_soap_limb_of(seg)
		if(limb_key && W.limbs[limb_key])
			held |= W.limbs[limb_key]
	if(!length(held))
		return null
	// A blow aimed at a place this part doesn't have (a missed aim lands on the chest) hits any of its limbs.
	return zone ? pick(held) : held[1]

/mob/living/simple_animal/void_soap_piece/proc/hurt_part(brute, burn)
	var/obj/item/bodypart/BP = damage_part()
	hit_zone = null // used up: the wound roll after it is told the zone again
	if(!BP)
		return FALSE
	if(brute > 0 || burn > 0)
		. = BP.receive_damage(max(brute, 0), max(burn, 0))
	if(brute < 0 || burn < 0)
		if(BP.owner)
			. = BP.heal_damage(max(-brute, 0), max(-burn, 0), 0)
		else
			// heal_damage() needs an owner; a loose limb heals directly.
			BP.brute_dam = round(max(BP.brute_dam + min(brute, 0), 0), DAMAGE_PRECISION)
			BP.burn_dam = round(max(BP.burn_dam + min(burn, 0), 0), DAMAGE_PRECISION)
			. = BP.update_bodypart_damage_state()
	var/datum/status_effect/washed_away/W = get_effect()
	W?.owner?.updatehealth() // loose limbs still count towards the person's health

// Pieces have no life of their own. Something that kills a piece outright (an animal form dying with its caster)
// kills the person. Gibbing just loses the piece; its parts go back into the bar.
// Every hit path on a simple mob (weapons, fists, bites, kicks, animals, arrows, thrown things) rolls its wounds here.
/mob/living/simple_animal/void_soap_piece/simple_woundcritroll(bclass = BCLASS_BLUNT, dam, mob/living/user, zone_precise = BODY_ZONE_CHEST, silent = FALSE, crit_message = FALSE, obj/item/weapon, penfactor = PEN_NONE, part_mult = 1)
	var/datum/status_effect/washed_away/W = get_effect()
	var/obj/item/bodypart/BP = damage_part(hit_zone || zone_precise)
	if(!W || !BP || !bclass || !dam)
		return FALSE
	return W.wound_part(BP, bclass, dam, user, weapon, src)

// A weapon hit only rolls wounds on a simple mob marked for them. A part is marked just for the hit (marked for good,
// it would bleed from blood of its own; its bleeding is the person's, see wound_part).
/mob/living/simple_animal/void_soap_piece/attacked_by(obj/item/I, mob/living/user)
	if(!get_effect() || HAS_TRAIT(src, TRAIT_SIMPLE_WOUNDS))
		return ..()
	ADD_TRAIT(src, TRAIT_SIMPLE_WOUNDS, VOID_SOAP_TRAIT)
	. = ..()
	REMOVE_TRAIT(src, TRAIT_SIMPLE_WOUNDS, VOID_SOAP_TRAIT)

// Simple mobs fold every aimed zone into "body" before the damage lands; remember the real one for this hit.
// The hit is named after the limb it lands on ("in the right leg"), not "the body".
/mob/living/simple_animal/void_soap_piece/simple_limb_hit(zone)
	hit_limb = null
	var/obj/item/bodypart/BP = damage_part(zone)
	hit_zone = zone
	hit_limb = BP
	hit_limb_zone = zone
	hit_limb_time = world.time
	return BP ? BP.name : ..()


/mob/living/simple_animal/void_soap_piece/death(gibbed)
	if(gibbed)
		return
	var/datum/status_effect/washed_away/W = get_effect()
	if(W && !QDELETED(W.owner) && W.owner.stat != DEAD)
		W.owner.death()

// Simple mobs ignore blindness; a loose head with both eyes washed must not see.
/mob/living/simple_animal/void_soap_piece/become_blind(source)
	var/was_blind = HAS_TRAIT(src, TRAIT_BLIND)
	ADD_TRAIT(src, TRAIT_BLIND, source)
	if(!was_blind)
		update_blindness()

/mob/living/simple_animal/void_soap_piece/set_item_sprite(obj/item/mob_item/orb)
	orb.icon_state = null
	var/icon/picture = void_soap_button_icon(src)
	if(picture)
		orb.icon = picture
		orb.overlays = list()
	else
		orb.icon = null
		orb.overlays = overlays.Copy()

// Help-intent clicks between your own parts join them.
/mob/living/simple_animal/void_soap_piece/UnarmedAttack(atom/A, proximity)
	if(isitem(A) && isturf(A.loc) && !dextrous && (BODY_ZONE_HEAD in segments))
		mouth_pick_up(A)
		return
	if(A == src && used_intent?.type == INTENT_HELP)
		var/datum/status_effect/washed_away/W = get_effect()
		var/mob/living/carbon/human/body = W?.owner
		if(istype(body))
			body.check_for_injuries(src)
			return
	if(isliving(A) && used_intent?.type == INTENT_HELP && void_soap_try_join(src, A))
		return
	// A part that can stand fights by kicking; a loose head with its mouth bites (aim at the mouth to bite with both).
	if(isliving(A) && used_intent?.type != INTENT_HELP)
		if(can_bite_with_mouth() && (!can_stand() || zone_selected == BODY_ZONE_PRECISE_MOUTH))
			try_bite(A)
			return
		if(can_stand())
			try_kick(A)
			return
	return ..()

/// TRUE if this part is the head and its mouth hasn't been washed away.
/mob/living/simple_animal/void_soap_piece/proc/can_bite_with_mouth()
	var/datum/status_effect/washed_away/W = get_effect()
	return W && (BODY_ZONE_HEAD in segments) && !(BODY_ZONE_PRECISE_MOUTH in W.zones)

/// A loose head's bite. The person's bite (bite.dm) needs a person biting, so this is its plain core: one bite,
/// damage from the head's own STR, through armor, onto the limb aimed at. No grab-and-chew.
/mob/living/simple_animal/void_soap_piece/proc/try_bite(mob/living/target)
	var/datum/status_effect/washed_away/W = get_effect()
	if(!W || target == src || !target.Adjacent(src) || incapacitated() || IsPetrified())
		return FALSE
	if(!can_bite_with_mouth())
		to_chat(src, span_warning("I have no mouth to bite with."))
		return FALSE
	if(HAS_TRAIT(src, TRAIT_NO_BITE) || HAS_TRAIT(W.owner, TRAIT_NO_BITE))
		to_chat(src, span_warning("I can't bite."))
		return FALSE
	if(!QDELETED(W.owner) && !get_location_accessible(W.owner, BODY_ZONE_PRECISE_MOUTH) && !HAS_TRAIT(W.owner, TRAIT_BITERHELM))
		to_chat(src, span_warning("My mouth is blocked."))
		return FALSE
	// Parts carry the soap's own pacifism (no weapons in loose hands); only the person's own counts here.
	if(HAS_TRAIT_NOT_FROM(src, TRAIT_PACIFISM, VOID_SOAP_TRAIT) || HAS_TRAIT(W.owner, TRAIT_PACIFISM))
		to_chat(src, span_warning("I don't want to harm [target]!"))
		return FALSE
	changeNext_move(CLICK_CD_MELEE)
	face_atom(target)
	var/datum/intent/bite/bitten = new()
	if(target.checkdefense(bitten, src))
		return FALSE
	var/damage = 10 * (STASTR / 20)
	if(HAS_TRAIT(src, TRAIT_STRONGBITE) || HAS_TRAIT(W.owner, TRAIT_STRONGBITE))
		damage *= 2
	do_attack_animation_simple(target, ATTACK_EFFECT_BITE)
	playsound(src, 'sound/gore/flesh_eat_01.ogg', 50, FALSE, -2)
	if(!iscarbon(target))
		target.apply_damage(damage, BRUTE)
		target.visible_message(span_danger("[src] bites [target]!"), span_userdanger("[src] bites me!"))
		log_combat(src, target, "bit")
		return TRUE
	var/mob/living/carbon/C = target
	var/def_zone = zone_selected
	switch(def_zone)
		if(BODY_ZONE_PRECISE_R_EYE, BODY_ZONE_PRECISE_L_EYE, BODY_ZONE_PRECISE_SKULL)
			def_zone = BODY_ZONE_HEAD
		if(BODY_ZONE_PRECISE_MOUTH)
			def_zone = BODY_ZONE_PRECISE_NECK
		if(BODY_ZONE_PRECISE_STOMACH)
			def_zone = BODY_ZONE_CHEST
	var/obj/item/bodypart/affecting = C.get_bodypart(check_zone(def_zone))
	if(!affecting)
		to_chat(src, span_warning("Nothing to bite."))
		return FALSE
	C.next_attack_msg.Cut()
	var/armor_block = C.run_armor_check(def_zone, "stab", armor_penetration = PEN_NONE, blade_dulling = BCLASS_BITE, damage = damage)
	if(C.apply_damage(damage, BRUTE, def_zone, armor_block, src))
		affecting.bodypart_attacked_by(BCLASS_BITE, damage, src, def_zone, crit_message = TRUE)
		playsound(C, "smallslash", 50, FALSE, -1)
	else
		C.next_attack_msg += VISMSG_ARMOR_BLOCKED
	C.visible_message(span_danger("[src] bites [C]'s [parse_zone(def_zone)]![C.next_attack_msg.Join()]"), \
		span_userdanger("[src] bites my [parse_zone(def_zone)]![C.next_attack_msg.Join()]"))
	C.next_attack_msg.Cut()
	log_combat(src, C, "bit")
	return TRUE

// A body with no mouth (washed away, or the head off somewhere) can't bite.
/datum/intent/bite/on_mmb(atom/target, mob/living/user, params)
	if(user?.void_soap_lacks(BODY_ZONE_PRECISE_MOUTH))
		to_chat(user, span_warning("I have no mouth to bite with."))
		return
	return ..()

// The kick from kick.dm, with a piece as the kicker (the human kick needs a human kicker).
/mob/living/simple_animal/void_soap_piece/try_kick(atom/A)
	if(!can_stand())
		to_chat(src, span_warning("I need legs under me to kick."))
		return FALSE
	if(!can_kick(A))
		return FALSE
	if(!kick_intent)
		kick_intent = new INTENT_KICK(src)
	changeNext_move(CLICK_CD_MELEE)
	face_atom(A)
	SEND_SIGNAL(src, COMSIG_MOB_ON_KICK)
	playsound(src, pick(PUNCHWOOSH), 100, FALSE, -1)
	do_attack_animation_simple(A, visual_effect_icon = kick_intent.animname)
	var/atom/target = A
	if(isturf(A))
		for(var/mob/living/M in A)
			if(M != src)
				target = M
				break
	if(isliving(target))
		var/mob/living/M = target
		sleep(kick_intent.swingdelay)
		if(QDELETED(src) || QDELETED(M) || !M.Adjacent(src) || incapacitated(ignore_restraints = TRUE))
			return FALSE
		if(M.checkmiss(src))
			return FALSE
		SEND_SIGNAL(M, COMSIG_MOB_KICKED)
		if(M.checkdefense(kick_intent, src))
			return FALSE
		SEND_SIGNAL(M, COMSIG_MOB_KICKED_SUCCESSFUL, src)
		if(ishuman(M))
			kick_person(M)
		else
			M.onkick(src)
	else
		target.onkick(src)
	OffBalance(3 SECONDS)
	return TRUE

/// Kick damage, from the piece's own STR the way a person's punch is.
/mob/living/simple_animal/void_soap_piece/get_punch_dmg()
	var/damage = UNARMED_DAMAGE_DEFAULT
	if(STASTR >= 11)
		damage += damage * (min(STASTR, STRENGTH_SOFTCAP) - 10) * STRENGTH_MULT
	else if(STASTR <= 9)
		damage = max(damage - damage * (10 - STASTR) * 0.1, 1)
	return damage

/// A kick landing on a person: a stomp if they're down on this tile, otherwise a shove back a tile that knocks them
/// down if they're blocked, worn out or off balance.
/mob/living/simple_animal/void_soap_piece/proc/kick_person(mob/living/carbon/human/target)
	var/damage = get_punch_dmg()
	var/stander = (target.mobility_flags & MOBILITY_STAND)
	var/verb_used = "kicks"
	if(!get_dist(src, target))
		if(stander)
			to_chat(src, span_warning("I'm too close to get a good kick in."))
			return
		damage *= 1.4
		verb_used = "stomps"
	else
		var/turf/old_turf = target.loc
		var/shove_dir = get_dir(src, old_turf)
		ADD_TRAIT(target, TRAIT_KICKED, "kick")
		target.Move(get_step(old_turf, shove_dir), shove_dir)
		REMOVE_TRAIT(target, TRAIT_KICKED, "kick")
		var/blocked = (target.loc == old_turf) && stander && !target.is_shove_knockdown_blocked() && !target.buckled
		if(blocked || (stander && target.stamina >= target.max_stamina) || target.IsOffBalanced())
			target.Knockdown(blocked ? SHOVE_KNOCKDOWN_SOLID : 100)
			target.drop_all_held_items()
			verb_used = "kicks down"
	var/selzone = zone_selected || BODY_ZONE_CHEST
	var/obj/item/bodypart/affecting = target.get_bodypart(check_zone(selzone)) || target.get_bodypart(BODY_ZONE_CHEST)
	var/armor_block = target.run_armor_check(selzone, "blunt", blade_dulling = BCLASS_BLUNT, damage = damage)
	target.next_attack_msg.Cut()
	if(!target.apply_damage(damage, BRUTE, affecting, armor_block))
		target.next_attack_msg += VISMSG_ARMOR_BLOCKED
	else if(affecting)
		affecting.bodypart_attacked_by(BCLASS_BLUNT, damage, src, selzone)
	target.visible_message(span_danger("[src] [verb_used] [target]![target.next_attack_msg.Join()]"), \
		span_danger("I'm kicked by [src]![target.next_attack_msg.Join()]"), span_hear("I hear a kick!"), COMBAT_MESSAGE_RANGE, src)
	target.next_attack_msg.Cut()
	playsound(target, verb_used == "stomps" ? 'sound/combat/hits/kick/stomp.ogg' : 'sound/combat/hits/kick/kick.ogg', 100, TRUE, -1)
	target.lastattacker = real_name
	target.lastattackerckey = ckey
	target.lastattacker_weakref = WEAKREF(src)
	log_combat(src, target, "kicked")

/mob/living/simple_animal/void_soap_piece/attack_hand(mob/living/carbon/human/M)
	if(M?.used_intent?.type == INTENT_HELP && void_soap_try_join(M, src))
		return
	// Anyone else picks a part up with a help click and an empty hand; dragging it onto yourself opens its menu instead.
	if(M?.used_intent?.type == INTENT_HELP && !M.get_active_held_item() && get_effect() && can_be_held(M))
		mob_try_pickup(M)
		return
	return ..()

/mob/living/simple_animal/void_soap_piece
	/// Set during a drag, so dragging a part onto yourself only opens its menu and doesn't also scoop it up.
	var/void_soap_dragging = FALSE

/mob/living/simple_animal/void_soap_piece/MouseDrop(atom/over)
	void_soap_dragging = TRUE
	. = ..()
	void_soap_dragging = FALSE

/mob/living/simple_animal/void_soap_piece/can_be_held(mob/by)
	if(void_soap_dragging)
		return FALSE
	return ..()

/// One of the player's parts reaches for another. Returns TRUE if it was handled (joined or refused).
/proc/void_soap_try_join(mob/living/reaching, mob/living/target)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(reaching)
	if(!W || void_soap_effect_of(target) != W)
		return FALSE
	if(!W.aimed_at_loose_part(reaching, target))
		void_soap_pick_up(reaching, target)
		return TRUE
	void_soap_fit_together(reaching, target)
	return TRUE

/// Two of the player's parts press together and join, if they fit.
/proc/void_soap_fit_together(mob/living/reaching, mob/living/target)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(reaching)
	if(!W)
		return
	if(!W.can_join(reaching, target))
		var/list/both = W.segments_of(reaching) + W.segments_of(target)
		if((BODY_ZONE_HEAD in both) && !(BODY_ZONE_PRECISE_NECK in both))
			to_chat(reaching, span_warning("There's no neck to hold it on."))
		else
			to_chat(reaching, span_warning("Those don't fit together."))
		return
	reaching.visible_message(span_notice("[reaching] presses against [target], trying to fit back together..."), vision_distance = 1)
	if(!do_after(reaching, 2 SECONDS, needhand = FALSE, target = target))
		return
	if(QDELETED(W) || !W.can_join(reaching, target))
		return
	reaching.visible_message(span_notice("[reaching] and [target] settle back together."), vision_distance = 1)
	W.join(reaching, target)

// A body with no working hand still presses against its own parts to fit them back together.
/mob/living/carbon/human/UnarmedAttack(atom/A, proximity, params)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(src)
	if(W && isliving(A) && A != src && void_soap_effect_of(A) == W && used_intent?.type == INTENT_HELP && !has_active_hand())
		void_soap_fit_together(src, A)
		return
	return ..()

/mob/living
	/// Set while this mob uses the Vore Player verb, so eating one of its own washed-away parts is meant.
	var/void_soap_meant_vore = FALSE

/mob/living/vore_player()
	void_soap_meant_vore = TRUE
	. = ..()
	void_soap_meant_vore = FALSE

// Pulling a grabbed part of yourself onto another part of yourself fits them together, instead of swallowing it.
/mob/living/vore_attackby(obj/item/I, mob/user)
	var/obj/item/grabbing/G = I
	if(istype(G) && isliving(G.grabbed) && G.grabbed != src)
		var/datum/status_effect/washed_away/W = void_soap_effect_of(G.grabbed)
		if(W && void_soap_effect_of(src) == W && void_soap_effect_of(user) == W)
			void_soap_fit_together(src, G.grabbed)
			return TRUE
	return ..()

/// Picks up one of your own parts that doesn't fit where you pressed it.
/proc/void_soap_pick_up(mob/living/reaching, mob/living/target)
	if(!target.can_be_held(reaching))
		to_chat(reaching, span_warning("That's too big to pick up. To fit back together, aim at the loose part."))
		return
	if(ishuman(reaching))
		target.mob_try_pickup(reaching)
		return
	var/mob/living/simple_animal/void_soap_piece/P = reaching
	if(!istype(P) || !P.dextrous)
		to_chat(reaching, span_warning("Those don't fit together, and I have no hand to pick it up with."))
		return
	if(P.get_active_held_item())
		to_chat(reaching, span_warning("My hand is full!"))
		return
	if(!do_after(P, 2 SECONDS, needhand = FALSE, target = target))
		return
	if(QDELETED(target) || P.get_active_held_item() || !P.Adjacent(target))
		return
	var/obj/item/mob_item/orb = target.become_item()
	if(orb)
		P.put_in_active_hand(orb)

/mob/living/simple_animal/void_soap_piece/proc/try_hand_reattach(mob/living/target, mob/living/user)
	var/datum/status_effect/washed_away/W = get_effect()
	if(!W || void_soap_effect_of(target) != W)
		to_chat(user, span_warning("[src] doesn't belong to [target]."))
		return
	// Help, or a held item's plain "use" (what a carried part offers in the hand).
	if(!(user.used_intent?.type in list(INTENT_HELP, /datum/intent/use)))
		to_chat(user, span_warning("I need a gentler touch for this."))
		return
	if(!W.can_join(src, target))
		to_chat(user, span_warning("[src] doesn't fit there."))
		return
	user.visible_message(span_notice("[user] presses [src] back against [target]..."), span_notice("I press [src] back against [target]..."), vision_distance = 1)
	if(!do_after(user, 3 SECONDS, target = target))
		return
	if(QDELETED(W) || !(src in W.pieces) || !W.can_join(src, target))
		return
	user.visible_message(span_notice("[src] settles back onto [target]."), vision_distance = 1)
	log_admin("[key_name(user)] reattached [key_name(W.owner)]'s loose [part_name()] by hand.")
	W.join(src, target)

// A scooped part (size scaling's pickup) used on its own person goes back on the same way, before the click can count
// as feeding it to them.
/mob/living/vore_attackby(obj/item/I, mob/user)
	var/mob/living/simple_animal/void_soap_piece/P = istype(I, /obj/item/holder) ? void_soap_carried_mob(I) : null
	if(istype(P) && isliving(user) && P.get_effect() && void_soap_effect_of(src) == P.get_effect())
		P.try_hand_reattach(src, user)
		return TRUE
	return ..()

// Using a carried piece on another part of its owner puts it back.
/obj/item/mob_item/attack(mob/living/M, mob/living/user)
	var/mob/living/simple_animal/void_soap_piece/P = stored_mob
	if(istype(P))
		P.try_hand_reattach(M, user)
		return
	return ..()

/// A button that shifts the player into one part, drawn as that part. Its target is the part (it goes when the part
/// does, and redraws when the part's look changes).
/datum/action/void_soap_part
	name = "Shift"
	desc = "Move my focus to this part of my washed-away body."
	check_flags = NONE
	button_icon = null
	button_icon_state = null
	var/datum/weakref/effect_ref
	/// The piece's picture, drawn once. Buttons are remade whenever the parts change, so it never goes stale.
	var/icon/cached_picture

/datum/action/void_soap_part/New(mob/living/part, datum/status_effect/washed_away/W)
	..(part)
	effect_ref = WEAKREF(W)
	name = "Shift my focus into my [W.part_label(part)]"

/datum/action/void_soap_part/Trigger(trigger_flags)
	. = ..()
	if(!.)
		return
	var/datum/status_effect/washed_away/W = effect_ref?.resolve()
	W?.shift_to(target)

/datum/action/void_soap_part/apply_button_icon(atom/movable/screen/movable/action_button/current_button, force = FALSE)
	current_button.icon = null
	current_button.icon_state = null

/datum/action/void_soap_part/apply_button_overlay(atom/movable/screen/movable/action_button/current_button, force = FALSE)
	var/mob/living/part = target
	if(!istype(part))
		return
	current_button.cut_overlays()
	var/mob/living/simple_animal/void_soap_piece/piece = part
	if(istype(piece))
		if(!cached_picture)
			cached_picture = void_soap_button_icon(piece)
		var/icon/flat = cached_picture
		if(flat)
			var/mutable_appearance/picture = mutable_appearance(flat)
			picture.plane = FLOAT_PLANE
			picture.layer = FLOAT_LAYER
			current_button.add_overlay(picture)
		return
	var/mutable_appearance/look = new(part)
	look.plane = FLOAT_PLANE
	look.layer = FLOAT_LAYER
	look.dir = SOUTH
	look.alpha = 255
	look.color = null
	look.pixel_x = 0
	look.pixel_y = 0
	look.pixel_w = 0
	look.pixel_z = 0
	look.transform = matrix()
	current_button.add_overlay(look)

/proc/cmp_void_soap_layer(image/a, image/b)
	return a.layer - b.layer

/// A loose part drawn upright, cropped to what is drawn and fitted into the middle of a 32x32 button.
/proc/void_soap_button_icon(mob/living/simple_animal/void_soap_piece/P)
	var/datum/status_effect/washed_away/W = P.get_effect()
	if(!W)
		return null
	// Lay the part's images onto a canvas with room around the tile, lowest layer first.
	var/icon/flat = icon('icons/effects/alphacolors.dmi', "white")
	flat.Scale(96, 96)
	flat.DrawBox(null, 1, 1, 96, 96)
	var/list/images = P.build_images(W)
	sortTim(images, GLOBAL_PROC_REF(cmp_void_soap_layer))
	for(var/image/I as anything in images)
		if(!I.icon || I.alpha == 0)
			continue
		// Flattened one picture at a time, so colour matrices and each picture's own overlays come out right.
		var/icon/layer_icon = getFlatIcon(I, SOUTH, no_anim = TRUE)
		if(layer_icon)
			flat.Blend(layer_icon, ICON_OVERLAY, 33 + I.pixel_x, 33 + I.pixel_y)
	var/list/box = void_soap_icon_bounds(flat)
	if(!box)
		return null
	flat.Crop(box[1], box[2], box[3], box[4])
	var/width = box[3] - box[1] + 1
	var/height = box[4] - box[2] + 1
	var/scale = min(32 / width, 32 / height, 1)
	var/new_width = max(1, round(width * scale))
	var/new_height = max(1, round(height * scale))
	flat.Scale(new_width, new_height)
	var/icon/button = icon('icons/effects/alphacolors.dmi', "white")
	button.Scale(32, 32)
	button.DrawBox(null, 1, 1, 32, 32)
	button.Blend(flat, ICON_OVERLAY, round((32 - new_width) / 2) + 1, round((32 - new_height) / 2) + 1)
	return button

// ---------------------------------------------------------------------------
// Vore
// ---------------------------------------------------------------------------

/// Called from vore_sanity_checks. Returns TRUE/FALSE to decide, or null to let the normal checks run.
/// Any part can be the predator: bellies are a catch-all, not just a stomach. A part the player isn't in has no mind,
/// which vore would treat as "anyone may eat it": instead it follows the player's own prefs, and counts as AFK only if
/// they are.
/proc/void_soap_vore_check(mob/living/user, mob/living/prey, mob/living/pred)
	// Your own parts meeting fit back together, never swallow each other by accident (stumbling, grabs, carrying).
	// Eating your own part takes the Vore Player verb on purpose.
	var/datum/status_effect/washed_away/own = void_soap_effect_of(prey)
	if(own && void_soap_effect_of(pred) == own && !user?.void_soap_meant_vore)
		if(own.can_join(prey, pred))
			pred.visible_message(span_notice("[prey] and [pred] settle back together."), vision_distance = 1)
			own.join(prey, pred)
		return FALSE
	var/datum/status_effect/washed_away/W = void_soap_effect_of(prey)
	if(!W)
		return null
	var/mob/living/player = W.get_player()
	if(prey == player)
		return null // the player is right here: normal checks
	var/devourable = player.client?.prefs_vr ? player.client.prefs_vr.devourable : W.owner.devourable
	if(!devourable)
		to_chat(user, span_notice("They aren't able to be devoured."))
		log_and_message_admins("attempted to devour [key_name_admin(prey)] (a washed-away part) against their prefs", user)
		return FALSE
	if(prey.absorbed || pred.absorbed)
		to_chat(user, span_warning("They aren't in a state to be devoured."))
		return FALSE
	if(!W.owner.can_be_afk_prey && (!player.client || player.away_from_keyboard))
		to_chat(user, span_notice("The prey prefers not to be eaten while AFK"))
		return FALSE
	if(!pred.can_be_afk_pred && (!pred.scene_client() || pred.scene_player().away_from_keyboard))
		to_chat(user, span_notice(user == pred ? "You aren't set as being able to pred while AFK" : "The predator prefers not to be fed while AFK"))
		return FALSE
	return TRUE

/// Moves everyone inside one part's bellies into the matching (same-named) bellies of another, so nobody is lost when
/// parts merge or a piece goes away.
/// TRUE if inner is outer or sits somewhere inside it.
/proc/void_soap_inside(atom/inner, atom/outer)
	for(var/atom/A = inner; A; A = A.loc)
		if(A == outer)
			return TRUE
	return FALSE

/proc/void_soap_hand_over_bellies(mob/living/from, mob/living/destination)
	if(!from || !LAZYLEN(from.vore_organs))
		return
	for(var/obj/belly/B as anything in from.vore_organs)
		for(var/atom/movable/AM as anything in B.contents.Copy())
			if(destination && void_soap_inside(destination, AM))
				AM.forceMove(from.drop_location()) // can't go into its own stomach
				continue
			var/obj/belly/into
			if(destination && !QDELETED(destination))
				for(var/obj/belly/candidate as anything in destination.vore_organs)
					if(candidate.name == B.name)
						into = candidate
						break
				into = into || destination.vore_selected
			if(into)
				B.transfer_contents(AM, into, silent = TRUE)
			else
				AM.forceMove(from.drop_location())

// ---------------------------------------------------------------------------
// OOC Escape
// ---------------------------------------------------------------------------

/// Called from escapeOOC(). Returns TRUE if there was washed-away state to undo.
/mob/living/proc/void_soap_ooc_escape()
	var/datum/status_effect/washed_away/W = void_soap_effect_of(src)
	if(!W)
		return FALSE
	log_and_message_admins("[key_name(src)] used the OOC escape button to undo being washed away by void soap.", src)
	var/obj/item/void_soap/bar = W.get_bar()
	bar?.forget_consent(mind)
	W.restore_everything()
	return TRUE

// ---------------------------------------------------------------------------
// Other magic meeting a washed person
// ---------------------------------------------------------------------------

// Regrowth: a limb the soap holds still exists, so nothing grows a second one.
/mob/living/carbon/regenerate_limb(limb_zone, noheal)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W?.holds_limb(limb_zone))
		if(world.time >= W.regrow_notices[limb_zone])
			W.regrow_notices[limb_zone] = world.time + 30 SECONDS
			to_chat(W.get_player(), span_notice("My [parse_zone(limb_zone)] tingles. It's still out there, somewhere."))
		return 0
	return ..()

// Species change would swap out every bodypart, including the ones the soap is holding.
/mob/living/carbon/human/set_species(datum/species/mrace, icon_update = TRUE, datum/preferences/pref_load = null)
	if(has_status_effect(/datum/status_effect/washed_away))
		to_chat(void_soap_effect_of(src).get_player(), span_warning("The soap's magic holds my shape."))
		return
	return ..()

// A limb really cut off (combat, surgery, a shattered statue...) is no longer the soap's business.
/obj/item/bodypart/drop_limb(special)
	var/mob/living/carbon/human/was_owner = owner
	var/datum/status_effect/washed_away/lent_by = was_owner?.has_status_effect(/datum/status_effect/washed_away)
	if(lent_by?.proxy_limb == src)
		return FALSE // a loose limb isn't attached to anything
	. = ..()
	if(!ishuman(was_owner))
		return
	var/datum/status_effect/washed_away/W = was_owner.has_status_effect(/datum/status_effect/washed_away)
	if(W && !W.moving_limbs)
		W.limb_cut_off(src)

// A washed-away part can't be cut off: a loose limb (only lent its owner while a hit's wounds are worked out), or the
// head while it is washed away or loose (it never leaves the body for real).
/obj/item/bodypart/dismember(dam_type = BRUTE, bclass = BCLASS_CUT, mob/living/user, zone_precise = src.body_zone, damage = 0, vorpal = FALSE, skip_checks = FALSE)
	var/datum/status_effect/washed_away/W = owner?.has_status_effect(/datum/status_effect/washed_away)
	if(W && (W.proxy_limb == src || (body_zone == BODY_ZONE_HEAD && !W.on_body(BODY_ZONE_HEAD))))
		return FALSE
	return ..()

// Limbs the soap has off the body are still yours: their damage and their bleeding count.
/mob/living/carbon/human/getBruteLoss()
	. = ..()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W)
		for(var/obj/item/bodypart/BP as anything in W.loose_limbs())
			. += BP.brute_dam

/mob/living/carbon/human/getFireLoss()
	. = ..()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W)
		for(var/obj/item/bodypart/BP as anything in W.loose_limbs())
			. += BP.burn_dam

/mob/living/carbon/human/get_bleed_rate()
	. = ..()
	if(!blood_volume || IsPetrified() || (NOBLOOD in dna?.species?.species_traits))
		return
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W)
		W.body_bleed = .
		for(var/limb_key in W.loose_bleed)
			. += W.loose_bleed[limb_key]

// Witch and Dendor shapes end the soap: every part comes back, then the whole body changes.
/obj/effect/proc_holder/spell/targeted/shapeshift/Shapeshift(mob/living/caster)
	return ..(void_soap_whole_again(caster))

/obj/effect/proc_holder/spell/targeted/shapeshift/dendor_touched/Shapeshift(mob/living/caster)
	return ..(void_soap_whole_again(caster))

/// Ends the soap on whoever caster is part of and returns the body (caster itself if it isn't washed).
/proc/void_soap_whole_again(mob/living/caster)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(caster)
	if(!W || QDELETED(W.owner))
		return caster
	var/mob/living/carbon/human/body = W.owner
	void_soap_tear_free(body)
	return body

// Druid and werewolf forms grow a whole new body: they tear free of the soap, and every part comes back first.
/mob/living/carbon/human/wildshape_transformation(shapepath, list/allowed_equipment, list/disallowed_equipment, grant_devotion = TRUE)
	void_soap_tear_free(src)
	return ..()

/mob/living/carbon/human/werewolf_transform()
	void_soap_tear_free(src)
	return ..()

// A murkling reshaping its ooze pulls every part back out of the void first, then the body changes.
/datum/action/cooldown/spell/murkling_shapeshift/cast(atom/cast_on)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(owner)
	if(!W || QDELETED(W.owner))
		return ..()
	var/mob/living/carbon/human/body = W.owner
	if(!istype(body.dna?.species, /datum/species/ooze))
		return FALSE
	var/from_part = (owner != body)
	void_soap_tear_free(body, "My ooze surges through the void, and draws me back together.")
	if(from_part)
		perform_murkling_shapeshift(body)
		return TRUE
	return ..()

// The druid's spell cast from a loose part: everything comes back first, then the body changes.
/obj/effect/proc_holder/spell/self/wildshape/cast(list/targets, mob/living/carbon/human/user = usr)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(user)
	if(W && user != W.owner && !QDELETED(W.owner))
		var/mob/living/carbon/human/body = W.owner
		void_soap_tear_free(body)
		user = body
	return ..(targets, user)

/proc/void_soap_tear_free(mob/living/carbon/human/H, message = "The power of nature reaches through the void, and renders me whole.")
	var/datum/status_effect/washed_away/W = H?.has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		return
	to_chat(W.get_player(), span_notice(message))
	W.restore_everything()

#undef VOID_SOAP_FILTER
#undef VOID_SOAP_FULLSCREEN
#undef VOID_SOAP_SENSE_TRAIT
#undef VOID_SOAP_MASK_SIZE
#undef VOID_SOAP_MASK_OFFSET
#undef VOID_SOAP_SNAP_RANGE
#undef VOID_SOAP_FEEL_RANGE
#undef VOID_SOAP_FOOT_ROWS
#undef VOID_SOAP_HAND_ROWS

// A washed-out brain can't make sense of writing.
/mob/living/carbon/human/is_literate()
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W && (BODY_ZONE_PRECISE_SKULL in W.zones))
		return FALSE
	return ..()

// Trying to read with a washed-out brain just gets drool.
/mob/living/carbon/human/can_read(obj/O, silent = FALSE)
	var/datum/status_effect/washed_away/W = has_status_effect(/datum/status_effect/washed_away)
	if(W && (BODY_ZONE_PRECISE_SKULL in W.zones))
		if(!silent)
			visible_message(span_notice("[src] drools."))
		return FALSE
	return ..()

// A carried part goes back on the floor the moment it leaves the hand, so the normal throw has nothing left to throw.
// Set it down, then throw the part itself.
/mob/living/carbon/throw_item(atom/target, offhand = FALSE)
	var/obj/item/held = offhand ? get_inactive_held_item() : get_active_held_item()
	var/mob/living/piece = void_soap_carried_mob(held)
	if(!istype(piece, /mob/living/simple_animal/void_soap_piece) || !target || !isturf(loc) || istype(target, /atom/movable/screen))
		return ..()
	SEND_SIGNAL(src, COMSIG_MOB_THROW, target)
	throw_mode_off()
	dropItemToGround(held, silent = TRUE)
	// A scoop on the floor only lets go of its creature on its next tick: let go now.
	if(!QDELETED(piece) && !isturf(piece.loc) && isturf(loc) && piece.loc == held)
		piece.forceMove(loc)
	if(QDELETED(piece) || !isturf(piece.loc))
		return
	do_attack_animation(target, no_effect = TRUE)
	visible_message(span_danger("[src] throws [piece]."), span_danger("I toss [piece]."))
	log_message("has thrown [piece]", LOG_ATTACK)
	var/mob/living/simple_animal/void_soap_piece/thrown_piece = piece
	thrown_piece.thrown_aim = zone_selected
	piece.safe_throw_at(target, 4, 1, src, force = move_force)
	changeNext_move(CLICK_CD_MELEE)
	playsound(get_turf(src), pick(PUNCHWOOSH), 60, FALSE)

// ---------------------------------------------------------------------------
// Digestion: void magic, nobody dies of it
// ---------------------------------------------------------------------------

/// Called from the vore digestion code. A washed person's part, or a player digested by anyone the soap is working
/// on, dissolves into the soap instead of being digested away. Returns TRUE if it did (digestion stops there).
/// force = digestion is finishing now (instant digest, death handling); otherwise only once the part is worn out.
/// TRUE if digesting this mob in that belly is void magic: it's a washed part, or a player eaten by a washed pred.
/// Void prey feed nobody and dissolve into the soap instead of dying.
/mob/living/proc/void_soap_void_prey(obj/belly/B)
	if(void_soap_effect_of(src))
		return TRUE
	if(!ishuman(src) || !(mind || key) || !B?.owner || IsPetrified())
		return FALSE
	var/mob/living/carbon/human/H = src
	if(H.stored_mob)
		return FALSE
	var/datum/status_effect/washed_away/pred_effect = void_soap_effect_of(B.owner)
	return !!pred_effect?.get_bar()

/mob/living/proc/void_soap_digest(obj/belly/B, force = FALSE)
	if(!void_soap_void_prey(B))
		return FALSE
	var/datum/status_effect/washed_away/W = void_soap_effect_of(src)
	if(!W)
		var/datum/status_effect/washed_away/pred_effect = void_soap_effect_of(B.owner)
		var/obj/item/void_soap/bar = pred_effect.get_bar()
		if(!force && getActualFuckingHealth() > 0)
			return FALSE
		W = apply_status_effect(/datum/status_effect/washed_away, bar)
		if(!W || QDELETED(W))
			return FALSE
		bar.washed_mobs |= WEAKREF(src)
		log_admin("[key_name(B.owner)] digested [key_name(src)] into void soap (the pred is washed away).")
	else if(!force && !W.part_worn_out(src))
		return FALSE
	W.dissolve(src, B)
	return TRUE

/// TRUE once digestion has done all it can to a part: the body is out cold, a piece's bodypart is ruined.
/datum/status_effect/washed_away/proc/part_worn_out(mob/living/M)
	if(M == owner)
		return owner.getActualFuckingHealth() <= 0 // vore's measure: brute and burn on the bodyparts count too
	var/mob/living/simple_animal/void_soap_piece/P = M
	var/obj/item/bodypart/BP = P.damage_part()
	return !BP || BP.get_damage() >= BP.max_damage

/// A part dissolves into the soap: healed of its digestion damage and put in the bar, whole.
/datum/status_effect/washed_away/proc/dissolve(mob/living/M, obj/belly/B)
	var/what
	M.digestion_in_progress = FALSE
	if(M == owner)
		what = "body"
		var/mob/living/carbon/human/H = owner
		for(var/obj/item/bodypart/BP as anything in H.bodyparts)
			BP.heal_damage(BP.brute_dam, BP.burn_dam, updating_health = FALSE)
		owner.setOxyLoss(0, FALSE)
		owner.setToxLoss(0, FALSE)
		owner.setCloneLoss(0, FALSE)
		owner.updatehealth()
		busy = TRUE
		for(var/seg in body_segments())
			zones[seg] = TRUE
		busy = FALSE
	else
		var/mob/living/simple_animal/void_soap_piece/P = M
		what = P.part_name()
		for(var/seg in P.segments)
			// A hand or foot's damage sits on its arm or leg.
			var/limb_key = (seg in GLOB.void_soap_limb_zones) ? seg : void_soap_limb_of(seg)
			var/obj/item/bodypart/BP = (seg == BODY_ZONE_HEAD) ? owner.get_bodypart(BODY_ZONE_HEAD) : (limb_key && limbs[limb_key])
			if(!BP)
				continue
			if(BP.owner)
				BP.heal_damage(BP.brute_dam, BP.burn_dam)
			else // heal_damage() needs an owner; a loose limb heals directly
				BP.brute_dam = 0
				BP.burn_dam = 0
				BP.update_bodypart_damage_state()
			zones[seg] = TRUE
		busy = TRUE
		remove_piece(P)
		busy = FALSE
		owner.updatehealth()
	var/message = span_warning("[owner.real_name]'s [what] dissolves, swirling away into the void.")
	if(B?.owner)
		to_chat(B.owner, message)
	var/mob/living/player = get_player()
	if(player && player != B?.owner)
		to_chat(player, message)
	log_admin("[key_name(owner)]'s [what] dissolved into void soap while being digested[B?.owner ? " by [key_name(B.owner)]" : ""].")
	sync()

// ---------------------------------------------------------------------------
// Sex actions (called from one-line hooks in the sex code)
// ---------------------------------------------------------------------------

/// TRUE if user can reach one of target's loose parts (next to it, or carrying it), so a sex session with target may
/// go on without being next to the body. Which actions work is decided per location by void_soap_erp_location().
/proc/void_soap_erp_reach(mob/living/user, mob/living/target)
	if(!user || !target)
		return FALSE
	// One of the user's own loose parts (a washed user runs scenes from their parts) touching the target.
	if(user.has_status_effect(/datum/status_effect/washed_away) && void_soap_reaches(user, target, FALSE))
		return TRUE
	var/datum/status_effect/washed_away/W = target.has_status_effect(/datum/status_effect/washed_away)
	if(!W)
		return FALSE
	for(var/mob/living/simple_animal/void_soap_piece/P as anything in W.pieces)
		if(void_soap_reaches(user, P, FALSE))
			return TRUE
	return FALSE

/// TRUE if user is touching the piece: carrying it, on its tile, or (unless same_tile is needed) next to it.
/proc/void_soap_can_touch(mob/living/user, mob/living/piece, same_tile)
	var/turf/user_turf = get_turf(user)
	var/turf/piece_turf = get_turf(piece)
	if(!user_turf || !piece_turf)
		return FALSE
	if(void_soap_carrier_item(piece) && user.is_holding(piece.loc))
		return TRUE
	if(user_turf == piece_turf)
		return TRUE
	return !same_tile && get_dist(user_turf, piece_turf) <= 1 && user.Adjacent(piece)

/// Can a sex action reach this location on target? Null = the normal rules decide (target isn't washed, or the
/// location is on the body and user is there). FALSE = it's in the soap, or on a part user can't reach. TRUE = it's on a
/// loose part user is touching: actions there go through to the person.
/proc/void_soap_erp_location(mob/living/user, mob/living/target, location, datum/sex_action/action)
	var/datum/status_effect/washed_away/W = target?.has_status_effect(/datum/status_effect/washed_away)
	if(!W || !location)
		return null
	var/key = W.target_key(location)
	if(!key)
		return null
	if(key in W.zones)
		return FALSE // washed away
	var/mob/living/holder = W.holder_of((key in GLOB.void_soap_sense_zones) ? BODY_ZONE_HEAD : key)
	if(!holder)
		return FALSE
	if(user == target && islist(GLOB.void_soap_self_probe))
		GLOB.void_soap_self_probe += holder
	// Building the panel's action list (once, when it opens): parts move, so list what's out of reach right now too.
	// The panel's live check (can_perform) greys out what can't be done yet.
	if(GLOB.void_soap_listing_menu)
		return holder == target ? null : TRUE
	if(holder == target)
		if(user != target && !void_soap_reaches(user, target, FALSE) && !(isbelly(user.loc) && (user.loc == target.loc || user.loc in target.vore_organs)))
			return FALSE // reaching a loose part doesn't reach the body
		return null
	if(user == target)
		// Your own loose part works with whoever the scene is with, if it's touching them (with yourself: touching
		// another of your parts).
		var/mob/living/partner = void_soap_scene_partner(user, action)
		. = partner ? void_soap_part_touches(holder, partner, action?.check_same_tile) : FALSE
	else
		. = void_soap_reaches(user, holder, action?.check_same_tile)
	if(. && islist(GLOB.void_soap_seen_holders))
		GLOB.void_soap_seen_holders |= holder

/// Collects the parts (body included) a washed person's action on themselves uses (see void_soap_self_partner).
GLOBAL_VAR(void_soap_self_probe)

/// Can a washed person do a partner action on themselves? Yes when the soap has them in pieces and the action is done
/// between different parts that are touching: a loose head can suck its own body off, loose legs give it a footjob.
/// Asked by void_soap_self_check (below), for the partner actions the soap opens up. The action is asked again to see which parts it checks:
/// - checks landing on two different parts: allowed, if the loose ones touch another part used;
/// - one check, on a loose part: allowed if that part touches the rest of you (the other side wasn't checked);
/// - everything on one part (the body, or a loose head kissing its own mouth): refused, as without the soap.
/proc/void_soap_self_partner(mob/living/user, datum/sex_action/action)
	if(islist(GLOB.void_soap_self_probe))
		return TRUE // the asking-again below: let it past this check, to its location checks
	var/datum/status_effect/washed_away/W = user?.has_status_effect(/datum/status_effect/washed_away)
	if(!W || !length(W.pieces) || !action)
		return FALSE
	var/listing = GLOB.void_soap_listing_menu
	GLOB.void_soap_self_probe = list()
	var/ok = listing ? action.shows_on_menu(user, user) : action.can_perform(user, user)
	var/list/used = GLOB.void_soap_self_probe
	GLOB.void_soap_self_probe = null
	if(!ok || !length(used))
		return FALSE
	var/list/parts = uniqueList(used)
	if(length(parts) == 1)
		var/mob/living/only = parts[1]
		if(only == W.owner || length(used) > 1)
			return FALSE
		return listing || void_soap_part_touches(only, user, FALSE)
	if(listing)
		return TRUE // the panel's live check decides whether the parts are touching yet
	// Every loose part used has to be touching another of the parts used.
	for(var/mob/living/part as anything in parts)
		if(part == W.owner)
			continue
		var/touching = FALSE
		for(var/mob/living/other as anything in parts)
			if(other != part && void_soap_can_touch(part, other, FALSE))
				touching = TRUE
				break
		if(!touching)
			return FALSE
	return TRUE

/// TRUE in a scene with yourself while the soap has you in pieces: poses (who lies down, who stands) don't apply, since
/// the parts aren't one shape.
/proc/void_soap_self_scene(mob/living/user, mob/living/target)
	if(user != target)
		return FALSE
	var/datum/status_effect/washed_away/W = user?.has_status_effect(/datum/status_effect/washed_away)
	return W && length(W.pieces)

// Partner actions between your own parts. These actions refuse user == target; in a scene with yourself while in pieces,
// the soap's version of their checks runs instead (void_soap_self_check), without that refusal or the lying/standing
// poses. Messages, sounds and effects are still the real action's. Anyone else: the action's own checks.
// The ones here are those your parts can do to each other: your loose head's mouth on your body (or your body's mouth on
// a loose groin), your groin in your own loose head's mouth or on your face, your breasts and feet on your own groin.
// Two holes, or a mouth on itself, still need someone else.

/// The checks of a partner action done between your own parts: its organs, its locks (only when performing), and the
/// places it uses (a list in places = any one of them). Which parts those places are on decides it (void_soap_self_partner).
/proc/void_soap_self_check(datum/sex_action/action, mob/living/carbon/human/user, list/organs, list/locks, list/places)
	if(!void_soap_self_partner(user, action))
		return FALSE
	for(var/organ in organs)
		if(!user.getorganslot(organ))
			return FALSE
	for(var/lock in locks)
		if(action.check_sex_lock(user, lock))
			return FALSE
	for(var/place in places)
		if(islist(place))
			var/reached = FALSE
			for(var/option in place)
				if(action.check_location_accessible(user, user, option, TRUE))
					reached = TRUE
					break
			if(!reached)
				return FALSE
		else if(!action.check_location_accessible(user, user, place, TRUE))
			return FALSE
	return TRUE

/datum/sex_action/oral/blowjob/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS), null, list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/blowjob/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS), list(ORGAN_SLOT_PENIS, BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/cunnilingus/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_VAGINA), null, list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/cunnilingus/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_VAGINA), list(ORGAN_SLOT_VAGINA, BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/rimming/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, null, list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/rimming/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, list(ORGAN_SLOT_ANUS, BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/suck_balls/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_TESTICLES), null, list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/suck_balls/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_TESTICLES), list(ORGAN_SLOT_TESTICLES, BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/crotch_nuzzle/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, null, list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/crotch_nuzzle/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, list(BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/suck_nipples/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_BREASTS), null, list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/suck_nipples/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_BREASTS), list(ORGAN_SLOT_BREASTS, BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/armpit_nuzzle/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, null, list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/armpit_nuzzle/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, list(BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/oral/foot_lick/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, null, list(BODY_ZONE_PRECISE_MOUTH, list(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)))

/datum/sex_action/oral/foot_lick/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, list(BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_PRECISE_MOUTH, list(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)))

/datum/sex_action/miscellaneous/tonguebath/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, null, list(BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_CHEST))

/datum/sex_action/miscellaneous/tonguebath/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, list(BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_CHEST))

// Its double-penis version asks this one.
/datum/sex_action/sex/throat/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS), null, list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/sex/throat/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS), list(ORGAN_SLOT_PENIS), list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/sex/boobjob/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS, ORGAN_SLOT_BREASTS), null, list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_CHEST))

/datum/sex_action/sex/boobjob/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS, ORGAN_SLOT_BREASTS), list(ORGAN_SLOT_PENIS), list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_CHEST))

/datum/sex_action/sex/other/boobjob/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS, ORGAN_SLOT_BREASTS), null, list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_CHEST))

/datum/sex_action/sex/other/boobjob/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS, ORGAN_SLOT_BREASTS), list(ORGAN_SLOT_PENIS), list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_CHEST))

/datum/sex_action/sex/other/boobsmother/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_BREASTS), null, list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/sex/other/boobsmother/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_BREASTS), null, list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/miscellaneous/facesitting/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_VAGINA), null, list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/miscellaneous/facesitting/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_VAGINA), list(ORGAN_SLOT_VAGINA, BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/miscellaneous/facesitting_anal/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, null, list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/miscellaneous/facesitting_anal/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, null, list(ORGAN_SLOT_ANUS, BODY_ZONE_PRECISE_MOUTH), list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_MOUTH))

/datum/sex_action/sex/footjob/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS), null, list(BODY_ZONE_PRECISE_GROIN, list(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)))

/datum/sex_action/sex/footjob/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS), list(ORGAN_SLOT_PENIS), list(BODY_ZONE_PRECISE_GROIN, list(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)))

/datum/sex_action/sex/other/footjob/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS), null, list(BODY_ZONE_PRECISE_GROIN, list(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)))

/datum/sex_action/sex/other/footjob/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_PENIS), list(ORGAN_SLOT_PENIS), list(BODY_ZONE_PRECISE_GROIN, list(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)))

/datum/sex_action/miscellaneous/stompjob/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_TESTICLES), null, list(BODY_ZONE_PRECISE_GROIN, list(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)))

/datum/sex_action/miscellaneous/stompjob/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!void_soap_self_scene(user, target))
		return ..()
	return void_soap_self_check(src, user, list(ORGAN_SLOT_TESTICLES), list(ORGAN_SLOT_TESTICLES), list(BODY_ZONE_PRECISE_GROIN, list(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)))

/// The other one in user's scene: the session's target if user runs it, its user if user is its target. Prefers the
/// session running this action. Null if user is in no scene.
/proc/void_soap_scene_partner(mob/living/user, datum/sex_action/action)
	var/mob/living/found
	for(var/datum/sex_session/S as anything in GLOB.sex_sessions)
		var/mob/living/other = (S.user == user) ? S.target : ((S.target == user) ? S.user : null)
		if(!other)
			continue
		if(action && S.current_action == action.type)
			return other
		found ||= other
	return found

/// TRUE if a loose part is touching person: the body or any of their loose parts (not counting itself).
/proc/void_soap_part_touches(mob/living/holder, mob/living/person, same_tile)
	var/list/spots = list(person)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(person)
	if(W)
		spots = list(W.owner) + W.pieces
	for(var/mob/living/spot as anything in spots)
		if(spot != holder && !QDELETED(spot) && void_soap_can_touch(holder, spot, same_tile))
			return TRUE
	return FALSE

/// Collects the loose parts a location check reached while void_soap_seen_parts() is asking.
GLOBAL_VAR(void_soap_seen_holders)

/// The loose parts (of either person) that the action between user and target is done with.
/proc/void_soap_seen_parts(datum/sex_action/action, mob/living/user, mob/living/target)
	. = list()
	if(!length(GLOB.void_soap_effects) || !action || !user || !target)
		return
	if(!void_soap_effect_of(user) && !void_soap_effect_of(target))
		return
	// Asking the action again which locations it needs shows which loose parts they are on.
	GLOB.void_soap_seen_holders = list()
	action.can_perform(user, target)
	. = GLOB.void_soap_seen_holders
	GLOB.void_soap_seen_holders = null

/// The loose part of the other person that user's running action works on, or null (not on a loose part).
/proc/void_soap_effect_spot(datum/sex_action/action, mob/living/user)
	if(!length(GLOB.void_soap_effects))
		return null
	for(var/datum/sex_session/S as anything in GLOB.sex_sessions)
		if(S.user != user || S.current_action != action.type)
			continue
		var/datum/status_effect/washed_away/W = void_soap_effect_of(S.target)
		if(!W)
			return null
		for(var/mob/living/part as anything in void_soap_seen_parts(action, user, S.target))
			if(void_soap_effect_of(part) == W)
				return part
		return null
	return null

/// While an action is performed: person -> the loose part of theirs it's done with, so its sounds come from there.
GLOBAL_VAR(void_soap_sound_spots)

/proc/void_soap_sound_spots_begin(datum/sex_action/action, mob/living/user, mob/living/target)
	GLOB.void_soap_sound_spots = null
	var/list/spots
	for(var/mob/living/part as anything in void_soap_seen_parts(action, user, target))
		var/datum/status_effect/washed_away/W = void_soap_effect_of(part)
		if(!W || QDELETED(W.owner) || (W.owner != user && W.owner != target) || (W.owner in spots))
			continue
		if(!spots)
			spots = list()
		spots[W.owner] = part
	GLOB.void_soap_sound_spots = spots

/proc/void_soap_sound_spots_end()
	GLOB.void_soap_sound_spots = null

/// Where a sound played during an ERP action comes from (hooked into playsound): the loose part it's done with, for
/// sounds at a person. Voices keep their own rule (see void_soap_voice_origin).
/proc/void_soap_sound_source(atom/source, soundin)
	var/list/spots = GLOB.void_soap_sound_spots
	if(!source || !spots?[source])
		return source
	var/soundfile = istype(soundin, /sound) ? "[soundin:file]" : "[soundin]"
	if(findtext(soundfile, "sound/vo"))
		return source
	return spots[source]

// Hearts and "Plap!" show on the loose part being worked on, not on the body.
/datum/sex_action/show_sex_effects(mob/living/carbon/human/user)
	var/atom/spot = void_soap_effect_spot(src, user)
	if(!spot)
		return ..()
	for(var/i in 1 to rand(1, 3))
		if(!user.cmode)
			new /obj/effect/temp_visual/heart/sex_effects(get_turf(spot))
		else
			new /obj/effect/temp_visual/heart/sex_effects/red_heart(get_turf(spot))

/datum/sex_action/do_onomatopoeia(mob/living/carbon/human/user)
	var/atom/spot = void_soap_effect_spot(src, user)
	if(!spot)
		return ..()
	spot.balloon_alert_to_viewers("Plap!", x_offset = rand(-15, 15), y_offset = rand(0, 25))

// Right-click menus are off for players, so scenes start from the IC tab verb or by dragging yourself onto someone.
// A player in a loose part gets the verb too, and the whole person runs the scene with the window on that part.
/mob/living/simple_animal/void_soap_piece/verb/void_soap_open_erp()
	set name = "Open ERP panel"
	set category = "IC"
	set src = usr
	if(void_soap_effect_of(src))
		void_soap_erp_menu(src)

// The people's verb also lists everyone reached through washed parts, when any are involved.
/mob/living/carbon/human/open_erp()
	if(!void_soap_erp_involved(src))
		return ..()
	void_soap_erp_menu(src)

// A player in a loose part dragging themself onto someone starts a scene, as with a person.
/mob/living/carbon/human/MiddleMouseDrop_T(atom/movable/dragged, mob/living/user)
	var/mob/living/simple_animal/void_soap_piece/P = user
	if(istype(P) && dragged == user && !user.mmb_intent && P.get_effect())
		var/datum/status_effect/washed_away/W = P.get_effect()
		if(void_soap_reaches(W.owner, src, FALSE))
			void_soap_erp_start(user, W.owner, src)
		return
	return ..()

// A part thrown at its own person, aimed at where it goes, lands back on.
/mob/living/simple_animal/void_soap_piece/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	var/aim = thrown_aim
	thrown_aim = null
	var/datum/status_effect/washed_away/W = get_effect()
	var/mob/living/target = hit_atom
	if(W && aim && isliving(target) && void_soap_effect_of(target) == W && (W.target_key(aim) in segments) && W.can_join(src, target))
		target.visible_message(span_notice("[src] lands back on [target] and settles into place."), vision_distance = 3)
		log_admin("[key_name(throwingdatum?.thrower)] threw [key_name(W.owner)]'s loose [part_name()] back on.")
		W.join(src, target)
		return
	return ..()

// Dragging yourself onto a loose part someone holds (its icon in their hand) reaches the part itself.
/obj/item/mob_item/MiddleMouseDrop_T(atom/movable/dragged, mob/living/user)
	if(istype(stored_mob, /mob/living/simple_animal/void_soap_piece))
		return stored_mob.MiddleMouseDrop_T(dragged, user)
	return ..()

/obj/item/holder/MiddleMouseDrop_T(atom/movable/dragged, mob/living/user)
	if(istype(held_mob, /mob/living/simple_animal/void_soap_piece))
		return held_mob.MiddleMouseDrop_T(dragged, user)
	return ..()

/// The person who runs a scene for this mob: the body, for one of its loose parts.
/proc/void_soap_scene_actor(mob/living/M)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(M)
	return W ? W.owner : M

/// The loose head a washed person's voice sound (sound/vo) comes from, or null to play it as normal.
/proc/void_soap_voice_origin(mob/user, soundfile)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(user)
	if(!W || !ishuman(user) || !findtext(soundfile, "sound/vo") || W.on_body(BODY_ZONE_HEAD))
		return null
	return W.piece_with(BODY_ZONE_HEAD)

/// TRUE if a washed person's voice sound has no head to come from (it's in the soap).
/proc/void_soap_voice_muted(mob/user, soundfile)
	var/datum/status_effect/washed_away/W = void_soap_effect_of(user)
	if(!W || !ishuman(user) || !findtext(soundfile, "sound/vo") || W.on_body(BODY_ZONE_HEAD))
		return FALSE
	return !W.piece_with(BODY_ZONE_HEAD)

/// TRUE if washed parts matter to who M can reach: M is washed, or a washed part is next to M or in M's hands.
/proc/void_soap_erp_involved(mob/living/M)
	if(void_soap_effect_of(M))
		return TRUE
	for(var/mob/living/simple_animal/void_soap_piece/P in view(1, M))
		return TRUE
	return length(void_soap_held_pieces(M)) > 0

/// The loose parts M is carrying in their hands.
/proc/void_soap_held_pieces(mob/living/M)
	. = list()
	for(var/obj/item/I in M?.held_items)
		var/mob/living/simple_animal/void_soap_piece/P = void_soap_carried_mob(I)
		if(istype(P))
			. += P

/// The mob carried in a held item: the soap's own pickup (mob_item) or a scoop (size scaling's holder).
/proc/void_soap_carried_mob(obj/item/I)
	if(istype(I, /obj/item/mob_item))
		var/obj/item/mob_item/orb = I
		return orb.stored_mob
	if(istype(I, /obj/item/holder))
		var/obj/item/holder/scoop = I
		return scoop.held_mob

/// The item M is being carried in, if it's being carried.
/proc/void_soap_carrier_item(mob/living/M)
	var/obj/item/I = M?.loc
	if(istype(I) && void_soap_carried_mob(I) == M)
		return I

/// The ERP target list for viewer (the mob the player is in), with everyone reached through washed parts.
/proc/void_soap_erp_menu(mob/living/viewer)
	var/mob/living/carbon/human/actor = void_soap_scene_actor(viewer)
	if(!istype(actor) || viewer.stat || actor.stat)
		to_chat(viewer, span_warning("I can't do that right now."))
		return
	if(actor.IsSleeping())
		to_chat(viewer, span_warning("You can't do that while sleeping."))
		return
	var/list/spots = list(viewer)
	var/datum/status_effect/washed_away/own = void_soap_effect_of(viewer)
	if(own)
		spots |= own.owner
		spots |= own.pieces
	var/list/choices = list()
	for(var/mob/living/spot as anything in spots)
		if(QDELETED(spot) || !get_turf(spot))
			continue
		for(var/mob/living/M in view(1, spot) + void_soap_held_pieces(spot))
			var/mob/living/carbon/human/person = void_soap_scene_actor(M)
			if(istype(person))
				choices |= person
	for(var/mob/living/carbon/human/person as anything in choices)
		var/client/C = person.scene_client()
		if(person != actor && !C?.prefs?.sexable)
			choices -= person
	if(!length(choices))
		to_chat(viewer, span_warning("There are no valid targets in range."))
		return
	var/mob/living/carbon/human/choice = tgui_input_list(viewer, "Who would you like to ERP with?", "ERP Panel", choices)
	if(!choice || QDELETED(viewer) || QDELETED(actor) || QDELETED(choice))
		return
	if(choice != actor && !void_soap_reaches(actor, choice, FALSE) && !void_soap_erp_reach(actor, choice))
		to_chat(viewer, span_warning("\The [choice] is too far away."))
		return
	void_soap_erp_start(viewer, actor, choice)

/// Starts (or reopens) actor's scene with target, the window shown to viewer.
/proc/void_soap_erp_start(mob/living/viewer, mob/living/carbon/human/actor, mob/living/carbon/human/target)
	if(!(actor.can_do_sex && target.can_do_sex))
		to_chat(viewer, span_warning("I can't do this."))
		return
	var/client/C = target.scene_client()
	if(target != actor && !C?.prefs?.sexable)
		to_chat(viewer, span_warning("[target] doesn't wish to be touched. (Their ERP preference under options)"))
		return
	if(target.IsPetrified() && !target.is_petrified_sensitive())
		to_chat(viewer, span_warning("[target] is not sensitive to that while petrified."))
		return
	var/datum/sex_session/session = actor.start_sex_session(target)
	if(session && viewer != actor)
		session.ui_interact(viewer)

/// The person a scene window shown to this mob acts for: the body, when the window is on one of its loose parts.
/proc/void_soap_scene_body(mob/M)
	var/mob/living/simple_animal/void_soap_piece/P = M
	if(istype(P))
		var/datum/status_effect/washed_away/W = P.get_effect()
		if(W?.owner)
			return W.owner
	return M

/// TRUE while a scene panel builds its list of actions (see void_soap_erp_location).
GLOBAL_VAR_INIT(void_soap_listing_menu, FALSE)

// A scene window on a loose part shows and acts for the whole person.
/datum/sex_session/ui_static_data(mob/user)
	var/washed = void_soap_effect_of(src.user) || void_soap_effect_of(target)
	if(washed)
		GLOB.void_soap_listing_menu = TRUE
	. = ..(void_soap_scene_body(user))
	GLOB.void_soap_listing_menu = FALSE

/datum/sex_session/ui_data(mob/user)
	return ..(void_soap_scene_body(user))

/// TRUE if user, or (for a washed user) any of their loose parts, is touching M.
/proc/void_soap_reaches(mob/living/user, mob/living/M, same_tile)
	if(void_soap_can_touch(user, M, same_tile))
		return TRUE
	var/datum/status_effect/washed_away/UW = user?.has_status_effect(/datum/status_effect/washed_away)
	if(UW)
		for(var/mob/living/simple_animal/void_soap_piece/P as anything in UW.pieces)
			if(P != M && void_soap_can_touch(P, M, same_tile))
				return TRUE
	return FALSE

/mob/living/simple_animal/void_soap_piece/MiddleMouseDrop_T(atom/movable/dragged, mob/living/user)
	var/datum/status_effect/washed_away/W = get_effect()
	if(!W || QDELETED(W.owner) || user.mmb_intent || dragged != user)
		return ..()
	if(ishuman(user))
		return W.owner.MiddleMouseDrop_T(dragged, user)
	// A player in a loose part dragging themself onto a loose part: their own (a scene with themself) or someone else's.
	var/datum/status_effect/washed_away/own = void_soap_effect_of(user)
	if(!own || QDELETED(own.owner))
		return ..()
	if(own == W || void_soap_reaches(own.owner, W.owner, FALSE))
		void_soap_erp_start(user, own.owner, W.owner)
