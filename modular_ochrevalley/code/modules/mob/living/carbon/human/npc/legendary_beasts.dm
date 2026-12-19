//VOLF
/mob/living/simple_animal/hostile/retaliate/rogue/wolf/legendary
	name = "great volf"
	desc = "A massive snarling beast of mangy fur and yellowed teeth. This volf is not only larger than most, it looks more aggressive, faster and more dangerous than any other."
	gender = FEMALE
	melee_damage_lower = 35
	melee_damage_upper = 50
	health = 600
	maxHealth = 600
	STACON = 16
	STASTR = 16
	STASPD = 20
	head_butcher = /obj/item/natural/head/volf/legendary

/mob/living/simple_animal/hostile/retaliate/rogue/wolf/legendary/Initialize()
	..()
	resize(1.3)

/obj/item/natural/head/volf/legendary
	name = "great volf head"
	desc = "The head of a particularly beastly volf."
	sellprice = 30

//DIREBEAR
/mob/living/simple_animal/hostile/retaliate/rogue/direbear/legendary
	name = "ghastly direbear"
	desc = "Renowned as a symbol of strength and rebirth by followers of Dendor, these mighty beasts are said to sleep for months on end without ever starving. This beast in particular is massive compared to others, covered in scars and frothing at the maw."
	melee_damage_lower = 80
	melee_damage_upper = 95
	health = 1000
	maxHealth = 1000
	STACON = 20
	STASTR = 20
	STASPD = 14
	head_butcher = /obj/item/natural/head/direbear/legendary

/mob/living/simple_animal/hostile/retaliate/rogue/direbear/legendary/Initialize(mapload)
	..()
	resize(1.3)

/obj/item/natural/head/direbear/legendary
	name = "ghastly direbear head"
	desc = "The head of a horrifying, massive direbear."
	sellprice = 40

//DIREVOLF
/mob/living/simple_animal/hostile/retaliate/rogue/direvolf/legendary
	name = "primordial direvolf"
	desc = "A large snarling beast of mangy fur and yellowed teeth. Direvolves oft hail from mountainous areas and are known to attack hapless travelers in the deep forests when prey is scarce. This beast in particular is massive compared to others, covered in scars and frothing at the maw."
	melee_damage_lower = 80
	melee_damage_upper = 95
	health = 1000
	maxHealth = 1000
	STACON = 20
	STASTR = 20
	STASPD = 14
	head_butcher = /obj/item/natural/head/direvolf/legendary

/mob/living/simple_animal/hostile/retaliate/rogue/direvolf/legendary/Initialize(mapload)
	..()
	resize(1.3)

/obj/item/natural/head/direvolf/legendary
	name = "primordial direvolf head"
	desc = "The head of a terrifying, massive direvolf."
	sellprice = 40

//MOSSBACK
/mob/living/simple_animal/hostile/retaliate/rogue/mossback/legendary
	name = "giant mossback"
	desc = "Much feared by all those who live on Psydonia's coasts, these creatures are said to be the envoys of Abyssor. This specimen appears to be particularly massive, with scarred chitin and hulking proportions, it has survived undoubtedly much longer than others of its kind."
	health = 600
	maxHealth = 600
	melee_damage_lower = 50
	melee_damage_upper = 75
	STACON = 18
	STASTR = 17
	STASPD = 12

/mob/living/simple_animal/hostile/retaliate/rogue/mossback/Initialize(mapload, mob/user, townercrab = FALSE)
	..()
	resize(1.5)

//TROLL
/mob/living/simple_animal/hostile/retaliate/rogue/troll/axe/legendary
	name = "massive troll skull-splitter"
	desc = "This one seems bigger than the rest... And its axe could cut a crowd in two."
	health = 800
	maxHealth = 800
	melee_damage_lower = 70
	melee_damage_upper = 85
	STACON = 18
	STASTR = 20
	STASPD = 3
	STAWIL = 20
	head_butcher = /obj/item/natural/head/troll/axe/legendary

/mob/living/simple_animal/hostile/retaliate/rogue/troll/Initialize()
	..()
	resize(1.3)

/obj/item/natural/head/troll/axe/legendary
	name = "massive troll head"
	desc = "The head of a once terrifying, gigantic troll."
	sellprice = 75

//BOAR
/mob/living/simple_animal/hostile/retaliate/rogue/boar/legendary
	name = "colossal bramblesnout"
	desc = "The ever terrifying bramblesnout. Not just large, but its many tusks hook into flesh to create grievous wounds. Being charged is a surefire way to perish. It is a hulking mass of muscle, yet still nimble. This beast has likely claimed the lives of many you have dared to hunt it, as it's body is adorned with scars from humen weapons."
	melee_damage_lower = 55
	melee_damage_upper = 70
	STASTR = 20
	STASPD = 18
	STACON = 18
	health = 1200
	maxHealth = 1200
	head_butcher = /obj/item/natural/head/boar/legendary

/mob/living/simple_animal/hostile/retaliate/rogue/boar/legendary/Initialize()
	..()
	resize(1.4)

/obj/item/natural/head/boar/legendary
	name = "colossal bramblesnout head"
	desc = "The head of a massive, brutally dangerous bramblesnout."
	sellprice = 70

//RAT
/mob/living/simple_animal/hostile/retaliate/rogue/bigrat/legendary
	name = "ROIS"
	desc = "This is a rodent of incredible strength, a rat of impressive speed, a rous of infinite splendor."
	melee_damage_lower = 50
	melee_damage_upper = 65
	STASTR = 16
	STASPD = 18
	STACON = 12
	health = 400
	maxHealth = 400
	head_butcher = /obj/item/natural/head/rous/legendary

/mob/living/simple_animal/hostile/retaliate/rogue/bigrat/legendary/Initialize()
	..()
	resize(2)

/obj/item/natural/head/rous/legendary
	name = "rois head"
	desc = "The head of an impossibly sizable rat."
	sellprice = 30
