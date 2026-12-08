extends "res://world/fallen_route.gd"
## One counterweight works two walkways until its far brake is pinned.
const MAP := [
	"####################",
	"#.....~~.....~~....#",
	"#.....~~.....~~.C..#",
	"#...W.ww.....~~....#",
	"#.E...~~.##..~~....#",
	"#.....~~.....~~...D#",
	"#.....~~..M..ee.A..#",
	"#.....~~.....~~....#",
	"#.....~~.....~~....#",
	"####################",
]
const ENTRY := Vector2(80,144)
const WEST_WINCH := Vector2(144,112)
const MIDDLE_WINCH := Vector2(336,208)
const ANCHOR := Vector2(528,208)
const REGISTER := Vector2(528,80)
const HALL_PASS := Vector2(592,176)
enum Beam { NONE, WEST, EAST, BOTH }
var beam := Beam.NONE
var motion := 0
var pinned := false
var hall_requested := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "The quarry register lies across two gaps. One weight, two spans."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var symbol: String = MAP[c.y][c.x]
	if symbol == "~" or (symbol == "w" and not span_open(Beam.WEST)) or (symbol == "e" and not span_open(Beam.EAST)):
		return "#"
	return symbol

func span_open(which: int) -> bool:
	return motion == 0 and (beam == which or beam == Beam.BOTH)

func restore_refuge(saved_anchor: bool, saved_register: bool) -> void:
	pinned = saved_anchor
	claimed = saved_register
	shortcut_open = saved_register
	beam = Beam.BOTH if pinned else Beam.NONE
	if claimed:
		status = "Two stable spans. The old clerk's passage leads into the Oath Hall."
	elif pinned:
		status = "Both spans are pinned. The far register is still there to read."

func step(heading: Vector2, action := "", guard := false) -> void:
	if motion > 0:
		motion -= 1
	super.step(heading,action,guard)

func hint() -> String:
	if player.distance_to(ENTRY) < 27.0:
		return "E / B: Back to the watch loft"
	if player.distance_to(WEST_WINCH) < 27.0:
		return "E / B: Lower west span" if not pinned else "Both spans pinned"
	if player.distance_to(MIDDLE_WINCH) < 27.0:
		return "E / B: Switch the weight" if not pinned else "Both spans pinned"
	if player.distance_to(ANCHOR) < 27.0:
		return "E / B: Pin both spans" if not pinned else "Anchor locked"
	if player.distance_to(REGISTER) < 27.0:
		return "E / B: Read the quarry register"
	if player.distance_to(HALL_PASS) < 29.0:
		return "E / B: Use the clerk's passage" if claimed else "Read the quarry register"
	return ""

func interact() -> void:
	if player.distance_to(ENTRY) < 27.0:
		returned = true
	elif player.distance_to(WEST_WINCH) < 27.0 and not pinned and motion == 0 and beam != Beam.WEST:
		beam = Beam.WEST
		motion = 34
		status = "The west span descends. Let it settle before crossing."
	elif player.distance_to(MIDDLE_WINCH) < 27.0 and not pinned and motion == 0:
		beam = Beam.WEST if beam == Beam.EAST else Beam.EAST
		motion = 34
		status = "The weight moves west. The east span rises." if beam == Beam.WEST else "The weight moves east. The west span rises."
	elif player.distance_to(ANCHOR) < 27.0 and not pinned and motion == 0 and beam == Beam.EAST:
		pinned = true
		beam = Beam.BOTH
		motion = 29
		status = "The crew's reserve pin holds both spans. There is a way back now."
	elif player.distance_to(REGISTER) < 27.0:
		if not pinned:
			status = "Pin both spans first. This way out was meant to stay open."
			return
		claimed = true
		shortcut_open = true
		status = "Thirty-six left through here. The sentry put his own name last."
	elif player.distance_to(HALL_PASS) < 29.0 and shortcut_open:
		hall_requested = true
