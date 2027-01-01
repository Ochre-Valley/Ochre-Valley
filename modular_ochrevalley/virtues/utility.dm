/datum/virtue/utility/culinarian
	name = "Culinarian"
	added_traits = list(TRAIT_HOMESTEAD_EXPERT)
	desc = "Anyone can cook. You know that better than everybody. Why should you settle for the blandness of rations and other chaff when you can prepare the good stuff yourself? You may even fancy making a brew or two."
	added_stashed_items = list("Mess Kit" = /obj/item/storage/gadget/messkit)
	added_skills = list(list(/datum/skill/craft/crafting, 2, 2),
                        list(/datum/skill/craft/cooking, 3, 3),
						list(/datum/skill/labor/butchering, 2, 2))

/*/datum/virtue/utility/beauty //OV EDIT 9.12.26 - Removed and replaced by SOCIALITE from upstream
	name = "Beauty (Beautiful Single-Pick)"
	added_traits = list(TRAIT_BEAUTIFUL, TRAIT_GOODLOVER)
	desc = "(THIS IS A SINGLE PICK FOR CLASSES LOCKED OUT OF THE WELL-OFF VIRTUE) Just looking at me relieves some of the hardships of the world, and I'm quite good in bed."
	added_stashed_items = list("Hand Mirror" = /obj/item/handmirror)*/


#define SPARK_CHILLFOOD "Chill Food"
#define SPARK_CLEANING "Greater Cleaning"
#define SPARK_FETCH "Lesser Fetch"
#define SPARK_REPEL "Lesser Repel"
#define SPARK_LIGHT "Light"
#define SPARK_MESSAGE "Message"
#define SPARK_MIRROR "Mirror Transform"
#define SPARK_NONDETECT "Nondetection"
#define SPARK_GROW "Reduce/Grow Person"
#define SPARK_INSTRUMENT "Conjure Instrument"
#define SPARK_TRANSCRIBE "Transcribe"
#define SPARK_OMEN "Read Omen"
#define SPARK_FRIDGE "Fridigitation"
#define SPARK_SELF_TF "Self Transmutation"

/datum/virtue/utility/spark
	name = "Spark of Magick"
	desc = "A little bit of the arycne graces my form. I can make use of up to three utility cantrips."
	max_choices = 3
	choice_costs = list(0, 0, 0)
	extra_choices = list(
		SPARK_CHILLFOOD,
		SPARK_FETCH,
		SPARK_REPEL,
		SPARK_LIGHT,
		SPARK_MESSAGE,
		SPARK_MIRROR,
		SPARK_NONDETECT,
		SPARK_GROW,
		SPARK_INSTRUMENT,
		SPARK_TRANSCRIBE,
		SPARK_OMEN,
		SPARK_SELF_TF,
	)
	choice_tooltips = list(
		SPARK_CHILLFOOD = "Chill a piece of food with a touch of frost without affecting its quality, extending its freshness by a half of a dae (15 MINUTES OOC).",
		SPARK_FETCH = "Shoot out a magical bolt that draws in a freestanding item towards the caster. Doesn't work on living targets.",
		SPARK_REPEL = "Shoot out a magical bolt that pushes away a freestanding item from the caster. Doesn't work on large or living targets. Instead of repelling a target, it will throw an object in your hand if cast while in throw mode.",
		SPARK_LIGHT = "Summons a condensed orb of light.",
		SPARK_MESSAGE = "Latch onto the mind of one who is familiar to you, whispering a message or sending an intuitive projection into their head.",
		SPARK_MIRROR = "Gives you a arcyne hand mirror that allows one to change their appearance at will.",
		SPARK_NONDETECT = "Shroud a target from divination magic for 1 hour.",
		SPARK_GROW = "A basic trick many apprentices would use to prank their master. Allows one to shift in size to their whims! (( Abuse of this spell for combat purposes will lead to consequences from staff. ))",
		SPARK_INSTRUMENT = "Conjure a Instrument of your choice in your hand. The instrument will be unsummoned should you conjure a new one or unbind the spell.",
		SPARK_TRANSCRIBE = "Conjure a parchment and a magical quill to write for you. This magical parchment will listen for up to ten minutes and transcribe what it has heard onto itself. (use in your hand, and then use again to stop the recording).",
		SPARK_OMEN = "Casting this spell, you draw upon the leylines themselves to reveal secrets of fate itself. (Casting it gives you a vague explanation of who the current storyteller is, if they are your patron the explanation is less vague.)",
		SPARK_SELF_TF = "A modification of the ritual of lux consolidation, allowing one to seal themselves inside an object.",
	)

/datum/virtue/utility/spark/apply_to_human(mob/living/carbon/human/recipient)
	. = ..()
	if(!triumph_check(recipient))
		return
	if (!recipient.mind?.has_spell(/datum/action/cooldown/spell/touch/prestidigitation))
		recipient.mind?.AddSpell(new /datum/action/cooldown/spell/touch/prestidigitation)
	for(var/choice in picked_choices)
		switch(choice)
			if(SPARK_CHILLFOOD)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/chill_food))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/chill_food)
			if(SPARK_FETCH)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/projectile/fetch))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/projectile/fetch)
			if(SPARK_REPEL)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/projectile/repel))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/projectile/repel)
			if(SPARK_LIGHT)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/light))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/light)
			if(SPARK_MESSAGE)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/message))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/message)
			if(SPARK_MIRROR)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/mirror_transform_ov))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/mirror_transform_ov)
			if(SPARK_NONDETECT)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/nondetection))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/nondetection)
			if(SPARK_GROW)
				if(!recipient.mind?.has_spell(/obj/effect/proc_holder/spell/targeted/touch/sizespell))
					recipient.mind?.AddSpell(new /obj/effect/proc_holder/spell/targeted/touch/sizespell)
			if(SPARK_INSTRUMENT)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/conjure_instrument))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/conjure_instrument)
			if(SPARK_TRANSCRIBE)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/transcribe))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/transcribe)
			if(SPARK_OMEN)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/readomen))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/readomen)
			if(SPARK_SELF_TF)
				if(!recipient.mind?.has_spell(/datum/action/cooldown/spell/self_tf))
					recipient.mind?.AddSpell(new /datum/action/cooldown/spell/self_tf)
#undef SPARK_CHILLFOOD
#undef SPARK_FETCH
#undef SPARK_REPEL
#undef SPARK_LIGHT
#undef SPARK_MESSAGE
#undef SPARK_MIRROR
#undef SPARK_NONDETECT
#undef SPARK_GROW
#undef SPARK_INSTRUMENT
#undef SPARK_TRANSCRIBE
#undef SPARK_OMEN
#undef SPARK_SELF_TF

/datum/virtue/utility/mountable
	name = "Mountable"
	desc = "You have trained and become fit enough to function as a suitable mount. People may ride you as they would a saiga."
	added_traits = list(TRAIT_MOUNTABLE)

/datum/virtue/utility/spinnerets
	name = "Spinnerets"
	desc = "Though their shape may vary, I can weave silken cocoons around myself and others with spinnerets upon my body"
	ui_fa_icon = "life-ring"

/datum/virtue/utility/spinnerets/apply_to_human(mob/living/carbon/human/recipient)
	if (!recipient.mind?.has_spell(/datum/action/cooldown/spell/touch/cocoon))
		recipient.mind?.AddSpell(new /datum/action/cooldown/spell/touch/cocoon)

/datum/virtue/utility/lesserquirk
	name = "Naturally Quirky"
	desc = "Fate has designated me to have one odder quirk than most, though I've learned to live with it."
	ui_fa_icon = "chevron-up"

/datum/virtue/utility/greaterquirk
	name = "Quirk of Nature (-2 TRI)"
	desc = "I was born as though the gods had fated me to have unusual circumstances - I carry multiple quirks many would find unusual."
	ui_fa_icon = "chevron-up"
	triumph_cost = 2
