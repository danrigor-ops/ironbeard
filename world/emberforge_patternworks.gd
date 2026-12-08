extends "res://world/fallen_route.gd"
const Temper = preload("res://combat/weapon_temper.gd")
const MAP := [
	"####################",
	"#....####....###...#",
	"#..##...........A..#",
	"#.....#......##....#",
	"#.............#....#",
	"#...Q.L...M......X.#",
	"#...#.........#....#",
	"#....R......###....#",
	"#.E................#",
	"####################",
]
const ENTRY := Vector2(80,272)
const QUICK_STATION := Vector2(144,176)
const LONG_STATION := Vector2(208,176)
const CLEAR_STATION := Vector2(176,240)
const CLOSE_STATION := Vector2(144,112)
const ANNEX := Vector2(528,80)
const MARK := Vector2(336,176)
const OUTLET := Vector2(560,176)
const TARGETS := [Vector2(375,176),Vector2(405,176),Vector2(344,130)]

var casting_requested := false
var annex_requested := false
var close_unlocked := false
var mode := Temper.NONE
var pending_temper := ""
var hits := [0,0,0]

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "One blank, one temper. Test either pattern on the three plates."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var t: String = MAP[c.y][c.x]
	return t

func step(heading: Vector2, action := "", guard := false) -> void:
	super.step(heading,action,guard)
	if returned or fighter.hp <= 0:
		return
	for i in hits.size():
		hits[i] = maxi(0,int(hits[i])-1)
		if clear_line(player,TARGETS[i]) and fighter.strike(TARGETS[i]-player,200+i) > 0:
			hits[i] = 26
			status = "Near plate hit." if i == 0 else ("Far plate hit. Reach matters." if i == 1 else "Side plate hit. Swing width matters.")

func station() -> String:
	if close_unlocked and player.distance_to(CLOSE_STATION) < 29.0: return Temper.CLOSE
	if player.distance_to(QUICK_STATION) < 30.0: return Temper.QUICK
	if player.distance_to(LONG_STATION) < 30.0: return Temper.LONG
	if player.distance_to(CLEAR_STATION) < 30.0: return Temper.NONE
	return ""

func hint() -> String:
	if player.distance_to(ENTRY) < 31.0: return "E / B: Back to the furnace"
	if player.distance_to(ANNEX) < 29.0: return "E / B: Enter the Quench Annex"
	var selected := station()
	if selected != "":
		return "E / B: Remove the temper" if selected == Temper.NONE else "E / B: Fit "+Temper.label(selected)
	if player.distance_to(MARK) < 23.0: return "Face right. K / Y: Test the heavy swing"
	if player.distance_to(OUTLET) < 35.0: return "E / B: Enter the casting chamber"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 31.0:
		returned = true
	elif player.distance_to(ANNEX) < 29.0:
		annex_requested = true
	elif station() != "":
		if fighter.phase != Fighter.Phase.IDLE:
			status = "Finish the swing before changing the temper."
			return
		var selected := station()
		if selected == mode:
			status = Temper.label(mode)+" is already set."
		else:
			pending_temper = selected
	elif player.distance_to(OUTLET) < 35.0:
		casting_requested = true

func confirm_temper(id: String) -> void:
	mode = id
	match mode:
		Temper.QUICK: status = "Quick Edge: quicker, cheaper heavies with less reach and width."
		Temper.LONG: status = "Long Arc: wider, longer heavies with more commitment."
		Temper.CLOSE: status = "Close Quench: light recovery -6f, startup +2f, reach -8 px."
		_: status = "Temper cleared. The blank is available at the other stations."
