extends RefCounted
const Temper = preload("res://combat/weapon_temper.gd")
# Limit persisted times to ten hours of active simulation (not wall time).
const MAX_TICKS := 2160000

static func key_for(weapon: String, temper: String) -> String:
	return "%s:%s" % [weapon,temper]

static func label(ticks: int) -> String:
	if ticks <= 0:
		return "-"
	var cs := roundi(ticks*100.0/60.0)
	return "%d:%02d.%02d" % [int(cs/6000),int(cs/100)%60,cs%100]

static func valid_ticks(ticks: Variant, min_value: int) -> bool:
	return typeof(ticks) in [TYPE_FLOAT,TYPE_INT] and ticks >= min_value and ticks <= MAX_TICKS and ticks == floor(ticks)

static func valid(records: Variant, weapons: Array, tempered: bool, close: bool, cleared: bool) -> bool:
	if not records is Dictionary or records.size() > weapons.size()*Temper.IDS.size() or (not cleared and not records.is_empty()):
		return false
	for id: Variant in records:
		if typeof(id) != TYPE_STRING:
			return false
		var fields: PackedStringArray = id.split(":")
		if fields.size() != 2 or fields[0] not in weapons or fields[1] not in Temper.IDS:
			return false
		if (fields[1] != Temper.NONE and not tempered) or (fields[1] == Temper.CLOSE and not close):
			return false
		var record: Variant = records[id]
		if not record is Dictionary or record.size() != 2 or not valid_ticks(record.get("best"),1) or not valid_ticks(record.get("clean"),0):
			return false
		if record.clean != 0 and record.clean < record.best:
			return false
	return true

static func improve(records: Dictionary,id: String,ticks: int,clean: bool) -> bool:
	if not valid_ticks(ticks,1):
		return false
	var current: Dictionary = records.get(id,{})
	var best: int = int(current.get("best",ticks))
	var clean_best: int = int(current.get("clean",0))
	var next := {"best":mini(best,ticks),"clean":ticks if clean and (clean_best == 0 or ticks < clean_best) else clean_best}
	if next == current:
		return false
	records[id] = next
	return true
