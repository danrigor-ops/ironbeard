extends Node
## Original offline-synthesized field effects. No audio event can drive combat.
const Fighter = preload("res://combat/fighter.gd")
const RATE := 22050
# Seconds, resonance in Hz, ending pitch ratio, noise mix, tail, peak gain.
const RECIPES := {
	"light": [0.115, 260.0, 0.60, 0.82, 4.1, 0.36],
	"heavy": [0.210, 137.0, 0.54, 0.70, 3.4, 0.43],
	"impact": [0.175, 91.0, 0.65, 0.53, 5.1, 0.47],
	"plate": [0.155, 467.0, 0.87, 0.45, 5.8, 0.38],
	"guard": [0.180, 286.0, 0.96, 0.41, 5.0, 0.41],
	"parry": [0.320, 614.0, 1.10, 0.12, 4.0, 0.43],
	"hurt": [0.190, 113.0, 0.39, 0.58, 4.4, 0.40],
	"roll": [0.200, 86.0, 0.80, 0.88, 4.8, 0.26],
	"heal": [0.280, 319.0, 1.58, 0.04, 3.7, 0.30],
	"latch": [0.235, 173.0, 0.71, 0.43, 4.6, 0.29],
	"pack": [0.095, 180.0, 0.81, 0.65, 5.7, 0.22],
}
const VOICES := 4
var clips := {}
var players: Array[AudioStreamPlayer] = []
var played := 0

func _ready() -> void:
	# Tests can validate the same generator separately. The dummy audio server
	# doesn't need to build or play these clips during every scene smoke test.
	if DisplayServer.get_name() == "headless":
		return
	for cue: String in RECIPES:
		clips[cue] = make_clip(cue)
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -8.0
		add_child(voice)
		players.append(voice)

func play_cue(cue: String) -> void:
	if not clips.has(cue):
		return
	var voice := players[played % players.size()]
	played += 1
	voice.stream = clips[cue]
	voice.play()

static func make_clip(cue: String) -> AudioStreamWAV:
	var p: Array = RECIPES[cue]
	var data := PackedByteArray()
	var count := roundi(p[0]*RATE)
	data.resize(count*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5120+RECIPES.keys().find(cue)*97
	var phase := 0.0
	var noise := 0.0
	for i in count:
		var t := float(i)/float(count-1)
		phase += TAU*float(p[1])*lerpf(1.0,float(p[2]),t)/RATE
		var grit := rng.randf_range(-1.0,1.0)
		noise = lerpf(noise,grit,0.19 if cue in ["roll","heavy","hurt"] else 0.57)
		var ring := (sin(phase)*0.61+sin(phase*1.409)*0.24+sin(phase*2.093)*0.15)
		var envelope := minf(1.0,t*33.0)*exp(-float(p[4])*t)*minf(1.0,(1.0-t)*16.0)
		var pulse := 1.0
		if cue == "latch":
			pulse = 0.55+0.45*pow(absf(cos(t*PI*2.0)),5.0)
		elif cue in ["roll","light","heavy"]:
			pulse = minf(1.0,t*5.0)
		var sample := lerpf(ring,noise,float(p[3]))*envelope*pulse*float(p[5])
		data.encode_s16(i*2,roundi(sample*32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	return wav

static func snapshot(route) -> Dictionary:
	return {
		"phase":route.fighter.phase, "defenses":route.fighter.defense_count,
		"foe_hp":route.foe_hp, "plate":route.block_flash,
		"latch":route.shortcut_open, "claimed":route.claimed,
	}

static func cues(before: Dictionary, route, changed_room: bool) -> Array[String]:
	var out: Array[String] = []
	if changed_room:
		out.append("latch")
		return out
	var fighter = route.fighter
	if fighter.phase != before.phase:
		if fighter.phase == Fighter.Phase.ACTIVE:
			out.append("heavy" if fighter.power > 0 else "light")
		elif fighter.phase == Fighter.Phase.DODGE:
			out.append("roll")
	if fighter.defense_count > before.defenses:
		match fighter.last_defense:
			"perfect": out.append("parry")
			"blocked": out.append("guard")
			"hit": out.append("hurt")
	if route.foe_hp < before.foe_hp:
		out.append("impact")
	elif route.block_flash > before.plate:
		out.append("plate")
	if (route.shortcut_open and not before.latch) or (route.claimed and not before.claimed):
		out.append("latch")
	return out
