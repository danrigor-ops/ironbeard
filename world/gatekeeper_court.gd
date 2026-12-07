extends "res://world/fallen_route.gd"
## First Gatekeeper combat pass; timed geometry is shared by damage and telegraphs.
const MAP := [
	"####################",
	"#.....##...........#",
	"#........###..##..D#",
	"#..##..............#",
	"#..#.....G.....S...#",
	"#........G.........#",
	"#......###....##...#",
	"#.............E....#",
	"#.E................#",
	"####################",
]
const ENTRY := Vector2(80,272)
const CREW_ENTRY := Vector2(464,240)
const STAIRS := Vector2(592,80)
const ARMOUR_RACK := Vector2(560,144)
const KEEP := Vector2(496,144)
const MAX_HP := 140
enum Pattern { HAMMER_LINE, CHAIN_SWEEP }
var pattern := Pattern.HAMMER_LINE
var crew := false
var mine_requested := false
var rack_requested := false
var rack_empty := false

func _init() -> void:
	player = ENTRY
	enemy = KEEP
	foe_hp = MAX_HP
	status = "The Gatekeeper drags its hammer. Read the floor and watch its chain."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func body_keepout() -> float:
	return 37.0

func attack_reach() -> float:
	return 90.0 if pattern == Pattern.HAMMER_LINE else 58.0

func attack_arc() -> float:
	return 0.92 if pattern == Pattern.HAMMER_LINE else -0.20

func attack_threatens(point: Vector2) -> bool:
	var toward := point-enemy
	return toward.length() <= attack_reach() and toward.normalized().dot(foe_direction) >= attack_arc() and clear_line(enemy,point)

func sentry_step() -> void:
	var toward := player-enemy
	match foe_state:
		Sentry.WATCH:
			if toward.length() > 150.0 or not clear_line(enemy,player):
				return
			foe_direction = toward.normalized()
			if toward.length() <= attack_reach()-8.0:
				foe_state = Sentry.WINDUP
				foe_ticks = 36 if pattern == Pattern.HAMMER_LINE else 27
				status = "Hammer line: step across it." if pattern == Pattern.HAMMER_LINE else "Chain sweep: retreat or catch it with a timed block."
			else:
				enemy = _slide(enemy,foe_direction*0.83)
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks <= 0:
				var outcome := fighter.take_damage(36 if pattern == Pattern.HAMMER_LINE else 24,-toward) if attack_threatens(player) else "miss"
				foe_state = Sentry.STAGGER if outcome == "perfect" else Sentry.RECOVER
				foe_ticks = 41 if outcome == "perfect" else (35 if pattern == Pattern.HAMMER_LINE else 24)
				status = "Perfect block. Its armor is open." if outcome == "perfect" else ("The Gatekeeper is committed. Strike before it recovers." if outcome in ["miss","evaded"] else "The Gatekeeper recovers its footing.")
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				pattern = Pattern.CHAIN_SWEEP if pattern == Pattern.HAMMER_LINE else Pattern.HAMMER_LINE
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	if foe_state in [Sentry.WATCH,Sentry.WINDUP] and (player-enemy).normalized().dot(foe_direction) > 0.32:
		if not heavy:
			block_flash = 11
			status = "Its front plate caught the strike. Wait for recovery or flank it."
			return
		damage = maxi(1, damage/3)
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		restore_victory()

func restore_victory() -> void:
	foe_state = Sentry.DEAD
	foe_hp = 0
	shortcut_open = true
	status = "The Gatekeeper has fallen. The mine stair is unsealed."

func start_via_crew() -> void:
	crew = true
	player = CREW_ENTRY
	status = "The shift log marked this crew stair. You cleared the hammer lane."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to lift landing"
	if player.distance_to(ENTRY) < 34.0 or (crew and player.distance_to(CREW_ENTRY) < 33.0):
		return "E / B: Back to the lift"
	if player.distance_to(ARMOUR_RACK) < 30.0 and foe_state == Sentry.DEAD:
		return "Empty armour rack" if rack_empty else "E / B: Check armour rack"
	if player.distance_to(STAIRS) < 37.0:
		return "E / B: Descend to the Hollow Mines" if shortcut_open else "The Gatekeeper holds the stair"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 34.0 or (crew and player.distance_to(CREW_ENTRY) < 33.0):
		returned = true
	elif player.distance_to(ARMOUR_RACK) < 30.0 and foe_state == Sentry.DEAD and not rack_empty:
		rack_requested = true
	elif player.distance_to(STAIRS) < 37.0:
		if shortcut_open:
			mine_requested = true
		else:
			status = "The court seal holds while the Gatekeeper stands."
