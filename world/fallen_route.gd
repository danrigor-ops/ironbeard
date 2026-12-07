extends RefCounted
## Authored, tile-aligned barracks and service passage. World units are native pixels.
const Fighter = preload("res://combat/fighter.gd")
const AXE = preload("res://combat/vanguard.tres")
const TILES := [
	"####################",
	"#..............C...#",
	"#..###.......##....#",
	"#..........#.......#",
	"#...#####.D##..S...#",
	"#.................##",
	"##.####.#####...#..#",
	"#.......L...G......#",
	"#.P............E...#",
	"####################",
]
const START := Vector2(80,272)
const SENTINEL := Vector2(496,144)
const DOOR := Vector2(336,144)
const CHEST := Vector2(496,48)
const WINCH := Vector2(272,240)
const EXIT := Vector2(496,272)

enum Sentry { WATCH, WINDUP, RECOVER, STAGGER, DEAD }

var fighter := Fighter.new(AXE)
var player := START
var enemy := SENTINEL
var foe_direction := Vector2.LEFT
var foe_state := Sentry.WATCH
var foe_hp := 65
var foe_ticks := 0
var block_flash := 0
var hit_flash := 0
var shortcut_open := false
var claimed := false
var returned := false
var walk_ticks := 0
var moving := false
var status := "Royal signal: cross the barracks and find the courier's cache."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= TILES.size() or c.x < 0 or c.x >= TILES[c.y].length():
		return "#"
	return TILES[c.y][c.x]

func walkable(p: Vector2) -> bool:
	for offset: Vector2 in [Vector2(-8,-6),Vector2(8,-6),Vector2(-8,6),Vector2(8,6)]:
		var c := Vector2i(((p+offset)/32.0).floor())
		var t := tile(c)
		if t == "#" or (t == "D" and not shortcut_open):
			return false
	return true

func clear_line(from: Vector2, to: Vector2) -> bool:
	var count := maxi(1,ceili(from.distance_to(to)/6.0))
	for i in range(1,count+1):
		var at := from.lerp(to,float(i)/count)
		var t := tile(Vector2i((at/32.0).floor()))
		if t == "#" or (t == "D" and not shortcut_open):
			return false
	return true

func _slide(from: Vector2, delta: Vector2) -> Vector2:
	var result := from
	if walkable(result + Vector2(delta.x,0)):
		result.x += delta.x
	if walkable(result + Vector2(0,delta.y)):
		result.y += delta.y
	return result

func body_keepout() -> float:
	return 22.0

func step(heading: Vector2, action := "", guard := false) -> void:
	moving = false
	if fighter.hp <= 0 or returned:
		return
	fighter.aim(heading)
	fighter.guard(guard)
	match action:
		"light": fighter.attack(0)
		"heavy": fighter.attack(1)
		"dodge": fighter.dodge(heading)
		"interact": interact()
	var direction := fighter.facing if fighter.phase == Fighter.Phase.DODGE else heading.limit_length()
	var goal := _slide(player,direction*1.85*fighter.move_scale())
	if foe_state != Sentry.DEAD and goal.distance_to(enemy) < body_keepout() and goal.distance_to(enemy) < player.distance_to(enemy):
		goal = player
	moving = not player.is_equal_approx(goal)
	if moving:
		walk_ticks += 1
	player = goal
	block_flash = maxi(0,block_flash-1)
	hit_flash = maxi(0,hit_flash-1)
	if foe_state != Sentry.DEAD:
		var hit := fighter.strike(enemy - player,1) if clear_line(player,enemy) else 0
		if hit > 0:
			resolve_hit(hit,fighter.power == 1)
		if foe_state != Sentry.DEAD:
			sentry_step()
	fighter.step()

func sentry_step() -> void:
	var toward := player - enemy
	match foe_state:
		Sentry.WATCH:
			if toward.length() <= 185.0:
				foe_direction = toward.normalized()
				if toward.length() < 56.0:
					foe_state = Sentry.WINDUP
					foe_ticks = 28
				else:
					enemy = _slide(enemy,foe_direction*0.72)
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks <= 0:
				var outcome := "miss"
				if toward.length() < 61.0 and toward.normalized().dot(foe_direction) > 0.42 and clear_line(enemy,player):
					outcome = fighter.take_damage(24,-toward)
				foe_state = Sentry.STAGGER if outcome == "perfect" else Sentry.RECOVER
				foe_ticks = 33 if outcome == "perfect" else 26
				if outcome == "perfect":
					status = "Perfect block. The sentinel's shield drops."
				elif outcome == "hit":
					status = "The spear bites. Watch the line before it lands."
				elif outcome == "evaded":
					status = "Clean dodge. Strike during recovery."
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, heavy: bool) -> void:
	if foe_state == Sentry.DEAD or damage <= 0:
		return
	var front := (player-enemy).normalized().dot(foe_direction) >= 0.35
	if front and foe_state in [Sentry.WATCH,Sentry.WINDUP]:
		if not heavy:
			block_flash = 11
			status = "Shield catches the blow. Heavy strike, flank or perfect block."
			return
		foe_state = Sentry.STAGGER
		foe_ticks = 31
		damage = maxi(1, damage/2)
		status = "Heavy strike opens the guard."
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		foe_state = Sentry.DEAD
		status = "The courier's cache is clear. Look along the north wall."

func hint() -> String:
	if fighter.hp == 0:
		return "Q / START: Return to the entry"
	if player.distance_to(WINCH) < 34.0 and not shortcut_open:
		return "E / B: Turn the freight winch"
	if player.distance_to(CHEST) < 36.0:
		return "E / B: Open the courier's cache" if not claimed else "Courier's cache: empty"
	if player.distance_to(EXIT) < 36.0:
		return "E / B: Return with the forge iron" if claimed else "The captain asked for the courier's cache."
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(WINCH) < 34.0 and not shortcut_open:
		shortcut_open = true
		status = "The freight bars rise. This shortcut stays open for the route."
	elif player.distance_to(CHEST) < 36.0:
		if foe_state != Sentry.DEAD:
			status = "The sentinel holds the cache."
		elif not claimed:
			claimed = true
			status = "Recovered: Royal Forge Iron. Bring it back to the exit."
		else:
			status = "Nothing else in the courier's cache."
	elif player.distance_to(EXIT) < 36.0:
		if claimed:
			returned = true
			status = "Back at the expedition door with Royal Forge Iron."
		else:
			status = "Return with the courier's cache to finish the route."
