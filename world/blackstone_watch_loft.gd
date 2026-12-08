extends "res://world/fallen_route.gd"
## The ward's two bolts can sever the very ropes they once guarded.
const MAP := [
	"####################",
	"#....#.............#",
	"#..G.#.....##......#",
	"#..P.............X.#",
	"#.E..#........##...#",
	"#....#..####.......#",
	"#..P.............X.#",
	"#....#........#D####",
	"#....#........#..CQ#",
	"####################",
]
const ENTRY := Vector2(80,144)
const GATE := Vector2(496,240)
const REFUGE := Vector2(592,272)
const RECEIPT := Vector2(560,272)
const BAITS := [Vector2(112,112),Vector2(112,208)]
const LAUNCH := [Vector2(560,112),Vector2(560,208)]
const ROPES := [Vector2(384,112),Vector2(384,208)]
const WARNING := 38
const BOLT_STEP := 9.0
const LEFT_STOP := 40.0
var clock := 0
var focus := -1
var warning := 0
var bolt := Vector2.ZERO
var live := false
var cut: Array[bool] = [false,false]
var settle := 0
var rope_flash: Array[int] = [0,0]
var latch_flash := 0
var refuge_requested := false

func _init() -> void:
	player = ENTRY
	foe_state = Sentry.DEAD
	foe_hp = 0
	status = "Two crossbows watch the brass plates. Their bolts cross the cage ropes."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func restore_register() -> void:
	cut = [true,true]
	claimed = true
	shortcut_open = true
	status = "The signed exit order is safe. Both shutters stay unlatched."

func _tick_bolt() -> void:
	var next := bolt-Vector2(BOLT_STEP,0)
	if next.x <= LEFT_STOP or not clear_line(bolt,next):
		live = false
		settle = 16
		return
	if not cut[focus] and next.x <= ROPES[focus].x and bolt.x >= ROPES[focus].x:
		cut[focus] = true
		rope_flash[focus] = 23
		shortcut_open = cut[0] and cut[1]
		if shortcut_open:
			latch_flash = 28
			status = "Both ropes cut. The barred stair has lifted."
		else:
			status = "The bolt cut a rope. Make the other plate sound."
	if next.x <= player.x+10.0 and bolt.x >= player.x-10.0 and absf(player.y-bolt.y) < 13.0:
		var result := fighter.take_damage(24,Vector2.RIGHT)
		if result != "evaded":
			live = false
			settle = 16
	bolt = next

func step(heading: Vector2, action := "", guard := false) -> void:
	super.step(heading,action,guard)
	if fighter.hp <= 0 or returned:
		return
	clock += 1
	settle = maxi(0,settle-1)
	latch_flash = maxi(0,latch_flash-1)
	for i in range(2):
		rope_flash[i] = maxi(0,rope_flash[i]-1)
	if live:
		_tick_bolt()
	elif warning > 0:
		warning -= 1
		if warning == 0:
			bolt = LAUNCH[focus]
			live = true
	elif not shortcut_open and settle == 0:
		for i in range(2):
			if not cut[i] and player.distance_to(BAITS[i]) < 14.0:
				focus = i
				warning = WARNING
				status = "Plate sounded. Step clear: the crossbow has locked this lane."
				break

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to granary"
	if player.distance_to(ENTRY) < 26.0:
		return "E / B: Back to the granary"
	if player.distance_to(REFUGE) < 24.0 and claimed:
		return "E / B: Quarry refuge"
	if shortcut_open and player.distance_to(RECEIPT) < 26.0:
		return "Exit order recovered" if claimed else "E / B: Take the exit order"
	if not shortcut_open and player.distance_to(GATE) < 35.0:
		return "The barred stair has two ropes"
	return ""

func interact() -> void:
	if player.distance_to(ENTRY) < 26.0:
		returned = true
	elif claimed and player.distance_to(REFUGE) < 24.0:
		refuge_requested = true
	elif shortcut_open and not claimed and player.distance_to(RECEIPT) < 26.0:
		claimed = true
		status = "Exit order: let the quarry families go. Beneath it, a second hand: No exceptions."
