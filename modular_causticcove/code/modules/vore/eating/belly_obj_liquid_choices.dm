//Similarly check out vore_liquid_defines.dm to add more options!

//////////////////////////// REAGENT SELECTION /////////////////////

//This is gonna end up a long proc, but its gonna have to make do for now

/obj/belly/proc/ReagentSwitch()
	var/list/our_reagents = list()
	for(var/entry in reagent_choices)
		our_reagents.Add(lowertext(entry))
	switch(belly_data.reagent_chosen)
		if(REAGENT_WATER)
			belly_data.generated_reagents = list(REAGENT_ID_WATER = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_WATER)
			belly_data.gen_amount = 2
			belly_data.gen_cost = 1
			belly_data.reagentcolor = "#0064C877"
		if(REAGENT_WATER_BATH)
			belly_data.generated_reagents = list(REAGENT_ID_WATER_BATH = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_WATER_BATH)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#c9e5eec6"
		if(REAGENT_WATER_SALT)
			belly_data.generated_reagents = list(REAGENT_ID_WATER_SALT = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_WATER_SALT)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#417ac5c6"
		if(REAGENT_WATER_HOLY)
			belly_data.generated_reagents = list(REAGENT_ID_WATER_HOLY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_WATER_HOLY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 20
			belly_data.reagentcolor = "#E0E8EF"
		if(REAGENT_WATER_UNHOLY)
			belly_data.generated_reagents = list(REAGENT_ID_WATER_UNHOLY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_WATER_UNHOLY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 20
			belly_data.reagentcolor = "#660000"
		if(REAGENT_MILK)
			belly_data.generated_reagents = list(REAGENT_ID_MILK = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_MILK)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#DFDFDF"
		if(REAGENT_COFFEE)
			belly_data.generated_reagents = list(REAGENT_ID_WATER = 1) //OV EDIT gamer prevention, just defaults to water
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_COFFEE)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#482000"
		if(REAGENT_TEA)
			belly_data.generated_reagents = list(REAGENT_ID_WATER = 1) //OV EDIT gamer prevention, just defaults to water
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_TEA)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#508141"
		if(REAGENT_TEA_ROSE)
			belly_data.generated_reagents = list(REAGENT_ID_WATER = 1) //OV EDIT gamer prevention, just defaults to water
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_TEA_ROSE)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 10
			belly_data.reagentcolor = "#f398b6"
		if(REAGENT_TEA_CALENDULA)
			belly_data.generated_reagents = list(REAGENT_ID_WATER = 1) //OV EDIT gamer prevention, just defaults to water
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_TEA_CALENDULA)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 15
			belly_data.reagentcolor = "#b38e17"
		if(REAGENT_TEA_VALERIAN)
			belly_data.generated_reagents = list(REAGENT_ID_WATER = 1) //OV EDIT gamer prevention, just defaults to water
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_TEA_VALERIAN)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 10
			belly_data.reagentcolor = "#f398b6"
		if(REAGENT_HONEY)
			belly_data.generated_reagents = list(REAGENT_ID_HONEY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_HONEY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 60
			belly_data.reagentcolor = "#d3a308"
		if(REAGENT_PARAPOISON)
			belly_data.generated_reagents = list(REAGENT_ID_PARAPOISON = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_PARAPOISON)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 250
			belly_data.reagentcolor = "#508141"
		if(REAGENT_SPACEDRUGS)
			belly_data.generated_reagents = list(REAGENT_ID_SPACEDRUGS = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_SPACEDRUGS)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 10
			belly_data.reagentcolor = "#60A584"
		if(REAGENT_POT_MANA)
			belly_data.generated_reagents = list(REAGENT_ID_WATER = 1) //OV EDIT non-exisiting option, just defaults to water
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_POT_MANA)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 15
			belly_data.reagentcolor = "#000042"
		if(REAGENT_POT_HEALTH)
			belly_data.generated_reagents = list(REAGENT_ID_WATER = 1) //OV EDIT non-exisiting option, just defaults to water
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_POT_HEALTH)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 20
			belly_data.reagentcolor = "#ff0000"
		if(REAGENT_POT_POPPY)
			belly_data.generated_reagents = list(REAGENT_ID_POT_POPPY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_POT_POPPY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 20
			belly_data.reagentcolor = "#dbd7d5"
		if(REAGENT_JUICE_JACKBERRY)
			belly_data.generated_reagents = list(REAGENT_ID_JUICE_JACKBERRY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_JUICE_JACKBERRY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 20
			belly_data.reagentcolor = "#F1EBDB"
		if(REAGENT_JUICE_TOMATO)
			belly_data.generated_reagents = list(REAGENT_ID_JUICE_TOMATO = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_JUICE_TOMATO)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#FF6347"
		if(REAGENT_JUICE_STRAWBERRY)
			belly_data.generated_reagents = list(REAGENT_ID_JUICE_STRAWBERRY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_JUICE_STRAWBERRY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#FA5053"
		if(REAGENT_JUICE_BLACKBERRY)
			belly_data.generated_reagents = list(REAGENT_ID_JUICE_BLACKBERRY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_JUICE_BLACKBERRY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#272C3F"
		if(REAGENT_JUICE_RASPBERRY)
			belly_data.generated_reagents = list(REAGENT_ID_JUICE_RASPBERRY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_JUICE_RASPBERRY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#A01600"
		if(REAGENT_JUICE_PEAR)
			belly_data.generated_reagents = list(REAGENT_ID_JUICE_PEAR = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_JUICE_PEAR)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#D2B48C"
		if(REAGENT_JUICE_LEMON)
			belly_data.generated_reagents = list(REAGENT_ID_JUICE_LEMON = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_JUICE_LEMON)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#FFFF00"
		if(REAGENT_JUICE_LIME)
			belly_data.generated_reagents = list(REAGENT_ID_JUICE_LIME = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_JUICE_LIME)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#00FF00"
		if(REAGENT_JUICE_PLUM)
			belly_data.generated_reagents = list(REAGENT_ID_JUICE_PLUM = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_JUICE_PLUM)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#8B008B"
		if(REAGENT_ALCOHOL_BEER)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_BEER = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_BEER)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 6
			belly_data.reagentcolor = "#a17c10"
		if(REAGENT_ALCOHOL_RUM)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_RUM = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_RUM)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 6
			belly_data.reagentcolor = "#5f3b23"
		if(REAGENT_ALCOHOL_CIDER_APPLE)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_CIDER_APPLE = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_CIDER_APPLE)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 6
			belly_data.reagentcolor = "#6aa945"
		if(REAGENT_ALCOHOL_CIDER_PEAR)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_CIDER_PEAR = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_CIDER_PEAR)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 6
			belly_data.reagentcolor = "#fffc6c"
		if(REAGENT_ALCOHOL_CIDER_STRAWBERRY)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_CIDER_STRAWBERRY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_CIDER_STRAWBERRY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 6
			belly_data.reagentcolor = "#da4d4d"
		if(REAGENT_ALCOHOL_BRANDY_APPLE)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_BRANDY_APPLE = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_BRANDY_APPLE)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 8
			belly_data.reagentcolor = "#6aa945"
		if(REAGENT_ALCOHOL_BRANDY_PEAR)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_BRANDY_PEAR = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_BRANDY_PEAR)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 8
			belly_data.reagentcolor = "#b9b607"
		if(REAGENT_ALCOHOL_BRANDY_STRAWBERRY)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_BRANDY_STRAWBERRY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_BRANDY_STRAWBERRY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 8
			belly_data.reagentcolor = "#bb1a1a"
		if(REAGENT_ALCOHOL_BRANDY_TANGERINE)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_BRANDY_TANGERINE = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_BRANDY_TANGERINE)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 8
			belly_data.reagentcolor = "#bb751a"
		if(REAGENT_ALCOHOL_BRANDY_PLUM)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_BRANDY_PLUM = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_BRANDY_PLUM)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 8
			belly_data.reagentcolor = "#5c0449"
		if(REAGENT_ALCOHOL_WINE)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_WINE = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_WINE)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 6
			belly_data.reagentcolor = "#8a0b0b"
		if(REAGENT_ALCOHOL_ALE)
			belly_data.generated_reagents = list(REAGENT_ID_ALCOHOL_ALE = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_ALCOHOL_ALE)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 6
			belly_data.reagentcolor = "#664300"
		if(REAGENT_WATER_DIRTY)
			belly_data.generated_reagents = list(REAGENT_ID_WATER_DIRTY = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_WATER_DIRTY)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 60
			belly_data.reagentcolor = "#98934bc6"
		if(REAGENT_WATER_SEWAGE)
			belly_data.generated_reagents = list(REAGENT_ID_WATER_SEWAGE = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_WATER_SEWAGE)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 100
			belly_data.reagentcolor = "#98934bc6"
		if(REAGENT_TAINTED_BLOOD)
			belly_data.generated_reagents = list(REAGENT_ID_TAINTED_BLOOD = 1)
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_TAINTED_BLOOD)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 150
			belly_data.reagentcolor = "#941010"
		if(REAGENT_PURE_MANA)
			belly_data.generated_reagents = list(REAGENT_ID_PURE_MANA = 1) //returned to being the pure mana now that the energy gain is destroyed.
			if(belly_data.reagent_name in our_reagents)
				belly_data.reagent_name = lowertext(REAGENT_PURE_MANA)
			belly_data.gen_amount = 1
			belly_data.gen_cost = 5
			belly_data.reagentcolor = "#0052c6"
