extends "res://world/fallen_route.gd"
## The tide is announced as a fixed channel, not a homing effect.
const MAP := [
	"####################",
	"#..###........##...#",
	"#.........G......D.#",
	"#.##..........G....#",
	"#....N...#.........#",
	"#..........P..K....#",
	"#....#.........#...#",
	"#....##............#",
	"#.E.........G......#",
	"####################",
]
const ENTRY := Vector2(80,272)
const KING := Vector2(464,176)
const NAMES := Vector2(176,144)
const GATE := Vector2(560,80)
const WEDGE_POST := Vector2(272,240)
const SOUTH_REFUGE := Rect2(416,224,32,32)
const HIGH_STONE := Rect2(352,160,32,32)
const SIDE_STONE := Rect2(416,128,32,32)
const NORTH_TIDE := Rect2(288,32,288,144)
const SOUTH_TIDE := Rect2(288,176,288,112)
const MAX_HP := 150
const BACKWASH_WARNING := 44

enum Attack { CLEAVE, TIDE }

var furnace_requested := false
var has_names := false
var side_stone := false
var has_wedge := false
var relief_shelf := false
var attack := Attack.CLEAVE
var next_attack := Attack.CLEAVE
var tide := NORTH_TIDE
var wash := 0
var wash_lane := NORTH_TIDE
var double_tide := false
var backwash := false

func _init() -> void:
	player = ENTRY
	enemy = KING
	foe_hp = MAX_HP
	status = "The throne faces an empty memorial. Its king will not turn away."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func body_keepout() -> float:
	return 32.0

func sheltered(point: Vector2) -> bool:
	return HIGH_STONE.has_point(point) or (side_stone and SIDE_STONE.has_point(point)) or (relief_shelf and SOUTH_REFUGE.has_point(point))

func tide_threatens(point: Vector2) -> bool:
	return tide.has_point(point) and not sheltered(point)

func sentry_step() -> void:
	var toward := player-enemy
	wash = maxi(0,wash-1)
	match foe_state:
		Sentry.WATCH:
			if toward.length() > 176.0 or not clear_line(enemy,player):
				return
			foe_direction = toward.normalized()
			if next_attack == Attack.TIDE:
				attack = Attack.TIDE
				next_attack = Attack.CLEAVE
				tide = NORTH_TIDE if player.y < 176.0 else SOUTH_TIDE
				foe_state = Sentry.WINDUP
				double_tide = foe_hp <= MAX_HP/2
				backwash = false
				foe_ticks = 48 if double_tide else 59
				var name := "North" if tide == NORTH_TIDE else "South"
				status = name+" flood, then backwash. Watch both channels." if double_tide else name+" channel fills. Move to high stone."
			elif toward.length() <= 58.0:
				attack = Attack.CLEAVE
				next_attack = Attack.TIDE
				foe_state = Sentry.WINDUP
				foe_ticks = 28
				status = "The crown blade rises. Read the front of the swing."
			else:
				enemy = _slide(enemy,foe_direction*0.82)
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			var outcome := "miss"
			if attack == Attack.TIDE:
				wash = 18
				wash_lane = tide
				if tide_threatens(player):
					outcome = fighter.take_damage(23 if backwash else 27,Vector2.ZERO)
				if double_tide and not backwash:
					backwash = true
					tide = SOUTH_TIDE if tide == NORTH_TIDE else NORTH_TIDE
					foe_ticks = BACKWASH_WARNING
					status = "South backwash! Return north or find high stone." if tide == SOUTH_TIDE else "North backwash! Return south or find high stone."
					return
			elif toward.length() <= 66.0 and toward.normalized().dot(foe_direction) >= 0.20 and clear_line(enemy,player):
				outcome = fighter.take_damage(30,-toward)
			foe_state = Sentry.STAGGER if outcome == "perfect" else Sentry.RECOVER
			foe_ticks = 50 if outcome == "perfect" else ((54 if backwash else 41) if attack == Attack.TIDE else 32)
			status = "The crown blade catches on your guard." if outcome == "perfect" else ("The water recedes. Strike now." if attack == Attack.TIDE else "The king has overcommitted to the cut.")
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	if foe_state == Sentry.WATCH or foe_state == Sentry.WINDUP:
		if not heavy:
			block_flash = 8
			status = "Tide armour turns your axe. Strike after his attack."
			return
		damage = maxi(1,damage/4)
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 7
	if foe_hp == 0:
		restore_victory()

func restore_victory() -> void:
	foe_state = Sentry.DEAD
	foe_hp = 0
	wash = 0
	backwash = false
	double_tide = false
	shortcut_open = true
	status = "The king falls. Behind the memorial, the old Emberforge stairs open."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to the boulevard"
	if player.distance_to(ENTRY) < 32.0:
		return "E / B: Back to the boulevard"
	if player.distance_to(NAMES) < 32.0:
		if side_stone:
			return "Evacuation refuge raised"
		return "E / B: Read the names aloud" if has_names else "E / B: Inspect the memorial"
	if has_wedge and player.distance_to(WEDGE_POST) < 30.0:
		return "South refuge: raised" if relief_shelf else "E / B: Wedge up the south refuge"
	if player.distance_to(GATE) < 34.0:
		return "E / B: Enter the Emberforge" if shortcut_open else "Emberforge stairs: sealed"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 32.0:
		returned = true
	elif player.distance_to(NAMES) < 32.0 and not side_stone:
		if has_names:
			side_stone = true
			status = "The names wake an evacuation platform. Use the extra patch of high stone."
		else:
			status = "The Crown left the stone blank. Someone scratched names in a refuge."
	elif has_wedge and player.distance_to(WEDGE_POST) < 30.0:
		relief_shelf = true
		status = "The keeper’s wedge raises a high patch in the south flood lane."
	elif player.distance_to(GATE) < 34.0 and shortcut_open:
		furnace_requested = true
