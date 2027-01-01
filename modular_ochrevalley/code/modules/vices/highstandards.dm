/datum/charflaw/highstandards
	name = "High Standards" //The Vice itself
	desc = "Some would be fine with subpar equipment and cleanliness, but not I! I find the prospect quite dreadful, really, alongside trudging through swampy waters and dealing with poor beds..."
	ui_fa_icon = "thumbs-down"

/datum/charflaw/highstandards/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_HIGH_STANDARDS, TRAIT_GENERIC)

/datum/charflaw/veryhighstandards
	name = "Very High Standards" //The Vice itself
	desc = "It's not enough  to keep gear well maintained and make sure I don't get too dirty, I can only have the finest of replacements for the gear I've learned to use. DISCLAIMER: This means ANY item you can equip on your body normally will activate this if it fails the quality check."
	ui_fa_icon = "thumbs-down"

/datum/charflaw/veryhighstandards/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_VERYHIGH_STANDARDS, TRAIT_GENERIC)

