extends "res://world/fallen_route.gd"
## The old foundry guard has been rebuilt as a sparring press.
const MAP := [
	"####################",
	"#..G...#....#...G..#",
	"#......#....#......#",
	"#................R.#",
	"#....G........G....#",
	"#.E.............P..#",
	"#....G........G....#",
	"#..................#",
	"#..G...#....#...G..#",
	"####################",
]
const ENTRY := Vector2(80,176)
const Records = preload("res://progression/shift_records.gd")
const BOARD := Vector2(560,112)
const START_PRESS := Vector2(528,176)
const PRESS := Vector2(392,176)
const HALF_STRIPE := 16.0
const FAN_REACH := 71.0
const FAN_DOT := 0.58
const HP := [58,78]

enum Move { FAN, STRIPE }
var pattern := Move.FAN
var wave := 0
var swings := 0
var stripe_at := 0.0
var stripe_vertical := false
var active := false
var mastered := false
var recorded := false
var replay_requested := false
var attempt_logged := false
var trial_ticks := 0
var board_open := false
var table: Array[Dictionary] = []
var new_best := false

func step(heading: Vector2, action := "", guard := false) -> void:
	if board_open:
		moving = false
		if action == "interact":
			board_open = false
		return
	if active and fighter.hp > 0:
		trial_ticks = mini(trial_ticks+1,Records.MAX_TICKS+1)
	super.step(heading,action,guard)

func _init() -> void:
	player = ENTRY
	enemy = PRESS
	foe_state = Sentry.DEAD
	foe_hp = 0
	status = "Second Shift: use the far lever to start. Your supplies stay outside."

func tile(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.y >= MAP.size() or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func begin_round() -> void:
	enemy = PRESS
	foe_state = Sentry.RECOVER
	foe_ticks = 57
	foe_hp = HP[wave]
	status = "First round: parry the press or step off its fan." if wave == 0 else "Second round: move off the hot stripe. It ignores guard."

func stripe_rect() -> Rect2:
	return Rect2(stripe_at-HALF_STRIPE,96,HALF_STRIPE*2,160) if stripe_vertical else Rect2(32,stripe_at-HALF_STRIPE,576,HALF_STRIPE*2)

func in_stripe(at: Vector2) -> bool:
	return stripe_rect().has_point(at)

func sentry_step() -> void:
	var toward := player-enemy
	match foe_state:
		Sentry.WATCH:
			foe_direction = toward.normalized()
			if wave == 1 and swings % 2 == 0:
				pattern = Move.STRIPE
				stripe_vertical = absf(toward.y) >= absf(toward.x) and player.y >= 96.0 and player.y < 256.0
				stripe_at = player.x if stripe_vertical else player.y
				foe_ticks = 33
				status = "Hot stripe set. Step across its edge."
			elif toward.length() <= 62.0 and clear_line(enemy,player):
				pattern = Move.FAN
				foe_ticks = 23 if wave == 1 else 31
				status = "The press draws back. Read the arc."
			else:
				enemy = _slide(enemy,foe_direction*1.15)
				return
			swings += 1
			foe_state = Sentry.WINDUP
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			var result := "miss"
			if pattern == Move.STRIPE:
				if in_stripe(player):
					result = fighter.take_damage(32,Vector2.ZERO)
			elif toward.length() < FAN_REACH and toward.normalized().dot(foe_direction) >= FAN_DOT and clear_line(enemy,player):
				result = fighter.take_damage(23,-toward)
			foe_state = Sentry.STAGGER if result == "perfect" else Sentry.RECOVER
			foe_ticks = 50 if result == "perfect" or pattern == Move.STRIPE else 40
			status = "Perfect block. Punish the open press." if result == "perfect" else "The press vents. Strike now."
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, _heavy: bool) -> void:
	if not active or foe_state == Sentry.DEAD:
		return
	if foe_state not in [Sentry.RECOVER,Sentry.STAGGER]:
		block_flash = 10
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 8
	if foe_hp > 0:
		return
	if wave == 0:
		wave = 1
		swings = 0
		begin_round()
		# Let the press re-seat before opening the final core.
		return
	active = false
	mastered = true
	foe_state = Sentry.DEAD
	status = "Both rounds clear in %s. Read the board by the lever." % Records.label(trial_ticks)

func hint() -> String:
	if board_open:
		return "E / B: Close the shift board"
	if fighter.hp == 0:
		return "Q / START: Back to the courtyard"
	if player.distance_to(ENTRY) < 30.0:
		return "E / B: Leave the trial"
	if not active and player.distance_to(BOARD) < 28.0:
		return "E / B: Read personal bests"
	if not active and player.distance_to(START_PRESS) < 29.0:
		return "E / B: Run it again" if mastered else "E / B: Start Second Shift"
	return ""

func interact() -> void:
	if player.distance_to(ENTRY) < 30.0:
		returned = true
	elif not active and player.distance_to(BOARD) < 28.0:
		board_open = true
	elif not active and player.distance_to(START_PRESS) < 29.0:
		if mastered:
			# A fresh practice run uses the existing reset path so gear and
			# medicine state come from the ledger, not the trial.
			replay_requested = true
			return
		active = true
		begin_round()

