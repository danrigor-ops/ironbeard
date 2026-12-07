extends RefCounted
## The material balance is derived from two permanent facts, never credited a second time.
const Profile = preload("res://combat/weapon_profile.gd")
const STOCK = preload("res://combat/vanguard.tres")
const SIDEGRADE = preload("res://combat/gatewright.tres")
const VERSION := 4
const FLAGS := ["shortcut","sentinel","cache","returned","forged","signal","shift_log","gatekeeper"]
const DEFAULTS := {"version":VERSION,"shortcut":false,"sentinel":false,"cache":false,"returned":false,"forged":false,"signal":false,"shift_log":false,"gatekeeper":false,"equipped":"vanguard"}

var data := DEFAULTS.duplicate()

static func valid(value: Variant) -> bool:
	if not value is Dictionary or value.size() != DEFAULTS.size():
		return false
	var version: Variant = value.get("version")
	if typeof(version) not in [TYPE_INT, TYPE_FLOAT] or version != VERSION:
		return false
	for key in FLAGS:
		if typeof(value.get(key)) != TYPE_BOOL:
			return false
	if typeof(value.get("equipped")) != TYPE_STRING or value.equipped not in ["vanguard","gatewright"]:
		return false
	return (not value.cache or value.sentinel) and (not value.returned or value.cache) and (not value.forged or value.returned) and (value.equipped != "gatewright" or value.forged) and (not value.signal or value.returned) and (not value.shift_log or value.signal) and (not value.gatekeeper or value.signal)

static func normalize(value: Variant) -> Dictionary:
	if not value is Dictionary:
		return {}
	var next: Dictionary = value.duplicate()
	var source_version: Variant = next.get("version")
	if typeof(source_version) not in [TYPE_INT,TYPE_FLOAT]:
		return {}
	if source_version < VERSION and next.has("gatekeeper"):
		return {}
	if typeof(next.get("version")) in [TYPE_INT,TYPE_FLOAT] and next.version == 1 and not next.has("signal") and not next.has("shift_log"):
		next.version = 2
		next.signal = false
	if typeof(next.get("version")) in [TYPE_INT,TYPE_FLOAT] and next.version == 2 and not next.has("shift_log"):
		next.version = 3
		next.shift_log = false
	if next.version == 3:
		next.version = VERSION
		next.gatekeeper = false
	if not valid(next):
		return {}
	next.version = VERSION
	return next

func restore(checkpoint: Dictionary) -> bool:
	var next := normalize(checkpoint)
	if next.is_empty():
		return false
	data = next
	return true

func snapshot() -> Dictionary:
	return data.duplicate()

func iron() -> int:
	return int(data.cache and not data.forged)

func equipped() -> Profile:
	return SIDEGRADE if data.equipped == "gatewright" else STOCK

func weapon_ids() -> Array:
	return ["vanguard","gatewright"] if data.forged else ["vanguard"]

func forge_gatewright() -> bool:
	if not data.returned or iron() != 1:
		return false
	data.forged = true
	return true

func equip(id: String) -> bool:
	if id not in weapon_ids() or data.equipped == id:
		return false
	data.equipped = id
	return true

func capture_route(shortcut: bool, defeated: bool, claimed: bool, returned: bool) -> bool:
	var next := snapshot()
	next.shortcut = next.shortcut or shortcut
	next.sentinel = next.sentinel or defeated
	next.cache = next.cache or claimed
	next.returned = next.returned or returned
	if not valid(next) or next == data:
		return false
	data = next
	return true


func capture_signal() -> bool:
	if not data.returned or data.signal:
		return false
	data.signal = true
	return true


func capture_shift_log() -> bool:
	if not data.signal or data.shift_log:
		return false
	data.shift_log = true
	return true


func capture_gatekeeper() -> bool:
	if not data.signal or data.gatekeeper:
		return false
	data.gatekeeper = true
	return true
