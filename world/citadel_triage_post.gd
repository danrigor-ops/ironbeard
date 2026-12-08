extends "res://world/fallen_route.gd"
## Nera follows positions that the player actually walked through, rather
## than taking straight-line shortcuts across the pillars.
const MAP := [
	"####################",
	"#...##.#...###.....#",
	"#......G.....#...M.#",
	"#...#..#.....G.....#",
	"#...#..#..#..#.....#",
	"#.E....#..#..#.....#",
	"#......G.....G.....#",
	"#..#...#.....#.....#",
	"#......#.....#.....#",
	"####################",
]
const ENTRY := Vector2(80,176)
const ALCOVE := Vector2(560,80)
const LANES := [Rect2(224,64,32,32),Rect2(224,192,32,32),Rect2(416,96,32,32),Rect2(416,192,32,32)]
const PERIOD := 132
const WARN := 77
const FIRE := 105
const END_PULSE := 111
const FOLLOW_DELAY := 12

var clock := 0
var medic := ALCOVE
var following := false
var trail: Array[Vector2] = []
var had_hit := [false,false]

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "Nera’s in the far alcove. The gates flash before the wards fire."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func rhythm(bank: int) -> int:
	return posmod(clock+bank*62,PERIOD)

func warning(bank: int) -> bool:
	return not claimed and rhythm(bank) >= WARN and rhythm(bank) < FIRE

func firing(bank: int) -> bool:
	return not claimed and rhythm(bank) >= FIRE and rhythm(bank) < END_PULSE

func in_bank(bank: int,p: Vector2) -> bool:
	return LANES[bank*2].has_point(p) or LANES[bank*2+1].has_point(p)

func _guide_medic() -> void:
	trail.append(player)
	if trail.size() <= FOLLOW_DELAY:
		return
	var target: Vector2 = trail[0]
	# Close a small gap to the first breadcrumb without skipping the path.
	var next := _slide(medic,medic.direction_to(target)*minf(2.65,medic.distance_to(target)))
	medic = next
	while trail.size() > FOLLOW_DELAY and medic.distance_to(trail[0]) < 1.5:
		trail.pop_front()

func step(heading: Vector2, action := "", guard := false) -> void:
	if fighter.hp <= 0 or returned:
		return
	super.step(heading,action,guard)
	if returned or claimed:
		return
	clock = (clock+1)%PERIOD
	if following:
		_guide_medic()
	for bank in 2:
		if not firing(bank):
			had_hit[bank] = false
			continue
		if in_bank(bank,player) and not had_hit[bank]:
			had_hit[bank] = true
			if fighter.take_damage(18,Vector2.ZERO) == "hit":
				status = "Ward flare! Wait for the gate to go dark."
		if following and in_bank(bank,medic):
			following = false
			trail.clear()
			# Nera falls back to a known refuge; this is a retry, never a
			# permanently failed quest or a forced player reset.
			medic = ALCOVE
			status = "Nera retreated to the alcove. Cross early enough for both of you."

func restore_rescue() -> void:
	claimed = true
	following = false
	medic = ENTRY+Vector2(32,-16)
	trail.clear()
	status = "Nera is safe. The triage wards are cold."

func hint() -> String:
	if fighter.hp <= 0: return "Q / START: Back to the wings"
	if player.distance_to(ENTRY) < 27.0:
		if following:
			return "E / B: Escort Nera out" if medic.distance_to(ENTRY) < 42.0 else "Wait for Nera to catch up"
		return "E / B: Back to the wings"
	if not claimed and not following and player.distance_to(ALCOVE) < 28.0:
		return "E / B: Ask Nera to follow"
	return ""

func interact() -> void:
	if player.distance_to(ENTRY) < 27.0:
		if following:
			if medic.distance_to(ENTRY) < 42.0:
				restore_rescue()
				status = "Nera’s safe. She’s taking the clinic keys back to Ironhold."
		else:
			returned = true
	elif not claimed and not following and player.distance_to(ALCOVE) < 28.0 and clear_line(medic,player):
		following = true
		trail.clear()
		status = "NERA: You go first. If it lights up, don’t leave me on the gate."
