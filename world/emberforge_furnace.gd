extends "res://world/fallen_route.gd"
## The feed raises heat, the far damper moderates it, and the press reads the live temperature.
const MAP := [
	"####################",
	"#..##..~~~~~~.....D#",
	"#......~~~~~~...P..#",
	"#..#...~~~~~~##....#",
	"#....F.HHHHHH......#",
	"#......~~~~~~..#...#",
	"#...#..~~~~~~.V....#",
	"#.E....CCCCCC......#",
	"#......~~~~~~..##..#",
	"####################",
]
const ENTRY := Vector2(80,240)
const FEED := Vector2(176,144)
const DAMPER := Vector2(464,208)
const PRESS := Vector2(528,80)
const OUTLET := Vector2(592,48)
const SAFE_HEAT := 22.0
const TEMPER_LOW := 52.0
const TEMPER_HIGH := 72.0
const RUNNER_WARN := 72.0
const RUNNER_HOT := 78.0

var patterns_requested := false
var fed := false
var damper := false
var heat := SAFE_HEAT
var burn_cooldown := 0
var sparks := 0

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "Feed the furnace. The far damper holds it at a working heat."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var t: String = MAP[c.y][c.x]
	return "#" if t == "~" else t

func target_heat() -> float:
	if not fed or claimed:
		return SAFE_HEAT
	return 63.0 if damper else 94.0

func temperable() -> bool:
	return heat >= TEMPER_LOW and heat <= TEMPER_HIGH

func step(heading: Vector2, action := "", guard := false) -> void:
	if fighter.hp <= 0 or returned:
		return
	super.step(heading,action,guard)
	if returned:
		return
	var target := target_heat()
	var rate := 0.32 if target > heat else (0.45 if damper or claimed else 0.18)
	heat = move_toward(heat,target,rate)
	burn_cooldown = maxi(0,burn_cooldown-1)
	sparks = maxi(0,sparks-1)
	if heat >= RUNNER_HOT and burn_cooldown == 0 and tile(Vector2i((player/32.0).floor())) == "H":
		burn_cooldown = 54
		if fighter.take_damage(18,Vector2.ZERO) == "hit":
			sparks = 12
			status = "Hot runner! Use the lower catwalk, or open the far damper."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to the memorial"
	if player.distance_to(ENTRY) < 31.0:
		return "E / B: Back to the memorial"
	if player.distance_to(FEED) < 30.0 and not claimed:
		return "E / B: Cut off the feed" if fed else "E / B: Feed the furnace"
	if player.distance_to(DAMPER) < 30.0 and not claimed:
		return "E / B: Close the damper" if damper else "E / B: Open the damper"
	if player.distance_to(PRESS) < 30.0:
		return "Tempered Ember Blank recovered" if claimed else "E / B: Temper the blank  /  Heat 52–72"
	if player.distance_to(OUTLET) < 30.0:
		return "E / B: Enter the Patternworks" if shortcut_open else "Upper gate: press interlock"
	return ""

func restore_blank() -> void:
	claimed = true
	shortcut_open = true
	fed = false
	damper = true
	status = "The blank is already recovered. The upper gate is open."

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 31.0:
		returned = true
	elif player.distance_to(FEED) < 30.0 and not claimed:
		fed = not fed
		status = "Feed on. Heat climbs; the far damper can hold it in range." if fed else "Feed off. The furnace will cool."
	elif player.distance_to(DAMPER) < 30.0 and not claimed:
		damper = not damper
		status = "Damper open. With feed on, heat settles at 63." if damper else "Damper closed. With feed on, heat rises past working range."
	elif player.distance_to(PRESS) < 30.0 and not claimed:
		if not temperable():
			status = "Press locked: too cold. Add feed." if heat < TEMPER_LOW else "Press locked: too hot. Open the far damper."
			return
		restore_blank()
		sparks = 24
		status = "Tempered Ember Blank recovered. The press releases the upper gate."
	elif player.distance_to(OUTLET) < 30.0 and shortcut_open:
		patterns_requested = true
