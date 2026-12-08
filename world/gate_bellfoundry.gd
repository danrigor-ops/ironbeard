extends "res://world/fallen_route.gd"
## Optional contract: the ringer chains two sweeps, unless a perfect guard breaks the rhythm.
const MAP := [
	"####################",
	"#.............W....#",
	"#...###............#",
	"#..........GG......#",
	"#..........GG......#",
	"#.E............S...#",
	"#......##..........#",
	"#......##..........#",
	"#..................#",
	"####################",
]
const ENTRY := Vector2(80,176)
const KEEPER := Vector2(496,176)
const CLAPPER := Vector2(464,48)
const MAX_HP := 82
var answering := false

func _init() -> void:
	player = ENTRY
	enemy = KEEPER
	foe_hp = MAX_HP
	status = "The ringer pulls twice. Perfect-guard the first stroke or wait for the answer."

func tile(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.y >= MAP.size() or c.x >= MAP[0].length():
		return "#"
	return MAP[c.y][c.x]

func attack_reach() -> float:
	return 68.0 if answering else 63.0

func attack_arc() -> float:
	return -0.12 if answering else 0.52

func threatens(point: Vector2) -> bool:
	var delta := point-enemy
	return delta.length() <= attack_reach() and delta.normalized().dot(foe_direction) >= attack_arc() and clear_line(enemy,point)

func sentry_step() -> void:
	var delta := player-enemy
	match foe_state:
		Sentry.WATCH:
			if delta.length() > 146 or not clear_line(enemy,player):
				return
			foe_direction = delta.normalized()
			if delta.length() < 60:
				answering = false
				foe_state = Sentry.WINDUP
				foe_ticks = 31
				status = "First stroke. The second is wider and faster."
			else:
				enemy = _slide(enemy,foe_direction*0.69)
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			var hit := fighter.take_damage(23 if answering else 17,-delta) if threatens(player) else "miss"
			if hit == "perfect":
				foe_state = Sentry.STAGGER
				foe_ticks = 40
				status = "Perfect block. The chain went slack."
			elif not answering:
				answering = true
				foe_direction = delta.normalized()
				foe_ticks = 17
				status = "Answering stroke! Break away or guard again."
			else:
				foe_state = Sentry.RECOVER
				foe_ticks = 49
				status = "Both pulls spent. Strike now."
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH
				answering = false

func resolve_hit(damage: int, _heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	if foe_state == Sentry.WINDUP:
		damage = maxi(1,damage/3)
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		foe_state = Sentry.DEAD
		status = "The ringer is still. Its clapper belongs in Ironhold."

func restore_contract() -> void:
	foe_hp = 0
	foe_state = Sentry.DEAD
	claimed = true
	status = "The bell hangs silent. Its clapper is back in Ironhold."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to Signal Gallery"
	if player.distance_to(ENTRY) < 34.0:
		return "E / B: Return to the gallery"
	if player.distance_to(CLAPPER) < 34.0:
		return "E / B: Take the bell clapper" if foe_state == Sentry.DEAD and not claimed else ("Empty bell cradle" if claimed else "The ringer holds its chain")
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 34.0:
		returned = true
	elif player.distance_to(CLAPPER) < 34.0 and foe_state == Sentry.DEAD and not claimed:
		claimed = true
		status = "Old evacuation bell. Three rings meant there was still a way home."
