/datum/emote/living/coo
	key = "coo"
	key_third_person = "coos"
	message = "coos!"
	emote_type = EMOTE_AUDIBLE | EMOTE_VISIBLE
	message_muffled = "makes a muffled sound!"
	vary = TRUE
	show_runechat = FALSE
	is_animal = TRUE

/mob/living/carbon/human/verb/emote_coo()
	set name = "Coo"
	set category = "Emotes.Wildtongue"
	emote("coo", intentional = TRUE, animal = TRUE)

/datum/emote/living/huff
	key = "huff"
	key_third_person = "huffs"
	message = "huffs!"
	emote_type = EMOTE_AUDIBLE | EMOTE_VISIBLE
	message_muffled = "makes a muffled sound!"
	vary = TRUE
	show_runechat = FALSE

/mob/living/carbon/human/verb/emote_huff()
	set name = "Huff"
	set category = "Emotes.Noises"
	emote("huff", intentional = TRUE)
