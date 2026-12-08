extends "res://world/fallen_route.gd"
## The near path is timed against vent pressure; the high stone path stays safe.
const MAP := [
	"####################",
	"#.......GGG........#",
	"#..####.###.####.E.#",
	"#..G....###........#",
	"#.......VVV...L....#",
	"#..G....###........#",
	"#.......###.....C..#",
	"#...##....D........#",
	"#.E.....###.....S..#",
	"####################",
]
const SURVEY_DOOR := Vector2(528,272)
const CABLE_DOOR := Vector2(560,80)
const ENTRY := Vector2(80,272)
const RELIEF := Vector2(464,144)
const COFFER := Vector2(528,208)
const SHORTCUT := Vector2(336,240)
const VENTS := [Vector2i(8,4),Vector2i(9,4),Vector2i(10,4)]
const CYCLE := 158
const WARN_AT := 88
const ERUPT_AT := 117
const VENT_DAMAGE := 18
enum Vent { QUIET, WARNING, BLOW, SAFE }

var pressure_tick := 0
var struck_this_pulse := false
var cable_requested := false
var survey_requested := false

func _init() -> void:
	player = ENTRY
	foe_state = Sentry.DEAD
	foe_hp = 0
	status = "Watch the steam grates. The high catwalk stays dry."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func vent_phase() -> Vent:
	if shortcut_open:
		return Vent.SAFE
	if pressure_tick >= ERUPT_AT:
		return Vent.BLOW
	return Vent.WARNING if pressure_tick >= WARN_AT else Vent.QUIET

func step(heading: Vector2, action := "", guard := false) -> void:
	super.step(heading,action,guard)
	if fighter.hp <= 0 or returned or shortcut_open:
		return
	pressure_tick = (pressure_tick+1)%CYCLE
	if pressure_tick == 0:
		struck_this_pulse = false
	if vent_phase() != Vent.BLOW or struck_this_pulse:
		return
	if tile(Vector2i((player/32.0).floor())) == "V":
		# This is a floor warning, not a direction-sensitive melee attack.
		fighter.hp = maxi(0,fighter.hp-VENT_DAMAGE)
		struck_this_pulse = true
		status = "Steam bursts through the floor. Wait for it to clear or take the catwalk."

func restore_pump(has_ore: bool) -> void:
	shortcut_open = true
	claimed = has_ore
	status = "Pressure is down; return by the lower sluice." if has_ore else "Pressure is down. The recovery chest is safe to open."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Return to the court"
	if player.distance_to(ENTRY) < 34.0:
		return "E / B: Back to Gate Court"
	if player.distance_to(RELIEF) < 33.0:
		return "Relief valve: open" if shortcut_open else "E / B: Vent the pump"
	if player.distance_to(CABLE_DOOR) < 34.0:
		return "E / B: Enter the Cable Gallery" if shortcut_open else "Gallery door: pressure lock"
	if player.distance_to(SURVEY_DOOR) < 34:
		return "E / B: Survey Counterload Junction" if shortcut_open else "Counterload gate: pressure lock"
	if player.distance_to(COFFER) < 34.0:
		return "E / B: Open the recovery chest" if not claimed else "Recovery chest: empty"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 34.0:
		returned = true
	elif player.distance_to(RELIEF) < 33.0 and not shortcut_open:
		restore_pump(false)
	elif player.distance_to(CABLE_DOOR) < 34.0:
		if shortcut_open:
			cable_requested = true
		else:
			status = "Pressure holds the door shut. Vent the pump first."
	elif player.distance_to(SURVEY_DOOR) < 34:
		survey_requested = shortcut_open
	elif player.distance_to(COFFER) < 34.0:
		if not shortcut_open:
			status = "The chest sits beside a live pressure pipe. Vent the pump first."
		elif not claimed:
			claimed = true
			status = "Recovered: blacksteel salvage. The smith might know its use."
		else:
			status = "The recovery chest is empty."
