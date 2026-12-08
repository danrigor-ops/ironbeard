extends "res://world/fallen_route.gd"
## Both wings can be inspected, but the failing lift has only one counterweight.
const MAP := [
	"####################",
	"#...####...#...#...#",
	"#.....A....N.......#",
	"#..#...T...#..#....#",
	"#...#......#....#.X#",
	"#..........#.......#",
	"#..#....S..#...#...#",
	"#......B...G.......#",
	"#.E...##...#.......#",
	"####################",
]
const ENTRY := Vector2(80,272)
const TRIAGE := Vector2(240,112)
const SERVICE := Vector2(272,208)
const ARCHIVE := Vector2(208,80)
const INFIRMARY := Vector2(240,240)
const NORTH := Vector2(368,80)
const SOUTH := Vector2(368,240)
const OUTLET := Vector2(592,144)
const NONE := "none"
const RECORDS := "records"
const SUPPLIES := "supplies"

var service_open := false
var available_choice := NONE
var selected := NONE
var pending := NONE
var return_service := false
var hall_requested := false
var triage_requested := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "The counterweight can save one load. Inspect both wings before choosing."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var t: String = MAP[c.y][c.x]
	if (t == "X" and selected == NONE) or (t == "N" and selected != RECORDS) or (t == "G" and selected != SUPPLIES):
		return "#"
	return t

func station() -> String:
	if player.distance_to(ARCHIVE) < 29.0: return RECORDS
	if player.distance_to(INFIRMARY) < 29.0: return SUPPLIES
	return NONE

func step(heading: Vector2, action := "", guard := false) -> void:
	super.step(heading,action,guard)
	if station() != available_choice:
		available_choice = NONE

func restore_salvage(choice: String) -> void:
	selected = choice
	available_choice = NONE
	if selected == RECORDS:
		status = "Orders saved. The north span is down; the infirmary load is lost."
	elif selected == SUPPLIES:
		status = "Field supplies saved. The south span is down; the orders are lost."

func hint() -> String:
	if player.distance_to(ENTRY) < 29.0:
		return "E / B: Back via the terrace postern"
	if service_open and player.distance_to(SERVICE) < 27.0:
		return "E / B: Back via the service passage"
	if player.distance_to(TRIAGE) < 27.0:
		return "E / B: Enter the Triage Post"
	var at := station()
	if at != NONE:
		if selected != NONE:
			return "Load secured" if at == selected else "Lift already committed"
		if available_choice == at:
			return "E / B again: Save this load"
		return "E / B: Inspect the sealed orders" if at == RECORDS else "E / B: Inspect the field supplies"
	if player.distance_to(OUTLET) < 35.0:
		return "E / B: Enter the command hall" if selected != NONE else "E / B: Inspect the inner gate"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 29.0:
		returned = true
		return_service = false
		return
	if service_open and player.distance_to(SERVICE) < 27.0:
		returned = true
		return_service = true
		return
	if player.distance_to(TRIAGE) < 27.0:
		triage_requested = true
		return
	var at := station()
	if at != NONE and selected == NONE:
		if available_choice == at:
			pending = at
		else:
			available_choice = at
			status = "Save sealed orders / open north. Field supplies will be lost." if at == RECORDS else "Save field supplies / open south. Sealed orders will be lost."
	elif player.distance_to(OUTLET) < 35.0:
		if selected != NONE:
			hall_requested = true
		else:
			status = "The inner gate bears the Ash General's seal."
