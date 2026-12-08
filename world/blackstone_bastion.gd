extends "res://world/fallen_route.gd"
## A real ranged threat with a locked aim, flying bolt, and stone cover.
const MAP := [
	"####################",
	"#..............C...#",
	"#..##..####.....#..#",
	"#..##..#..#....S...#",
	"#......#...........#",
	"#..#.......##.....D#",
	"#..#..##...##......#",
	"#.....##...........#",
	"#.E.......G........#",
	"####################",
]
const ENTRY := Vector2(80,272)
const ARCHER := Vector2(496,112)
const RECORD := Vector2(496,48)
const CISTERN_WEST := Vector2(80,144)
const CISTERN_EAST := Vector2(560,112)
const EAST_GATE := Vector2(592,176)
const MAX_HP := 62
const SPEED := 5.2
const RANGE := 210.0
const RECORD_TEXT := "Blackstone levy: bread for the families was diverted to the Crown."

var granary_requested := false
var cistern_requested := ""
var cistern_open := false
var bolt := Vector2.ZERO
var bolt_heading := Vector2.ZERO
var bolt_ticks := 0
var blocked_at := Vector2.ZERO
var block_ticks := 0

func _init() -> void:
	player = ENTRY
	enemy = ARCHER
	foe_hp = MAX_HP
	status = "The north rampart watches the courtyard. Use the pillars when the bow draws."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func step(heading: Vector2, action := "", guard := false) -> void:
	super.step(heading,action,guard)
	if block_ticks > 0:
		block_ticks -= 1
	if fighter.hp <= 0 or returned or bolt_ticks <= 0:
		return
	var sample := bolt+bolt_heading*SPEED
	if not clear_line(bolt,sample):
		_spend_bolt(sample)
		return
	if sample.distance_to(player) <= 12.0 and clear_line(sample,player):
		var result := fighter.take_damage(22,bolt-player)
		if result != "evaded":
			_spend_bolt(sample)
			status = "Perfect block. Close the gap while it reloads." if result == "perfect" else ("Bolt caught by the shield." if result == "blocked" else "The bolt landed. Break line of sight with stone.")
			return
	bolt = sample
	bolt_ticks -= 1

func _spend_bolt(point: Vector2) -> void:
	blocked_at = point
	block_ticks = 7
	bolt_ticks = 0

func sentry_step() -> void:
	var toward := player-enemy
	match foe_state:
		Sentry.WATCH:
			if toward.length() <= RANGE and clear_line(enemy,player):
				foe_direction = toward.normalized()
				foe_state = Sentry.WINDUP
				foe_ticks = 35
				status = "The bow has picked a line. Get behind stone or move across the lane."
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks <= 0:
				bolt_heading = foe_direction
				bolt = enemy
				bolt_ticks = 40
				foe_state = Sentry.RECOVER
				foe_ticks = 41
		Sentry.RECOVER:
			foe_ticks -= 1
			if toward.length() < 54.0:
				enemy = _slide(enemy,-toward.normalized()*0.70)
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH
		Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		clear_watch()
	elif heavy:
		foe_state = Sentry.STAGGER
		foe_ticks = 18
		status = "Heavy hit broke the draw."

func clear_watch() -> void:
	foe_state = Sentry.DEAD
	foe_hp = 0
	bolt_ticks = 0
	status = "The north rampart is clear. Look for the quartermaster's record."

func restore_record() -> void:
	clear_watch()
	claimed = true
	shortcut_open = true
	status = RECORD_TEXT

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Return to the road"
	if player.distance_to(ENTRY) < 34.0:
		return "E / B: Back to the Blackstone road"
	if player.distance_to(CISTERN_WEST) < 31.0:
		return "E / B: Down to the rain cistern"
	if cistern_open and player.distance_to(CISTERN_EAST) < 31.0:
		return "E / B: Down the rear stair"
	if player.distance_to(RECORD) < 35.0:
		return "E / B: Check the levy record"
	if player.distance_to(EAST_GATE) < 36.0:
		return "E / B: Enter the granary" if shortcut_open else "Granary gate: counterweight locked"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 34.0:
		returned = true
	elif player.distance_to(CISTERN_WEST) < 31.0:
		cistern_requested = "west"
	elif cistern_open and player.distance_to(CISTERN_EAST) < 31.0:
		cistern_requested = "east"
	elif player.distance_to(RECORD) < 35.0:
		if foe_state != Sentry.DEAD:
			status = "The rampart archer covers the quartermaster's position."
		elif not claimed:
			restore_record()
		else:
			status = RECORD_TEXT
	elif player.distance_to(EAST_GATE) < 36.0 and shortcut_open:
		granary_requested = true
