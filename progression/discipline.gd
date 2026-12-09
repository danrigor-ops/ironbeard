extends RefCounted
## One-time earned experience derives from persistent expedition facts.
const CAP := 50
const XP := {
	"bell_clapper":55,"sentinel":30,"cache":35,"returned":35,"signal":30,"shift_log":20,"gatekeeper":90,
	"pump_bled":25,"crew_rescued":50,"canal_bridge":20,"freehaul_loot":10,"devourer":100,
	"blackstone_record":30,"blackstone_exit_order":45,"quarry_register":55,"granary_marks":15,"common_oven":40,"hollow_knight":110,"evacuation_register":20,
	"slag_award":55,"refuge_names":25,"drowned_king":120,"tempered_blank":35,"pouring_brake":30,"iron_colossus":135,
	"ash_eye_unbound":25,"triage_rescued":65,"ash_general":150,"first_works_rubbing":20,"unbound_names":55,"aqueduct_riveter":70,"workshop_seal":35,
	"ancient_warden":160,"vault_crew_register":60,"royal_confession":45,"hollow_king":200
}
const BRACE := 1
const STEP := 2
const HEW := 4
const SIGNATURE := 8
const BREATH := 16
const RETURN_STEP := 32
const STONE_GUARD := 64
const MASTERY := 128
const IDS := [BRACE, STEP, HEW, SIGNATURE, BREATH, RETURN_STEP, STONE_GUARD, MASTERY]
const ALL := BRACE | STEP | HEW | SIGNATURE | BREATH | RETURN_STEP | STONE_GUARD | MASTERY
const REQUIREMENTS := {"borin":BRACE,"durgan":STEP,"thrain":HEW}
const SIGNATURES := {
	"borin":["Iron Reprisal","Perfect guard empowers your next heavy hit (+8 for 1 second)."],
	"durgan":["Furnace Blood","Spend full Fury on a heavy hit to recover 12 stamina."],
	"thrain":["Deep Inscription","An active rune ward absorbs up to 14 weapon damage."]
}
const MASTERIES := {
	"borin":["Quick Reprisal","After a perfect guard, a light hit can spend reprisal for +5 damage."],
	"durgan":["Fury from Stone","A perfect guard builds one Fury without taking a hit."],
	"thrain":["Runic Rebound","When a weapon breaks your rune ward, recover 10 stamina."]
}
const DATA := {
	STONE_GUARD: ["Stone Guard","Normal frontal blocks let 2 less damage through."],
	RETURN_STEP: ["Return Step","A successful roll refunds 6 stamina once per dodge."],
	BREATH: ["Measured Breath","Recover stamina faster while ready; not during attacks or guard."],
	BRACE: ["Shield Timing","Perfect guard stays open 2 frames longer."],
	STEP: ["Late Step","Roll immunity lasts 2 more frames."],
	HEW: ["Economy of Iron","Heavy swings cost 4 less stamina; light is unchanged."]
}

static func cost_to_level(level: int) -> int:
	var n := clampi(level,1,CAP)-1
	return 100*n+15*n*(n-1)

static func experience(snapshot: Dictionary) -> int:
	var total := 0
	for key: String in XP:
		if snapshot.get(key,false) == true:
			total += int(XP[key])
	return total

static func level_for(xp: int) -> int:
	var level := 1
	while level < CAP and xp >= cost_to_level(level+1):
		level += 1
	return level

static func invested(mask: int) -> int:
	var n := 0
	for skill: int in IDS:
		if mask & skill:
			n += 1
	return n

static func details(id: int, hero: String) -> Array:
	if id == MASTERY: return MASTERIES[hero]
	return SIGNATURES[hero] if id == SIGNATURE else DATA[id]

static func prerequisite(hero: String) -> int:
	return int(REQUIREMENTS.get(hero,BRACE))

static func unlocked(id: int, hero: String, mask: int) -> bool:
	return (mask & required(id,hero)) != 0 if id in [SIGNATURE,BREATH,RETURN_STEP,STONE_GUARD,MASTERY] else true

static func required(id: int, hero: String) -> int:
	if id == MASTERY: return SIGNATURE
	if id == STONE_GUARD: return BRACE
	return STEP if id == RETURN_STEP else (HEW if id == BREATH else prerequisite(hero))
