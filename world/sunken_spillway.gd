extends "res://world/fallen_route.gd"
## Two differently directed moving fronts; standing anywhere in a warned lane
## isn't damage. Dodge the actual front, face it and guard, or let it pass.
const MAP := [
	"####################",
	"#.....#.....#......#",
	"#..#..#.....#......#",
	"#.....#........#...#",
	"#.....#.....#......#",
	"#...........#...K..#",
	"#.....#.....#.....X#",
	"#.E...D.....D......#",
	"#.....#.....#......#",
	"####################",
]
const ENTRY := Vector2(80,240)
const KEEPER := Vector2(528,176)
const BELLWAY := Vector2(592,208)
const LANES := [Rect2(160,128,96,96),Rect2(352,64,96,96)]
const PERIOD := 180
const WARN := 35
const CREST := 67
const END := 109
const OFFSET := [0,88]

var flow_clock := 0
var was_contact := [false,false]
var bellway_requested := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "Two surge fronts cross in turn. Watch the foam, then move."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= 20:
		return "#"
	return MAP[c.y][c.x]

func rhythm(lane: int) -> int:
	return (flow_clock+OFFSET[lane])%PERIOD

func warning(lane: int) -> bool:
	return not shortcut_open and rhythm(lane) >= WARN and rhythm(lane) < CREST

func crest(lane: int) -> Rect2:
	var phase := rhythm(lane)
	if shortcut_open or phase < CREST or phase >= END:
		return Rect2()
	var progress := float(phase-CREST)/float(END-CREST-1)
	var r: Rect2 = LANES[lane]
	if lane == 0:
		return Rect2(roundf(lerpf(r.end.x-10,r.position.x,progress)),r.position.y,10,r.size.y)
	return Rect2(r.position.x,roundf(lerpf(r.position.y,r.end.y-10,progress)),r.size.x,10)

func restore_keeper() -> void:
	shortcut_open = true
	claimed = true
	status = "The keeper pinned the dry grates. The spillway is quiet now."

func step(heading: Vector2, action := "", guard := false) -> void:
	if fighter.hp <= 0 or returned:
		return
	var origin := player
	super.step(heading,action,guard)
	if shortcut_open or returned:
		return
	for lane in range(2):
		var front := crest(lane)
		if not front.has_area():
			was_contact[lane] = false
			continue
		var contact := front.grow(4).has_point(player) or front.grow(4).has_point(origin)
		if not contact or was_contact[lane]:
			continue
		var from := Vector2.RIGHT if lane == 0 else Vector2.UP
		var outcome := fighter.take_damage(18,from)
		if outcome == "evaded":
			# A roll through the thin leading edge clears this entire surge.
			status = "You slipped through the leading edge."
		elif outcome == "perfect" or outcome == "blocked":
			status = "The braced guard keeps you on your feet."
		else:
			player = _slide(player,-from*12.0)
			status = "The crest caught you. Turn into it, roll, or wait."
		was_contact[lane] = true
	flow_clock = (flow_clock+1)%PERIOD

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to the boulevard"
	if player.distance_to(ENTRY) < 31.0:
		return "E / B: Back to the boulevard"
	if player.distance_to(BELLWAY) < 25.0:
		return "E / B: Enter the bellway" if shortcut_open else "The keeper knows this route"
	if player.distance_to(KEEPER) < 31.0:
		return "E / B: Speak with the keeper" if shortcut_open else "E / B: Free the spillway keeper"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 31.0:
		returned = true
	elif shortcut_open and player.distance_to(BELLWAY) < 25.0:
		bellway_requested = true
	elif player.distance_to(KEEPER) < 31.0:
		if shortcut_open:
			status = "KEEPER: The south pilaster can carry a refuge shelf. Use my wedge."
		else:
			restore_keeper()
			status = "KEEPER: Pin those grates! Take my wedge to the south pilaster."
