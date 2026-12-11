/obj/item/reagent_containers/glass/bottle/alchemical/shrink
	list_reagents = list(/datum/reagent/size/shrink = 30)

/obj/item/reagent_containers/glass/bottle/alchemical/grow
	list_reagents = list(/datum/reagent/size/grow = 30)

/obj/item/reagent_containers/glass/bottle/alchemical/normal
	list_reagents = list(/datum/reagent/size/normal = 30)

/obj/item/reagent_containers/glass/bottle/alchemical/shrink/named
	name = "Reduction Draught"

/obj/item/reagent_containers/glass/bottle/alchemical/grow/named
	name = "Enlargement Draught"

/obj/item/reagent_containers/glass/bottle/alchemical/normal/named
	name = "Normalization Draught"

/obj/item/storage/belt/rogue/pouch/size_change
	desc = "A small pouch that contains a few vials of size-altering potions, one sip of each will take a full sized person to the respective size limit. The potions are labeled with their effects."
	populate_contents = list(
	/obj/item/reagent_containers/glass/bottle/alchemical/shrink/named,
	/obj/item/reagent_containers/glass/bottle/alchemical/grow/named,
	/obj/item/reagent_containers/glass/bottle/alchemical/normal/named,
	)
