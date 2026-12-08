/datum/sprite_accessory/wings/moth/monarch_colorable
	name = "Monarch (colorable)"
	icon = 'modular_ochrevalley/icons/mob/sprite_accessory/wings/moth_wings.dmi'
	icon_state = "monarch_color"

/datum/sprite_accessory/wings/ochre/
	icon = 'modular_ochrevalley/icons/mob/sprite_accessory/wings/wings.dmi'

/datum/sprite_accessory/wings/ochre/wingarms_speckles
	icon_state = "wingarms_speckles"
	name = "harpy wings, speckled"
	color_keys = 2
	color_key_names = list("Wings","Speckles")
	relevant_layers = list(BODY_FRONT_LAYER)

/datum/sprite_accessory/wings/ochre/wingarms_2tone
	icon_state = "wingarms_2tone"
	name = "harpy wings, 2 tone"
	color_keys = 2
	color_key_names = list("One","Two")
	relevant_layers = list(BODY_FRONT_LAYER)

/datum/sprite_accessory/wings/ochre/speckled_tricolor
	icon_state = "shadow_tricolor"
	name = "large speckled leather wings, tricolor, sparkling"
	color_keys = 3
	color_key_names = list("Outline","Membrane","Sparkles")

/datum/sprite_accessory/wings/ochre/mantis_m
	name = "Mantis (Male)"
	icon_state = "mantis_m"
	color_keys = 2
	color_key_names = list("Tibia","Coxa-femur")
	relevant_layers = list(BODY_FRONT_LAYER)

/datum/sprite_accessory/wings/ochre/mantis_f /// The unfortunate consequences of basesprites lacking cohesion
	name = "Mantis (Fem)"
	icon_state = "mantis_f"
	color_keys = 2
	color_key_names = list("Tibia","Coxa-femur")
	relevant_layers = list(BODY_FRONT_LAYER)

/datum/sprite_accessory/wings/ochre/spider_m
	name = "Spider (Male)"
	icon_state = "spider_m"
	can_hide = TRUE
	color_keys = 2
	color_key_names = list("Legs","Stripes")

/datum/sprite_accessory/wings/ochre/spider_f /// The unfortunate consequences of basesprites lacking cohesion
	name = "Spider (Fem)"
	icon_state = "spider_f"
	can_hide = TRUE
	color_keys = 2
	color_key_names = list("Legs","Stripes")

/datum/sprite_accessory/wings/wide/ochre
	icon = 'modular_ochrevalley/icons/mob/sprite_accessory/wings/wings_wide.dmi'

/datum/sprite_accessory/wings/wide/ochre/harpywings_bat_noneckfluff
	name = "Harpy (Bat) (No Neck Fluff)"
	icon_state = "harpybat_noneckfluff"
	can_hide = TRUE

/datum/sprite_accessory/wings/wide/ochre/harpywings_bat_top_noneckfluff // Jesus christ what a name, I am so sorry
	name = "Harpy (Bat) (Top) (No Neck Fluff)"
	icon_state = "harpybat_top_noneckfluff"
	relevant_layers = list(BODY_FRONT_LAYER)
	can_hide = TRUE
