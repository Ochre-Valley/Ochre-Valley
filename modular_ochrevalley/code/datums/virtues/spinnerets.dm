/datum/virtue/utility/spinnerets
	name = "Spinnerets"
	desc = "Though their shape may vary, I can weave silken cocoons around myself and others with spinnerets upon my body"
	ui_fa_icon = "life-ring"

/datum/virtue/utility/spinnerets/apply_to_human(mob/living/carbon/human/recipient)
	if (!recipient.mind?.has_spell(/datum/action/cooldown/spell/touch/cocoon))
		recipient.mind?.AddSpell(new /datum/action/cooldown/spell/touch/cocoon)

