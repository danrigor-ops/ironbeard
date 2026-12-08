extends "res://world/fallen_route.gd"
## Cable hauler follows a fixed lane after winding up; masonry can stop its skid.
const MAP := [
	"####################",
	"#......L...........#",
	"#..####.####...#####",
	"#..G....##.....D.C.#",
	"#......###.....#####",
	"#......G.....S.....#",
	"#..#####...........#",
	"#..........###.....#",
	"#.E..............E.#",
	"####################",
]
const SERVICE_RELEASE := Vector2(144,240)
const CANAL_DOOR := Vector2(560,272)
const ENTRY := Vector2(80,272)
const ISOLATOR := Vector2(240,48)
const CREW := Vector2(560,112)
const HATCH := Vector2(496,112)
const HAULER := Vector2(432,176)
const MAX_HP := 64
const CHARGE_SPEED := 5.0
const CHARGE_TICKS := 14

var charging := false
var isolated := false
var canal_requested := false
var surveyed_service := false

func _init() -> void:
	player = ENTRY
	enemy = HAULER
	foe_hp = MAX_HP
	status = "A call comes from behind the crew shelter. The cable hauler is loose."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func sentry_step() -> void:
	var toward := player-enemy
	match foe_state:
		Sentry.WATCH:
			if toward.length() <= 145.0 and clear_line(enemy,player):
				foe_direction = toward.normalized()
				if toward.length() < 80.0:
					foe_state = Sentry.WINDUP
					foe_ticks = 28
					charging = false
					status = "The hauler winds its cable. Get off its line or brace at impact."
				else:
					enemy = _slide(enemy,foe_direction*0.86)
		Sentry.WINDUP:
			foe_ticks -= 1
			if not charging:
				if foe_ticks == 0:
					charging = true
					foe_ticks = CHARGE_TICKS
				return
			var next := enemy+foe_direction*CHARGE_SPEED
			if not walkable(next):
				_end_charge(true,"The hauler struck stone. Its brake is exposed.")
				return
			if player.distance_to(next) <= 24.0 and clear_line(enemy,player):
				var outcome := fighter.take_damage(23,-toward)
				if outcome != "evaded":
					_end_charge(outcome == "perfect","Perfect block. The brake jumps its catch." if outcome == "perfect" else "The hauler rolls to a stop.")
					return
			enemy = next
			if foe_ticks <= 0:
				_end_charge(false,"The hauler overshot. Attack before its cable rewinds.")
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func _end_charge(exposed: bool, exchange: String) -> void:
	charging = false
	foe_state = Sentry.STAGGER if exposed else Sentry.RECOVER
	foe_ticks = 37 if exposed else 24
	status = exchange

func resolve_hit(damage: int, heavy: bool) -> void:
	if foe_state == Sentry.DEAD or damage <= 0:
		return
	if not heavy and foe_state in [Sentry.WATCH,Sentry.WINDUP]:
		block_flash = 11
		status = "The cable drum is armored. Wait for the brake or use a heavy."
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		disable_hauler(false)

func disable_hauler(from_isolator: bool) -> void:
	charging = false
	isolated = from_isolator
	foe_state = Sentry.DEAD
	foe_hp = 0
	shortcut_open = true
	status = "The isolator cut power. The crew shelter is open." if isolated else "The cable hauler is down. The crew shelter is open."

func restore_crew(from_isolator: bool) -> void:
	disable_hauler(from_isolator)
	claimed = true
	status = "The shelter is empty. The crew has made it back to Ironhold."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Return to the Pumpworks"
	if player.distance_to(ENTRY) < 34.0:
		return "E / B: Back to the Pumpworks"
	if player.distance_to(CANAL_DOOR) < 34.0:
		return "E / B: Descend to the lower canal" if claimed else "Canal lift: crew needed"
	if surveyed_service and player.distance_to(SERVICE_RELEASE) < 32.0 and foe_state != Sentry.DEAD:
		return "E / B: Pull the surveyed disconnect"
	if player.distance_to(ISOLATOR) < 34.0:
		return "Isolator: off" if isolated else "E / B: Cut the hauler's power"
	if player.distance_to(CREW) < 34.0:
		return "Shelter: evacuated" if claimed else "E / B: Open the crew shelter"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 34.0:
		returned = true
	elif player.distance_to(CANAL_DOOR) < 34.0:
		if claimed:
			canal_requested = true
		else:
			status = "The lower lift needs the crew. Check the shelter."
	elif surveyed_service and player.distance_to(SERVICE_RELEASE) < 32.0 and foe_state != Sentry.DEAD:
		disable_hauler(true)
		status = "The survey traced this disconnect. The hauler is intact; reach the crew."
	elif player.distance_to(ISOLATOR) < 34.0 and foe_state != Sentry.DEAD:
		disable_hauler(true)
	elif player.distance_to(CREW) < 34.0 and shortcut_open:
		if not claimed:
			claimed = true
			status = "Mara: The lift crew is clear. Tell the smith I still have his punch."
		else:
			status = "Only boot prints and a cold lantern remain."
