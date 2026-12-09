extends "res://world/fallen_route.gd"
## Route the live current with three floor mirrors. Blocking terrain,
## incoming direction and every visible turn come from the same trace.
const MAP := [
	"####################",
	"#...............#..#",
	"#.....M......M..#..#",
	"#..#............#..#",
	"#..#......#.....#..#",
	"#.S...M...#.....#..#",
	"#......#........#..#",
	"#.E....#.....R..D.C#",
	"#...............#.X#",
	"####################",
]
const ENTRY := Vector2(80,240)
const SOURCE := Vector2i(2,5)
const MIRRORS := [Vector2i(6,5),Vector2i(6,2),Vector2i(13,2)]
const RECEIVER := Vector2i(13,7)
const ARCHIVE := Vector2(592,240)
const AQUEDUCT_STAIR := Vector2(592,272)
const CACHE_DOOR := Vector2(528,240)

var surface: Array[bool] = [false,false,true]
var trace: Array[Vector2i] = []
var receiver_reached := false
var aqueduct_requested := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "The archive lens only accepts current from the north. Turn the mirrors."
	_refresh_trace()

static func center(at: Vector2i) -> Vector2:
	return Vector2(at*32)+Vector2(16,16)

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

static func reflect(heading: Vector2i, slash: bool) -> Vector2i:
	return Vector2i(-heading.y,-heading.x) if slash else Vector2i(heading.y,heading.x)

func _refresh_trace() -> void:
	trace = [SOURCE]
	var visited := {}
	var heading := Vector2i.RIGHT
	var current := SOURCE
	receiver_reached = false
	for i in 800:
		current += heading
		if tile(current) in ["#","D"]:
			break
		var state := Vector4i(current.x,current.y,heading.x,heading.y)
		if visited.has(state):
			break
		visited[state] = true
		if current == RECEIVER:
			trace.append(current)
			receiver_reached = heading == Vector2i.DOWN
			break
		var index := MIRRORS.find(current)
		if index >= 0:
			trace.append(current)
			heading = reflect(heading,surface[index])
		else:
			# Only the turning points and the last free cell are needed to draw.
			var ahead := tile(current+heading)
			if ahead in ["#","D"]:
				trace.append(current)
	shortcut_open = receiver_reached or claimed

func mirror_nearby() -> int:
	for i in MIRRORS.size():
		if player.distance_to(center(MIRRORS[i])) < 26.0:
			return i
	return -1

func restore_archive() -> void:
	claimed = true
	surface = [true,true,false]
	_refresh_trace()
	status = "The archive is open. Its names are yours to carry."

func hint() -> String:
	if player.distance_to(ENTRY) < 28.0:
		return "E / B: Back to the First Works"
	if mirror_nearby() >= 0 and not claimed:
		return "E / B: Turn the mirror"
	if player.distance_to(center(RECEIVER)) < 26.0:
		return "Receiver powered" if shortcut_open else "Receiver needs current from the north"
	if claimed and player.distance_to(AQUEDUCT_STAIR) < 15.0:
		return "E / B: Take the return aqueduct"
	if player.distance_to(ARCHIVE) < 28.0:
		return "Names recovered" if claimed else "E / B: Read the unbound names"
	return ""

func interact() -> void:
	if player.distance_to(ENTRY) < 28.0:
		returned = true
	elif claimed and player.distance_to(AQUEDUCT_STAIR) < 15.0:
		aqueduct_requested = true
	elif not claimed and receiver_reached and player.distance_to(ARCHIVE) < 28.0:
		restore_archive()
		status = "Unbound names recovered. These people were never the crown’s to keep."
	elif not claimed:
		var index := mirror_nearby()
		if index >= 0:
			surface[index] = not surface[index]
			_refresh_trace()
			status = "The lens takes the current. The archive door is open." if receiver_reached else "The beam turned. Follow the light to the next mirror."
