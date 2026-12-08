extends "res://world/fallen_route.gd"
## The first marching order and its echo never track after being called.
const MAP := [
	"####################",
	"#....#...#.....#..D#",
	"#.B.............#..#",
	"#...##.............#",
	"#.............G....#",
	"#.E..........K.....#",
	"#.......G.......#..#",
	"#..#...............#",
	"#.....#...#...#....#",
	"####################",
]
const ENTRY := Vector2(80,176)
const MEDKIT := Vector2(80,80)
const GENERAL := Vector2(432,176)
const OUTLET := Vector2(592,48)
const MAX_HP := 180
const PULSE_X := 192.0
const CLEAVE_REACH := 67.0
const CLEAVE_ARC := 0.51
const RISE_TICKS := 46
const ECHO_TICKS := 32
enum Move { CLEAVE, ORDER, ECHO }

var load_id := "none"
var medicine_used := false
var medicine_requested := false
var works_requested := false
var move := Move.CLEAVE
var order_next := false
var engaged := false
var first_rank := -1
var echo_rank := -1
var burst_rank := -1
var burst_ticks := 0
var reserve_rank := -1
var reserve_pending := false

func _init() -> void:
	player = ENTRY
	enemy = GENERAL
	foe_hp = MAX_HP
	status = "Orders still march when no one is left to obey."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func body_keepout() -> float:
	return 30.0

func row_of(point: Vector2) -> int:
	return floori(point.y / 32.0)

func echo_visible() -> bool:
	return foe_state == Sentry.WINDUP and (move == Move.ECHO or (move == Move.ORDER and load_id == "records"))

func safe_for(point: Vector2, rank: int) -> bool:
	return point.x < PULSE_X or row_of(point) != rank

func _pulse(rank: int) -> void:
	burst_rank = rank
	burst_ticks = 14
	if not safe_for(player,rank):
		fighter.take_damage(26,Vector2.ZERO)

func _open(ticks: int, staggered: bool) -> void:
	foe_state = Sentry.STAGGER if staggered else Sentry.RECOVER
	foe_ticks = ticks

func sentry_step() -> void:
	burst_ticks = maxi(0,burst_ticks-1)
	var toward := player-enemy
	match foe_state:
		Sentry.WATCH:
			if toward.length() > 163.0 or not clear_line(enemy,player):
				return
			engaged = true
			foe_direction = toward.normalized()
			if order_next:
				move = Move.ORDER
				first_rank = row_of(player)
				echo_rank = first_rank+1 if first_rank < 5 else first_rank-1
				reserve_pending = foe_hp <= MAX_HP / 2
				reserve_rank = first_rank if reserve_pending else -1
				foe_ticks = RISE_TICKS
				order_next = false
				foe_state = Sentry.WINDUP
				status = "Reserve called: first rank will return!" if reserve_pending else ("Sealed orders: solid rank first, dashed rank second." if load_id == "records" else "First rank, march! Leave the painted row.")
			elif toward.length() <= 56.0:
				move = Move.CLEAVE
				foe_state = Sentry.WINDUP
				foe_ticks = 28 if foe_hp > MAX_HP/2 else 24
				order_next = true
				status = "The General raises his blade. Read the sweep."
			else:
				enemy = _slide(enemy,foe_direction*0.70)
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			match move:
				Move.ORDER:
					_pulse(first_rank)
					move = Move.ECHO
					foe_ticks = ECHO_TICKS
					status = "Second rank, march! Dodge clear of the new solid row."
				Move.ECHO:
					_pulse(echo_rank)
					if reserve_pending:
						reserve_pending = false
						echo_rank = reserve_rank
						foe_ticks = ECHO_TICKS
						status = "Reserve rank! Return to the clear row before striking."
						return
					_open(53 if reserve_rank >= 0 else 43,false)
					status = "The ranks went past. Strike while he lowers the standard."
				Move.CLEAVE:
					var in_arc := toward.length() <= CLEAVE_REACH and toward.normalized().dot(foe_direction) >= CLEAVE_ARC and clear_line(enemy,player)
					var outcome := fighter.take_damage(30,-toward) if in_arc else "miss"
					_open(34 if outcome == "perfect" else 24,outcome == "perfect")
					status = "Perfect block. The General drops his guard." if outcome == "perfect" else "The blade passes. There is a brief opening."
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, _heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	if not foe_state in [Sentry.STAGGER,Sentry.RECOVER]:
		block_flash = 10
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 8
	if foe_hp == 0:
		restore_victory()

func restore_victory() -> void:
	foe_state = Sentry.DEAD
	foe_hp = 0
	burst_ticks = 0
	reserve_pending = false
	reserve_rank = -1
	shortcut_open = true
	status = "The orders fall silent. A tunnel opens into the Forgotten Kingdom."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to the wings"
	if player.distance_to(ENTRY) < 28.0:
		return "E / B: Back to the wings"
	if player.distance_to(MEDKIT) < 28.0 and load_id == "supplies":
		if medicine_used: return "Field dressing used"
		return "E / B: Bind wounds" if fighter.hp < 100 else "Field dressing / no wounds"
	if player.distance_to(OUTLET) < 29.0:
		return "E / B: Enter the Forgotten Kingdom" if shortcut_open else "The General holds the tunnel"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 28.0:
		returned = true
	elif player.distance_to(MEDKIT) < 28.0 and load_id == "supplies" and not medicine_used and fighter.hp < 100:
		medicine_requested = true
	elif player.distance_to(OUTLET) < 29.0 and shortcut_open:
		works_requested = true
