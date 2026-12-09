extends "res://world/fallen_route.gd"
## The shell, the collars and the last voice are distinct parts of the encounter.
const MAP := [
	"####################",
	"#.....##.........D.#",
	"#..##.......#......#",
	"#..........N.....#.#",
	"#....#.............#",
	"#.E..L.......K.....#",
	"#....#....W........#",
	"#..........S..B....#",
	"#......##..........#",
	"####################",
]
const ENTRY := Vector2(80,176)
const LECTERN := Vector2(176,176)
const WITNESS := Vector2(336,208)
const WITNESS_RADIUS := 14.0
const THRONE := Vector2(432,176)
const NORTH_LINK := Vector2(368,112)
const SOUTH_LINK := Vector2(368,240)
const CREW_BRAKE := Vector2(464,240)
const BRAKE_REOPEN_TICKS := 25
const OUTLET := Vector2(560,48)
const SHELL_HP := 92
const LAST_HP := 110
const SLASH_REACH := 64.0
const SLASH_ARC := 0.47
const SIGIL_RADIUS := 30.0
const REPLY_RADIUS := 35.0
enum Act { SHELL, BINDING, LAST, RELEASED }
enum Attack { BLADE, SIGIL, REPLY }

var act := Act.SHELL
var attack := Attack.BLADE
var sigil_next := false
var mark := Vector2.ZERO
var flash_at := Vector2.ZERO
var flash_radius := 0.0
var flash_ticks := 0
var north_cut := false
var south_cut := false
var confession_known := false
var words_spoken := false
var names_known := false
var names_read := false
var shelter_spent := false
var shelter_flash := false
var home_requested := false
var crew_brake_known := false
var crew_brake_spent := false
var crew_brake_pending := false

func _init() -> void:
	player = ENTRY
	enemy = THRONE
	foe_hp = SHELL_HP
	status = "HOLLOW KING: I kept the mountain alive. That is the same as saving it."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func body_keepout() -> float:
	return 31.0

func mark_radius() -> float:
	return REPLY_RADIUS if attack == Attack.REPLY else SIGIL_RADIUS

func _recover(ticks: int, staggered := false) -> void:
	foe_state = Sentry.STAGGER if staggered else Sentry.RECOVER
	foe_ticks = ticks

func _call_sigil() -> void:
	attack = Attack.SIGIL
	mark = player
	foe_state = Sentry.WINDUP
	foe_ticks = 35 if act == Act.LAST else 43
	status = "The throne marks your footing. Leave the circle."

func witness_ready() -> bool:
	return act == Act.LAST and names_read and not shelter_spent

func crew_brake_ready() -> bool:
	return crew_brake_known and not crew_brake_spent and act == Act.LAST and attack == Attack.REPLY and foe_state == Sentry.WINDUP

func _fire_mark() -> void:
	flash_radius = mark_radius()
	flash_at = mark
	flash_ticks = 13
	shelter_flash = false
	if player.distance_to(mark) <= flash_radius:
		if attack == Attack.REPLY and witness_ready() and player.distance_to(WITNESS) <= WITNESS_RADIUS:
			shelter_spent = true
			shelter_flash = true
			return
		fighter.take_damage(28 if act == Act.LAST else 24,Vector2.ZERO)

func sentry_step() -> void:
	flash_ticks = maxi(0,flash_ticks-1)
	var toward := player-enemy
	match foe_state:
		Sentry.WATCH:
			if act == Act.BINDING:
				if toward.length() <= 196.0:
					_call_sigil()
				return
			if toward.length() > 174.0 or not clear_line(enemy,player):
				return
			foe_direction = toward.normalized()
			if sigil_next:
				sigil_next = false
				_call_sigil()
			elif toward.length() <= 58.0:
				attack = Attack.BLADE
				sigil_next = true
				foe_state = Sentry.WINDUP
				foe_ticks = 25 if act == Act.LAST else 30
				status = "The Crown draws back. Read the blade."
			else:
				enemy = _slide(enemy,foe_direction*(0.90 if act == Act.LAST else 0.70))
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			if attack == Attack.BLADE:
				var inside := toward.length() <= SLASH_REACH and toward.normalized().dot(foe_direction) >= SLASH_ARC and clear_line(enemy,player)
				var outcome := fighter.take_damage(28,-toward) if inside else "miss"
				_recover(35 if outcome == "perfect" else 26,outcome == "perfect")
				status = "The blade passes. Strike under the Crown."
			else:
				_fire_mark()
				if act == Act.LAST and attack == Attack.SIGIL:
					attack = Attack.REPLY
					mark = player
					foe_ticks = 37
					status = "Second mark! Leave the circle or shelter on the lit stone." if witness_ready() else "It repeats the order on fresh ground. Keep moving."
				else:
					var hold := crew_brake_pending and attack == Attack.REPLY
					crew_brake_pending = false
					_recover(40 if act == Act.BINDING else 49+(BRAKE_REOPEN_TICKS if hold else 0))
					if hold:
						status = "The crew brake holds the Crown open. Strike now."
					elif shelter_flash:
						status = "The named dead refuse the order. One opening. Take it."
					else:
						status = "Cut the two live collars, not the king." if act == Act.BINDING else "The order has spent itself. The Crown is open."
		Sentry.RECOVER, Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, _heavy: bool) -> void:
	if damage <= 0 or foe_state == Sentry.DEAD:
		return
	if act == Act.BINDING or foe_state not in [Sentry.RECOVER,Sentry.STAGGER]:
		block_flash = 10
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 8
	if foe_hp > 0:
		return
	if act == Act.SHELL:
		act = Act.BINDING
		enemy = THRONE
		flash_ticks = 0
		_recover(70 if words_spoken else 39)
		status = "HOLLOW KING: I remember the doors. The throne answers for me." if words_spoken else "The body is pinned to the throne. Cut the two pale collars."
	else:
		restore_victory()

func step(heading: Vector2, action := "", guard := false) -> void:
	super.step(heading,action,guard)
	if returned or fighter.hp <= 0 or act != Act.BINDING:
		return
	if foe_state not in [Sentry.RECOVER,Sentry.STAGGER]:
		return
	if not north_cut and clear_line(player,NORTH_LINK) and fighter.strike(NORTH_LINK-player,450) > 0:
		north_cut = true
		status = "One live collar cut. One still pulls."
	if not south_cut and clear_line(player,SOUTH_LINK) and fighter.strike(SOUTH_LINK-player,451) > 0:
		south_cut = true
		status = "One live collar cut. One still pulls."
	if north_cut and south_cut:
		act = Act.LAST
		foe_hp = LAST_HP
		sigil_next = true
		flash_ticks = 0
		_recover(36)
		status = "The last voice breaks loose. A royal order now strikes twice."

func restore_victory() -> void:
	crew_brake_pending = false
	act = Act.RELEASED
	foe_hp = 0
	flash_ticks = 0
	foe_state = Sentry.DEAD
	north_cut = true
	south_cut = true
	shortcut_open = true
	status = "The throne stops answering. No voice holds the mountain alone."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to the vault"
	if player.distance_to(ENTRY) < 27.0:
		return "E / B: Back to the vault"
	if act == Act.SHELL and confession_known and not words_spoken and player.distance_to(LECTERN) < 29.0:
		return "E / B: Read his last entry aloud"
	if player.distance_to(CREW_BRAKE) < 27.0 and act != Act.RELEASED:
		if not crew_brake_known:
			return "Unmarked brake casing"
		if crew_brake_spent:
			return "Crew brake spent"
		return "E / B: Pull the crew brake" if crew_brake_ready() else "Crew brake: wait for the second mark"
	if player.distance_to(WITNESS) < 27.0 and act != Act.RELEASED:
		if not names_known:
			return "Names scraped away"
		if not names_read:
			return "E / B: Speak the archive names"
		if shelter_spent:
			return "Witness stone spent"
		if witness_ready():
			return "Lit stone blocks the echo"
		return "Stone shields one echo"
	if act == Act.BINDING:
		if player.distance_to(NORTH_LINK if not north_cut else SOUTH_LINK) < 68.0:
			return "Strike a pale collar" if foe_state == Sentry.RECOVER else "Collars are charged"
	if player.distance_to(OUTLET) < 32.0:
		return "E / B: Return to Ironhold" if shortcut_open else "The Crown holds the way home"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 27.0:
		returned = true
	elif act == Act.SHELL and confession_known and not words_spoken and player.distance_to(LECTERN) < 29.0:
		words_spoken = true
		status = "BORIN: No one made you shut the doors. Those are your own words."
	elif crew_brake_ready() and player.distance_to(CREW_BRAKE) < 27.0:
		crew_brake_spent = true
		crew_brake_pending = true
		status = "Brake caught. The mark still lands. Step clear."
	elif names_known and not names_read and act != Act.RELEASED and player.distance_to(WITNESS) < 27.0:
		names_read = true
		status = "Names, not numbers. This stone can defy one echoed order."
	elif shortcut_open and player.distance_to(OUTLET) < 32.0:
		home_requested = true
