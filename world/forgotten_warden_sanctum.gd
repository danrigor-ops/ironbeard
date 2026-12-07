extends "res://world/fallen_route.gd"
## A moving wall of current has a normal service gap; a stored worker can widen it once.
const MAP := [
	"####################",
	"#...###....###....D#",
	"#..........#.......#",
	"#..##.......G......#",
	"#.......#..........#",
	"#.E....A......K....#",
	"#.......#..........#",
	"#..#........G......#",
	"#....##....###.....#",
	"####################",
]
const ENTRY := Vector2(80,176)
const STATION := Vector2(240,176)
const WARDEN := Vector2(464,176)
const OUTLET := Vector2(592,48)
const MAX_HP := 192
const WAVE_START := 591.0
const WAVE_END := 297.0
const WAVE_THICKNESS := 7.0
const WAVE_SPEED := 6.0
const GAP_HALF := 21.0
const CENTER := 176.0
const NORTH := 112.0
const SOUTH := 224.0
const HAMMER_REACH := 65.0
const HAMMER_ARC := 0.49
enum Move { HAMMER, CURRENT }

var move := Move.HAMMER
var wave_next := false
var wave_x := -1.0
var previous_x := -1.0
var wave_north := false
var north_next := false
var wave_hit := false
var echo_ready := false
var echo_spent := false
var shared_wave := false

func _init() -> void:
	player = ENTRY
	enemy = WARDEN
	foe_hp = MAX_HP
	status = "The Warden is still clearing the floor. The west station can hold an echo."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func body_keepout() -> float:
	return 32.0

func gap_y() -> float:
	return NORTH if wave_north else SOUTH

func safe_gap(y: float) -> bool:
	return absf(y-gap_y()) <= GAP_HALF or (shared_wave and absf(y-CENTER) <= GAP_HALF)

func sweeps(point: Vector2) -> bool:
	return wave_x >= WAVE_END and point.x >= WAVE_END and point.x <= WAVE_START and point.x >= wave_x-WAVE_THICKNESS and point.x <= previous_x+WAVE_THICKNESS and not safe_gap(point.y)

func _recover(ticks: int, staggered := false) -> void:
	foe_state = Sentry.STAGGER if staggered else Sentry.RECOVER
	foe_ticks = ticks

func _start_current() -> void:
	move = Move.CURRENT
	wave_next = false
	wave_north = north_next and foe_hp <= MAX_HP/2
	north_next = not north_next if foe_hp <= MAX_HP/2 else true
	shared_wave = echo_ready
	if shared_wave:
		echo_ready = false
		echo_spent = true
	wave_hit = false
	wave_x = -1.0
	foe_state = Sentry.WINDUP
	foe_ticks = 47 if foe_hp <= MAX_HP/2 else 56
	status = "The echo grounds the middle gap. The side gap is still open." if shared_wave else ("The wall is charging. Use the north gap." if wave_north else "The wall is charging. Use the south gap.")

func sentry_step() -> void:
	var toward := player-enemy
	match foe_state:
		Sentry.WATCH:
			if toward.length() > 150.0 or not clear_line(enemy,player):
				return
			foe_direction = toward.normalized()
			if wave_next:
				_start_current()
			elif toward.length() <= 56.0:
				move = Move.HAMMER
				wave_next = true
				foe_ticks = 28
				foe_state = Sentry.WINDUP
				status = "The Warden lowers its hammer. Parry it or leave the arc."
			else:
				enemy = _slide(enemy,foe_direction*0.78)
		Sentry.WINDUP:
			if move == Move.CURRENT and wave_x >= 0.0:
				previous_x = wave_x
				wave_x = maxf(WAVE_END,wave_x-WAVE_SPEED)
				if sweeps(player) and not wave_hit:
					wave_hit = true
					fighter.take_damage(31,Vector2.ZERO)
				if wave_x <= WAVE_END:
					wave_x = -1.0
					_recover(75 if shared_wave else 52)
					status = "Shared current cools the core. Take the long opening." if shared_wave else "The wall has passed. The core is exposed."
				return
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			if move == Move.CURRENT:
				wave_x = WAVE_START
				previous_x = WAVE_START
				if sweeps(player):
					wave_hit = true
					fighter.take_damage(31,Vector2.ZERO)
				return
			var caught := toward.length() <= HAMMER_REACH and toward.normalized().dot(foe_direction) >= HAMMER_ARC and clear_line(enemy,player)
			var result := fighter.take_damage(31,-toward) if caught else "miss"
			_recover(33 if result == "perfect" else 24,result == "perfect")
			status = "Hammer caught. The chest seal has slipped." if result == "perfect" else "The hammer falls. Get a hit in before it resets."
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, _heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	if foe_state not in [Sentry.RECOVER,Sentry.STAGGER]:
		block_flash = 10
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 8
	if foe_hp == 0:
		restore_victory()

func restore_victory() -> void:
	foe_state = Sentry.DEAD
	foe_hp = 0
	wave_x = -1.0
	shared_wave = false
	echo_ready = false
	shortcut_open = true
	status = "The Warden falls silent. The stair to the Throne Beneath is open."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to the workshop"
	if player.distance_to(ENTRY) < 27.0:
		return "E / B: Back to the workshop"
	if foe_state != Sentry.DEAD and player.distance_to(STATION) < 28.0:
		if echo_spent: return "The station is spent"
		return "Echo ready" if echo_ready else "E / B: Record a grounding echo"
	if player.distance_to(OUTLET) < 31.0:
		return "Throne stair open" if shortcut_open else "The Warden holds the stair"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 27.0:
		returned = true
	elif player.distance_to(STATION) < 28.0 and foe_state != Sentry.DEAD and not echo_ready and not echo_spent:
		echo_ready = true
		status = "Your echo will ground the middle gap on the next sweep."
	elif player.distance_to(OUTLET) < 31.0 and shortcut_open:
		status = "A royal order covers the old rule. Only one voice is permitted below."
