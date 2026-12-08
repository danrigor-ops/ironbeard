extends "res://world/fallen_route.gd"
## Two independent crossings: a call-and-ride ferry and an east-operated return bridge.
const MAP := [
	"####################",
	"#......~~~~~.......#",
	"#..##..~~~~~..##..E#",
	"#......~~~~~.....C.#",
	"#.....J~~~~~J......#",
	"#..##..~~~~~..##..E#",
	"#......~~~~~.......#",
	"#......DDDDD.....L.#",
	"#.E....~~~~~.......#",
	"####################",
]
const WEST_WINCH := Vector2(144,272)
const DEN_DOOR := Vector2(592,80)
const ENTRY := Vector2(80,272)
const WEST := Vector2(208,144)
const EAST := Vector2(400,144)
const RETURN_CRANK := Vector2(560,240)
const SOUNDING := Vector2(560,112)
const LOCKER := Vector2(144,144)
const RIDE_SPEED := 3.0
enum Travel { AT_DOCK, CALLING, RIDING }

var ferry := WEST
var destination := WEST
var travel := Travel.AT_DOCK
var seen_sounding := false
var den_requested := false
var preserved_hauler := false
var locker_requested := false
var locker_empty := false

func _init() -> void:
	player = ENTRY
	foe_state = Sentry.DEAD
	foe_hp = 0
	status = "Mara got the ferry moving. Call it at the marked dock."

func configure_crew(with_hauler: bool) -> void:
	preserved_hauler = with_hauler
	status = "Mara put the saved hauler on ferry duty." if with_hauler else "Mara rigged a spare winch to run the ferry."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var key: String = MAP[c.y][c.x]
	return "#" if key == "~" else key

func restore_canal() -> void:
	shortcut_open = true
	status = "The lower bridge is latched. The ferry can still use either dock."

func step(heading: Vector2, action := "", guard := false) -> void:
	if fighter.hp <= 0 or returned:
		return
	if travel == Travel.RIDING:
		moving = false
		_advance_ferry()
		fighter.step()
		return
	super.step(heading,action,guard)
	if travel != Travel.AT_DOCK:
		_advance_ferry()

func _advance_ferry() -> void:
	ferry = ferry.move_toward(destination,RIDE_SPEED)
	if travel == Travel.RIDING:
		player = ferry
	if ferry.is_equal_approx(destination):
		status = "Ferry docked. Step onto the stone." if travel == Travel.RIDING else "Ferry here. Use the dock to board."
		travel = Travel.AT_DOCK

func _available_dock() -> Vector2:
	if player.distance_to(WEST) < 27.0:
		return WEST
	if player.distance_to(EAST) < 27.0:
		return EAST
	return Vector2.ZERO

func hint() -> String:
	if travel == Travel.RIDING:
		return "Crossing the canal"
	if player.distance_to(ENTRY) < 34.0:
		return "E / B: Back to Cable Gallery"
	if preserved_hauler and player.distance_to(WEST_WINCH) < 30.0:
		return "Bridge: latched" if shortcut_open else "E / B: Let the hauler lower the bridge"
	if player.distance_to(RETURN_CRANK) < 34.0:
		return "Bridge: latched" if shortcut_open else "E / B: Lower the return bridge"
	if player.distance_to(DEN_DOOR) < 28.0:
		return "E / B: Enter the Devourer den"
	if player.distance_to(SOUNDING) < 36.0:
		return "E / B: Inspect the sounding rail"
	if player.distance_to(LOCKER) < 33.0:
		return "Empty ferry locker" if locker_empty else "E / B: Check Mara's locker"
	var dock := _available_dock()
	if dock != Vector2.ZERO:
		if travel == Travel.CALLING:
			return "Ferry is on its way"
		return "E / B: Ride across" if ferry == dock else "E / B: Call the ferry"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned or travel == Travel.RIDING:
		return
	if player.distance_to(ENTRY) < 34.0:
		returned = true
	elif preserved_hauler and player.distance_to(WEST_WINCH) < 30.0:
		if not shortcut_open:
			restore_canal()
			status = "The preserved hauler lowered the bridge from the west bank."
	elif player.distance_to(RETURN_CRANK) < 34.0:
		if not shortcut_open:
			restore_canal()
			status = "The return bridge is down. You can cross the lower span on foot."
	elif player.distance_to(DEN_DOOR) < 28.0:
		den_requested = true
	elif player.distance_to(SOUNDING) < 36.0:
		seen_sounding = true
		status = "Fresh scrape marks. The feeding plate echoes the sounding rail." if preserved_hauler else "Mara: Use the salvaged chain on the sounding plate. It will hold the jaw longer."
	elif player.distance_to(LOCKER) < 33.0 and not locker_empty:
		if shortcut_open:
			locker_requested = true
		else:
			status = "Mara left a note: lower the return bridge, then check my locker."
	elif travel == Travel.AT_DOCK:
		var dock := _available_dock()
		if dock == Vector2.ZERO:
			return
		if ferry == dock:
			destination = EAST if dock == WEST else WEST
			travel = Travel.RIDING
			player = dock
			status = "Hold fast. The ferry is crossing."
		else:
			destination = dock
			travel = Travel.CALLING
			status = "Calling the ferry to this bank."
