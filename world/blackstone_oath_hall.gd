extends "res://world/fallen_route.gd"
## The oath repeats the first attack. Testimony can remove that repeat, not the foe.
const MAP := [
	"####################",
	"#.U................#",
	"#...##...##......#D#",
	"#..............G...#",
	"#..##..............#",
	"#.......G.....S....#",
	"#...##.............#",
	"#......L.....#.....#",
	"#.E................#",
	"####################",
]
const CLERK_ENTRY := Vector2(80,48)
const ENTRY := Vector2(80,272)
const WITNESS := Vector2(240,240)
const KNIGHT := Vector2(464,176)
const GATE := Vector2(592,80)
const MAX_HP := 128

var sluice_requested := false
var evidence := false
var via_clerk := false
var oath_broken := false
var echo := false
var first_parried := false

func _init() -> void:
	player = ENTRY
	enemy = KNIGHT
	foe_hp = MAX_HP
	status = "The hall repeats the knight's oath. Listen for the second swing."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func body_keepout() -> float:
	return 34.0

func reach() -> float:
	return 71.0 if echo else 57.0

func arc() -> float:
	return 0.76 if echo else 0.02

func threatens(point: Vector2) -> bool:
	var toward := point-enemy
	return toward.length() <= reach() and toward.normalized().dot(foe_direction) >= arc() and clear_line(enemy,point)

func sentry_step() -> void:
	var toward := player-enemy
	match foe_state:
		Sentry.WATCH:
			if toward.length() > 138.0 or not clear_line(enemy,player):
				return
			foe_direction = toward.normalized()
			if toward.length() <= 54.0:
				echo = false
				first_parried = false
				foe_state = Sentry.WINDUP
				foe_ticks = 31
				status = "The knight raises a wide cut. Its ward wants to repeat it." if not oath_broken else "The oath is broken. Read the single cut."
			else:
				enemy = _slide(enemy,foe_direction*0.80)
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			var outcome := "miss"
			if threatens(player):
				outcome = fighter.take_damage(24 if echo else 29,-toward)
			if not echo and not oath_broken and fighter.hp > 0:
				first_parried = outcome == "perfect"
				echo = true
				foe_ticks = 20
				# Echo from the second half can re-aim once, but never tracks after its warning.
				if foe_hp <= MAX_HP/2 and toward != Vector2.ZERO:
					foe_direction = toward.normalized()
				status = "The oath echoes. Read the narrow second line."
				return
			var exposed := outcome == "perfect" or (first_parried and outcome in ["miss","evaded"])
			foe_state = Sentry.STAGGER if exposed else Sentry.RECOVER
			foe_ticks = 48 if exposed else (36 if oath_broken else 27)
			status = "The oathsteel guard is open." if exposed else "The knight cannot answer until it recovers."
			echo = false
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	if foe_state in [Sentry.WATCH,Sentry.WINDUP] and (player-enemy).normalized().dot(foe_direction) > 0.32:
		if not heavy:
			block_flash = 11
			status = "The breastplate turns light blows. Punish the recovery."
			return
		damage = maxi(1,damage/4)
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		restore_victory()

func restore_victory() -> void:
	foe_state = Sentry.DEAD
	foe_hp = 0
	shortcut_open = true
	echo = false
	status = "The oath falls silent. The sluice stair is open."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to the granary"
	if player.distance_to(ENTRY) < 34.0:
		return "E / B: Back to the granary"
	if player.distance_to(WITNESS) < 34.0 and foe_hp > 0:
		return "Oath seal: broken" if oath_broken else ("E / B: Present the dispatch marks" if evidence else "An oath without a witness")
	if player.distance_to(GATE) < 36.0:
		return "E / B: Enter the Sunken Halls" if shortcut_open else "Sluice stair: oath sealed"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 34.0:
		returned = true
	elif player.distance_to(WITNESS) < 34.0 and foe_hp > 0:
		if evidence and not oath_broken:
			oath_broken = true
			status = "The dispatch marks void the oath. Its next cut will not echo."
		elif not evidence:
			status = "The oath claims the grain was paid out. Search the dispatch crates."
	elif player.distance_to(GATE) < 36.0 and shortcut_open:
		sluice_requested = true
