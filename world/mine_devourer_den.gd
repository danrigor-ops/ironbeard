extends "res://world/fallen_route.gd"
## The Devourer locks a visible ground target, then exposes its jaw on impact.
const MAP := [
	"####################",
	"#....#.............#",
	"#..##.............D#",
	"#.........G........#",
	"#..##..........#...#",
	"#......G...........#",
	"#............L.....#",
	"#....##............#",
	"#.E................#",
	"####################",
]
const ENTRY := Vector2(80,272)
const OUTLET := Vector2(592,80)
const BAIT := Vector2(432,208)
const LAIR := Vector2(496,144)
const MAX_HP := 132
const BURST_RADIUS := 43.0
const SLAM_RADIUS := 67.0
enum Threat { BURST, SLAM }

var threat := Threat.BURST
var target := LAIR
var clue := false
var reinforced_bait := false
var bait_ready := false
var bait_used := false
var baited_strike := false
var awaiting_slam := false
var dust := 0
var bastion_requested := false

func _init() -> void:
	player = ENTRY
	enemy = LAIR
	foe_hp = MAX_HP
	status = "The boards tremble. Move off the ripple, then strike the exposed jaw."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func radius() -> float:
	return SLAM_RADIUS if threat == Threat.SLAM else BURST_RADIUS

func visible_body() -> bool:
	return foe_state in [Sentry.RECOVER,Sentry.STAGGER] or (foe_state == Sentry.WINDUP and threat == Threat.SLAM)

func body_keepout() -> float:
	return 31.0 if visible_body() else 0.0

func sentry_step() -> void:
	dust = maxi(0,dust-1)
	match foe_state:
		Sentry.WATCH:
			if player.x < 154.0:
				return
			if awaiting_slam and player.distance_to(enemy) <= 99.0 and not bait_ready:
				threat = Threat.SLAM
				target = enemy
				baited_strike = false
				foe_ticks = 36
				status = "The Devourer rears. Back clear of the wide jaw slam."
			else:
				threat = Threat.BURST
				baited_strike = bait_ready
				target = BAIT if bait_ready else player
				if bait_ready:
					bait_ready = false
					bait_used = true
				foe_ticks = 38 if not baited_strike else 46
				status = "It took the bait. Keep clear of the sounding plate." if baited_strike else "Ripple locked. Leave the circle before it breaks."
			foe_state = Sentry.WINDUP
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			enemy = target
			dust = 14
			var result := "miss"
			if player.distance_to(target) <= radius() and clear_line(target,player):
				result = fighter.take_damage(32 if threat == Threat.BURST else 40,target-player)
			awaiting_slam = threat == Threat.BURST
			foe_state = Sentry.STAGGER if baited_strike or result == "perfect" else Sentry.RECOVER
			foe_ticks = (122 if reinforced_bait else 92) if baited_strike else (52 if threat == Threat.BURST else 45)
			if baited_strike:
				status = "The salvaged chain holds. Make the extra opening count." if reinforced_bait else "The rail trapped its jaw. A long opening, not a free kill."
			else:
				status = "Its jaw is exposed. Strike now." if result in ["miss","evaded","perfect"] else "The impact landed. Wait for a clean opening."
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, _heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	if foe_state not in [Sentry.RECOVER,Sentry.STAGGER]:
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		restore_victory()

func restore_victory() -> void:
	dust = 0
	foe_state = Sentry.DEAD
	foe_hp = 0
	shortcut_open = true
	status = "The Devourer is down. The old road gate has opened."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Return to the canal"
	if player.distance_to(ENTRY) < 34.0:
		return "E / B: Return to the canal"
	if player.distance_to(BAIT) < 31.0 and foe_hp > 0:
		if bait_ready or bait_used:
			return "Sounding plate: %s" % ("armed" if bait_ready else "spent")
		return ("E / B: Rig the chain bait" if reinforced_bait else "E / B: Ring the sounding plate") if clue else "A plate worn by feeding"
	if player.distance_to(OUTLET) < 37.0:
		return "E / B: Take the Blackstone road" if shortcut_open else "The beast blocks the east road"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 34.0:
		returned = true
	elif player.distance_to(BAIT) < 31.0 and foe_hp > 0:
		if clue and not bait_ready and not bait_used:
			bait_ready = true
			status = "The plate rings underfoot. Next time it burrows, clear the plate."
		elif not clue:
			status = "What makes it feed here? The canal sounding rail may tell you."
	elif player.distance_to(OUTLET) < 37.0 and shortcut_open:
		bastion_requested = true
