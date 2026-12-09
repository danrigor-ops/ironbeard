extends RefCounted
## Identity mechanics. A Fighter owns one kit so transient power cannot leak across runs.
const BORIN := "borin"
const DURGAN := "durgan"
const THRAIN := "thrain"
const IDS := [BORIN,DURGAN,THRAIN]
const FULL_FURY := 3
const FURY_BONUS := 18
const WARD_STRENGTH := 8
const NAMES := {BORIN:"Borin Ironbeard", DURGAN:"Durgan Stonebreaker", THRAIN:"Thrain Emberforge"}
const ROLES := {BORIN:"IRON VANGUARD", DURGAN:"MOUNTAIN BERSERKER", THRAIN:"RUNIC GUARDIAN"}
const TIPS := {
	BORIN:"Face the strike and perfect-block, then answer with the axe.",
	DURGAN:"First contact with a light swing or an unblocked weapon hit builds Fury.",
	THRAIN:"Land a heavy swing to inscribe one ward. It will catch the next weapon hit."
}

var id: String
var fury := 0
var ward := false
var cue := ""

func _init(hero := BORIN) -> void:
	id = hero if hero in IDS else BORIN

func contact(power: int, base: int) -> int:
	if id == DURGAN:
		if power == 0:
			_build_fury()
		elif fury >= FULL_FURY:
			fury = 0
			cue = "Fury spent. Breaker impact!"
			return base+FURY_BONUS
	elif id == THRAIN and power == 1 and not ward:
		ward = true
		cue = "Heavy contact inscribed a ward."
	return base

func unblocked_damage(amount: int, source: Vector2, ward_bonus := 0) -> int:
	# Radial hazards never give Fury or consume the weapon ward.
	if source.is_zero_approx():
		return amount
	if id == DURGAN:
		_build_fury()
	elif id == THRAIN and ward:
		ward = false
		var strength := WARD_STRENGTH+ward_bonus
		cue = "The ward absorbed up to %d damage." % strength
		return maxi(0,amount-strength)
	return amount

func perfect_guard() -> void:
	if id == DURGAN:
		_build_fury()

func _build_fury() -> void:
	if fury < FULL_FURY:
		fury += 1
		cue = "Fury %d / %d." % [fury,FULL_FURY] if fury < FULL_FURY else "Full Fury: next heavy contact hits harder."
