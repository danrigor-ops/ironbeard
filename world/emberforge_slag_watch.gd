extends "res://world/fallen_route.gd"
## The yard watch chooses a nearby fan or a ranged scrap lob. The lob
## locks its landing point before it falls, so space and cover matter.
const MAP := [
	"####################",
	"#....####..........#",
	"#...............C..#",
	"#......##..........#",
	"#...........W......#",
	"#....##.......##...#",
	"#....##............#",
	"#.E............#...#",
	"#.........###......#",
	"####################",
]
const ENTRY := Vector2(80,240)
const LOCKER := Vector2(528,80)
const WATCH := Vector2(400,144)
const MAX_HP := 72
const FAN_REACH := 61.0
const FAN_DOT := 0.32
const LOB_RADIUS := 29.0
const CLOSE_RECOVERY := 35
const LOB_RECOVERY := 29
enum Threat { FAN, LOB }
var attack := Threat.FAN
var aim_point := Vector2.ZERO
var landing_flash := 0

func _init() -> void:
	player = ENTRY
	enemy = WATCH
	foe_hp = MAX_HP
	status = "Workers’ awards were locked up with the scrap. Mind the yard watch."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func threatens(point: Vector2) -> bool:
	if attack == Threat.LOB:
		return point.distance_to(aim_point) <= LOB_RADIUS and clear_line(aim_point,point)
	var offset := point-enemy
	return offset.length() <= FAN_REACH and offset.normalized().dot(foe_direction) >= FAN_DOT and clear_line(enemy,point)

func sentry_step() -> void:
	var offset := player-enemy
	landing_flash = maxi(0,landing_flash-1)
	match foe_state:
		Sentry.WATCH:
			if offset.length() > 177.0 or not clear_line(enemy,player):
				return
			foe_direction = offset.normalized()
			attack = Threat.FAN if offset.length() <= 68.0 else Threat.LOB
			aim_point = player
			foe_state = Sentry.WINDUP
			foe_ticks = 29 if attack == Threat.FAN else 43
			status = "The watch winds back. Step behind it or parry the sweep." if attack == Threat.FAN else "The watch marks a spot for falling scrap. Move before it lands."
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			if attack == Threat.LOB:
				landing_flash = 12
				if threatens(player):
					fighter.take_damage(25,Vector2.ZERO)
				foe_state = Sentry.RECOVER
				foe_ticks = LOB_RECOVERY
				status = "The scrap arm is down. A long swing can reach from the rim."
			else:
				var result := fighter.take_damage(28,-offset) if threatens(player) else "miss"
				foe_state = Sentry.STAGGER if result == "perfect" else Sentry.RECOVER
				foe_ticks = CLOSE_RECOVERY if result in ["perfect","miss","evaded"] else 20
				status = "The guard drops. A tight light chain or a single heavy." if result == "perfect" else "The watch has to wind its arms back in."
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks == 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, heavy: bool) -> void:
	if foe_state == Sentry.DEAD or damage <= 0:
		return
	if foe_state in [Sentry.WATCH,Sentry.WINDUP]:
		var front := (player-enemy).normalized().dot(foe_direction) > -0.18
		if front or not heavy:
			block_flash = 10
			return
		# A flank heavy can hook the exposed hinge and interrupt a telegraph.
		foe_state = Sentry.STAGGER
		foe_ticks = 22
		status = "The blow catches the hinge. The attack is interrupted."
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		foe_state = Sentry.DEAD
		landing_flash = 0
		status = "The watch is down. Open the locker to read the crew’s award."

func restore_record() -> void:
	foe_hp = 0
	foe_state = Sentry.DEAD
	claimed = true
	status = "The crew’s award is recovered. The yard is quiet."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to Casting"
	if player.distance_to(ENTRY) < 29.0:
		return "E / B: Back to Casting"
	if player.distance_to(LOCKER) < 29.0:
		return "Locker: wait for the yard watch" if foe_state != Sentry.DEAD else ("Crew award recovered" if claimed else "E / B: Read the crew’s award")
	return ""

func interact() -> void:
	if player.distance_to(ENTRY) < 29.0:
		returned = true
	elif player.distance_to(LOCKER) < 29.0 and foe_state == Sentry.DEAD and not claimed:
		claimed = true
		status = "Crew award: Ashworks Plate and 55 XP. The inspector never came below."
