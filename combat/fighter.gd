extends RefCounted
const Fittings = preload("res://combat/shield_fitting.gd")
const Gear = preload("res://progression/field_gear.gd")
const Discipline = preload("res://progression/discipline.gd")
const HeroKit = preload("res://combat/hero_kit.gd")
const Profile = preload("res://combat/weapon_profile.gd")
enum Phase { IDLE, WINDUP, ACTIVE, RECOVERY, GUARD, DODGE }
const MAX_STAMINA := 100
const PARRY_TICKS := 7
const DODGE_TICKS := 18
const DODGE_COST := 24

var profile: Profile
var fitting := Fittings.NONE
var body_armour := Gear.NONE
var discipline_mask := 0
var kit: HeroKit
var phase := Phase.IDLE
var tick := 0
var stamina := MAX_STAMINA
var guard_age := 0
var hp := 100
var facing := Vector2.DOWN
var power := 0
var current := Vector4i.ZERO
var swing_hits: Dictionary = {}
var buffered := -1
var regen_clock := 0
var dodge_age := 0
var evade_refunded := false
var evade_feedback_ticks := 0
# Presentation observes resolved blows; ignored and evaded contacts stay silent.
var reprisal_ticks := 0
var defense_count := 0
var last_defense := ""

func _init(weapon: Profile, fitting_id := Fittings.NONE, armour_id := Gear.NONE, techniques := 0, hero := HeroKit.BORIN) -> void:
	profile = weapon
	kit = HeroKit.new(hero)
	discipline_mask = techniques & Discipline.ALL
	body_armour = armour_id if Gear.BODY.has(armour_id) else Gear.NONE
	if fitting_id in Fittings.IDS:
		fitting = fitting_id

func dodge_cost() -> int:
	var light_roll := Fittings.FLEET_DODGE_DISCOUNT if fitting == Fittings.FLEET else 0
	return DODGE_COST-light_roll+int(Gear.BODY.get(body_armour,{}).get("roll_cost",0))

func aim(direction: Vector2) -> void:
	if phase == Phase.IDLE and direction.length_squared() > 0.0:
		facing = direction.normalized()

func attack_cost(strength: int) -> int:
	var reduction := 0
	if strength == 1:
		reduction = (4 if discipline_mask & Discipline.HEW else 0)+int(Gear.BODY.get(body_armour,{}).get("heavy_reduction",0))
	return maxi(1,profile.stamina_cost[strength]-reduction)

func attack(strength: int) -> bool:
	if strength not in [0, 1] or hp <= 0:
		return false
	if phase == Phase.RECOVERY and tick >= current.z - 6:
		buffered = strength
		return false
	if phase != Phase.IDLE or stamina < attack_cost(strength):
		return false
	power = strength
	current = profile.timings(strength)
	stamina -= attack_cost(strength)
	swing_hits.clear()
	phase = Phase.WINDUP
	tick = 0
	return true

func guard(held: bool) -> void:
	if held and phase == Phase.IDLE and hp > 0 and stamina > 0:
		guard_age = 0
		phase = Phase.GUARD
	elif not held and phase == Phase.GUARD:
		phase = Phase.IDLE

func dodge(direction: Vector2) -> bool:
	if phase not in [Phase.IDLE, Phase.GUARD] or stamina < dodge_cost() or hp <= 0:
		return false
	if direction.length_squared() > 0.0:
		facing = direction.normalized()
	phase = Phase.DODGE
	dodge_age = 0
	evade_refunded = false
	stamina -= dodge_cost()
	return true

func move_scale() -> float:
	match phase:
		Phase.WINDUP: return 0.35
		Phase.ACTIVE: return 0.45
		Phase.RECOVERY: return 0.65
		Phase.GUARD: return 0.44
		Phase.DODGE: return 2.25 if dodge_age < 11 else 0.38
		_: return 1.0

func step() -> void:
	evade_feedback_ticks = maxi(0,evade_feedback_ticks-1)
	reprisal_ticks = maxi(0,reprisal_ticks-1)
	match phase:
		Phase.IDLE:
			regen_clock = (regen_clock + 1) % (2 if discipline_mask & Discipline.BREATH else 3)
			if regen_clock == 0:
				stamina = mini(stamina + 1, MAX_STAMINA)
		Phase.GUARD:
			guard_age += 1
		Phase.DODGE:
			dodge_age += 1
			if dodge_age >= DODGE_TICKS:
				phase = Phase.IDLE
		_:
			tick += 1
			var length := current[phase - Phase.WINDUP]
			if tick >= length:
				tick = 0
				if phase == Phase.RECOVERY:
					phase = Phase.IDLE
					var next := buffered
					buffered = -1
					if next >= 0:
						attack(next)
				else:
					phase = (phase + 1) as Phase

func strike(relative: Vector2, target: int) -> int:
	if phase != Phase.ACTIVE or swing_hits.has(target) or relative.length_squared() > pow(profile.reach_px[power], 2):
		return 0
	if relative.length_squared() > 0.0 and relative.normalized().dot(facing) < profile.arc_cosine[power]:
		return 0
	var first_contact := swing_hits.is_empty()
	swing_hits[target] = true
	if not first_contact:
		return current.w
	var full := kit.fury >= HeroKit.FULL_FURY
	var damage := kit.contact(power,current.w)
	if discipline_mask & Discipline.SIGNATURE and power == 1:
		if kit.id == HeroKit.DURGAN and full and kit.fury == 0:
			stamina = mini(MAX_STAMINA,stamina+12)
		elif kit.id == HeroKit.BORIN and reprisal_ticks > 0:
			reprisal_ticks = 0
			damage += 8
	elif power == 0 and kit.id == HeroKit.BORIN and discipline_mask & Discipline.MASTERY and reprisal_ticks > 0:
		reprisal_ticks = 0
		damage += 5
	return damage

func normal_guard_cost(amount: int) -> int:
	return maxi(4,ceili(amount * 0.5)-int(Gear.BODY.get(body_armour,{}).get("guard_discount",0)))

func take_damage(amount: int, source: Vector2) -> String:
	if amount <= 0 or hp <= 0:
		return "ignored"
	if phase == Phase.DODGE and dodge_age >= 2 and dodge_age < (12 if discipline_mask & Discipline.STEP else 10):
		var refund := int(Gear.BODY.get(body_armour,{}).get("evade_refund",0))+(6 if discipline_mask & Discipline.RETURN_STEP else 0)
		if refund > 0 and not evade_refunded:
			evade_refunded = true
			stamina = mini(MAX_STAMINA,stamina+refund)
			evade_feedback_ticks = 44
		return "evaded"
	if phase == Phase.GUARD and source.normalized().dot(facing) >= 0.35:
		if guard_age < PARRY_TICKS+(2 if discipline_mask & Discipline.BRACE else 0):
			if fitting == Fittings.BRACE:
				stamina = mini(stamina+Fittings.BRACE_REFUND,MAX_STAMINA)
			if kit.id == HeroKit.BORIN and discipline_mask & Discipline.SIGNATURE:
				reprisal_ticks = 60
			if discipline_mask & Discipline.MASTERY:
				kit.perfect_guard()
			return _record_defense("perfect")
		var cost := normal_guard_cost(amount)
		if stamina >= cost:
			stamina -= cost
			var reduction := int(Gear.BODY.get(body_armour,{}).get("chip_reduction",0))+(2 if discipline_mask & Discipline.STONE_GUARD else 0)
			hp = maxi(0,hp-maxi(0,floori(amount*0.2)-reduction))
			return _record_defense("blocked")
		stamina = 0
		phase = Phase.IDLE
	var ward_active := kit.ward
	hp = maxi(0,hp-kit.unblocked_damage(amount,source,6 if discipline_mask & Discipline.SIGNATURE else 0))
	if hp > 0 and discipline_mask & Discipline.MASTERY and ward_active and not kit.ward:
		stamina = mini(MAX_STAMINA,stamina+10)
	return _record_defense("hit")

func _record_defense(outcome: String) -> String:
	defense_count += 1
	last_defense = outcome
	return outcome
