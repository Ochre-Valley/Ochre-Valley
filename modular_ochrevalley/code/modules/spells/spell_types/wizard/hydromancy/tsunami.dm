#define LOCKDOWN_CAST "usingspell"
/datum/action/cooldown/spell/tsunami
	button_icon = 'icons/mob/actions/mage_fulgurmancy.dmi'
	name = "Tsunami"
	desc = "onjure and send forth a massive wave of crushing waters, dealing significant damage to all targets caught in its path and knocking them back."
	button_icon = 'icons/mob/actions/roguespells.dmi'
	button_icon_state = "rune2"
	sound = 'sound/combat/wooshes/bladed/wooshlarge (1).ogg'
	spell_color = GLOW_COLOR_WATER
	glow_intensity = GLOW_INTENSITY_VERY_HIGH
	attunement_school = ASPECT_NAME_HYDROMANCY

	click_to_activate = TRUE
	cast_range = SPELL_RANGE_GROUND

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_ULTIMATE

	invocations = list("Unda Ingens!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	weapon_cast_penalized = TRUE
	charge_time = CHARGETIME_HEAVY
	charge_swingdelay_type = SWINGDELAY_CANCEL
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_HEAVY
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 80 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_impact_intensity = SPELL_IMPACT_HIGH

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

	var/push_dist = 1
	var/tsunami_damage = SPELL_DMG(60)

/datum/action/cooldown/spell/tsunami/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H) || !get_turf(H))
		return FALSE
	INVOKE_ASYNC(src, PROC_REF(windup_tsunami), owner, target)

/datum/action/cooldown/spell/tsunami/proc/windup_tsunami(mob/living/H, atom/cast_on)
	var/list/indicator = list()
	var/turf/last_turf
	var/list/offsets = get_tsunami_offsets()
	var/locked_facing = telegraph_cardinal(H.dir)
	if(charge_slowdown)
		H.add_movespeed_modifier(MOVESPEED_ID_SPELL_CASTING, TRUE, 100, override = TRUE, multiplicative_slowdown = charge_slowdown)
	announce_telegraph(H)
	apply_cast_freeze(H, 1 SECONDS)
	ADD_TRAIT(H, TRAIT_SPELLBLOCK, LOCKDOWN_CAST)
	show_cast_effect(H)
	for(var/i in 1 to 5)
		if(QDELETED(H) || H.stat != CONSCIOUS)
			break
		if(get_turf(H) != last_turf)
			last_turf = get_turf(H)
			telegraph_draw(last_turf, locked_facing, indicator, offsets, /obj/effect/temp_visual/telegraph/pillar, TRUE)
		sleep(2)
	clear_cast_effect(H)
	telegraph_clear(indicator)
	if(QDELETED(H) || H.stat != CONSCIOUS)
		clear_cast_freeze(H)
		REMOVE_TRAIT(H, TRAIT_SPELLBLOCK, LOCKDOWN_CAST)
		H.remove_movespeed_modifier(MOVESPEED_ID_SPELL_CASTING)
		return
	do_tsunami(get_tsunami_bands(), get_turf(owner), locked_facing, owner, tsunami_damage , owner.zone_selected, 2)
	clear_cast_freeze(H)
	REMOVE_TRAIT(H, TRAIT_SPELLBLOCK, LOCKDOWN_CAST) //We don't want you casting during the big aoes
	if(charge_slowdown && !QDELETED(H))
		H.remove_movespeed_modifier(MOVESPEED_ID_SPELL_CASTING)

/datum/action/cooldown/spell/tsunami/proc/do_tsunami(list/offsets, turf/origin, dir, mob/living/carbon/human/caster, damage, aim_zone, delay = 2)
	playsound(origin, 'sound/foley/water_land1.ogg', 100, TRUE, 5)
	var/list/hit = list()
	for(var/list/band in offsets)
		var/list/turfs = telegraph_resolve_turfs(origin, dir, band, TRUE)
		for(var/turf/T in turfs)
			new /obj/effect/temp_visual/hydro_burst(T)
			for(var/obj/structure/S in T)
				S.take_damage(damage, BRUTE, "blunt", FALSE)
			for(var/obj/machinery/light/rogue/Ls in T)
				if(Ls.on)
					Ls.extinguish()
			for(var/mob/living/L in T)
				if(L.stat == DEAD)
					continue
				if(L.anti_magic_check())
					continue
				if(L.guard_deflect_spell("Flood", TRUE, caster, punish_caster = FALSE)) //Punish the initial hit, not any riders
					continue
				if(istype(caster) && !QDELETED(caster))
					if(arcyne_strike(caster, L, null, damage * (L in hit ? 0.5 : 1), aim_zone || BODY_ZONE_CHEST, BCLASS_BLUNT, spell_name = "Flood", damage_type = BRUTE, skip_animation = TRUE, exact_zone = TRUE, SPELL_STRIKE_SCALING) == ARCYNE_STRIKE_WARDED)
						continue
				else
					L.adjustBruteLoss(SPELL_DMG_VS(L, damage * (L in hit ? 0.5 : 1)))
				var/push_dir = get_dir(origin, L) || dir
				if(push_dir in GLOB.cardinals) //Keeps this spell from being super fucked up and evil
					if(NSCOMPONENT(push_dir))
						push_dir |= pick(EAST, WEST)
					else
						push_dir |= pick(NORTH, SOUTH)
				L.safe_throw_at(get_ranged_target_turf(L, push_dir, push_dist), push_dist + 1, 1, caster, force = MOVE_FORCE_STRONG) //+1 So that we can toss diagonally
				L.apply_status_effect(/datum/status_effect/debuff/vulnerable, 5 SECONDS)
				hit |= L
		sleep(delay)

/datum/action/cooldown/spell/tsunami/proc/get_tsunami_bands()
	var/list/bands = list()
	for(var/i in 1 to 7)
		bands += list(list(list(-2, i), list(-1, i),list(0, i), list(1, i), list(2, i)))
	return bands

/datum/action/cooldown/spell/tsunami/proc/get_tsunami_offsets()
	var/list/offs = list()
	for(var/i in 1 to 7)
		offs += list(list(-2, i), list(-1, i),list(0, i), list(1, i), list(2, i))
	return offs
#undef LOCKDOWN_CAST
