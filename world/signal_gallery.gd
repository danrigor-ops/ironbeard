extends "res://world/fallen_route.gd"
## The gallery's shutter and its narrow timing window are independent of the barracks.
const MAP := [
	"####################",
	"#......#...........#",
	"#..##..#...##..E...#",
	"#.......GGGGG.S....#",
	"#..##...###........#",
	"#....#......##.....#",
	"#.........###...L..#",
	"#..######...D......#",
	"#.P.E.......#..F...#",
	"####################",
]
const ENTRY := Vector2(80,272)
const BELL_DOOR := Vector2(496,272)
const LANDING_DOOR := Vector2(496,80)
const HATCH := Vector2(144,272)
const WARDEN := Vector2(464,112)
const LATCH := Vector2(528,208)
const SHUTTER := Vector2(400,240)
const WATCH_HP := 48

var rail_lit := false
var landing_requested := false
var bell_requested := false

func _init() -> void:
	player = ENTRY
	enemy = WARDEN
	foe_hp = WATCH_HP
	status = "Follow the iron track. Relight the signal beyond the shutter."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func sentry_step() -> void:
	var toward := player-enemy
	match foe_state:
		Sentry.WATCH:
			if toward.length() < 130.0 and clear_line(enemy,player):
				foe_direction = toward.normalized()
				if toward.length() < 53.0:
					foe_state = Sentry.WINDUP
					foe_ticks = 22
				else:
					enemy = _slide(enemy,foe_direction*0.86)
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks == 0:
				var outcome := "miss"
				if toward.length() < 42.0 and toward.normalized().dot(foe_direction) > 0.71 and clear_line(enemy,player):
					outcome = fighter.take_damage(21,-toward)
				foe_state = Sentry.STAGGER if outcome == "perfect" else Sentry.RECOVER
				foe_ticks = 27 if outcome == "perfect" else 9
				status = "Perfect block. The shutter guard is wide open." if outcome == "perfect" else ("Stay just off the blade, or catch the strike on your shield." if outcome == "hit" else "The blade is clear. A quick strike can catch the opening.")
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, _heavy: bool) -> void:
	if foe_state == Sentry.DEAD or damage <= 0:
		return
	if foe_state in [Sentry.WATCH,Sentry.WINDUP] and (player-enemy).normalized().dot(foe_direction) >= 0.28:
		block_flash = 11
		status = "The guard closes fast. Punish the swing or get behind it."
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		foe_state = Sentry.DEAD
		status = "The shutter guard fell. Reach the signal latch to the southeast."

func restore_signal() -> void:
	foe_state = Sentry.DEAD
	foe_hp = 0
	shortcut_open = true
	rail_lit = true
	status = "The signal is burning. The lower shutter stays open."

func hint() -> String:
	if rail_lit and player.distance_to(BELL_DOOR) < 33:
		return "E / B: Enter the Bellfoundry"
	if fighter.hp <= 0:
		return "Q / START: Return to Ironhold"
	if player.distance_to(LATCH) < 34.0:
		return "Signal latch: burning" if rail_lit else "E / B: Raise the signal"
	if player.distance_to(LANDING_DOOR) < 30.0:
		return "E / B: Enter the Lift Landing" if rail_lit else "Lift gate: relay unlit"
	if player.distance_to(HATCH) < 32.0:
		return "E / B: Return to Ironhold"
	return ""

func interact() -> void:
	if fighter.hp > 0 and not returned and rail_lit and player.distance_to(BELL_DOOR) < 33:
		bell_requested = true
		return
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(LATCH) < 34.0:
		if foe_state != Sentry.DEAD:
			status = "The latch rattles. The shutter guard is still at its post."
		elif not rail_lit:
			restore_signal()
			status = "Signal raised. Take the lower shutter back to Ironhold."
	elif player.distance_to(LANDING_DOOR) < 30.0:
		if rail_lit:
			landing_requested = true
		else:
			status = "The lift gate has no power. Raise the signal first."
	elif player.distance_to(HATCH) < 32.0:
		returned = true
