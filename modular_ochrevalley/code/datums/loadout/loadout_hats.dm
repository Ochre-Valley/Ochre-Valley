/datum/loadout_item/courtphysician_hat
	name = "Sanguine Hat"
	path = /obj/item/clothing/head/roguetown/courtphysician
	sort_category = "Hats"

/datum/loadout_item/widewitch
	name = "Wide Witch Hat"
	path = /obj/item/clothing/head/roguetown/widewitchhat
	sort_category = "Hats"

/obj/item/clothing/head/roguetown/widewitchhat
	name = "wide witch hat"
	desc = "Large enough to make sure you can look imposing while casting even the most basic magics."
	icon_state = "witchhat"
	item_state = "witchhat"
	detail_tag = "_detail"
	dynamic_hair_suffix = "+generic"
	armor = ARMOR_CLOTHING
	icon = 'modular_ochrevalley/icons/roguetown/clothing/head.dmi'
	mob_overlay_icon = 'modular_ochrevalley/icons/roguetown/clothing/onmob/64x64/head.dmi'
	bloody_icon = 'icons/effects/blood64.dmi'
	worn_x_dimension = 64
	worn_y_dimension = 64
	color = CLOTHING_WHITE
	detail_color = CLOTHING_BLACK
	sewrepair = TRUE
	resistance_flags = FIRE_PROOF

/obj/item/clothing/head/roguetown/widewitchhat/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/clothing/head/roguetown/widewitchhat/update_icon()
	cut_overlays()
	if(get_detail_tag())
		var/mutable_appearance/pic = mutable_appearance(icon(icon, "[get_detail_state(icon_state)][detail_tag]"))
		pic.appearance_flags = RESET_COLOR
		if(get_detail_color())
			pic.color = get_detail_color()
		add_overlay(pic)
