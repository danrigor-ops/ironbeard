extends "res://world/fallen_route.gd"
## The final room shows rather than grades discoveries from the expedition.
const MAP := [
	"####################",
	"#ggg####....####ggg#",
	"#ggg#..........#ggg#",
	"#gg....W...F....ggg#",
	"#g..............Tgg#",
	"#.E...........B....#",
	"#g......C.P.....U.g#",
	"#ggg...........Oggg#",
	"#gggg#.......##gggg#",
	"####################",
]
const ENTRY := Vector2(80,176)
const WITNESS := Vector2(240,112)
const FORGE := Vector2(368,112)
const CLINIC := Vector2(272,208)
const WORKBENCH := Vector2(336,208)
const OVEN := Vector2(496,240)
const FREIGHT := Vector2(528,208)
const SHIFT := Vector2(528,144)
const BELL := Vector2(464,176)
const LAST_PAGE := 3

var rescued_by_isolator := false
var named_refuge := false
var recorded_refuge := false
var royal_record := false
var vault_crew_register := false
var common_oven := false
var keeper_workbench := false
var triage_rescued := false
var unbound_names := false
var quarry_register := false
var salvage := "none"
var page := -1
var bell_ticks := 0
var finished := false
var shift_requested := false
var shift_mastered := false
var freight_mastered := false
var freight_requested := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "Ironhold keeps the forge cold until you ring the first bell."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func step(heading: Vector2, action := "", guard := false) -> void:
	bell_ticks = maxi(0,bell_ticks-1)
	if page >= 0:
		moving = false
		if action == "interact":
			if page == LAST_PAGE:
				page = -1
				finished = true
				status = "The forge is yours to visit. It isn't anyone's to command."
			else:
				page += 1
		return
	super.step(heading,"interact" if action == "interact" else "",false)

func witness_line() -> String:
	if vault_crew_register:
		return "WITNESS WALL: The night crew left the hatch open. Ironhold names them."
	if quarry_register:
		return "Thirty-six names from the quarry. This time the sentry signs alongside them."
	if unbound_names and royal_record:
		return "The names come first now. The king’s confession is below them."
	if unbound_names and named_refuge:
		return "The names from the refuge and the archive share one wall."
	if unbound_names:
		return "The archive names are on the first wall. Every family can add its own."
	if royal_record and named_refuge:
		return "Names on the wall. His admission is underneath, in smaller letters."
	if royal_record:
		return "His admission is on the wall now. The doors were not shut by accident."
	if named_refuge:
		return "The refuge names are carved at eye level, where the children can read."
	if recorded_refuge:
		return "The register counted forty-one. The wall leaves room for their names."
	return "The masons left the wall blank. The families will write it themselves."

func smith_line() -> String:
	return "SMITH: Keep the isolator. From now on, both shifts get a key." if rescued_by_isolator else "SMITH: We made two forge keys. No one gets to lock a crew in again."

func clinic_line() -> String:
	if triage_rescued:
		return "NERA: First rule of my clinic: no awards for hiding the injured."
	match salvage:
		"records": return "The marshal's orders are evidence now, not instructions."
		"supplies": return "The field supplies made it upstairs. The last wrap went to a mason."
	return "The infirmary has its own door now. No one needs a royal seal to enter."

func hint() -> String:
	if page >= 0:
		return "E / B: Back to the courtyard" if page == LAST_PAGE else "E / B: Continue"
	if player.distance_to(ENTRY) < 29.0:
		return "E / B: Back to the forge"
	if player.distance_to(WITNESS) < 29.0:
		return "E / B: Read the witness wall"
	if player.distance_to(FORGE) < 29.0:
		return "E / B: Speak with the smith"
	if player.distance_to(CLINIC) < 29.0:
		return "E / B: Ask about the infirmary"
	if keeper_workbench and player.distance_to(WORKBENCH) < 29.0:
		return "E / B: Speak with the keeper"
	if common_oven and player.distance_to(OVEN) < 29.0:
		return "E / B: Visit the common oven"
	if player.distance_to(FREIGHT) < 25.0:
		return "E / B: Counterweight" if shift_mastered else "Clear Second Shift first"
	if player.distance_to(SHIFT) < 26.0:
		return "E / B: Second Shift" if finished else "Trial opens after the last bell"
	if player.distance_to(BELL) < 31.0:
		return "E / B: Remember the first bell" if finished else "E / B: Ring the first bell"
	return ""

func interact() -> void:
	if returned or page >= 0:
		return
	if player.distance_to(ENTRY) < 29.0:
		returned = true
	elif player.distance_to(WITNESS) < 29.0:
		status = witness_line()
	elif player.distance_to(FORGE) < 29.0:
		status = smith_line()
	elif player.distance_to(CLINIC) < 29.0:
		status = clinic_line()
	elif keeper_workbench and player.distance_to(WORKBENCH) < 29.0:
		status = "KEEPER: The children are building a model floodgate. No locks on theirs."
	elif common_oven and player.distance_to(OVEN) < 29.0:
		status = "The first loaves go to the names on the door. Nobody needs a stamp."
	elif shift_mastered and player.distance_to(FREIGHT) < 25.0:
		freight_requested = true
	elif finished and player.distance_to(SHIFT) < 26.0:
		shift_requested = true
	elif player.distance_to(BELL) < 31.0:
		page = 0
		bell_ticks = 64
