extends RefCounted
## The pouch has one shared dose. A new campaign milestone replaces it;
## switching recipes or returning to Ironhold cannot manufacture another.
const NONE := "none"
const WRAP := "red_wrap"
const SALT := "ember_salts"
const CHOICES := [WRAP,SALT]
const LABEL := {WRAP:"Red Wrap",SALT:"Ember Salts"}
const AMOUNT := {WRAP:24,SALT:34}

static func resupply_mark(data: Dictionary) -> int:
	return int(data.get("ash_general",false))+int(data.get("ancient_warden",false))

static func ready(data: Dictionary) -> bool:
	return data.get("triage_rescued",false) and data.get("clinic_kit",NONE) in CHOICES and data.get("clinic_spent_at",-1) < resupply_mark(data)

static func status_label(data: Dictionary) -> String:
	var choice: String = data.get("clinic_kit",NONE)
	if choice not in CHOICES:
		return "No treatment packed"
	return "%s · %s" % [LABEL[choice],"ready" if ready(data) else "used"]
