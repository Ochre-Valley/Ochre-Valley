//Venison cuts so hunters can stockpile them and let other people purchase the cuts without direct purchasing.
//Also includes boar meat at Oben's suggestion.
//MODIFIED after Upstream Port of this file - Deviant 10.24.26
//MODIFIED AGAIN after Econ 4.0 Changes OUGH - Rando 12.5.26

/datum/roguestock/stockpile/deerloins
	market_target = MARKET_TARGET_RARE //Rarer cuts of meat than other Saiga cuts: Modest tries to keep 25 in the market, Rare only keeps 10
	name = "Venison Loins"
	desc = "Exquisitely edible loin-flesh harvested from a saiga."
	item_type = /obj/item/reagent_containers/food/snacks/rogue/meat/saiga_loins
	trade_good_id = TRADE_GOOD_VENISON_LOINS
	category = "Animal"

/datum/roguestock/stockpile/deerprime
	market_target = MARKET_TARGET_RARE
	name = "Venison Prime Cuts"
	desc = "Decadently edible prime cuts of flesh harvested from a saiga."
	item_type = /obj/item/reagent_containers/food/snacks/rogue/meat/saiga_prime
	trade_good_id = TRADE_GOOD_VENISON_PRIMECUTS
	category = "Animal"
