extends "res://world/fallen_route.gd"
## Optional survey: choose the grounded catwalk or open the short, powered haulage route.
const MAP := [
	"####################",
	"#.............W....#",
	"#..##...#..###.....#",
	"#.....G.#..........#",
	"#.......#..........#",
	"#.E.....#......S...#",
	"#.....L.D..........#",
	"#.......#...###....#",
	"#.......#..........#",
	"####################",
]
const ENTRY := Vector2(80,176)
const GROUND := Vector2(208,112)
const POWER := Vector2(208,208)
const HAUL_GATE := Vector2(272,208)
const MARK := Vector2(464,48)
const KEEP := Vector2(496,176)
const MAX_HP := 106
const NONE := "none"
const BRACED := "braced"
const DIRECT := "direct"

var mode := NONE
var rushing := false
var rush_ticks := 0
var underway := false

func _init() -> void:
	player = ENTRY
	enemy = KEEP
	foe_hp = MAX_HP
	status = "The north catwalk is safe. Power the short gate and the hauler hits harder."

func tile(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.y >= MAP.size() or c.x >= MAP[0].length():
		return "#"
	return MAP[c.y][c.x]

func body_keepout() -> float:
	return 29.0

func _finish_rush(perfect := false) -> void:
	rushing = false
	foe_state = Sentry.STAGGER if perfect else Sentry.RECOVER
	foe_ticks = 48 if perfect else 43
	status = "Its rail teeth have stopped. Strike before it resets."

func sentry_step() -> void:
	var toward := player-enemy
	if rushing:
		var pace := 3.1 if mode != DIRECT else 5.0
		var next := _slide(enemy,foe_direction*pace)
		rush_ticks -= 1
		if player.distance_to(next) < 32 and clear_line(next,player):
			var outcome := fighter.take_damage(21 if mode != DIRECT else 34,(enemy-player).normalized())
			if outcome != "evaded":
				_finish_rush(outcome == "perfect")
				return
		if next.distance_to(enemy) < pace*0.45 or rush_ticks <= 0:
			_finish_rush()
			return
		enemy = next
		return
	match foe_state:
		Sentry.WATCH:
			if toward.length() > 156 or not clear_line(enemy,player):
				return
			foe_direction = toward.normalized()
			if toward.length() < 107:
				underway = true
				foe_state = Sentry.WINDUP
				foe_ticks = 44 if mode != DIRECT else 28
				status = "The hauler commits to one rail. Step out or time a guard."
			else:
				enemy = _slide(enemy,foe_direction*0.68)
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks <= 0:
				rushing = true
				rush_ticks = 28 if mode != DIRECT else 31
				status = "Hauler charging. It can't change direction."
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	if foe_state in [Sentry.WATCH,Sentry.WINDUP]:
		if (player-enemy).normalized().dot(foe_direction) > 0.3:
			block_flash = 9
			if not heavy:
				status = "Front teeth stop light hits. Wait for its recovery."
				return
			damage = maxi(1,damage/3)
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		rushing = false
		foe_state = Sentry.DEAD
		status = "The track is still. Look for the survey plate on the north wall."

func restore_survey(route_mode: String) -> void:
	mode = route_mode
	shortcut_open = mode == DIRECT
	underway = true
	foe_state = Sentry.DEAD
	foe_hp = 0
	claimed = true
	status = "The survey plate is back in Ironhold."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to Pumpworks"
	if player.distance_to(ENTRY) < 34:
		return "E / B: Back to Pumpworks"
	if player.distance_to(GROUND) < 34:
		return "E / B: Ground the rail" if not underway else "Points locked"
	if player.distance_to(POWER) < 34:
		return "E / B: Power the haulage gate" if not underway else "Points locked"
	if player.distance_to(MARK) < 34 and foe_state == Sentry.DEAD:
		return "E / B: Take survey plate" if not claimed else "Empty plate cradle"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 34:
		returned = true
	elif not underway and player.distance_to(GROUND) < 34:
		mode = BRACED
		shortcut_open = false
		status = "Grounded. Take the north catwalk. The next charge will be slower."
	elif not underway and player.distance_to(POWER) < 34:
		mode = DIRECT
		shortcut_open = true
		status = "The haulage gate is open. So is the hauler's full power."
	elif player.distance_to(MARK) < 34 and foe_state == Sentry.DEAD and not claimed:
		if mode == NONE:
			mode = BRACED
			# Approaching without operating the points leaves the dead system grounded.
		claimed = true
		status = "Survey plate: a relief shaft runs straight from Ironhold to Pumpworks."
