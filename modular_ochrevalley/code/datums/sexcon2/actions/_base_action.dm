/datum/sex_action/proc/handle_erp_damage(mob/living/carbon/human/user, mob/living/carbon/human/target, dmg_value, zone, oxy_dmg)
	//Make sure there is no risk of damage being applied without being in dangerous mode with appropriate prefs
	var/datum/sex_session/sex_session = get_sex_session(user, target)
	if(sex_session.force != SEX_FORCE_DANGEROUS)
		return FALSE
	if(!user.erp_damage)
		return FALSE
	if(!target.erp_damage)
		return FALSE

	if(dmg_value)
		target.apply_damage(dmg_value, BRUTE, zone, FALSE)

	if(oxy_dmg)
		target.adjustOxyLoss(oxy_dmg)
	return TRUE
