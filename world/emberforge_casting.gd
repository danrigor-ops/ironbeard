extends "res://world/fallen_route.gd"
const MAP := [
	"####################",
	"#...###.....###...D#",
	"#.......V.G........#",
	"#..#.............#.#",
	"#..#.......G.......#",
	"#.....L.......K....#",
	"#...##..........#..#",
	"#.............G....#",
	"#.E....A...........#",
	"####################",
]
const ENTRY := Vector2(80,272)
const YARD := Vector2(240,272)
const CASTING_LOG := Vector2(208,176)
const VENT := Vector2(272,80)
const VENT_BONUS := 34
const COLOSSUS := Vector2(464,176)
const OUTLET := Vector2(592,48)
const MAX_HP := 164
const PISTON_REACH := 64.0
const PURGE_REACH := 67.0
const PISTON_ARC := 0.43
const PISTON_OPEN := 20
const PURGE_OPEN := 48
enum Attack { PISTON, PURGE }

var citadel_requested := false
var yard_requested := false
var attack := Attack.PISTON
var next_attack := Attack.PISTON
var spent_heat := 0
var slate_read := false
var vent_armed := false
var vent_spent := false

func _init() -> void:
	player = ENTRY
	enemy = COLOSSUS
	foe_hp = MAX_HP
	status = "The Colossus is still casting locks. Watch the piston and the vents."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func body_keepout() -> float:
	return 37.0

func threatens(point: Vector2) -> bool:
	var toward := point-enemy
	if attack == Attack.PURGE:
		return toward.length() <= PURGE_REACH
	return toward.length() <= PISTON_REACH and toward.normalized().dot(foe_direction) >= PISTON_ARC and clear_line(enemy,point)

func sentry_step() -> void:
	var toward := player-enemy
	match foe_state:
		Sentry.WATCH:
			if toward.length() > 166.0 or not clear_line(enemy,player):
				return
			foe_direction = toward.normalized()
			if next_attack == Attack.PURGE:
				attack = Attack.PURGE
				next_attack = Attack.PISTON
				foe_state = Sentry.WINDUP
				foe_ticks = 42 if foe_hp <= MAX_HP/2 else 53
				status = "The vents all glow. Step outside the marked circle."
			elif toward.length() <= 59.0:
				attack = Attack.PISTON
				next_attack = Attack.PURGE
				foe_state = Sentry.WINDUP
				foe_ticks = 26
				status = "The piston locks forward. Parry or leave its line."
			else:
				enemy = _slide(enemy,foe_direction*0.87)
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			if attack == Attack.PURGE:
				spent_heat = 17
				if threatens(player): fighter.take_damage(24,Vector2.ZERO)
				foe_state = Sentry.RECOVER
				foe_ticks = PURGE_OPEN + (VENT_BONUS if vent_armed else 0)
				status = "Service vent dumps pressure. Longer core opening!" if vent_armed else "The purge exposes the whole core. Punish it from the rim."
				if vent_armed:
					vent_armed = false
					vent_spent = true
			else:
				var outcome := fighter.take_damage(33,-toward) if threatens(player) else "miss"
				foe_state = Sentry.STAGGER if outcome == "perfect" else Sentry.RECOVER
				foe_ticks = PISTON_OPEN if outcome == "perfect" or outcome in ["miss","evaded"] else 12
				status = "Piston seized. A quick heavy can reach the core." if outcome == "perfect" else "Short opening before the piston closes."
		Sentry.RECOVER, Sentry.STAGGER:
			spent_heat = maxi(0,spent_heat-1)
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, _heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	if foe_state == Sentry.WATCH or foe_state == Sentry.WINDUP:
		block_flash = 10
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 8
	if foe_hp == 0:
		restore_victory()

func restore_victory() -> void:
	foe_state = Sentry.DEAD
	foe_hp = 0
	spent_heat = 0
	vent_armed = false
	shortcut_open = true
	status = "The cast locks fall quiet. The stair to the Citadel of Ash is open."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to Patternworks"
	if player.distance_to(ENTRY) < 31.0:
		return "E / B: Back to Patternworks"
	if player.distance_to(YARD) < 28.0:
		return "E / B: Enter the Slag Yard"
	if player.distance_to(CASTING_LOG) < 30.0:
		return "E / B: Read the casting slate"
	if player.distance_to(VENT) < 29.0:
		if foe_state == Sentry.DEAD or vent_spent: return "Service vent exhausted"
		if vent_armed: return "Service vent armed for next purge"
		return "E / B: Arm service vent" if slate_read else "Inspect the casting slate first"
	if player.distance_to(OUTLET) < 31.0:
		return "E / B: Enter the Citadel of Ash" if shortcut_open else "Citadel stair: interlocked"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 31.0:
		returned = true
	elif player.distance_to(YARD) < 28.0:
		yard_requested = true
	elif player.distance_to(CASTING_LOG) < 30.0:
		slate_read = true
		status = "Workers: arm the north service vent before the next purge."
	elif player.distance_to(VENT) < 29.0 and slate_read and not vent_armed and not vent_spent and foe_state != Sentry.DEAD:
		vent_armed = true
		status = "Vent armed. Next purge opens the core longer, but still burns."
	elif player.distance_to(OUTLET) < 31.0 and shortcut_open:
		citadel_requested = true
