extends RefCounted
## Local feedback only. No personal data, exports or network activity.
const LABELS := ["Fallen Gate","Hollow Mines","Castle Blackstone","Sunken Halls","Emberforge","Citadel of Ash","Forgotten Kingdom","Throne Beneath","Ironhold Homecoming"]
const IDLE_MS := 45000
const BUCKET_MS_LIMIT := 360000000
var last_ms := -1
var budget_ms := 0

static func empty() -> Array:
	return [0,0,0,0,0,0,0,0,0]

static func valid(buckets: Variant) -> bool:
	if not buckets is Array or buckets.size() != LABELS.size():
		return false
	for value: Variant in buckets:
		if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or value < 0 or value > BUCKET_MS_LIMIT or value != floor(value):
			return false
	return true

func sample(buckets: Array, segment: int, now: int, has_focus: bool, active_input: bool) -> void:
	var delta := now-last_ms if last_ms >= 0 else 0
	last_ms = now
	if segment < 0 or segment >= buckets.size() or not has_focus:
		budget_ms = 0
		return
	# Ticks with a long suspension are not evidence of active play.
	if delta < 0 or delta > 250:
		delta = 0
		budget_ms = 0
	if active_input:
		budget_ms = IDLE_MS
	var increment := mini(delta,budget_ms)
	budget_ms -= increment
	buckets[segment] = mini(BUCKET_MS_LIMIT,int(buckets[segment])+increment)

static func elapsed(buckets: Array) -> int:
	var total := 0
	for ms: Variant in buckets:
		total += int(ms)
	return total

static func label(ms: int) -> String:
	var seconds := int(ms/1000)
	return "%d:%02d:%02d" % [int(seconds/3600),int(seconds/60)%60,seconds%60]
