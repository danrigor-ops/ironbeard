extends "res://world/fallen_route.gd"
## The throne draws on two conduits, each briefly bare while the other carries the load.
const MAP := [
	"####################",
	"#...#....##...#..M.#",
	"#.....N..##...##G###",
	"#...#....##.W##....#",
	"#.....#..##......V.#",
	"#.E......DR........#",
	"#.....#..##...#....#",
	"#.....S..##.......X#",
	"#........##...##...#",
	"####################",
]
const ENTRY := Vector2(80,176)
const NORTH := Vector2(208,80)
const SOUTH := Vector2(208,240)
const LOCK := Vector2(304,176)
const SLATE := Vector2(336,176)
const BYPASS := Vector2(400,112)
const VENT := Vector2(560,144)
const SERVICE_GATE := Vector2(528,80)
const REGISTER := Vector2(560,48)
const BLEED_WINDOW := 230
const OUTLET := Vector2(592,240)
const CYCLE := 204
const WINDOW := 74
const SHIFT := 102
const NEAR_SLATE := 28.0
const CONFESSION := [
	"FIRST ENTRY: Two hands on every relay. Their rule, not mine.",
	"SECOND ENTRY: I cut away one hand. The stone kept obeying.",
	"LAST ENTRY: I ordered the flood doors shut. No one made me.",
]

var timing := 0
var north_severed := false
var south_severed := false
var slate_saved := false
var slate_page := 0
var throne_requested := false
var bleed_ticks := 0
var service_open := false
var register_saved := false
var sparks := [0,0]
var flash_block := [0,0]

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "Feed and return tie the throne shut. Strike each collar while it glows pale."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var t: String = MAP[c.y][c.x]
	if t == "X":
		return "." if shortcut_open else "#"
	if t == "G" and not service_open:
		return "#"
	return t

func severed(index: int) -> bool:
	return north_severed if index == 0 else south_severed

func remaining(index: int) -> int:
	return (timing + (SHIFT if index == 1 else 0)) % CYCLE

func exposed(index: int) -> bool:
	return not severed(index) and remaining(index) < WINDOW

func next_exposure(index: int) -> int:
	return posmod(CYCLE-remaining(index),CYCLE)

func restore_cuts(north_cut: bool, south_cut: bool) -> void:
	north_severed = north_cut
	south_severed = south_cut
	shortcut_open = north_severed and south_severed
	if shortcut_open:
		status = "Two released lines. The bridge to the royal record is clear."
	elif north_cut or south_cut:
		status = "One line cut. The other is still feeding the throne."

func step(heading: Vector2, action := "", guard := false) -> void:
	super.step(heading,action,guard)
	if returned or fighter.hp <= 0:
		return
	if bleed_ticks > 0:
		bleed_ticks -= 1
		if bleed_ticks == 0 and not service_open:
			status = "Pressure returned. Reopen the west bypass and try again."
	for index in range(2):
		sparks[index] = maxi(0,sparks[index]-1)
		flash_block[index] = maxi(0,flash_block[index]-1)
		if severed(index):
			continue
		var target := NORTH if index == 0 else SOUTH
		if not clear_line(player,target) or fighter.strike(target-player,310+index) <= 0:
			continue
		if exposed(index):
			restore_cuts(north_severed or index == 0,south_severed or index == 1)
			sparks[index] = 28
		else:
			flash_block[index] = 11
			status = "The charged collar turns the edge. Wait for the pale window."
	if not shortcut_open:
		timing = (timing+1)%CYCLE
	if player.distance_to(SLATE) >= NEAR_SLATE and slate_page > 0 and not slate_saved:
		slate_page = 0
		status = "The slate goes quiet. The first entry can be read again."

func hint() -> String:
	if player.distance_to(ENTRY) < 29.0:
		return "E / B: Back to the sanctum"
	if shortcut_open and player.distance_to(SLATE) < NEAR_SLATE:
		return "E / B: Next entry" if slate_page > 0 and slate_page < CONFESSION.size() else "E / B: Read the royal slate"
	if player.distance_to(BYPASS) < 24.0:
		return "E / B: Bleed pressure for the east vent" if not service_open else "Service line isolated"
	if player.distance_to(VENT) < 24.0:
		return "E / B: Pull the vent" if bleed_ticks > 0 else ("Service hatch open" if service_open else "Open the west bypass first")
	if service_open and player.distance_to(REGISTER) < 23.0:
		return "E / B: Read the crew register"
	for i in range(2):
		if player.distance_to(NORTH if i == 0 else SOUTH) < 71.0:
			if severed(i): return "Collar cut"
			return "J / X: Strike pale collar" if exposed(i) else "Collar charged. Wait for pale."
	if player.distance_to(OUTLET) < 35.0:
		return "E / B: Enter the throne hall" if shortcut_open else "The binding still holds"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 29.0:
		returned = true
	elif shortcut_open and player.distance_to(SLATE) < NEAR_SLATE:
		slate_page = 0 if slate_page >= CONFESSION.size() else slate_page
		status = CONFESSION[slate_page]
		slate_page += 1
		if slate_page == CONFESSION.size():
			slate_saved = true
	elif shortcut_open and player.distance_to(BYPASS) < 24.0 and not service_open:
		bleed_ticks = BLEED_WINDOW
		status = "Pressure is falling. Reach the east vent before it returns."
	elif shortcut_open and player.distance_to(VENT) < 24.0 and not service_open:
		if bleed_ticks > 0:
			service_open = true
			bleed_ticks = 0
			status = "The service hatch released. The crew room is north."
		else:
			status = "The vent is locked by pressure. Bleed the west bypass."
	elif service_open and player.distance_to(REGISTER) < 23.0:
		register_saved = true
		status = "CREW REGISTER: South brake catches the second call. Leave the last hatch open."
	elif shortcut_open and player.distance_to(OUTLET) < 35.0:
		throne_requested = true
