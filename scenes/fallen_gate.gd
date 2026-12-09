extends Node2D
const Route = preload("res://world/fallen_route.gd")
const Freight = preload("res://world/ironhold_counterweight.gd")
const Shift = preload("res://world/ironhold_second_shift.gd")
const Home = preload("res://world/ironhold_homecoming.gd")
const Throne = preload("res://world/throne_hollow_king.gd")
const Vault = preload("res://world/throne_binding_vault.gd")
const Warden = preload("res://world/forgotten_warden_sanctum.gd")
const Workshop = preload("res://world/forgotten_echo_workshop.gd")
const Aqueduct = preload("res://world/forgotten_return_aqueduct.gd")
const NamesArchive = preload("res://world/forgotten_names_archive.gd")
const Works = preload("res://world/forgotten_first_works.gd")
const Command = preload("res://world/citadel_command_hall.gd")
const Triage = preload("res://world/citadel_triage_post.gd")
const Wings = preload("res://world/citadel_salvage_wings.gd")
const Terrace = preload("res://world/citadel_ash_terrace.gd")
const Slag = preload("res://world/emberforge_slag_watch.gd")
const Pouring = preload("res://world/emberforge_pouring.gd")
const Casting = preload("res://world/emberforge_casting.gd")
const Quench = preload("res://world/emberforge_quench.gd")
const Patterns = preload("res://world/emberforge_patternworks.gd")
const Temper = preload("res://combat/weapon_temper.gd")
const Furnace = preload("res://world/emberforge_furnace.gd")
const Memorial = preload("res://world/sunken_memorial.gd")
const Bellway = preload("res://world/sunken_bellway.gd")
const Spillway = preload("res://world/sunken_spillway.gd")
const Boulevard = preload("res://world/sunken_boulevard.gd")
const Sluice = preload("res://world/sunken_sluice.gd")
const Hall = preload("res://world/blackstone_oath_hall.gd")
const Quarry = preload("res://world/blackstone_quarry_refuge.gd")
const Loft = preload("res://world/blackstone_watch_loft.gd")
const Granary = preload("res://world/blackstone_granary.gd")
const Cistern = preload("res://world/blackstone_cistern.gd")
const Bastion = preload("res://world/blackstone_bastion.gd")
const Den = preload("res://world/mine_devourer_den.gd")
const Canal = preload("res://world/mine_lower_canal.gd")
const Cable = preload("res://world/mine_cable_gallery.gd")
const Survey = preload("res://world/mine_counterload.gd")
const Mine = preload("res://world/mine_pumpworks.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Bell = preload("res://world/gate_bellfoundry.gd")
const Brake = preload("res://world/fallen_brakehouse.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Expedition = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Motion = preload("res://art/borin_motion.gd")
const Fittings = preload("res://combat/shield_fitting.gd")
const Fighter = preload("res://combat/fighter.gd")
const Inputs = preload("res://scenes/player_inputs.gd")
const Guide = preload("res://scenes/barracks_guide.gd")
const FieldAudio = preload("res://audio/field_audio.gd")
const Pack = preload("res://scenes/field_pack.gd")
const art := "res://art/fallen/"
const FLOOR = preload(art + "floor.png")
const FLOOR_PLAIN = preload(art + "floor_plain.png")
const GRATE = preload(art + "grate.png")
const STEP_EXIT = preload(art + "exit.png")
const WALL = preload(art + "wall.png")
const RAIL = preload(art + "gate.png")
const COFFER = preload(art + "chest.png")
const OPEN_COFFER = preload(art + "chest_open.png")
const TORCHES := [preload(art + "torch0.png"), preload(art + "torch1.png")]
const LAVA := [preload("res://art/fallen/ember_lava_0.png"),preload("res://art/fallen/ember_lava_1.png"),preload("res://art/fallen/ember_lava_2.png")]
const ASH_EYE = preload("res://art/fallen/ash_eye.png")
const ASH_WALL = preload("res://art/fallen/ash_cracked_wall.png")
const HOME_GRASS = preload("res://art/fallen/ironhold_grass.png")
const HOME_CITIZEN = preload("res://art/fallen/ironhold_citizen.png")
const HOLLOW_KING_ART = preload("res://art/fallen/hollow_king.png")
const WARDEN_ART = preload("res://art/fallen/ancient_warden.png")
const GENERAL_ART = preload("res://art/fallen/ash_general.png")
const COLOSSUS = preload("res://art/fallen/iron_colossus.png")
const DROWNED = preload("res://art/fallen/drowned_king.png")
const KNIGHT = preload(art + "oath_knight.png")
const CRATE = preload(art + "granary_crate.png")
const RATION = preload(art + "granary_ration.png")
const ARCHER = preload(art + "blackstone_archer.png")
const VINES = preload(art + "blackstone_vines.png")
const BANNER = preload(art + "blackstone_banner.png")
const DEVOURER = preload(art + "devourer.png")
const HAULER = preload(art + "hauler.png")
const SENTINEL = preload(art + "sentinel.png")
const SCROLL_ICON = preload("res://art/vendor/spritecook/scroll.png")
const AXE_ICON = preload("res://art/vendor/spritecook/axe.png")
const BLANK_ICON = preload("res://art/vendor/spritecook/cube.png")
const SHIELD_ICON = preload("res://art/vendor/spritecook/shield.png")
const HeroArt = preload("res://art/hero_motion.gd")
const Kit = Ledger.Kit
const BORIN = preload(art + "borin_motion.png")
const TORCH_SPOTS := [Vector2(112,96),Vector2(271,40),Vector2(431,128),Vector2(592,96),Vector2(624,176),Vector2(160,209),Vector2(387,209)]

var expedition: Expedition
var route: Route
var save_path := "user://ironbeard_checkpoint.json"
var ignore_launch_input := false
var forge_selected := 0
var fitting_selected := 0
var fitting_tab := false
var font := ThemeDB.fallback_font
var clock := 0
var pack := Pack.new()
var journey := Ledger.Journey.new()
var field_audio: FieldAudio

func _ready() -> void:
	Inputs.install()
	field_audio = FieldAudio.new()
	add_child(field_audio)
	expedition = Expedition.new(save_path)
	route = expedition.route
	forge_selected = int(expedition.ledger.data.equipped == Ledger.SIDE_IDS[expedition.ledger.data.hero] or (expedition.at_forge and not expedition.ledger.data.forged and expedition.ledger.iron() == 1))
	fitting_selected = int(expedition.ledger.data.fitting == Fittings.FLEET)

func _read_journey_input() -> bool:
	if Input.get_vector("move_left","move_right","move_up","move_down").length_squared() > 0.0:
		return true
	for action: String in ["guard","interact","dodge","light","heavy","field_pack","switch_profile","bell_dressing","mine_lift","homecoming","enter_gallery"]:
		if Input.is_action_just_pressed(action):
			return true
	return false

func _physics_process(_dt: float) -> void:
	if ignore_launch_input:
		ignore_launch_input = false
		return
	journey.sample(expedition.ledger.data.journey_ms,expedition.journey_segment(),Time.get_ticks_msec(),get_window().has_focus(),_read_journey_input())
	if Input.is_action_just_pressed("field_pack"):
		field_audio.play_cue("pack")
		if pack.open:
			pack.open = false
		elif route.fighter.hp > 0 and (not route is Home or (route as Home).page < 0) and (not route is Shift or not (route as Shift).board_open):
			pack.start(expedition)
		queue_redraw()
		return
	if pack.open:
		if Input.is_action_just_pressed("switch_profile"):
			pack.open = false
		else:
			pack.input(expedition)
		queue_redraw()
		return
	if Input.is_action_just_pressed("bell_dressing") and expedition.use_field_treatment():
		field_audio.play_cue("heal")
		queue_redraw()
		return
	var prior := route
	var listening: Dictionary = FieldAudio.snapshot(route) if not field_audio.players.is_empty() else {}
	if Input.is_action_just_pressed("switch_profile"):
		expedition.reset_or_drill()
		route = expedition.route
	elif expedition.at_forge:
		forge_input()
	else:
		var heading := Input.get_vector("move_left","move_right","move_up","move_down")
		var action := ""
		for id in ["heavy","light","dodge","interact"]:
			if Input.is_action_just_pressed(id):
				action = id
				break
		expedition.field_tick(heading,action,Input.is_action_pressed("guard"))
		route = expedition.route
		# First return: highlight the craftable axe without spending any iron.
		if expedition.at_forge and not expedition.drill and not expedition.ledger.data.forged and expedition.ledger.iron() == 1:
			forge_selected = 1
	if not listening.is_empty():
		for cue: String in FieldAudio.cues(listening,route,prior != route):
			field_audio.play_cue(cue)
	if expedition.dirty and clock % 120 == 0:
		expedition.save_pending()
	clock += 1
	queue_redraw()

func forge_input() -> void:
	if Input.is_action_just_pressed("mine_lift") and expedition.enter_survey_lift():
		route = expedition.route
		return
	if Input.is_action_just_pressed("homecoming") and expedition.enter_homecoming():
		route = expedition.route
		return
	if Input.is_action_just_pressed("heavy"):
		fitting_tab = not fitting_tab
		return
	if Input.is_action_just_pressed("enter_gallery") and expedition.enter_gallery():
		route = expedition.route
		return
	if fitting_tab:
		if Input.is_action_just_pressed("move_left"):
			fitting_selected = 0
		elif Input.is_action_just_pressed("move_right"):
			fitting_selected = 1
		if Input.is_action_just_pressed("interact"):
			expedition.fit_blacksteel(Fittings.IDS[fitting_selected])
		return
	if Input.is_action_just_pressed("move_left"):
		forge_selected = 0
	elif Input.is_action_just_pressed("move_right"):
		forge_selected = 1
	if not Input.is_action_just_pressed("interact"):
		return
	if forge_selected == 1 and not expedition.ledger.data.forged:
		expedition.use_forge()
	else:
		expedition.equip(Ledger.SIDE_IDS[expedition.ledger.data.hero] if forge_selected == 1 else Ledger.STARTER_IDS[expedition.ledger.data.hero])

func _draw() -> void:
	if expedition == null:
		return
	if expedition.at_forge:
		draw_forge()
		if pack.open:
			pack.paint(self,expedition)
		return
	draw_rect(Rect2(0,0,640,360),Color("#101219"))
	var gallery: bool = expedition.in_gallery
	var landing: bool = expedition.in_landing
	var brake := route as Brake
	var bell := route as Bell
	var court := route as Court
	var mine := route as Mine
	var survey := route as Survey
	var cable := route as Cable
	var canal := route as Canal
	var den := route as Den
	var cistern := route as Cistern
	var bastion := route as Bastion
	var granary := route as Granary
	var loft := route as Loft
	var quarry := route as Quarry
	var hall := route as Hall
	var sluice := route as Sluice
	var boulevard := route as Boulevard
	var spillway := route as Spillway
	var bellway := route as Bellway
	var memorial := route as Memorial
	var pouring := route as Pouring
	var furnace := route as Furnace
	var quench := route as Quench
	var patterns := route as Patterns
	var slag := route as Slag
	var casting := route as Casting
	var terrace := route as Terrace
	var triage := route as Triage
	var wings := route as Wings
	var command := route as Command
	var archive := route as NamesArchive
	var aqueduct := route as Aqueduct
	var works := route as Works
	var shop := route as Workshop
	var warden := route as Warden
	var vault := route as Vault
	var throne := route as Throne
	var home := route as Home
	var shift := route as Shift
	var freight := route as Freight
	var map: Array = Hall.MAP if hall != null else (Granary.MAP if granary != null else (Bastion.MAP if bastion != null else (Den.MAP if den != null else (Canal.MAP if canal != null else (Cable.MAP if cable != null else (Mine.MAP if mine != null else (Court.MAP if court != null else (Landing.MAP if landing else (Gallery.MAP if gallery else Route.TILES)))))))))
	if quarry != null:
		map = Quarry.MAP
	elif loft != null:
		map = Loft.MAP
	if sluice != null:
		map = Sluice.MAP
	if boulevard != null:
		map = Boulevard.MAP
	if bellway != null:
		map = Bellway.MAP
	if spillway != null:
		map = Spillway.MAP
	if memorial != null:
		map = Memorial.MAP
	if pouring != null:
		map = Pouring.MAP
	if furnace != null:
		map = Furnace.MAP
	if quench != null:
		map = Quench.MAP
	if patterns != null:
		map = Patterns.MAP
	if slag != null:
		map = Slag.MAP
	if casting != null:
		map = Casting.MAP
	if terrace != null:
		map = Terrace.MAP
	if freight != null:
		map = Freight.MAP
	elif shift != null:
		map = Shift.MAP
	elif home != null:
		map = Home.MAP
	elif throne != null:
		map = Throne.MAP
	elif vault != null:
		map = Vault.MAP
	elif warden != null:
		map = Warden.MAP
	elif shop != null:
		map = Workshop.MAP
	elif aqueduct != null:
		map = Aqueduct.MAP
	elif archive != null:
		map = NamesArchive.MAP
	elif works != null:
		map = Works.MAP
	elif command != null:
		map = Command.MAP
	elif triage != null:
		map = Triage.MAP
	elif wings != null:
		map = Wings.MAP
	if cistern != null:
		map = Cistern.MAP
	if survey != null:
		map = Survey.MAP
	elif brake != null:
		map = Brake.MAP
	elif bell != null:
		map = Bell.MAP
	for y in map.size():
		for x in map[y].length():
			var p := Vector2(x*32,y*32)
			var t: String = map[y][x]
			if quarry != null:
				draw_quarry_tile(quarry,t,p,x,y)
				continue
			if loft != null:
				draw_watch_loft_tile(loft,t,p,x,y)
				continue
			if cistern != null:
				draw_cistern_tile(cistern,t,p,x,y)
				continue
			if freight != null:
				draw_freight_tile(freight,t,p,x,y)
				continue
			if shift != null:
				draw_shift_tile(shift,t,p,x,y)
				continue
			if home != null:
				draw_home_tile(home,t,p,x,y)
				continue
			if throne != null:
				draw_throne_tile(throne,t,p,x,y)
				continue
			if vault != null:
				draw_vault_tile(vault,t,p,x,y)
				continue
			if warden != null:
				draw_warden_tile(warden,t,p,x,y)
				continue
			if shop != null:
				draw_workshop_tile(shop,t,p,x,y)
				continue
			if aqueduct != null:
				draw_aqueduct_tile(aqueduct,t,p,x,y)
				continue
			if archive != null:
				draw_names_tile(archive,t,p,x,y)
				continue
			if works != null:
				draw_works_tile(works,t,p,x,y)
				continue
			if command != null:
				draw_command_tile(command,t,p,x,y)
				continue
			if triage != null:
				draw_triage_tile(triage,t,p,x,y)
				continue
			if wings != null:
				draw_wing_tile(wings,t,p,x,y)
				continue
			if terrace != null:
				draw_terrace_tile(terrace,t,p,x,y)
				continue
			if slag != null:
				draw_slag_tile(t,p,x,y)
				continue
			if casting != null:
				draw_casting_tile(casting,t,p,x,y)
				continue
			if quench != null:
				draw_quench_tile(quench,t,p,x,y)
				continue
			if patterns != null:
				draw_patterns_tile(t,p,x,y)
				continue
			if pouring != null:
				draw_pouring_tile(pouring,t,p,x,y)
				continue
			if furnace != null:
				draw_furnace_tile(furnace,t,p,x,y)
				continue
			if memorial != null:
				draw_memorial_tile(memorial,t,p,x,y)
				continue
			if bellway != null:
				draw_bellway_tile(bellway,t,p,x,y)
				continue
			if spillway != null:
				draw_spillway_tile(spillway,t,p,x,y)
				continue
			if boulevard != null:
				draw_boulevard_tile(boulevard,t,p,x,y)
				continue
			if sluice != null:
				draw_sluice_tile(sluice,t,p,x,y)
				continue
			if canal != null and (t == "~" or (t == "D" and not canal.shortcut_open)):
				draw_canal_water(p,x,y)
				continue
			if t == "~":
				draw_rect(Rect2(p,Vector2(32,32)),Color("#141018"))
				draw_line(p+Vector2(3,0),p+Vector2(3,31),Color("#433034"),2,false)
				draw_line(p+Vector2(28,0),p+Vector2(28,31),Color("#322731"),2,false)
				continue
			if t == "#":
				var wall_color := Color(0.65,0.61,0.60) if (x+y)%6 < 1 else Color(0.49,0.47,0.49)
				if bastion != null or granary != null or hall != null:
					draw_texture(VINES if (x*3+y*7)%5 < 2 else WALL,p,Color("#7f806b"))
				else:
					draw_texture(WALL,p,wall_color if mine == null and cable == null and canal == null and den == null and survey == null else wall_color * Color("#82adae"))
			else:
				draw_texture(FLOOR if y in [1,5,8] and (x+y)%3 != 2 else FLOOR_PLAIN,p,Color("#a99a9b") if court != null else (Color("#a29a8e") if landing else (Color("#8f9d9b") if gallery else Color(0.70,0.66,0.71))))
			if t == "D":
				if canal != null:
					draw_texture(GRATE,p,Color("#d5ba89"))
					draw_line(p+Vector2(0,3),p+Vector2(32,3),Color("#947e62"),2,false)
					draw_line(p+Vector2(0,28),p+Vector2(32,28),Color("#573b33"),2,false)
				elif landing:
					if route.shortcut_open:
						draw_texture(GRATE,p,Color("#c3a783"))
					else:
						draw_rect(Rect2(p,Vector2(32,32)),Color("#141018"))
						draw_texture(RAIL,p,Color("#995b50"))
				elif route.shortcut_open:
					draw_rect(Rect2(p+Vector2(2,5),Vector2(28,3)),Color("#82716a"))
				else:
					draw_texture(RAIL,p)
			if t == "G":
				draw_texture(GRATE,p,Color("#90ada2") if mine != null else (Color("#a19c8b") if gallery else Color(0.76,0.70,0.68)))
			if t == "P":
				draw_texture(GRATE,p,Color("#da9864"))
				draw_rect(Rect2(p+Vector2(2,2),Vector2(28,28)),Color("#a17b59"),false,2)
			if granary != null and t == "H":
				draw_texture(STEP_EXIT if granary.bread_hatch_open() else RAIL,p,Color("#b9a687"))
			if granary != null and t == "G":
				draw_texture(RATION,p,Color("#bcb28a"))
			if t == "J":
				draw_texture(GRATE,p,Color("#b1a184"))
			if t == "V":
				draw_vent(mine,p,x)
			if t == "E" or t == "A":
				draw_texture(STEP_EXIT,p,Color("#8fb5ae") if t == "A" else Color.WHITE)
			if (court != null or den != null or bastion != null or granary != null or hall != null) and t == "D" and route.shortcut_open:
				draw_texture(STEP_EXIT,p,Color("#cab895"))
	var lamps := [Vector2(144,80),Vector2(144,224),Vector2(300,144),Vector2(396,144),Vector2(529,129)] if landing else ([Vector2(256,96),Vector2(431,56),Vector2(529,209),Vector2(592,132)] if gallery else TORCH_SPOTS)
	if cistern != null:
		lamps = [Vector2(76,257),Vector2(162,245),Vector2(272,155),Vector2(427,152),Vector2(536,63),Vector2(590,64)]
	if survey != null:
		lamps = [Vector2(122,114),Vector2(245,49),Vector2(340,87),Vector2(446,129),Vector2(554,176),Vector2(395,244)]
	if brake != null:
		lamps = [Vector2(111,146),Vector2(225,56),Vector2(335,82),Vector2(545,125),Vector2(470,224)]
	if bell != null:
		lamps = [Vector2(136,73),Vector2(270,121),Vector2(447,85),Vector2(529,187),Vector2(352,253)]
	if home != null:
		lamps = [Vector2(120,152),Vector2(286,91),Vector2(411,85),Vector2(501,147),Vector2(514,218)]
	elif throne != null:
		lamps = [Vector2(105,128),Vector2(214,211),Vector2(326,126),Vector2(327,239),Vector2(518,127),Vector2(529,220)]
	elif vault != null:
		lamps = [Vector2(103,119),Vector2(166,64),Vector2(168,228),Vector2(262,174),Vector2(395,168),Vector2(540,237)]
	elif warden != null:
		lamps = [Vector2(113,128),Vector2(221,148),Vector2(364,122),Vector2(393,233),Vector2(535,101),Vector2(559,223)]
	elif shop != null:
		lamps = [Vector2(117,67),Vector2(226,116),Vector2(258,251),Vector2(367,217),Vector2(533,123),Vector2(508,243)]
	elif archive != null:
		lamps = [Vector2(129,70),Vector2(134,237),Vector2(366,129),Vector2(467,93),Vector2(571,205)]
	elif works != null:
		lamps = [Vector2(109,61),Vector2(143,256),Vector2(258,143),Vector2(380,168),Vector2(451,212),Vector2(554,80)]
	elif command != null:
		lamps = [Vector2(112,112),Vector2(181,186),Vector2(290,185),Vector2(460,134),Vector2(524,207),Vector2(565,75)]
	elif triage != null:
		lamps = [Vector2(140,147),Vector2(181,83),Vector2(294,120),Vector2(382,223),Vector2(520,178),Vector2(555,68)]
	elif wings != null:
		lamps = [Vector2(107,144),Vector2(217,66),Vector2(308,122),Vector2(266,228),Vector2(467,116),Vector2(559,209)]
	elif terrace != null:
		lamps = [Vector2(108,137),Vector2(238,193),Vector2(379,107),Vector2(548,104),Vector2(553,208)]
	elif casting != null:
		lamps = [Vector2(91,117),Vector2(193,148),Vector2(300,103),Vector2(368,126),Vector2(526,231),Vector2(578,100)]
	elif patterns != null:
		lamps = [Vector2(110,132),Vector2(167,89),Vector2(284,139),Vector2(440,163),Vector2(548,111),Vector2(585,227)]
	elif furnace != null:
		lamps = [Vector2(107,95),Vector2(182,174),Vector2(457,113),Vector2(559,109),Vector2(560,199)]
	elif memorial != null:
		lamps = [Vector2(126,111),Vector2(186,141),Vector2(308,98),Vector2(379,237),Vector2(545,108),Vector2(590,210)]
	elif boulevard != null:
		lamps = [Vector2(116,108),Vector2(194,169),Vector2(434,130),Vector2(547,98),Vector2(578,219)]
	elif sluice != null:
		lamps = [Vector2(122,83),Vector2(228,170),Vector2(408,76),Vector2(541,113),Vector2(452,247)]
	elif hall != null:
		lamps = [Vector2(112,198),Vector2(240,233),Vector2(369,104),Vector2(489,147),Vector2(593,102)]
	elif granary != null:
		lamps = [Vector2(102,173),Vector2(272,113),Vector2(432,134),Vector2(522,69),Vector2(589,143)]
	elif bastion != null:
		lamps = [Vector2(109,139),Vector2(268,117),Vector2(395,171),Vector2(490,48),Vector2(592,175)]
	elif den != null:
		lamps = [Vector2(144,195),Vector2(240,157),Vector2(415,224),Vector2(561,101)]
	elif canal != null:
		lamps = [Vector2(112,206),Vector2(187,129),Vector2(417,128),Vector2(561,108),Vector2(560,228)]
	elif cable != null:
		lamps = [Vector2(112,112),Vector2(240,48),Vector2(398,111),Vector2(560,105),Vector2(575,205)]
	elif mine != null:
		lamps = [Vector2(112,205),Vector2(224,112),Vector2(400,106),Vector2(463,128),Vector2(528,197)]
	elif court != null:
		lamps = [Vector2(112,144),Vector2(304,144),Vector2(528,87),Vector2(592,207)]
	if shift != null:
		lamps = [Vector2(117,100),Vector2(118,247),Vector2(255,126),Vector2(259,218),Vector2(460,100),Vector2(459,252),Vector2(568,145)]
	if freight != null:
		lamps = [Vector2(94,106),Vector2(162,233),Vector2(257,121),Vector2(379,233),Vector2(483,230),Vector2(557,104)]
	if quarry != null:
		lamps = [Vector2(106,78),Vector2(149,231),Vector2(303,92),Vector2(347,247),Vector2(520,133),Vector2(581,254)]
	if loft != null:
		lamps = [Vector2(124,66),Vector2(117,251),Vector2(256,129),Vector2(391,186),Vector2(556,156),Vector2(584,259)]
	for p in lamps:
		torch_at(p)
	if quarry != null:
		draw_quarry_effects(quarry)
	elif loft != null:
		draw_watch_loft_effects(loft)
	elif freight != null:
		draw_freight_effects(freight)
	elif shift != null:
		draw_shift_warning(shift)
	elif home != null:
		draw_home_crowd(home)
	elif throne != null:
		draw_king_effects(throne)
	elif vault != null:
		draw_vault_collars(vault)
	elif warden != null:
		draw_warden_warning(warden)
	elif archive != null:
		draw_names_trace(archive)
	elif works != null:
		draw_works_relays(works)
		if works.shortcut_open:
			draw_texture(STEP_EXIT,Works.ARCHIVE_STAIR-Vector2(16,16),Color("#b2c4ac"))
	elif command != null:
		draw_command_warning(command)
	elif terrace != null:
		draw_ash_eye(terrace)
	elif casting != null:
		draw_casting_warning(casting)
		draw_signal_latch(Casting.VENT,casting.vent_armed)
		draw_texture(STEP_EXIT,Casting.YARD-Vector2(16,16),Color("#c69276"))
	elif quench != null:
		draw_quench_props(quench)
	elif slag != null:
		draw_slag_effects(slag)
	elif patterns != null:
		draw_pattern_benches(patterns)
		draw_texture(STEP_EXIT,Patterns.ANNEX-Vector2(16,16),Color("#b6a993"))
	elif pouring != null:
		draw_signal_latch(Pouring.BRAKE,pouring.brake_set)
		var rail := pouring.trolley().round()
		var live := pouring.direction() != 0.0
		var tread := Color("#8e8471") if pouring.brake_set else Color("#b8946e")
		for y in [-8,5]:
			draw_rect(Rect2(rail+Vector2(-15,y),Vector2(30,4)),Color("#302a29"))
			for x in [-13,8]:
				draw_rect(Rect2(rail+Vector2(x,y),Vector2(5,4)),tread)
		draw_texture_rect(GRATE,Rect2(rail-Vector2(13,10),Vector2(26,19)),false,tread)
		draw_rect(Rect2(rail-Vector2(13,10),Vector2(26,19)),Color("#bc9a74"),false,1)
		draw_rect(Rect2(rail-Vector2(6,6),Vector2(12,10)),Color("#492f26"))
		draw_rect(Rect2(rail-Vector2(4,4),Vector2(8,5)),Color("#eab16e") if live else Color("#967b5c"))
		if live:
			var nose := rail+Vector2(pouring.direction()*13.0,0.0)
			draw_rect(Rect2(nose-Vector2(1,4),Vector2(2,7)),Color("#e8cb94"))
	elif furnace != null:
		draw_signal_latch(Furnace.FEED,furnace.fed)
		draw_signal_latch(Furnace.DAMPER,furnace.damper)
		if furnace.foe_state == Route.Sentry.DEAD and not furnace.claimed:
			draw_texture(GRATE,Furnace.RAM-Vector2(16,16),Color("#80928c") if furnace.ram_disabled else Color("#bb9a75"))
		if furnace.foe_state == Route.Sentry.WINDUP:
			var lane := furnace.ram_lane()
			draw_rect(lane,Color(0.93,0.45,0.20,0.28))
			draw_rect(lane,Color("#e6ac75"),false,1.0)
		elif furnace.ram_impact > 0:
			var reach := roundf(Furnace.RAM_REACH*float(furnace.ram_impact)/12.0)
			var end := furnace.enemy + furnace.foe_direction*reach
			draw_line(furnace.enemy.round(),end.round(),Color("#745548"),9,false)
			draw_line(furnace.enemy.round(),end.round(),Color("#d6ac83"),4,false)
			draw_rect(Rect2(end.round()-Vector2(3,6),Vector2(6,12)),Color("#eab681"))
		draw_texture(OPEN_COFFER if furnace.claimed else COFFER,Furnace.PRESS-Vector2(16,16),Color("#e0ac7c"))
		if furnace.sparks > 0:
			draw_furnace_sparks(furnace)
	elif memorial != null:
		if memorial.has_wedge:
			draw_signal_latch(Memorial.WEDGE_POST,memorial.relief_shelf)
		draw_memorial_tide(memorial)
	elif spillway != null:
		draw_signal_latch(Spillway.KEEPER,spillway.shortcut_open)
		draw_texture_rect(HOME_CITIZEN,Rect2(Spillway.KEEPER-Vector2(28,41),Vector2(50,50)),false,Color("#b2c6b0"))
	elif boulevard != null:
		draw_texture(STEP_EXIT,Boulevard.SPILLWAY-Vector2(16,16),Color("#aeb9a0"))
		draw_signal_latch(Boulevard.BRIDGE_WINCH,boulevard.shortcut_open)
		draw_boulevard_jets(boulevard)
		for p in [Vector2(444,41),Vector2(505,35),Vector2(566,41)]:
			draw_texture(BANNER,p,Color("#a19b87"))
	elif sluice != null:
		draw_signal_latch(Sluice.WEST,sluice.mode == Sluice.DRAINED)
		draw_signal_latch(Sluice.EAST,sluice.mode == Sluice.DRAINED)
		draw_texture(BANNER,Vector2(541,38),Color("#68828c"))
		draw_texture(BANNER,Vector2(575,38),Color("#68828c"))
	elif hall != null:
		if hall.via_clerk:
			draw_texture(STEP_EXIT,Hall.CLERK_ENTRY-Vector2(16,16),Color("#bdc296"))
		draw_signal_latch(Hall.WITNESS,hall.oath_broken)
		for p in [Vector2(299,48),Vector2(491,55)]:
			draw_texture(BANNER,p,Color("#c8a7c1"))
	elif granary != null:
		draw_texture(STEP_EXIT if granary.shortcut_open else RAIL,Granary.WATCH_LOFT-Vector2(16,16),Color("#c0bdaa"))
		draw_signal_latch(Granary.CRANK,granary.shortcut_open)
		draw_texture(BANNER,Granary.DISPATCH-Vector2(16,29),Color("#c9a47d"))
		draw_texture(CRATE,Granary.DISPATCH-Vector2(16,14),Color("#8e755f"))
		draw_texture(RATION,Granary.DISPATCH+Vector2(11,2),Color("#b29479"))
		if granary.bread_hatch_open():
			var book_at := Granary.RATION_BOOK - Vector2(16,14)
			draw_texture(OPEN_COFFER if granary.ration_book else COFFER,book_at,Color("#b7a77f"))
			if not granary.ration_book:
				draw_texture(SCROLL_ICON,book_at-Vector2(-7,5),Color("#eed8ab"))

	elif cistern != null:
		draw_ratchet(Cistern.LOWER,1 if cistern.lower_dry or cistern.shortcut_open else 0,cistern.lower_dry or cistern.shortcut_open)
		draw_ratchet(Cistern.BALANCE,0 if cistern.lower_dry else 1,not cistern.lower_dry or cistern.shortcut_open)
		draw_signal_latch(Cistern.CRANK,cistern.shortcut_open)
		draw_texture(BANNER,Cistern.CRANK+Vector2(-21,-27),Color("#d2b799"))
		if not cistern.shortcut_open:
			var marker := Cistern.CRANK if cistern.player.y < 102.0 else (Cistern.BALANCE if cistern.player.y < 194.0 else Cistern.LOWER)
			draw_field_marker(marker)
	elif bastion != null:
		draw_texture(STEP_EXIT,Bastion.CISTERN_WEST-Vector2(16,16),Color("#9ec4be"))
		if bastion.cistern_open:
			draw_texture(STEP_EXIT,Bastion.CISTERN_EAST-Vector2(16,16),Color("#9ec4be"))
		for p in [Vector2(481,24),Vector2(577,24),Vector2(228,40)]:
			draw_texture(BANNER,p,Color("#d1b498"))
		draw_texture(OPEN_COFFER if bastion.claimed else COFFER,Bastion.RECORD-Vector2(16,13),Color("#c2a985"))
	elif den != null:
		draw_signal_latch(Den.BAIT,den.bait_ready)
		if den.foe_state == Route.Sentry.WINDUP:
			draw_den_warning(den)
	elif canal != null:
		draw_signal_latch(Canal.RETURN_CRANK,canal.shortcut_open)
		if canal.preserved_hauler:
			draw_ratchet(Canal.WEST_WINCH,1 if canal.shortcut_open else 0,canal.shortcut_open)
		draw_texture(GRATE,Canal.SOUNDING-Vector2(16,15),Color("#a9957e"))
		draw_line(Canal.SOUNDING+Vector2(-8,3),Canal.SOUNDING+Vector2(8,-12),Color("#ac826c"),3,false)
		draw_ferry(canal)
		draw_texture(OPEN_COFFER if canal.locker_empty else COFFER,Canal.LOCKER-Vector2(16,16),Color("#8ba699"))
		if canal.shortcut_open and not canal.locker_empty:
			draw_texture(Pack.ARMOUR,Canal.LOCKER-Vector2(10,20),Color("#a5c5bc"))
	elif cable != null:
		draw_signal_latch(Cable.ISOLATOR,cable.isolated)
		if cable.surveyed_service:
			draw_signal_latch(Cable.SERVICE_RELEASE,cable.isolated)
		var shelter := Cable.CREW - Vector2(16,19)
		draw_texture(OPEN_COFFER if cable.claimed else COFFER,shelter,Color("#97a99a"))
		if not cable.claimed:
			draw_circle(Cable.CREW-Vector2(0,12),9,Color(0.84,0.57,0.20,0.35))
	elif court != null:
		var rack := Court.ARMOUR_RACK
		draw_texture(OPEN_COFFER if court.rack_empty else COFFER,rack-Vector2(16,16),Color("#b0a38e"))
		if court.foe_state == Route.Sentry.DEAD and not court.rack_empty:
			draw_texture(Pack.ARMOUR,rack-Vector2(10,20))
	elif mine != null:
		draw_signal_latch(Mine.RELIEF,mine.shortcut_open)
		draw_texture(OPEN_COFFER if mine.claimed else COFFER,Mine.COFFER-Vector2(16,19),Color("#99b8ad"))
		draw_texture(RAIL,Mine.SURVEY_DOOR-Vector2(16,23),Color("#9fae9f") if mine.shortcut_open else Color("#574e49"))
	elif survey != null:
		draw_ratchet(Survey.GROUND,1 if survey.mode == Survey.BRACED else 0,survey.underway)
		draw_ratchet(Survey.POWER,1 if survey.mode == Survey.DIRECT else 0,survey.underway)
		draw_texture(OPEN_COFFER if survey.claimed else COFFER,Survey.MARK-Vector2(16,17),Color("#8db7ac"))
	elif bell != null:
		draw_foundry_bell(Bell.CLAPPER,not bell.claimed)
	elif brake != null:
		draw_brakehouse(brake)
	elif landing:
		var lift := route as Landing
		draw_ratchet(Landing.NORTH,lift.north,lift.locked_in)
		draw_ratchet(Landing.SOUTH,lift.south,lift.locked_in)
		draw_texture(OPEN_COFFER if lift.claimed else COFFER,Landing.LOG-Vector2(16,19),Color("#bdb28d"))
		draw_texture(RAIL,Landing.BRAKE_DOOR-Vector2(16,25),Color("#a9977c") if lift.claimed else Color("#5b4e48"))
	elif gallery:
		var latched: bool = (route as Gallery).rail_lit
		draw_signal_latch(Gallery.LATCH,latched)
		draw_texture(RAIL,Gallery.BELL_DOOR-Vector2(16,22),Color("#bc9d78") if latched else Color("#61514d"))
	elif court == null and mine == null and canal == null and den == null and bastion == null and granary == null and hall == null and sluice == null and boulevard == null and memorial == null and furnace == null and pouring == null and patterns == null and casting == null and slag == null and terrace == null and triage == null and wings == null and command == null and archive == null and aqueduct == null and bellway == null and works == null and shop == null and warden == null and vault == null and throne == null and home == null and shift == null and freight == null and loft == null and quarry == null:
		draw_rect(Rect2(Route.WINCH+Vector2(-10,5),Vector2(20,4)),Color("#222025"))
		draw_rect(Rect2(Route.WINCH+Vector2(-9,-7),Vector2(18,13)),Color("#51464a"))
		draw_line(Route.WINCH+Vector2(-5,3),Route.WINCH+Vector2(4,-13),Color("#b59a6c"),3)
		draw_texture(OPEN_COFFER if route.claimed else COFFER,Route.CHEST-Vector2(16,19))
	var player: Vector2 = route.player.round()
	var enemy: Vector2 = route.enemy.round()
	if route.foe_state == Route.Sentry.WINDUP and not gallery and court == null and cable == null and den == null and bastion == null and hall == null and memorial == null and furnace == null and pouring == null and patterns == null and casting == null and slag == null and terrace == null and triage == null and wings == null and command == null and archive == null and aqueduct == null and bellway == null and works == null and shop == null and warden == null and vault == null and throne == null and home == null and shift == null and freight == null and loft == null and quarry == null:
		var end := enemy + route.foe_direction * 58.0
		draw_line(enemy,end.round(),Color("#8c4734"),6)
		draw_line(enemy,end.round(),Color("#ffc778"),2 if clock%12 < 7 else 1)
	if aqueduct != null and aqueduct.foe_state == Route.Sentry.WINDUP:
		var reach := 0.0
		for step in range(1,ceili(aqueduct.thrust_length())+1):
			if not Aqueduct.BOUT.has_point(enemy+aqueduct.foe_direction*step):
				break
			reach = float(step)
		var tip := enemy+aqueduct.foe_direction*reach
		var side := aqueduct.foe_direction.orthogonal()*Aqueduct.RIVETER_WIDTH
		var tint := Color("#edac77") if aqueduct.live_thrust else Color("#c1cfaa")
		draw_colored_polygon(PackedVector2Array([enemy-side,enemy+side,tip+side,tip-side]),Color(tint,0.22))
		draw_line(enemy,tip,tint,2)
	if triage != null and triage.medic.y < player.y:
		draw_nera(triage)
	var foe_behind := enemy.y < player.y or (casting != null and enemy.y <= player.y+6.0)
	if route.foe_state != Route.Sentry.DEAD and foe_behind and (den == null or den.visible_body()):
		draw_foe(enemy)
	if granary != null and granary.crate_display().y < player.y:
		draw_granary_crate(granary)
	if shop != null and shop.echo_ticks > 0:
		draw_workshop_echo(shop)
	if warden != null and warden.echo_ready:
		var cell := Vector2(Motion.CELL,Motion.CELL)
		var at := Warden.STATION-Vector2(36,65)
		draw_texture_rect_region(BORIN,Rect2(at,cell),Rect2(Vector2.ZERO,cell),Color(0.62,0.95,0.88,0.53))
	draw_hero(player)
	if granary != null and granary.crate_display().y >= player.y:
		draw_granary_crate(granary)
	if triage != null and triage.medic.y >= player.y:
		draw_nera(triage)
	if route.foe_state != Route.Sentry.DEAD and not foe_behind and (den == null or den.visible_body()):
		draw_foe(enemy)
	if den != null and den.dust > 0:
		for i in range(8):
			var jerk := Vector2.from_angle(float(i)*TAU/8.0)*float(29-den.dust)
			draw_rect(Rect2((enemy+jerk).round(),Vector2(4,3)),Color("#caa587"))
	if route.foe_state == Route.Sentry.DEAD and not landing and brake == null and bell == null and mine == null and canal == null and granary == null and sluice == null and boulevard == null and memorial == null and furnace == null and pouring == null and patterns == null and casting == null and terrace == null and triage == null and wings == null and command == null and archive == null and aqueduct == null and bellway == null and works == null and shop == null and warden == null and vault == null and throne == null and home == null and shift == null and freight == null and loft == null and quarry == null:
		draw_texture_rect(KNIGHT if hall != null else (ARCHER if bastion != null else (DEVOURER if den != null else (HAULER if cable != null else SENTINEL))),Rect2(enemy-Vector2(14,9),Vector2(28,12)),false,Color("#656071"))
	if throne != null and throne.foe_state == Route.Sentry.DEAD:
		draw_texture_rect(HOLLOW_KING_ART,Rect2(enemy-Vector2(16,10),Vector2(32,14)),false,Color("#856b7d"))
	if warden != null and warden.foe_state == Route.Sentry.DEAD:
		draw_texture_rect(WARDEN_ART,Rect2(enemy-Vector2(16,10),Vector2(32,14)),false,Color("#73908c"))
	if command != null and command.foe_state == Route.Sentry.DEAD:
		draw_texture_rect(GENERAL_ART,Rect2(enemy-Vector2(16,10),Vector2(32,14)),false,Color("#75534e"))
	if slag != null and slag.foe_state == Route.Sentry.DEAD:
		draw_texture_rect(HAULER,Rect2(enemy-Vector2(25,23),Vector2(50,43)),false,Color("#675852"))
	if casting != null and casting.foe_state == Route.Sentry.DEAD:
		draw_texture_rect(COLOSSUS,Rect2(enemy-Vector2(18,10),Vector2(36,16)),false,Color("#725750"))
	if memorial != null and memorial.foe_state == Route.Sentry.DEAD:
		draw_texture_rect(DROWNED,Rect2(enemy-Vector2(16,10),Vector2(32,14)),false,Color("#6c7f87"))
	if route.foe_state == Route.Sentry.WINDUP:
		if memorial != null and memorial.attack == Memorial.Attack.CLEAVE:
			var tip := (enemy + memorial.foe_direction*66.0).round()
			draw_line(enemy,tip,Color("#7e5d53"),6,false)
			draw_line(enemy,tip,Color("#eebd8d"),2,false)
		elif bell != null:
			draw_bell_telegraph(bell)
		elif gallery:
			draw_gallery_telegraph(enemy)
		elif court != null:
			draw_court_telegraph(court,enemy)
		elif survey != null:
			draw_survey_warning(survey)
		elif cable != null:
			draw_cable_warning(cable,enemy)
		elif bastion != null:
			draw_archer_lane(bastion,enemy)
		elif hall != null:
			draw_oath_warning(hall,enemy)
	if bastion != null:
		if bastion.bolt_ticks > 0:
			var tip := bastion.bolt.round()
			draw_line((tip-bastion.bolt_heading*13.0).round(),tip,Color("#b79a75"),2,false)
			draw_rect(Rect2(tip,Vector2(2,2)),Color("#f4d6a3"))
		if bastion.block_ticks > 0:
			for i in range(3):
				var bit := bastion.blocked_at+Vector2(i*4-4,-i*2)
				draw_rect(Rect2(bit.round(),Vector2(2,2)),Color("#e8ae79"))
	draw_impact(enemy)
	var beat := Guide.beat(route,expedition.drill)
	if beat != Guide.Beat.HIDDEN and beat != Guide.Beat.SENTINEL:
		draw_field_marker(Guide.target(route,beat))
	hud()
	if shift != null and shift.board_open:
		draw_shift_board(shift)
	if home != null and home.page >= 0:
		draw_ending_panel(home)
	if pack.open:
		pack.paint(self,expedition)

func draw_sluice_tile(sluice: Sluice, t: String, p: Vector2, x: int, y: int) -> void:
	var flooded := sluice.tile(Vector2i(x,y)) == "#" and t not in ["#","X"]
	if flooded:
		draw_canal_water(p,x,y,false)
		if x == 8 or x == 12:
			var lip := Vector2(1 if x == 8 else 29,0)
			draw_rect(Rect2(p+lip,Vector2(2,32)),Color("#476162"))
		if t == "F" or t == "B":
			draw_texture(GRATE if t == "F" else FLOOR,p,Color(0.31,0.53,0.54,0.45))
		return
	if t == "#":
		draw_texture(VINES if (x+y*3)%7 < 2 else WALL,p,Color("#688984"))
		return
	draw_texture(FLOOR if (x+y*2)%3 == 0 else FLOOR_PLAIN,p,Color("#779390"))
	match t:
		"F":
			draw_texture(GRATE,p,Color("#c2a981"))
			draw_rect(Rect2(p,Vector2(32,2)),Color("#8a6d54"))
			draw_rect(Rect2(p+Vector2(0,30),Vector2(32,2)),Color("#493c35"))
			draw_rect(Rect2(p+Vector2(1,5),Vector2(3,22)),Color("#785f4f"))
		"B":
			draw_texture(FLOOR,p,Color("#939477"))
			draw_rect(Rect2(p+Vector2(0,1),Vector2(32,1)),Color("#9ab4a5"))
			draw_rect(Rect2(p+Vector2(0,29),Vector2(32,2)),Color("#638174"))
			draw_rect(Rect2(p+Vector2(31,3),Vector2(1,25)),Color("#4d5c52"))
		"E":
			draw_texture(STEP_EXIT,p,Color("#8fb5ae"))
		"X":
			draw_texture(STEP_EXIT,p,Color("#8fb5ae"))
		"J":
			draw_texture(COFFER if sluice.mode == Sluice.PRESSURE else OPEN_COFFER,p,Color("#727f71") if sluice.mode == Sluice.PRESSURE else Color("#ac9470"))

func draw_nera(room: Triage) -> void:
	var p := room.medic.round()
	draw_circle(p,9,Color(0.17,0.13,0.18,0.5))
	draw_texture_rect(HOME_CITIZEN,Rect2(p-Vector2(23,40),Vector2(46,46)),false,Color("#e0c7ad"))
	if room.following:
		draw_rect(Rect2(p-Vector2(2,40),Vector2(4,3)),Color("#b7d6bf"))

func draw_triage_tile(room: Triage,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x+y*3)%4 == 0 else WALL,p,Color("#97908b"))
		return
	draw_texture(FLOOR if (x+y*5)%7 < 2 else FLOOR_PLAIN,p,Color("#a29386"))
	match t:
		"E":
			draw_texture(STEP_EXIT,p,Color("#b3b4a0"))
		"M":
			draw_texture(CRATE,p,Color("#b2a694"))
			draw_texture(SCROLL_ICON,p+Vector2(5,5),Color("#e4ccb1"))
		"G":
			var bank := int(x > 9)
			var danger := room.firing(bank)
			var warning := room.warning(bank)
			var tone := Color("#f1b4a1") if danger else (Color("#eaa578") if warning else Color("#8a9f96"))
			draw_texture(GRATE,p,tone)
			draw_rect(Rect2(p+Vector2(2,1),Vector2(28,30)),Color(tone,0.47 if danger else 0.23),false,2 if danger or warning else 1)
			if warning:
				var ratio := float(room.rhythm(bank)-Triage.WARN) / (Triage.FIRE-Triage.WARN)
				draw_rect(Rect2(p+Vector2(4,27),Vector2(ceilf(24*ratio),2)),tone)
			elif danger:
				for i in 3:
					var x_offset := 5.0+i*8.0
					draw_line(p+Vector2(x_offset,3),p+Vector2(x_offset+6,25),tone,2)

func draw_wing_tile(wings: Wings, t: String, p: Vector2, x: int, y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x*3+y)%5 == 0 else WALL,p,Color("#9a9290") if y < 5 else Color("#9c8274"))
		return
	draw_texture(FLOOR if (x*3+y*2)%5 < 2 else FLOOR_PLAIN,p,Color("#969a92") if y < 5 else Color("#a79583"))
	match t:
		"A", "B":
			var icon := SCROLL_ICON if t == "A" else BLANK_ICON
			var id := Wings.RECORDS if t == "A" else Wings.SUPPLIES
			var emphasis := Color("#edc090") if wings.selected == id or wings.available_choice == id else Color("#a89078")
			draw_texture(OPEN_COFFER if wings.selected == id else COFFER,p,emphasis)
			draw_texture(icon,(p+Vector2(16,10)-icon.get_size()/2.0).floor(),emphasis)
			if wings.selected == Wings.NONE:
				draw_string(font,p+Vector2(-3,32),"RECORDS" if t == "A" else "SUPPLIES",HORIZONTAL_ALIGNMENT_LEFT,-1,10,emphasis)
		"N", "G":
			var open := (t == "N" and wings.selected == Wings.RECORDS) or (t == "G" and wings.selected == Wings.SUPPLIES)
			draw_texture(GRATE if open else RAIL,p,Color("#bca084") if open else Color("#8f7064"))
		"T":
			draw_texture(STEP_EXIT,p,Color("#bfad94"))
		"S":
			draw_texture(STEP_EXIT if wings.service_open else RAIL,p,Color("#a5a889"))
		"E":
			draw_texture(STEP_EXIT,p,Color("#a49581"))
		"X":
			draw_texture(RAIL if wings.selected == Wings.NONE else STEP_EXIT,p,Color("#aa897d"))

func draw_terrace_tile(terrace: Terrace, t: String, p: Vector2, x: int, y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x*3+y)%5 == 0 else WALL,p,Color("#96887f"))
		return
	draw_texture(FLOOR if (x*7+y*3)%5 < 2 else FLOOR_PLAIN,p,Color("#a49c91"))
	if t == "M":
		draw_rect(Rect2(p,Vector2(32,32)),Color(0.72,0.63,0.53,0.14))
		draw_rect(Rect2(p+Vector2(1,1),Vector2(30,30)),Color("#584943"),false,1)
		for i in range(3):
			var q := p+Vector2(posmod(x*13+y*9+i*7,28),posmod(y*7+x*2+i*15,28))
			draw_rect(Rect2(q,Vector2(2,1)),Color("#89786d"))
	elif t == "D":
		draw_texture(GRATE if terrace.shortcut_open else RAIL,p,Color("#a7a58d"))
	elif t == "X":
		draw_texture(STEP_EXIT,p,Color("#a48a76"))
	elif t == "S":
		draw_texture(STEP_EXIT if terrace.shortcut_open else RAIL,p,Color("#a8a58d"))
	elif t == "E":
		draw_texture(STEP_EXIT,p,Color("#bba190"))

func draw_ash_eye(terrace: Terrace) -> void:
	draw_texture(GRATE,Terrace.VESSEL-Vector2(16,16),Color("#a67f78"))
	draw_texture(OPEN_COFFER if terrace.shortcut_open else COFFER,Terrace.VESSEL-Vector2(16,19),Color("#a28c72"))
	draw_texture(GRATE,Terrace.EYE-Vector2(16,13),Color("#8a7f70"))
	if not terrace.shortcut_open:
		var glow := Color("#ebad81") if terrace.phase == Terrace.Cast.MARK else Color("#b37965")
		var y := float(int(clock/10)%3-1)*2.0
		draw_texture_rect(ASH_EYE,Rect2(Terrace.EYE-Vector2(32,42-y),Vector2(64,64)),false,glow)
	else:
		draw_texture_rect(ASH_EYE,Rect2(Terrace.EYE-Vector2(16,15),Vector2(32,14)),false,Color("#716868"))
	if terrace.phase in [Terrace.Cast.MARK,Terrace.Cast.FLASH]:
		var lit := terrace.phase == Terrace.Cast.FLASH
		var area := terrace.mark_rect().grow(5.0)
		draw_rect(area,Color(0.76,0.36,0.21,0.39 if lit else 0.16))
		draw_rect(area,Color("#f3bc97") if lit else Color("#c18d76"),false,1)
		var center := area.get_center()
		draw_rect(Rect2(center-Vector2(8,1),Vector2(16,2)),Color("#ebba98"))
		draw_rect(Rect2(center-Vector2(1,8),Vector2(2,16)),Color("#ebba98"))
		if lit:
			for i in range(7):
				var point := center+Vector2((i*13)%28-14,-i*3-float(12-terrace.clock_left)*1.8)
				draw_rect(Rect2(point.round(),Vector2(3,2)),Color("#eac2a4"))
	for i in range(30):
		var q := Vector2(32+posmod(i*143+int(clock/3),570),33+posmod(i*157+int(clock/9),249))
		draw_rect(Rect2(q,Vector2(1 if i%2 == 0 else 2,1)),Color(0.76,0.67,0.59,0.34))

func draw_casting_tile(casting: Casting, t: String, p: Vector2, x: int, y: int) -> void:
	if t == "#":
		draw_texture(WALL,p,Color("#a7907c"))
		return
	draw_texture(FLOOR if (x*2+y)%3 == 0 else FLOOR_PLAIN,p,Color("#ad9579"))
	match t:
		"D":
			draw_texture(STEP_EXIT if casting.shortcut_open else RAIL,p,Color("#ca9c79"))
		"E":
			draw_texture(STEP_EXIT,p,Color("#bd9c7c"))
		"L":
			draw_texture(CRATE,p,Color("#a89072"))
			draw_rect(Rect2(p+Vector2(8,4),Vector2(15,9)),Color("#8c7c69"))
			for i in range(3):
				draw_rect(Rect2(p+Vector2(11,6+i*2),Vector2(9-i*2,1)),Color("#cfad7d"))
		"G", "K":
			draw_texture(GRATE,p,Color("#b58465"))
			if casting.foe_state != Route.Sentry.DEAD:
				var px := Vector2(7+posmod(x*4+int(clock/4),19),18-posmod(y*3+int(clock/5),12))
				draw_rect(Rect2(p+px,Vector2(2,2)),Color("#e7a974"))

func draw_casting_warning(casting: Casting) -> void:
	var at := casting.enemy.round()
	if casting.attack == Casting.Attack.PURGE and (casting.foe_state == Route.Sentry.WINDUP or casting.spent_heat > 0):
		var active := casting.spent_heat > 0
		draw_circle(at,Casting.PURGE_REACH,Color(0.73,0.23,0.10,0.29 if active else 0.14),true,-1,false)
		draw_arc(at,Casting.PURGE_REACH,0,TAU,48,Color("#e58c63") if active else Color("#ae654d"),2,false)
		if active:
			var radius := Casting.PURGE_REACH*float(18-casting.spent_heat)/18.0
			draw_arc(at,radius,0,TAU,36,Color("#ebac75"),1,false)
	elif casting.foe_state == Route.Sentry.WINDUP:
		var axis := casting.foe_direction.angle()
		var half := acos(Casting.PISTON_ARC)
		var left := (at+Vector2.from_angle(axis-half)*Casting.PISTON_REACH).round()
		var right := (at+Vector2.from_angle(axis+half)*Casting.PISTON_REACH).round()
		draw_colored_polygon(PackedVector2Array([at,left,(at+casting.foe_direction*Casting.PISTON_REACH).round(),right]),Color(0.72,0.32,0.18,0.22))
		draw_arc(at,Casting.PISTON_REACH,axis-half,axis+half,20,Color("#d89a70"),1,false)

func draw_patterns_tile(t: String, p: Vector2, x: int, y: int) -> void:
	if t == "#":
		draw_texture(WALL,p,Color("#9a887c"))
		return
	draw_texture(FLOOR if (x+2*y)%3 == 0 else FLOOR_PLAIN,p,Color("#b49e80"))
	if t == "E":
		draw_texture(STEP_EXIT,p,Color("#bb9a7c"))
	elif t == "X":
		draw_texture(STEP_EXIT,p,Color("#bb9a7c"))
	elif t == "M":
		draw_texture(GRATE,p,Color("#d3a575"))
		draw_rect(Rect2(p+Vector2(3,3),Vector2(26,26)),Color("#747b67"),false,1)
		for i in range(3):
			draw_rect(Rect2(p+Vector2(12+5*i,13+i*2),Vector2(2,2)),Color("#dab281"))

func draw_pattern_benches(patterns: Patterns) -> void:
	var spots := [Patterns.QUICK_STATION,Patterns.LONG_STATION,Patterns.CLEAR_STATION]
	var modes := [Temper.QUICK,Temper.LONG,Temper.NONE]
	var labels := ["QUICK", "LONG", "CLEAR"]
	if patterns.close_unlocked:
		spots.append(Patterns.CLOSE_STATION)
		modes.append(Temper.CLOSE)
		labels.append("CLOSE")
	for i in spots.size():
		var at: Vector2 = spots[i]
		var tone := Color("#edbe85") if patterns.mode == modes[i] else Color("#9f8a79")
		draw_texture(GRATE,at-Vector2(16,16),Color("#b18972"))
		var icon := BLANK_ICON if i == 2 else AXE_ICON
		draw_texture(icon,(at-icon.get_size()/2.0).floor(),tone)
		draw_string(font,at+Vector2(-16,28),labels[i],HORIZONTAL_ALIGNMENT_LEFT,-1,10,tone)
	for i in Patterns.TARGETS.size():
		var at: Vector2 = Patterns.TARGETS[i]
		var marked: bool = patterns.hits[i] > 0
		draw_texture(GRATE,at-Vector2(16,16),Color("#ecc58a") if marked else Color("#78635a"))
		draw_rect(Rect2(at-Vector2(5,5),Vector2(10,10)),Color("#d09f76") if marked else Color("#947353"),false,2)
		if marked:
			for j in range(3):
				var q := at+Vector2((j-1)*3,-float(30-patterns.hits[i])/2.0)
				draw_rect(Rect2(q.round(),Vector2(2,2)),Color("#f5cb94"))

func draw_slag_tile(t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(WALL,p,Color("#907368"))
		return
	draw_texture(FLOOR if (x*3+y)%6 < 2 else FLOOR_PLAIN,p,Color("#a98b7b"))
	if t == "E":
		draw_texture(STEP_EXIT,p,Color("#ccab8c"))
	elif (x==9 or x==13) and (y==5 or y==6):
		draw_texture(GRATE,p,Color("#9c7462"))
	elif (x+y*7)%19 == 0:
		draw_texture(GRATE,p,Color("#785c57"))

func draw_slag_effects(room: Slag) -> void:
	draw_texture(OPEN_COFFER if room.claimed else COFFER,Slag.LOCKER-Vector2(16,16),Color("#d4b38f"))
	if room.attack == Slag.Threat.LOB and (room.foe_state == Route.Sentry.WINDUP or room.landing_flash > 0):
		var c := room.aim_point.round()
		draw_circle(c,Slag.LOB_RADIUS,Color(0.87,0.43,0.25,0.23),true,-1,false)
		draw_arc(c,Slag.LOB_RADIUS,0,TAU,24,Color("#e69b72"),2,false)
		if room.landing_flash > 0:
			for i in 7:
				var d := Vector2.from_angle(float(i)*TAU/7.0)*(12-room.landing_flash)*2.4
				draw_rect(Rect2((c+d).round(),Vector2(3,3)),Color("#f4bb82"))
		else:
			var radius := Slag.LOB_RADIUS*(1.0-float(room.foe_ticks)/43.0)
			draw_arc(c,maxf(1.0,radius),0,TAU,20,Color("#efc294"),1,false)
	elif room.foe_state == Route.Sentry.WINDUP:
		var at := room.enemy.round()
		var angle := room.foe_direction.angle()
		var edge := acos(Slag.FAN_DOT)
		var arc := PackedVector2Array([at])
		for i in 13:
			arc.append((at+Vector2.from_angle(lerpf(angle-edge,angle+edge,float(i)/12))*Slag.FAN_REACH).round())
		draw_colored_polygon(arc,Color(0.8,0.46,0.26,0.26))
		draw_arc(at,Slag.FAN_REACH,angle-edge,angle+edge,24,Color("#e4a27f"),2,false)

func draw_quench_tile(room: Quench,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(WALL,p,Color("#85706b"))
		return
	draw_texture(FLOOR if (x+y*3)%7 < 2 else FLOOR_PLAIN,p,Color("#a58c7c"))
	if y == 2 and x >= 3 and x <= 15:
		draw_rect(Rect2(p+Vector2(0,8),Vector2(32,2)),Color("#866d5e"))
		draw_rect(Rect2(p+Vector2(0,22),Vector2(32,2)),Color("#866d5e"))
	if t == "D":
		draw_texture(GRATE,p,Color("#a1b3a5") if room.shortcut_open else Color("#d3a27d"))
		if not room.shortcut_open:
			draw_rect(Rect2(p+Vector2(3,2),Vector2(26,28)),Color("#372e2b"),false,2)
	elif t == "E":
		draw_texture(STEP_EXIT,p,Color("#c8b298"))

func draw_quench_props(room: Quench) -> void:
	draw_oven(Quench.CRADLE,false)
	draw_signal_latch(Quench.COUNTERWEIGHT,room.shortcut_open)
	draw_texture(GRATE,Quench.TROUGH-Vector2(16,16),Color("#9db8ab"))
	draw_rect(Rect2(Quench.TROUGH-Vector2(12,9),Vector2(24,17)),Color("#334b49"))
	for i in 3:
		var ripple := posmod(int(clock/8.0)+i*5,15)
		draw_rect(Rect2(Quench.TROUGH+Vector2(-10+i*6,5-ripple),Vector2(5,1)),Color("#a4c7b9"))
	if room.claimed:
		draw_texture(BLANK_ICON,Quench.TROUGH+Vector2(4,-19),Color("#f4d7ac"))
	if room.heat_ticks > 0:
		var p := room.player.round()-Vector2(18,17)
		draw_rect(Rect2(p-Vector2(1,1),Vector2(9,8)),Color("#573b32"))
		draw_rect(Rect2(p,Vector2(7,6)),Color("#f2b871"))

func draw_pouring_tile(pouring: Pouring,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(WALL,p,Color("#9e8376"))
		return
	if t == "~":
		draw_texture(LAVA[posmod(int(clock/15)+x*2+y,LAVA.size())],p,Color("#b37e69"))
		return
	draw_texture(FLOOR if (x+y)%3 == 0 else FLOOR_PLAIN,p,Color("#b6927e"))
	match t:
		"R":
			draw_texture(GRATE,p,Color("#ab8b71"))
			for dy in [6,25]:
				draw_rect(Rect2(p+Vector2(0,dy),Vector2(32,2)),Color("#a77856"))
		"N", "C":
			draw_texture(WALL,p,Color("#b3a182"))
			draw_rect(Rect2(p+Vector2(2,2),Vector2(28,2)),Color("#86776a"))
		"E":
			draw_texture(STEP_EXIT,p,Color("#c7a787"))
		"X":
			draw_texture(STEP_EXIT if pouring.brake_set else RAIL,p,Color("#c39b7c"))

func draw_furnace_tile(furnace: Furnace, t: String, p: Vector2, x: int, y: int) -> void:
	if t == "~":
		var tile_frame := posmod(int(clock/15)+x*2+y, LAVA.size())
		draw_texture(LAVA[tile_frame],p,Color("#ab745a"))
		if x in [7,12]:
			var lip := Vector2(1 if x == 7 else 29,0)
			draw_rect(Rect2(p+lip,Vector2(2,32)),Color("#704a3e"))
		if (x+y)%3 == 0:
			var rise := Vector2(posmod(x*7+y*11+clock/3,28),posmod(y*8-clock/2,28))
			draw_rect(Rect2(p+rise,Vector2(2,1)),Color("#d7a26f"))
		return
	if t == "#":
		draw_texture(WALL,p,Color("#9c8072"))
		return
	draw_texture(FLOOR if (x+y)%3 == 1 else FLOOR_PLAIN,p,Color("#b19075"))
	match t:
		"H":
			var lit := Color("#8ba9a1") if furnace.ram_disabled else (Color("#ec9262") if furnace.heat >= Furnace.RUNNER_HOT else (Color("#c4a05b") if furnace.heat >= Furnace.RUNNER_WARN else Color("#a08067")))
			draw_texture(GRATE,p,lit)
			draw_rect(Rect2(p+Vector2(0,1),Vector2(32,2)),lit)
			draw_rect(Rect2(p+Vector2(0,29),Vector2(32,2)),lit.darkened(0.31))
			if not furnace.ram_disabled and furnace.heat >= Furnace.RUNNER_WARN:
				draw_rect(Rect2(p+Vector2(4,6),Vector2(24,20)),Color(0.74,0.30,0.08,0.22))
				var q := p+Vector2(posmod(int(clock/3)+x*8,27),8+posmod(-int(clock/4)+x*5,13))
				draw_rect(Rect2(q,Vector2(2,2)),Color("#f4bd80"))
		"C":
			draw_texture(WALL,p,Color("#a79a83"))
			draw_rect(Rect2(p,Vector2(32,2)),Color("#887564"))
			draw_rect(Rect2(p+Vector2(0,29),Vector2(32,2)),Color("#594a40"))
		"P":
			draw_texture(GRATE,p,Color("#b08d76"))
			draw_rect(Rect2(p+Vector2(4,4),Vector2(24,24)),Color("#776357"),false,1)
		"D":
			draw_texture(STEP_EXIT if furnace.shortcut_open else RAIL,p,Color("#c19a79"))
		"E":
			draw_texture(STEP_EXIT,p,Color("#bb9a7c"))

func draw_furnace_sparks(furnace: Furnace) -> void:
	var at := Furnace.PRESS if furnace.claimed else furnace.player
	var age := 24-furnace.sparks
	for i in range(7):
		var q := (at+Vector2(float(i-3)*age/3.0,-4.0-float((i%3)+1)*age/2.0)).round()
		draw_rect(Rect2(q,Vector2(2,2)),Color("#f0b56f"))

func draw_memorial_tile(memorial: Memorial, t: String, p: Vector2, x: int, y: int) -> void:
	if t == "#":
		draw_texture(WALL,p,Color("#7d8a84"))
		return
	draw_texture(FLOOR if (x+y)%3 == 0 else FLOOR_PLAIN,p,Color("#9e9a8b"))
	if t == "G":
		draw_texture(GRATE,p,Color("#ada281"))
	if t == "N":
		draw_texture(WALL,p,Color("#98937c"))
		draw_texture(BANNER,p-Vector2(0,11),Color("#a9a18a"))
	if t == "D":
		draw_texture(STEP_EXIT if memorial.shortcut_open else RAIL,p,Color("#c29a78"))
	if t == "E":
		draw_texture(STEP_EXIT,p,Color("#8fb5ae"))
	if memorial.sheltered(p+Vector2(16,16)):
		draw_texture(WALL,p,Color("#bba98b"))
		draw_rect(Rect2(p,Vector2(32,32)),Color("#9c9276"),false,1)

func draw_memorial_tide(memorial: Memorial) -> void:
	var rising := memorial.attack == Memorial.Attack.TIDE and memorial.foe_state == Route.Sentry.WINDUP
	if memorial.wash > 0:
		draw_memorial_lane(memorial,memorial.wash_lane,false,false)
	if rising:
		draw_memorial_lane(memorial,memorial.tide,true,memorial.backwash)

func draw_memorial_lane(memorial: Memorial,zone: Rect2,rising: bool,return_wave: bool) -> void:
	for y in range(int(zone.position.y/32),ceili(zone.end.y/32)):
		for x in range(int(zone.position.x/32),ceili(zone.end.x/32)):
			if memorial.tile(Vector2i(x,y)) == "#":
				continue
			var p := Vector2(x*32,y*32)
			# The south/north division cuts across a tile. Clip it to exactly match collision.
			var patch := Rect2(p,Vector2(32,32)).intersection(zone)
			if not patch.has_area() or memorial.sheltered(p+Vector2(16,16)):
				continue
			draw_rect(patch,Color(0.37,0.60,0.69,0.44) if return_wave else Color(0.16,0.57,0.57,0.28 if rising else 0.55))
			var phase := posmod(x*11+y*7+clock/(4 if rising else 2),22)
			var at := patch.position+Vector2(phase+1,floorf(patch.size.y*0.6))
			draw_rect(Rect2(at,Vector2(7,1)),Color("#bcdfeb") if return_wave else (Color("#799c95") if rising else Color("#b1d2c6")))
	var line_y := zone.end.y if zone.position.y < 100 else zone.position.y
	draw_line(Vector2(zone.position.x,line_y),Vector2(zone.end.x,line_y),Color("#91ac9b"),1,false)

func draw_bellway_tile(room: Bellway,t: String,p: Vector2,x: int,y: int) -> void:
	if x in [6,13] and y in range(1,9):
		draw_texture(FLOOR_PLAIN,p,Color("#455d63"))
		for i in range(3):
			var at := Vector2((i*11+x+int(clock/3))%32,5+i*10)
			draw_line(p+at,p+Vector2(minf(at.x+8,32),at.y),Color("#637e81"),1)
		if t == "L":
			draw_texture(FLOOR,p,Color("#95a98b"))
		elif t in ["A","B"]:
			draw_texture(GRATE,p,Color("#b6b392"))
		elif p+Vector2(16,16) in [Bellway.NORTH_BRIDGE,Bellway.SOUTH_BRIDGE]:
			draw_texture(RAIL,p,Color("#657278"))
		return
	if t == "#":
		draw_texture(WALL,p,Color("#6f9295"))
		return
	draw_texture(FLOOR if (x+y)%4 == 0 else FLOOR_PLAIN,p,Color("#8b9b90"))
	if t in ["E","X"]:
		draw_texture(STEP_EXIT,p,Color("#bdbe96"))
	if t == "I":
		draw_signal_latch(p+Vector2(16,16),true)
	if t == "W":
		draw_ratchet(p+Vector2(16,16),0 if room.north_down else 1,true)

func draw_spillway_tile(room: Spillway,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(VINES if (x+y*2)%5 == 2 else WALL,p,Color("#709286"))
		return
	draw_texture(FLOOR_PLAIN,p,Color("#82918f"))
	if t == "E":
		draw_texture(STEP_EXIT,p,Color("#abb99e"))
	if t == "X":
		draw_texture(STEP_EXIT if room.shortcut_open else RAIL,p,Color("#abb99e"))
	if t == "D":
		draw_texture(GRATE if room.shortcut_open else RAIL,p,Color("#aaa07f") if room.shortcut_open else Color("#637972"))
	var tile_box := Rect2(p,Vector2(32,32))
	for lane in range(2):
		if not Spillway.LANES[lane].intersects(tile_box):
			continue
		draw_rect(Rect2(p+Vector2(0,26),Vector2(32,3)),Color("#486865"))
		if room.warning(lane):
			draw_rect(Rect2(p+Vector2(1,1),Vector2(30,30)),Color(0.32,0.56,0.53,0.30))
			draw_rect(Rect2(p+Vector2(1,1),Vector2(30,30)),Color("#91a981"),false,1)
			var dir := Vector2.LEFT if lane == 0 else Vector2.DOWN
			var mark := p+Vector2(16,16)
			draw_line(mark-dir*6,mark+dir*5,Color("#c6c389"),2,false)
			draw_line(mark+dir*5,mark-dir*3+dir.orthogonal()*4,Color("#c6c389"),1,false)
			draw_line(mark+dir*5,mark-dir*3-dir.orthogonal()*4,Color("#c6c389"),1,false)
		var wash := tile_box.intersection(room.crest(lane))
		if wash.has_area():
			draw_rect(wash,Color("#719b94"))
			var crest_edge := Rect2(wash.position,Vector2(2,wash.size.y)) if lane == 0 else Rect2(wash.position+Vector2(0,wash.size.y-2),Vector2(wash.size.x,2))
			draw_rect(crest_edge,Color("#c1ded1"))

func draw_boulevard_jets(boulevard: Boulevard) -> void:
	if boulevard.mode != Sluice.DRAINED:
		return
	for i in range(Boulevard.JETS.size()):
		var area: Rect2 = Boulevard.JETS[i]
		var live := boulevard.jet_live(i)
		var warn := boulevard.jet_warning(i)
		draw_rect(Rect2(area.position,Vector2(area.size.x,4)),Color("#334f4e"))
		for x in range(4,int(area.size.x),8):
			draw_rect(Rect2(area.position+Vector2(x,1),Vector2(3,2)),Color("#b1c8b6") if warn or live else Color("#789586"))
		if live or warn:
			draw_rect(area,Color("#739ea1") if live else Color("#a99365"),false,1.0)
		if live:
			for j in range(7):
				var x := 3+posmod(j*11+i*17,int(area.size.x)-6)
				var y := 4+posmod(j*7+boulevard.jet_tick*2,24)
				draw_rect(Rect2(area.position+Vector2(x,y),Vector2(2,4)),Color("#b3d3cc"))

func draw_boulevard_tile(boulevard: Boulevard, t: String, p: Vector2, x: int, y: int) -> void:
	if t == "#":
		draw_texture(WALL if (x*3+y)%7 > 1 else VINES,p,Color("#738d86"))
		return
	if (boulevard.tile(Vector2i(x,y)) == "#" and t != "X") or (t == "D" and not boulevard.shortcut_open):
		draw_canal_water(p,x,y,false)
		if t == "B" or t == "C":
			draw_texture(FLOOR,p,Color(0.47,0.53,0.49,0.36))
		if t == "P":
			draw_texture(VINES,p,Color(0.47,0.63,0.57,0.45))
		return
	draw_texture(FLOOR if (x+y)%3 == 1 else FLOOR_PLAIN,p,Color("#8b9890"))
	match t:
		"C":
			draw_texture(GRATE,p,Color("#8faba9"))
			draw_rect(Rect2(p+Vector2(0,2),Vector2(32,2)),Color("#3b6566"))
			draw_rect(Rect2(p+Vector2(0,29),Vector2(32,2)),Color("#37585e"))
			var tone := Color("#a8cbc0") if boulevard.surging() else (Color("#809a92") if boulevard.warning() else Color("#547772"))
			for i in range(3):
				var q := p+Vector2(posmod(x*11+i*9-boulevard.tide_tick*(2 if boulevard.surging() else 1),26),8+i*8)
				draw_rect(Rect2(q,Vector2(4 if boulevard.surging() else 2,1)),tone)
		"B":
			draw_texture(WALL,p,Color("#8d8b79"))
			draw_rect(Rect2(p,Vector2(32,2)),Color("#7d8a76"))
			draw_rect(Rect2(p+Vector2(0,29),Vector2(32,2)),Color("#5d7970"))
		"D":
			draw_texture(GRATE,p,Color("#d1ba92"))
			draw_rect(Rect2(p+Vector2(0,2),Vector2(32,2)),Color("#b2865d"))
			draw_rect(Rect2(p+Vector2(0,29),Vector2(32,2)),Color("#795d48"))
		"P":
			draw_texture(WALL,p,Color("#877567"))
			for i in range(5):
				draw_rect(Rect2(p+Vector2(8+(i%2)*4,6+i*4),Vector2(10-i%3,1)),Color("#aaa084"))
		"E":
			draw_texture(STEP_EXIT,p,Color("#8fb5ae"))
		"X":
			draw_texture(RAIL,p,Color("#a99483"))

func draw_oath_warning(hall: Hall, at: Vector2) -> void:
	var angle := hall.foe_direction.angle()
	var span := acos(hall.arc())
	var r := hall.reach()
	var tone := Color("#d5a6e6") if hall.echo else Color("#f7b883")
	for polarity in [-1.0,1.0]:
		var edge := (at+Vector2.from_angle(angle+span*polarity)*r).round()
		draw_line(at,edge,Color("#443047"),3,false)
		draw_line(at,edge,tone,1,false)
	draw_arc(at,r,angle-span,angle+span,24,tone,2,false)
	if hall.echo:
		draw_arc(at,r-7.0,angle-span,angle+span,24,Color("#946fa6"),1,false)

func draw_granary_crate(granary: Granary) -> void:
	var at := granary.crate_display()
	draw_rect(Rect2(at+Vector2(-14,10),Vector2(28,4)),Color("#2c2023"))
	draw_texture(CRATE,at-Vector2(16,19),Color("#cfb48e"))
	draw_rect(Rect2(at+Vector2(-2,-6),Vector2(4,4)),Color("#c38a66"))

func draw_archer_lane(archer: Bastion, at: Vector2) -> void:
	for i in range(2,28):
		var near := at+archer.foe_direction*float(i*7)
		var far := near+archer.foe_direction*3.0
		if not archer.clear_line(at,far):
			break
		draw_line(near.round(),far.round(),Color("#dbc388"),1.0,false)

func draw_den_warning(den: Den) -> void:
	var r := den.radius()
	var tone := Color("#f7b779") if den.threat == Den.Threat.BURST else Color("#f1856d")
	draw_circle(den.target,r,Color(0.50,0.20,0.15,0.24),true,-1,false)
	draw_arc(den.target,r,0,TAU,36,tone,2,false)
	var inner := r*clampf(float(den.foe_ticks)/46.0,0.12,1.0)
	draw_arc(den.target,inner,0,TAU,28,Color("#9b5748"),1,false)
	var point := den.target.round()
	draw_line(point-Vector2(6,0),point+Vector2(6,0),tone,1,false)
	draw_line(point-Vector2(0,6),point+Vector2(0,6),tone,1,false)

func draw_cistern_tile(room: Cistern, t: String, at: Vector2, x: int, y: int) -> void:
	if t in ["A","B"]:
		if room.span_open(t):
			draw_texture(GRATE,at,Color("#aaa689"))
			draw_rect(Rect2(at+Vector2(0,1),Vector2(32,2)),Color("#c1a377"))
		else:
			draw_canal_water(at,x,y)
			draw_texture(RAIL,at,Color("#71877f"))
			for band in range(3):
				var drift := posmod(floori(clock/5.0)+band*7,14)
				var p := at+Vector2(3+drift,11+band*6)
				draw_line(p,p+Vector2(9,0),Color("#729c97"),1,false)
		return
	if t == "#":
		draw_texture(VINES if (x+y*3)%5 < 2 else WALL,at,Color("#687b70"))
		if y in [3,6]:
			draw_line(at+Vector2(0,30),at+Vector2(31,30),Color("#697d72"),1,false)
		return
	draw_texture(FLOOR if (x+y)%3 == 0 else FLOOR_PLAIN,at,Color("#829384") if y < 4 else Color("#849594"))
	if t == "E":
		draw_texture(STEP_EXIT if y > 4 or room.shortcut_open else RAIL,at,Color("#a8b69c"))
	if (x*7+y*5)%13 == 3:
		draw_line(at+Vector2(4,23),at+Vector2(14,23),Color("#4d6666"),2,false)
		draw_line(at+Vector2(9,24),at+Vector2(18,24),Color("#637f78"),1,false)

func draw_canal_water(at: Vector2, x: int, y: int, canal_edges := true) -> void:
	draw_rect(Rect2(at,Vector2(32,32)),Color("#172b33") if (x+y)%3 == 0 else Color("#17282f"))
	for i in range(3):
		var shift := (int(clock/8)+x*11+y*5+i*13)%23
		var from := at+Vector2(shift,5+i*9)
		var to := from+Vector2(3+(x+y+i)%5,0)
		draw_line(from,to,Color("#365058") if i == 0 else Color("#263e47"),1,false)
	if canal_edges and x in [7,11]:
		var edge := 1 if x == 7 else 30
		draw_line(at+Vector2(edge,0),at+Vector2(edge,32),Color("#48524b"),2,false)

func draw_ferry(canal: Canal) -> void:
	var at := canal.ferry.round()
	if canal.travel != Canal.Travel.AT_DOCK:
		for i in range(5):
			var p := at+Vector2((at.x-canal.destination.x)*0.07+float(i*3-7),13+i%3*3)
			draw_line(p.round(),(p+Vector2(5,0)).round(),Color("#5c7173"),1,false)
	draw_rect(Rect2(at+Vector2(-18,-8),Vector2(36,21)),Color("#291d20"))
	draw_texture(GRATE,at-Vector2(16,16),Color("#c0a985"))
	draw_line(at+Vector2(-17,9),at+Vector2(17,9),Color("#bc9b67"),3,false)
	draw_line(at+Vector2(-17,-9),at+Vector2(17,-9),Color("#89705a"),2,false)

func draw_cable_warning(cable: Cable, at: Vector2) -> void:
	var fwd := cable.foe_direction
	if cable.charging:
		for i in range(3):
			var p := at-fwd*float(12+6*i)+fwd.orthogonal()*float(i*3-3)
			draw_rect(Rect2(p.round(),Vector2(4,2)),Color("#d9a878"))
		return
	var end := at
	for i in range(1,Cable.CHARGE_TICKS+1):
		var next := at + fwd*Cable.CHARGE_SPEED*i
		if not cable.walkable(next):
			break
		end = next
	draw_line(at,end.round(),Color("#523c32"),9,false)
	draw_line(at,end.round(),Color("#eab285"),3,false)
	draw_line((end+fwd.orthogonal()*10.0).round(),(end-fwd.orthogonal()*10.0).round(),Color("#eab285"),1,false)

func draw_vent(mine: Mine, p: Vector2, cell: int) -> void:
	var phase := mine.vent_phase()
	draw_texture(GRATE,p,Color("#a6b8ad") if phase == Mine.Vent.SAFE else Color("#b58c6c"))
	if phase == Mine.Vent.WARNING or phase == Mine.Vent.BLOW:
		var rim := Color("#f1ac68") if phase == Mine.Vent.WARNING else Color("#da7156")
		draw_rect(Rect2(p+Vector2(3,3),Vector2(26,26)),rim,false,1)
	if phase == Mine.Vent.BLOW:
		for i in range(6):
			var age: int = (mine.pressure_tick+cell*9+i*11)%31
			var at := p+Vector2(8+(i*7)%20,28-age)
			var mist := Color(0.86,0.91,0.85,float(32-age)/39.0)
			draw_rect(Rect2(at,Vector2(3+age/10,2+age/12)),mist)
			draw_rect(Rect2(at+Vector2(-2,1),Vector2(7+age/12,2)),mist)
	elif phase == Mine.Vent.WARNING:
		for i in range(3):
			var at := p+Vector2(7+i*8,20-(mine.pressure_tick+i*3)%7)
			draw_rect(Rect2(at,Vector2(2,3)),Color("#e8a96f"))

func draw_court_telegraph(court: Court, at: Vector2) -> void:
	var angle := court.foe_direction.angle()
	var span := acos(court.attack_arc())
	var reach := court.attack_reach()
	var tone := Color("#e9a675") if court.pattern == Court.Pattern.HAMMER_LINE else Color("#e77e72")
	for side in [-1.0,1.0]:
		var tip := (at+Vector2.from_angle(angle+span*side)*reach).round()
		draw_line(at,tip,Color("#532a2c"),4,false)
		draw_line(at,tip,tone,1,false)
	draw_arc(at,reach,angle-span,angle+span,24,Color("#532a2c"),4,false)
	draw_arc(at,reach,angle-span,angle+span,24,tone,1,false)

func draw_gallery_telegraph(at: Vector2) -> void:
	# Floor-aligned warning markings remain visible even where the dwarf and guard overlap.
	var heading := route.foe_direction
	var side := heading.orthogonal()*7.0
	var from := at+heading*13.0+Vector2(0,6)
	var tip := at+heading*42.0+Vector2(0,6)
	var tone := Color("#ffc778") if clock % 12 < 7 else Color("#bd7655")
	for sign in [-1,1]:
		var edge := side*float(sign)
		draw_line((from+edge).round(),(tip+edge).round(),Color("#4b2527"),3,false)
		draw_line((from+edge).round(),(tip+edge).round(),tone,1,false)
		draw_line((tip+edge).round(),(tip+heading*3.0).round(),tone,1,false)


func draw_ratchet(at: Vector2, notch: int, locked: bool) -> void:
	draw_texture(GRATE,at-Vector2(16,12),Color("#ae8e75"))
	draw_line(at,at+Vector2(float(notch-1)*6.0,-11),Color("#cbb588"),3,false)
	for i in range(3):
		var tone := Color("#d1cf98") if locked else Color("#dbaa68")
		draw_rect(Rect2(at+Vector2(-7+6*i,9),Vector2(3,3)),tone if i <= notch else Color("#5c4c45"))

func draw_signal_latch(at: Vector2, lit: bool) -> void:
	draw_texture(GRATE,at-Vector2(16,16),Color("#8c9e9b"))
	draw_rect(Rect2(at-Vector2(8,6),Vector2(16,8)),Color("#263637"))
	draw_line(at-Vector2(0,4),at+Vector2(-4,-13) if lit else at+Vector2(6,-12),Color("#a2aa98"),3)
	if lit:
		draw_circle(at-Vector2(0,11),9,Color(0.21,0.70,0.62,0.19))
		draw_rect(Rect2(at-Vector2(3,15),Vector2(6,4)),Color("#a9ebbf"))

func draw_forge() -> void:
	draw_rect(Rect2(0,0,640,360),Color("#141218"))
	for y in range(11):
		for x in range(20):
			if y < 3 or x < 2 or x > 17:
				draw_texture(WALL,Vector2(x*32,y*32),Color("#54433e"))
	for x in [66,574]:
		torch_at(Vector2(x,72))
	for i in range(9):
		var life := (clock+i*17)%72
		var spark := Vector2(309 + (i*19)%41-20+life/8,102-life)
		draw_rect(Rect2(spark,Vector2(2,2)),Color(0.95,0.44,0.20,float(72-life)/90))
	if expedition.ledger.data.keeper_workbench:
		draw_texture_rect(Pack.ARMOUR,Rect2(241,71,17,15),false,Color("#a5c5bc"))
		draw_string(font,Vector2(261,83),"KEEPER’S REPAIR BENCH",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#b8cabd"))
	if expedition.ledger.data.common_oven:
		draw_oven(Vector2(118,78))
	if expedition.ledger.data.bell_restored:
		draw_foundry_bell(Vector2(602,77),true)
		draw_texture(OPEN_COFFER if expedition.ledger.data.bell_dressing_used else COFFER,Vector2(552,59),Color("#d2bca0"))
	draw_rect(Rect2(27,89,586,209),Color(0.12,0.11,0.13,0.97))
	draw_rect(Rect2(27,89,586,209),Color("#846759"),false,1)
	draw_rect(Rect2(32,94,576,199),Color("#463631"),false,1)
	draw_string(font,Vector2(36,41),"IRONHOLD  /  THE FIRST FORGE",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#f4d9a6"))
	if expedition.ledger.training_points() > 0 and expedition.ledger.data.discipline_mask != Pack.Discipline.ALL:
		draw_string(font,Vector2(434,40),"TRAINING   I / R3, THEN J / X",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#deb780"))
	if expedition.ledger.data.triage_rescued:
		draw_string(font,Vector2(36,310),"CLINIC  I / R3, THEN C / L3",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#bacbb3"))
	draw_string(font,Vector2(409,83),"NOTICE BOARD  I / R3, THEN K / Y",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#d6b284"))
	draw_string(font,Vector2(36,66),"The smith: Brace for the blow, or roll clear?" if fitting_tab else ("The smith: Good iron. You want a wider swing, or a quicker axe?" if expedition.ledger.data.hero == Kit.BORIN else "The smith: Tell me how you fight. Then we can talk about the hammer."),HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#ddbd96"))
	var hero: String = expedition.ledger.data.hero
	if fitting_tab:
		draw_string(font,Vector2(47,116),"BLACKSTEEL STOCK  %s   /   ONE FITTING SLOT" % expedition.ledger.blacksteel_stock(),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#deb780"))
		draw_fitting_card(0,Vector2(48,133))
		draw_fitting_card(1,Vector2(327,133))
	else:
		draw_string(font,Vector2(47,116),"ROYAL FORGE IRON  %s" % expedition.ledger.iron(),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#deb780"))
		if expedition.ledger.data.tempered_blank:
			draw_string(font,Vector2(374,116),"TEMPER: "+Temper.label(expedition.ledger.data.weapon_temper),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#deb780"))
		draw_weapon_card(0,Vector2(48,133),Ledger.STOCKS[hero],hero)
		draw_weapon_card(1,Vector2(327,133),Ledger.SIDES[hero],hero)
	var line := expedition.note
	if line.is_empty():
		line = "One piece makes either fitting. Refits are free." if fitting_tab else "The workbench keeps your equipped weapon at each checkpoint."
	if fitting_tab and not expedition.ledger.data.blacksteel and not expedition.dirty:
		line = "Recover blacksteel from the Hollow Mines Pumpworks to begin."
	draw_string(font,Vector2(47,280),line,HORIZONTAL_ALIGNMENT_LEFT,547,14,Color("#ddbd96"))
	var controls := "K / Y: %s" % ("weapons" if fitting_tab else "blacksteel")
	controls += "     A / D: select     E / B: forge / fit / equip"
	draw_string(font,Vector2(36,322),controls,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#ccaf90"))
	if expedition.ledger.data.bell_restored and not expedition.ledger.data.bell_dressing_used:
		draw_string(font,Vector2(442,321),"DRESSING  C / L3 IN FIELD",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#dcb982"))
	var footer := "Q / START: drill     R / RB: Signal Gallery     H / VIEW: Homecoming" if expedition.ledger.data.hollow_king else "Q / START: sparring drill     R / RB: Signal Gallery"
	if expedition.ledger.data.survey_lift and not expedition.ledger.data.hollow_king:
		footer = "Q / START: drill   ·   R / RB: Gallery   ·   T / D-pad Right: Mine lift"
	elif expedition.ledger.data.survey_lift:
		draw_string(font,Vector2(431,300),"T / D-pad Right: Mine lift",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#d6b284"))
	draw_string(font,Vector2(36,342),footer,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#ccaf90"))

func draw_fitting_card(index: int, at: Vector2) -> void:
	var id: String = Fittings.IDS[index]
	var saved: String = expedition.ledger.data.fitting
	var selected := fitting_selected == index
	draw_rect(Rect2(at,Vector2(263,119)),Color("#423038") if selected else Color("#2a242e"))
	draw_rect(Rect2(at,Vector2(263,119)),Color("#e2ad71") if selected else Color("#665254"),false,1)
	draw_texture(SHIELD_ICON,at+Vector2(222,11),Color("#d0b28b") if index == 0 else Color("#98bbb6"))
	draw_string(font,at+Vector2(12,25),Fittings.label(id),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#f4d9a6"))
	var perk := "Perfect block restores 12 stamina" if index == 0 else "Dodge: 18 stamina (was 24)"
	draw_string(font,at+Vector2(12,53),perk,HORIZONTAL_ALIGNMENT_LEFT,239,14,Color("#ddbd96"))
	var choice := "FITTED" if id == saved else ("REFIT FREE" if saved != Fittings.NONE else ("FIT: 1 BLACKSTEEL" if expedition.ledger.data.blacksteel else "SALVAGE NEEDED"))
	draw_string(font,at+Vector2(12,99),choice,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#edbf81") if id == saved else Color("#b99c90"))

func draw_weapon_card(index: int, at: Vector2, profile: Ledger.Profile, hero: String) -> void:
	var active: bool = expedition.ledger.data.equipped == (Ledger.STARTER_IDS[hero] if index == 0 else Ledger.SIDE_IDS[hero])
	var available: bool = index == 0 or expedition.ledger.data.forged
	var edge := Color("#e2ad71") if forge_selected == index else Color("#665254")
	var bg := Color("#423038") if forge_selected == index else Color("#2a242e")
	draw_rect(Rect2(at,Vector2(263,119)),bg)
	draw_rect(Rect2(at,Vector2(263,119)),edge,false,1)
	draw_string(font,at+Vector2(12,25),profile.label,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#f4d9a6"))
	if hero == Kit.BORIN:
		draw_texture(AXE_ICON,at+Vector2(221,9),Color("#e7c288") if active else Color("#a68e7f"))
	var detail: String = {
		Kit.BORIN:["Wider arc and longer reach","Quicker light swing; shorter reach"],
		Kit.DURGAN:["Reach and raw impact","Recover faster; trade away reach"],
		Kit.THRAIN:["Quicker, stronger heavy impact","Wider, cheaper ward-building swing"]
	}[hero][index]
	draw_string(font,at+Vector2(12,47),detail,HORIZONTAL_ALIGNMENT_LEFT,239,13,Color("#ddbd96"))
	var light := "Light     %d dmg  ·  %d st  ·  %d px  ·  %df windup" % [profile.light.w,profile.stamina_cost.x,profile.reach_px.x,profile.light.x]
	var heavy := "Heavy   %d dmg  ·  %d st  ·  %d px  ·  %df windup" % [profile.heavy.w,profile.stamina_cost.y,profile.reach_px.y,profile.heavy.x]
	draw_string(font,at+Vector2(12,66),light,HORIZONTAL_ALIGNMENT_LEFT,239,11,Color("#ddbd96"))
	draw_string(font,at+Vector2(12,82),heavy,HORIZONTAL_ALIGNMENT_LEFT,239,11,Color("#ddbd96"))
	var choice := "EQUIPPED" if active else ("READY TO EQUIP" if available else "FORGE: 1 ROYAL FORGE IRON")
	draw_string(font,at+Vector2(12,105),choice,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#edbf81") if active else Color("#b99c90"))

func torch_at(p: Vector2) -> void:
	var flicker := int((clock/5+int(p.x))%5)
	draw_circle(p+Vector2(0,3),20+flicker,Color(0.65,0.24,0.02,0.07),true,-1,false)
	draw_circle(p+Vector2(0,2),12+flicker,Color(0.86,0.32,0.04,0.12),true,-1,false)
	draw_texture(TORCHES[int((clock/8+int(p.x))%2)],p-Vector2(16,16))

func draw_foe(p: Vector2) -> void:
	var shade := Color("#d5ad81") if route is Bell else (Color("#9bb9a8") if route is Survey else (Color("#c0e4dc") if expedition.in_gallery else Color.WHITE))
	if route.hit_flash > 0: shade = Color("#ffab81")
	elif route.block_flash > 0: shade = Color("#afc9d1")
	elif route.foe_state == Route.Sentry.STAGGER: shade = Color("#c1aaaa")
	if route is Freight:
		var tram := route as Freight
		var tone := Color("#d4a178") if tram.core else Color("#9caeaf")
		draw_texture_rect(HAULER,Rect2(p-Vector2(48,72),Vector2(96,96)),false,tone if shade == Color.WHITE else shade)
		if tram.core:
			draw_rect(Rect2(p-Vector2(20,71),Vector2(40,3)),Color("#21171a"))
			draw_rect(Rect2(p-Vector2(20,71),Vector2(roundi(40.0*route.foe_hp/Freight.CORE_HP),3)),Color("#e19962"))
		return
	if route is Shift:
		var press := route as Shift
		if shade == Color.WHITE:
			shade = Color("#e0a97a") if press.wave == 1 else Color("#b5a496")
		draw_texture_rect(HAULER,Rect2(p-Vector2(43,67),Vector2(86,86)),false,shade)
		draw_rect(Rect2(p-Vector2(23,66),Vector2(46,3)),Color("#25171a"))
		draw_rect(Rect2(p-Vector2(23,66),Vector2(roundi(46.0*route.foe_hp/Shift.HP[press.wave]),3)),Color("#d19463"))
		return
	if route is Throne:
		var king := route as Throne
		var tone := Color("#ddb0c5") if king.act == Throne.Act.LAST else Color("#aab0c5")
		draw_texture_rect(HOLLOW_KING_ART,Rect2(p-Vector2(64,102),Vector2(128,128)),false,tone if shade == Color.WHITE else shade)
		return
	if route is Aqueduct:
		draw_texture_rect(SENTINEL,Rect2(p-Vector2(26,38),Vector2(52,52)),false,Color("#a6c7ad") if shade == Color.WHITE else shade)
		draw_rect(Rect2(p-Vector2(16,35),Vector2(32,3)),Color("#25171a"))
		draw_rect(Rect2(p-Vector2(16,35),Vector2(roundi(32.0*route.foe_hp/Aqueduct.RIVETER_HP),3)),Color("#c68459"))
		return
	if route is Warden:
		var tone := Color("#c2d5ce") if shade == Color.WHITE else shade
		draw_texture_rect(WARDEN_ART,Rect2(p-Vector2(64,104),Vector2(128,128)),false,tone)
		return
	if route is Command:
		var tone := Color("#e1b0a3") if shade == Color.WHITE else shade
		draw_texture_rect(GENERAL_ART,Rect2(p-Vector2(64,104),Vector2(128,128)),false,tone)
		return
	if route is Slag:
		var tone := Color("#c1a18f") if shade == Color.WHITE else shade
		draw_texture_rect(HAULER,Rect2(p-Vector2(39,64),Vector2(78,78)),false,tone)
		draw_rect(Rect2(p-Vector2(19,63),Vector2(38,3)),Color("#292427"))
		draw_rect(Rect2(p-Vector2(19,63),Vector2(roundi(38.0*route.foe_hp/Slag.MAX_HP),3)),Color("#cf886e"))
		return
	if route is Furnace:
		draw_texture_rect(HAULER,Rect2(p-Vector2(28,46),Vector2(56,56)),false,Color("#d8a781") if shade == Color.WHITE else shade)
		if route.foe_state in [Route.Sentry.RECOVER,Route.Sentry.STAGGER]:
			draw_rect(Rect2(p-Vector2(6,13),Vector2(12,6)),Color("#d6b067"))
		return
	if route is Casting:
		var tone := Color("#cdb097") if shade == Color.WHITE else shade
		draw_texture_rect(COLOSSUS,Rect2(p-Vector2(64,110),Vector2(128,128)),false,tone)
		var active := route.foe_state in [Route.Sentry.RECOVER,Route.Sentry.STAGGER]
		var core := p+Vector2(0,-48)
		if active:
			draw_rect(Rect2(core-Vector2(5,5),Vector2(10,10)),Color("#743d30"))
			draw_rect(Rect2(core-Vector2(3,2),Vector2(6,4)),Color("#e19662"))
		return
	if route is Memorial:
		var tone := Color("#afc8cb") if shade == Color.WHITE else shade
		draw_texture_rect(DROWNED,Rect2(p-Vector2(64,106),Vector2(128,128)),false,tone)
		return
	if route is Hall:
		var knight_tone := Color("#ecd2c4") if shade == Color.WHITE else shade
		draw_texture_rect(KNIGHT,Rect2(p-Vector2(64,105),Vector2(128,128)),false,knight_tone)
		return
	if route is Den:
		var worm_tone := Color("#e9c5a8") if shade == Color.WHITE else shade
		draw_texture_rect(DEVOURER,Rect2(p-Vector2(64,89),Vector2(128,128)),false,worm_tone)
		return
	if route is Court:
		var boss_tone := Color("#b98d78") if shade == Color.WHITE else shade
		draw_texture_rect(SENTINEL,Rect2(p-Vector2(64,105),Vector2(128,128)),false,boss_tone)
		return
	draw_texture_rect(ARCHER if route is Bastion else (HAULER if route is Cable or route is Bell or route is Survey else SENTINEL),Rect2(p-Vector2(32,49),Vector2(64,64)),false,shade)
	var max_hp := Survey.MAX_HP if route is Survey else (Bell.MAX_HP if route is Bell else (Bastion.MAX_HP if route is Bastion else (Cable.MAX_HP if route is Cable else (Gallery.WATCH_HP if expedition.in_gallery else 65))))
	if route.foe_state == Route.Sentry.STAGGER or route.foe_hp < max_hp:
		draw_rect(Rect2(p-Vector2(16,48),Vector2(32,3)),Color("#25171a"))
		draw_rect(Rect2(p-Vector2(16,48),Vector2(roundi(32.0*route.foe_hp/float(max_hp)),3)),Color("#c16557"))

func draw_impact(enemy: Vector2) -> void:
	var flash: int = maxi(route.hit_flash,route.block_flash)
	if flash <= 0:
		return
	var blocked: bool = route.block_flash > 0 and route.hit_flash <= 0
	var tone := Color("#d2e9e9") if blocked else Color("#f5ab6b")
	var age := (11 if blocked else 7)-flash
	var toward: Vector2 = (route.player-enemy).normalized()
	var point: Vector2 = enemy+Vector2(0,-17)+toward*16
	var outward := toward.orthogonal()
	for s in [-1,0,1]:
		var ray: Vector2 = toward+outward*float(s)*0.7
		var spark: Vector2 = (point+ray*float(2+age*2)).round()
		draw_rect(Rect2(spark,Vector2(2,2)),tone)
		if age < 4:
			draw_line(spark,(spark+ray*3.0).round(),tone,1.0,false)

func draw_hero(p: Vector2) -> void:
	var fighter: Fighter = route.fighter
	var d := fighter.facing
	var at := p-Vector2(36,65)
	var dst := Rect2(at,Vector2(Motion.CELL,Motion.CELL))
	draw_rect(Rect2(p+Vector2(-16,-3),Vector2(32,3)),Color(0.10,0.08,0.11,0.45))
	draw_texture_rect_region(HeroArt.texture(fighter.kit.id),dst,Motion.frame(fighter,route.moving,route.walk_ticks))
	if fighter.phase == Fighter.Phase.ACTIVE:
		draw_swing(p,fighter)
	if fighter.phase == Fighter.Phase.GUARD and fighter.guard_age < Fighter.PARRY_TICKS:
		var edge := (p+d*17).round()
		var tangent := d.orthogonal()
		draw_line((edge+tangent*9).round(),(edge-tangent*9).round(),Color("#9db7ba"),1,false)

func draw_swing(p: Vector2, fighter: Fighter) -> void:
	var bounds := Motion.arc_endpoints(fighter)
	var reach := float(fighter.profile.reach_px[fighter.power])
	var wind := float(fighter.tick)/float(fighter.current.y)
	var head := lerpf(bounds.x,bounds.y,clampf(wind+0.45,0.0,1.0))
	draw_arc(p,reach-4,bounds.x,head,16,Color("#ac6751"),2,false)
	draw_arc(p,reach,bounds.x,head,16,Color("#edb77c"),2 if fighter.power == 0 else 4,false)
	draw_arc(p,reach+2,maxf(bounds.x,head-0.45),head,8,Color("#f9e1af"),1,false)

func draw_field_marker(at: Vector2) -> void:
	# Shape and light both identify the target; keep it off Borin's feet and the object.
	var y := clampf(at.y-29-floorf((clock%60)/20.0),29,292)
	var center := Vector2(at.x,y)
	draw_colored_polygon(PackedVector2Array([center+Vector2(-6,-3),center+Vector2(6,-3),center+Vector2(0,6)]),Color("#302029"))
	draw_colored_polygon(PackedVector2Array([center+Vector2(-4,-2),center+Vector2(4,-2),center+Vector2(0,4)]),Color("#f6c87a"))

func hud() -> void:
	# 320px playfield + 40px HUD, with a restrained objective header above the wall.
	draw_rect(Rect2(0,0,640,26),Color("#17181e"))
	draw_rect(Rect2(0,25,640,1),Color("#665350"))
	var room_title := "OATH HALL" if route is Hall else ("GRANARY" if route is Granary else ("BASTION" if route is Bastion else ("DEVOURER DEN" if route is Den else ("LOWER CANAL" if route is Canal else ("CABLE GALLERY" if route is Cable else ("PUMPWORKS" if route is Mine else ("GATE COURT" if route is Court else ("LIFT LANDING" if expedition.in_landing else ("SIGNAL GALLERY" if expedition.in_gallery else "COURIER BARRACKS")))))))))
	if route is Quarry:
		room_title = "QUARRY REFUGE"
	elif route is Loft:
		room_title = "WATCH LOFT"
	elif route is Cistern:
		room_title = "RAIN CISTERN"
	elif route is Survey:
		room_title = "COUNTERLOAD JUNCTION"
	elif route is Bell:
		room_title = "BELLFOUNDRY"
	elif route is Brake:
		room_title = "BRAKEHOUSE"
	elif route is Sluice:
		room_title = "SLUICE LANDING"
	elif route is Boulevard:
		room_title = "FLOODED BOULEVARD"
	elif route is Bellway:
		room_title = "BELLWAY"
	elif route is Spillway:
		room_title = "SPILLWAY REFUGE"
	elif route is Memorial:
		room_title = "EMPTY MEMORIAL"
	elif route is Pouring:
		room_title = "POURING WALK"
	elif route is Furnace:
		room_title = "FURNACE FLOOR"
	elif route is Quench:
		room_title = "QUENCH ANNEX"
	elif route is Patterns:
		room_title = "PATTERNWORKS"
	elif route is Slag:
		room_title = "SLAG YARD"
	elif route is Casting:
		room_title = "CASTING CHAMBER"
	elif route is Terrace:
		room_title = "SIEGE TERRACE"
	elif route is Triage:
		room_title = "TRIAGE POST"
	elif route is Wings:
		room_title = "SALVAGE WINGS"
	elif route is Command:
		room_title = "COMMAND HALL"
	elif route is Aqueduct:
		room_title = "RETURN AQUEDUCT"
	elif route is NamesArchive:
		room_title = "NAMES ARCHIVE"
	elif route is Works:
		room_title = "FIRST WORKS"
	elif route is Workshop:
		room_title = "ECHO WORKSHOP"
	elif route is Warden:
		room_title = "WARDEN SANCTUM"
	elif route is Vault:
		room_title = "BINDING VAULT"
	elif route is Throne:
		room_title = "HOLLOW KING"
	elif route is Freight:
		room_title = "COUNTERWEIGHT"
	elif route is Shift:
		room_title = "SECOND SHIFT"
	elif route is Home:
		room_title = "FIRST BELL"
	draw_string(font,Vector2(14,19),("IRONHOLD  /  " if route is Home or route is Shift or route is Freight else "THRONE BENEATH  /  " if route is Vault or route is Throne else "FORGOTTEN KINGDOM  /  " if route is Works or route is Workshop or route is Warden or route is NamesArchive or route is Aqueduct else "CITADEL OF ASH  /  " if route is Terrace or route is Wings or route is Command or route is Triage else "EMBERFORGE  /  " if route is Furnace or route is Pouring or route is Patterns or route is Casting or route is Quench or route is Slag else "SUNKEN HALLS  /  " if route is Sluice or route is Boulevard or route is Memorial or route is Spillway or route is Bellway else "CASTLE BLACKSTONE  /  " if route is Bastion or route is Cistern or route is Granary or route is Hall or route is Loft or route is Quarry else ("HOLLOW MINES  /  " if route is Mine or route is Cable or route is Canal or route is Den or route is Survey else "FALLEN GATE  /  "))+room_title,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#e4c8a3"))
	if route is Shift and (route as Shift).active:
		var shift := route as Shift
		draw_string(font,Vector2(439,18),"ROUND %d/2   %s" % [shift.wave+1,Shift.Records.label(shift.trial_ticks)],HORIZONTAL_ALIGNMENT_RIGHT,185,13,Color("#e8c295"))
	if route is Throne and route.foe_state != Route.Sentry.DEAD:
		var king := route as Throne
		var label := "I : SHELL" if king.act == Throne.Act.SHELL else ("II : BINDING" if king.act == Throne.Act.BINDING else "III : LAST VOICE")
		draw_string(font,Vector2(318,13),label,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#d6abae"))
		draw_rect(Rect2(318,16,95,4),Color("#432d36"))
		if king.act == Throne.Act.BINDING:
			if not king.north_cut: draw_rect(Rect2(319,17,44,2),Color("#cf9c8e"))
			if not king.south_cut: draw_rect(Rect2(367,17,44,2),Color("#cf9c8e"))
		else:
			var mx := Throne.SHELL_HP if king.act == Throne.Act.SHELL else Throne.LAST_HP
			draw_rect(Rect2(319,17,roundi(93.0*king.foe_hp/mx),2),Color("#c87e84"))
	if route is Warden and route.foe_hp > 0:
		draw_string(font,Vector2(378,13),"WARDEN",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#b4d2c6"))
		draw_rect(Rect2(378,16,53,4),Color("#263437"))
		draw_rect(Rect2(379,17,roundi(51.0*route.foe_hp/Warden.MAX_HP),2),Color("#7eb2a0"))
	if (route is Court or route is Den or route is Hall or route is Memorial or route is Casting or route is Command) and route.foe_hp > 0:
		draw_string(font,Vector2(308,13),"ASH GENERAL" if route is Command else "IRON COLOSSUS" if route is Casting else ("DROWNED KING" if route is Memorial else ("HOLLOW KNIGHT" if route is Hall else ("THE DEVOURER" if route is Den else "THE GATEKEEPER"))),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#d9a686"))
		draw_rect(Rect2(308,16,101,4),Color("#372826"))
		draw_rect(Rect2(309,17,roundi(99.0*route.foe_hp/(Command.MAX_HP if route is Command else Casting.MAX_HP if route is Casting else (Memorial.MAX_HP if route is Memorial else (Hall.MAX_HP if route is Hall else (Den.MAX_HP if route is Den else Court.MAX_HP))))),2),Color("#cc765d"))
	if route is Furnace:
		var furnace := route as Furnace
		var tone := Color("#d4b07c") if furnace.temperable() else Color("#cd795c")
		draw_string(font,Vector2(287,13),"HEAT %d" % roundi(furnace.heat),HORIZONTAL_ALIGNMENT_LEFT,-1,11,tone)
		draw_rect(Rect2(287,17,84,3),Color("#4c3c32"))
		draw_rect(Rect2(331,16,16,5),Color("#5e6352"))
		draw_rect(Rect2(287,17,roundi(furnace.heat*0.84),2),tone)
	if route is Quench and (route as Quench).heat_ticks > 0:
		var remaining := (route as Quench).heat_ticks
		var tone := Color("#f3bd7d") if remaining > 60 else Color("#e3816b")
		draw_string(font,Vector2(287,13),"JIG HEAT",HORIZONTAL_ALIGNMENT_LEFT,-1,10,tone)
		draw_rect(Rect2(287,16,91,3),Color("#504039"))
		draw_rect(Rect2(287,16,ceili(91.0*remaining/Quench.HEAT_TICKS),3),tone)
	if route is Patterns:
		var patterns := route as Patterns
		draw_texture(AXE_ICON,Vector2(290,3),Color("#d5b38f"))
		draw_string(font,Vector2(315,18),Temper.label(patterns.mode),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#e4c8a3"))
	if route is Workshop and (route as Workshop).echo_ticks > 0:
		var shop := route as Workshop
		draw_string(font,Vector2(370,13),"ECHO",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#c0ddd2"))
		draw_rect(Rect2(370,17,66,3),Color("#354743"))
		draw_rect(Rect2(370,17,ceili(66.0*shop.echo_ticks/shop.duration()),3),Color("#a7c9bd"))
	var advice: String = route.hint()
	draw_string(font,Vector2(624-font.get_string_size(advice,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x,18),advice,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#d0ae7c"))
	draw_rect(Rect2(0,320,640,40),Color("#17181e"))
	draw_rect(Rect2(0,320,640,1),Color("#665350"))
	draw_rect(Rect2(14,331,102,5),Color("#40282f"))
	draw_rect(Rect2(15,332,route.fighter.hp,3),Color("#c06152"))
	draw_rect(Rect2(14,342,102,5),Color("#344038"))
	draw_rect(Rect2(15,343,route.fighter.stamina,3),Color("#a0aa6b"))
	if Pack.Clinic.ready(expedition.ledger.data):
		var supply := "WRAP C / L3" if expedition.ledger.data.clinic_kit == Pack.Clinic.WRAP else "SALTS C / L3"
		draw_string(font,Vector2(14,328),supply,HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#c9e4b6"))
	if route.fighter.evade_feedback_ticks > 0:
		draw_string(font,Vector2(120-font.get_string_size("SLIP",HORIZONTAL_ALIGNMENT_LEFT,-1,9).x,328),"SLIP",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#c9e4b6"))
	var kit: Kit = route.fighter.kit
	var skilled := (route.fighter.discipline_mask & Pack.Discipline.SIGNATURE) != 0
	var charge := "FURY %d/3" % kit.fury if kit.id == Kit.DURGAN else ("WARD READY" if kit.ward else "WARD EMPTY")
	if skilled and kit.id == Kit.DURGAN and kit.fury == Kit.FULL_FURY:
		charge = "FURY READY / +12"
	elif skilled and kit.id == Kit.THRAIN and kit.ward:
		charge = "DEEP WARD READY"
	elif kit.id == Kit.BORIN:
		charge = "REPRISAL / HEAVY"
	if kit.id != Kit.BORIN or route.fighter.reprisal_ticks > 0:
		draw_string(font,Vector2(14,358),charge,HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#e4c8a3"))
	var stage := Guide.beat(route,expedition.drill)
	if stage == Guide.Beat.HIDDEN or expedition.dirty:
		draw_string(font,Vector2(130,343),expedition.note if not expedition.note.is_empty() else route.status,HORIZONTAL_ALIGNMENT_LEFT,497,13,Color("#e4c8a3"))
	else:
		draw_string(font,Vector2(131,335),Guide.objective(stage),HORIZONTAL_ALIGNMENT_LEFT,491,13,Color("#f5d5a4"))
		var tip := Guide.advice(route,stage)
		if route.block_flash > 0 and route.status.begins_with("Shield catches"):
			tip = "Shield deflected your hit. Use Heavy (K / Y) or swing from the side."
		draw_string(font,Vector2(131,352),tip,HORIZONTAL_ALIGNMENT_LEFT,491,12,Color("#cbbaad"))
	if route.returned or route.fighter.hp <= 0:
		draw_rect(Rect2(145,126,350,97),Color(0.10,0.10,0.14,0.96))
		draw_rect(Rect2(145,126,350,97),Color("#977e60"),false,1)
		draw_string(font,Vector2(163,164),"Courier’s cache recovered" if route.returned else (Kit.NAMES[route.fighter.kit.id].get_slice(" ",0)+" fell"),HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("#e4c8a3"))
		draw_string(font,Vector2(165,197),"Q / START to return to the granary" if route is Loft else "Q / START to return to the courtyard" if route is Shift or route is Freight else "Q / START to return to the wings" if route is Triage else "Q / START to return to Casting" if route is Slag else "Q / START to return to the boulevard" if route is Spillway else "Q / START to return to Pumpworks" if route is Survey else "Q / START to return to Signal Gallery" if route is Bell else "Q / START to return to the lift" if route is Brake else "Q / START to return to the vault" if route is Throne else "Q / START to return to the workshop" if route is Warden else "Q / START to return to the wings" if route is Command else "Q / START to return to Emberforge" if route is Terrace else ("Q / START to return to Patternworks" if route is Casting else ("Q / START to return to the memorial" if route is Furnace else ("Q / START to return to the boulevard" if route is Memorial else ("Q / START to return to the granary" if route is Hall else ("Q / START to return to the road" if route is Bastion else ("Q / START to return to the canal" if route is Den else ("Q / START to return to Pumpworks" if route is Cable else ("Q / START to return to Gate Court" if route is Mine else ("Q / START to return to the lift" if route is Court else ("Q / START to return to Ironhold" if expedition.in_gallery else "Q / START to retry or return to the forge")))))))))),HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#c9b394"))


func draw_survey_warning(survey: Survey) -> void:
	var tone := Color("#ef9b70") if survey.mode == Survey.DIRECT else Color("#cdb580")
	var advance := 4 if survey.rushing else 0
	for i in range(1,12):
		var at := survey.enemy+survey.foe_direction*(i*12+advance)
		if not survey.walkable(at):
			break
		var edge := survey.foe_direction.orthogonal()*10
		draw_line((at-edge).round(),(at+edge).round(),Color(tone,0.85),2,false)

func draw_foundry_bell(at: Vector2, clapper: bool) -> void:
	draw_rect(Rect2(at+Vector2(-19,-24),Vector2(38,4)),Color("#624a39"))
	draw_rect(Rect2(at+Vector2(-6,-22),Vector2(12,6)),Color("#91744a"))
	draw_rect(Rect2(at+Vector2(-11,-17),Vector2(22,10)),Color("#b38a55"))
	draw_rect(Rect2(at+Vector2(-15,-7),Vector2(30,6)),Color("#745338"))
	draw_rect(Rect2(at+Vector2(-13,-7),Vector2(25,2)),Color("#e2b577"))
	if clapper:
		draw_rect(Rect2(at+Vector2(-2,-2),Vector2(4,7)),Color("#c98547"))

func draw_bell_telegraph(bell: Bell) -> void:
	var angle := acos(bell.attack_arc())
	var look := bell.foe_direction.angle()
	var toward := bell.enemy
	var tone := Color("#ef8a61") if bell.answering else Color("#ceb37c")
	for ray in range(13):
		var d := Vector2.from_angle(look+lerpf(-angle,angle,float(ray)/12.0))
		var tip := toward+d*bell.attack_reach()
		if bell.clear_line(toward,tip):
			draw_line((toward+d*27).round(),tip.round(),Color(tone,0.6),2,false)

func draw_brakehouse(brake: Brake) -> void:
	var lane := Brake.LANE
	var warning := not brake.isolated and brake.tick >= Brake.WARN and brake.tick < Brake.PULSE
	var pulse := not brake.isolated and brake.tick >= Brake.PULSE and brake.tick < Brake.PULSE+5
	draw_rect(lane,Color(0.76,0.30,0.09,0.31) if warning else Color(0.17,0.16,0.17,0.56))
	draw_rect(lane,Color("#b97145") if warning else Color("#574f4a"),false,1)
	for y in range(110,int(lane.end.y),16):
		draw_line(Vector2(297,y),Vector2(373,y),Color("#94704f") if warning else Color("#3b3535"),2,false)
		if pulse:
			draw_line(Vector2(298,y),Vector2(373,y+3),Color("#b9855c"),3,false)
	for x in [303,368]:
		draw_rect(Rect2(x,99,4,lane.size.y+4),Color("#68594a"))
		draw_texture(GRATE,Vector2(x-14,92),Color("#a49880"))
	draw_ratchet(Brake.WHEEL,1 if brake.isolated else 0,brake.isolated)
	draw_texture(OPEN_COFFER if brake.claimed else COFFER,Brake.ORDER-Vector2(16,19),Color("#d2b08a"))
	if not brake.claimed:
		draw_texture(Pack.CUBE,Brake.ORDER-Vector2(10,18),Color("#deb676"))

func draw_command_tile(command: Command, t: String, p: Vector2, x: int, y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x+y*2)%4 == 0 else WALL,p,Color("#938386"))
		return
	draw_texture(FLOOR if (x*3+y)%5 < 2 else FLOOR_PLAIN,p,Color("#a89994") if x > 5 else Color("#948d88"))
	match t:
		"G":
			draw_texture(GRATE,p,Color("#99827f"))
		"K":
			draw_texture(BANNER,p,Color("#d4907b"))
		"B":
			var stock := command.load_id == "supplies" and not command.medicine_used
			draw_texture(COFFER if stock else OPEN_COFFER,p,Color("#ae9b87"))
			if stock:
				draw_texture(BLANK_ICON,(p+Vector2(16,8)-BLANK_ICON.get_size()/2).floor())
		"E":
			draw_texture(STEP_EXIT,p,Color("#ab9d86"))
		"D":
			draw_texture(STEP_EXIT if command.shortcut_open else RAIL,p,Color("#cba688"))

func draw_command_warning(command: Command) -> void:
	if command.burst_ticks > 0:
		draw_command_rank(command.burst_rank,Color("#df8271"),false,true)
	if command.foe_state != Route.Sentry.WINDUP:
		return
	match command.move:
		Command.Move.CLEAVE:
			var p := command.enemy.round()
			var a := command.foe_direction.angle()
			var turn := acos(Command.CLEAVE_ARC)
			var r := Command.CLEAVE_REACH
			draw_arc(p,r,a-turn,a+turn,16,Color("#e9a27d"),2,false)
			draw_line(p,(p+Vector2.from_angle(a-turn)*r).round(),Color("#ac715d"),1)
			draw_line(p,(p+Vector2.from_angle(a+turn)*r).round(),Color("#ac715d"),1)
		Command.Move.ORDER:
			draw_command_rank(command.first_rank,Color("#e8a881"),false,false)
			if command.echo_visible():
				draw_command_rank(command.echo_rank,Color("#eac7aa"),true,false)
		Command.Move.ECHO:
			draw_command_rank(command.echo_rank,Color("#e8a881"),false,false)

func draw_command_rank(rank: int, tone: Color, dashed: bool, pulse: bool) -> void:
	for col in range(int(Command.PULSE_X)/32,19):
		if Command.MAP[rank][col] == "#":
			continue
		var p := Vector2(col*32,rank*32)
		if not dashed:
			draw_rect(Rect2(p,Vector2(32,32)),Color(tone,0.32 if pulse else 0.18))
		for offset in ([0,16] if dashed else [0]):
			var extent := 6 if dashed else 32
			for edge in [1,30]:
				draw_rect(Rect2(p+Vector2(offset,edge),Vector2(extent,1)),tone)


func draw_names_tile(room: NamesArchive,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x*3+y)%4 == 0 else WALL,p,Color("#86918a"))
		return
	draw_texture(FLOOR if (x+y*3)%6 < 2 else FLOOR_PLAIN,p,Color("#928f80"))
	match t:
		"D":
			draw_texture(GRATE if room.shortcut_open else RAIL,p,Color("#b7c9ae") if room.shortcut_open else Color("#907e66"))
			if room.shortcut_open:
				draw_rect(Rect2(p+Vector2(3,7),Vector2(26,2)),Color("#a8beab"))
				draw_rect(Rect2(p+Vector2(3,24),Vector2(26,2)),Color("#8f9b86"))
		"E":
			draw_texture(STEP_EXIT,p,Color("#b0b99c"))
		"X":
			draw_texture(STEP_EXIT if room.claimed else RAIL,p,Color("#bac5a3"))
		"C":
			draw_texture(OPEN_COFFER if room.claimed else COFFER,p,Color("#cdb699"))
			draw_texture(SCROLL_ICON,p+Vector2(5,3),Color("#dfc9ac"))
		"R":
			draw_texture(GRATE,p,Color("#a4cbae") if room.receiver_reached else Color("#948473"))

func draw_aqueduct_tile(room: Aqueduct,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x*3+y)%4 == 0 else WALL,p,Color("#7e948d"))
		return
	draw_texture(FLOOR if (x+y*3)%6 < 2 else FLOOR_PLAIN,p,Color("#879880"))
	match t:
		"E","X":
			draw_texture(STEP_EXIT,p,Color("#bac5a3"))
		"P":
			draw_texture(GRATE,p,Color("#738875"))
			draw_texture(ASH_EYE,p+Vector2(0,-3),Color("#817c6d") if room.riveter_cleared else Color("#d2ac72"))
		"G":
			draw_texture(COFFER,p,Color("#b7cdaa") if room.discharged else Color("#a38f66"))
		"C":
			draw_texture(OPEN_COFFER if room.mantle_taken else COFFER,p,Color("#b9c7a6") if room.discharged else Color("#806e56"))
		"~":
			draw_texture(GRATE,p,Color("#edbd88") if room.warning() else Color("#a7c9ae"))
			if room.live():
				draw_rect(Rect2(p+Vector2(0,4),Vector2(32,24)),Color("#dfbc7799"))
				for lane in range(3):
					var z := fposmod(float(room.ticks*3+x*7+lane*11),32.0)
					draw_line(p+Vector2(z,6),p+Vector2(minf(32,z+8),26),Color("#fff2bb"),1.0)
			elif room.warning():
				draw_rect(Rect2(p+Vector2(0,5),Vector2(32,2)),Color("#eac382"))
				draw_rect(Rect2(p+Vector2(0,25),Vector2(32,2)),Color("#eac382"))

func draw_names_trace(room: NamesArchive) -> void:
	var tone := Color("#bde1b7")
	for i in range(room.trace.size()-1):
		var from := NamesArchive.center(room.trace[i])
		var to := NamesArchive.center(room.trace[i+1])
		draw_line(from,to,Color("#54695a"),5,false)
		draw_line(from,to,tone,2,false)
	var source := NamesArchive.center(NamesArchive.SOURCE)
	draw_rect(Rect2(source-Vector2(8,8),Vector2(16,16)),Color("#506855"))
	draw_rect(Rect2(source-Vector2(5,3),Vector2(11,6)),tone)
	for i in NamesArchive.MIRRORS.size():
		var p := NamesArchive.center(NamesArchive.MIRRORS[i])
		var tilt := Vector2(7,-7) if room.surface[i] else Vector2(7,7)
		draw_rect(Rect2(p-Vector2(8,8),Vector2(16,16)),Color("#3e4844"))
		draw_line(p-tilt,p+tilt,Color("#dbe2c3"),2,false)
		draw_rect(Rect2(p-Vector2(1,1),Vector2(3,3)),Color("#b5aa83"))
	var receiver := NamesArchive.center(NamesArchive.RECEIVER)
	draw_rect(Rect2(receiver-Vector2(6,6),Vector2(12,12)),tone if room.receiver_reached else Color("#a98e73"),false,2)
	draw_rect(Rect2(receiver-Vector2(4,9),Vector2(8,3)),tone if room.receiver_reached else Color("#a98e73"))
	draw_string(font,receiver+Vector2(-20,22),"LENS",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#c9c1a1"))

func draw_works_tile(works: Works, t: String, p: Vector2, x: int, y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x*3+y)%5 == 0 else WALL,p,Color("#7d9594"))
		return
	draw_texture(FLOOR if (x+y*2)%5 < 2 else FLOOR_PLAIN,p,Color("#a3ada0"))
	match t:
		"E":
			draw_texture(STEP_EXIT,p,Color("#aab395"))
		"D":
			draw_texture(GRATE if works.shortcut_open else RAIL,p,Color("#aac5a8") if works.shortcut_open else Color("#708d91"))
		"X":
			draw_texture(STEP_EXIT if works.shortcut_open else RAIL,p,Color("#9a9990"))
		"W":
			draw_texture(GRATE,p,Color("#a7a386"))
			draw_texture(SCROLL_ICON,(p+Vector2(16,12)-SCROLL_ICON.get_size()/2).floor(),Color("#acbcaa") if works.witness_read else Color("#e2ca97"))

func draw_works_relays(works: Works) -> void:
	for sink: Vector2 in [Works.BURIED_NORTH,Works.BURIED_SOUTH,Works.SERVICE,Works.RECEIVER]:
		draw_texture(GRATE,sink-Vector2(16,16),Color("#91ada4"))
	for at_north: bool in [true,false]:
		var source := Works.NORTH if at_north else Works.SOUTH
		var dial := works.north if at_north else works.south
		var sink := works.terminal(at_north)
		var elbow := Vector2(sink.x,source.y)
		var points := PackedVector2Array([source,elbow,sink])
		var line_tone := Color("#b0d4ab") if dial == Works.Dial.SHARE else Color("#9f745c")
		if dial == Works.Dial.SHARE:
			# The seam receiver sits below masonry; feed it from the floor corridor.
			points = PackedVector2Array([source,Vector2(273,source.y),Vector2(273,sink.y),sink])
		elif dial == Works.Dial.OPEN_CIRCUIT:
			line_tone = Color("#9b9c70")
		draw_polyline(points,Color("#253a3a"),5,false)
		draw_polyline(points,line_tone,1,false)
		draw_signal_latch(source,dial == Works.Dial.SHARE)
		var label := "SEAM" if dial == Works.Dial.SHARE else ("PIT" if dial == Works.Dial.OPEN_CIRCUIT else "BURIED")
		draw_string(font,source+Vector2(-13,22),label,HORIZONTAL_ALIGNMENT_LEFT,-1,10,line_tone)
	if works.shortcut_open:
		draw_line(Works.RECEIVER,Works.BRIDGE+Vector2(14,0),Color("#b0d4ab"),2,false)


func draw_workshop_tile(shop: Workshop, t: String, p: Vector2, x: int, y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x*3+y)%4 == 0 else WALL,p,Color("#7c9298"))
		return
	draw_texture(FLOOR if (x+y*2)%5 < 2 else FLOOR_PLAIN,p,Color("#9ca79c"))
	match t:
		"E":
			draw_texture(STEP_EXIT,p,Color("#9bbba6"))
		"A", "B":
			var paired := shop.shortcut_open or shop.paired_ticks > 0
			var lit := paired or (t == "A" and shop.echo_ticks > 0)
			var tone := Color("#acc4a7") if lit else Color("#7e908d")
			draw_texture(GRATE,p,tone)
			draw_rect(Rect2(p+Vector2(3,3),Vector2(26,26)),tone,false,1)
			draw_string(font,p+Vector2(3,29),"REC" if t == "A" else "HOLD",HORIZONTAL_ALIGNMENT_LEFT,-1,10,tone)
			if t == "B" and shop.paired_ticks > 0:
				draw_rect(Rect2(p+Vector2(3,4),Vector2(roundi(26.0*shop.paired_ticks/Workshop.HOLD_TICKS),2)),Color("#dae1b9"))
		"T":
			draw_signal_latch(p+Vector2(16,16),shop.tuned)
			if shop.has_rubbing:
				draw_texture(SCROLL_ICON,(p+Vector2(23,6)-SCROLL_ICON.get_size()/2).floor())
		"D":
			draw_texture(STEP_EXIT if shop.shortcut_open else RAIL,p,Color("#a1b4a4"))
		"X":
			draw_texture(STEP_EXIT if shop.shortcut_open else RAIL,p,Color("#96958a"))

func draw_workshop_echo(shop: Workshop) -> void:
	var at := Workshop.COPY_PAD-Vector2(36,65)
	var cell := Vector2(Motion.CELL,Motion.CELL)
	var alpha := clampf(float(shop.echo_ticks)/36.0,0.16,0.76)
	draw_texture_rect_region(BORIN,Rect2(at,cell),Rect2(Motion.column(shop.echo_facing)*Motion.CELL,0,Motion.CELL,Motion.CELL),Color(0.60,0.95,0.88,alpha))


func draw_warden_tile(warden: Warden, t: String, p: Vector2, x: int, y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x+y*2)%5 == 0 else WALL,p,Color("#819a9a"))
		return
	draw_texture(FLOOR if (x*2+y)%5 < 2 else FLOOR_PLAIN,p,Color("#9faaa7"))
	match t:
		"E":
			draw_texture(STEP_EXIT,p,Color("#abc1af"))
		"A":
			draw_texture(GRATE,p,Color("#b0d2be") if warden.echo_ready else Color("#809688"))
			draw_signal_latch(p+Vector2(16,16),warden.echo_ready)
		"G", "K":
			draw_texture(GRATE,p,Color("#adb6a0"))
		"D":
			draw_texture(STEP_EXIT if warden.shortcut_open else RAIL,p,Color("#a6bdac"))

func draw_warden_warning(warden: Warden) -> void:
	if warden.foe_state != Route.Sentry.WINDUP:
		return
	if warden.move == Warden.Move.HAMMER:
		var origin := warden.enemy.round()
		var axis := warden.foe_direction.angle()
		var arc := acos(Warden.HAMMER_ARC)
		draw_arc(origin,Warden.HAMMER_REACH,axis-arc,axis+arc,18,Color("#e1a489"),2,false)
		for end in [axis-arc,axis+arc]:
			draw_line(origin,(origin+Vector2.from_angle(end)*Warden.HAMMER_REACH).round(),Color("#a77965"),1,false)
		return
	var gaps := [warden.gap_y()]
	if warden.shared_wave:
		gaps.append(Warden.CENTER)
	for y: float in gaps:
		for side in [-1,1]:
			var edge: float = y+side*Warden.GAP_HALF
			for x in range(int(Warden.WAVE_END),int(Warden.WAVE_START)-8,24):
				draw_rect(Rect2(x,edge,13,1),Color("#94b9a4"))
	var wave_col := roundi(warden.wave_x) if warden.wave_x >= 0 else int(Warden.WAVE_START)
	for y in range(40,288):
		if not warden.safe_gap(y) and warden.tile(Vector2i(wave_col/32,y/32)) != "#" and (warden.wave_x >= 0 or y%8 < 5):
			if warden.wave_x >= 0:
				draw_rect(Rect2(wave_col-6,y,13,1),Color("#766054"))
			draw_rect(Rect2(wave_col-1,y,3,1),Color("#e7b590"))


func draw_vault_tile(vault: Vault,t: String,p: Vector2,x: int,y: int) -> void:
	if not vault.service_open and Vector2i(x,y) == Vector2i((Vault.SERVICE_GATE/32.0).floor()):
		draw_texture(FLOOR_PLAIN,p,Color("#ac9591"))
		draw_texture(RAIL,p,Color("#acb697"))
		return
	if t == "#":
		draw_texture(ASH_WALL if (x*2+y)%6 == 0 else WALL,p,Color("#997e8a"))
		return
	draw_texture(FLOOR if (x+y*2)%5 < 2 else FLOOR_PLAIN,p,Color("#ac9591"))
	match t:
		"E":
			draw_texture(STEP_EXIT,p,Color("#c3ad98"))
		"D":
			draw_texture(STEP_EXIT if vault.shortcut_open else RAIL,p,Color("#c7a295"))
		"R":
			draw_texture(OPEN_COFFER if vault.slate_saved else COFFER,p,Color("#bfa399"))
			draw_texture(SCROLL_ICON,(p+Vector2(16,11)-SCROLL_ICON.get_size()/2).floor(),Color("#c9acb1") if vault.slate_saved else Color("#f3d6aa"))
		"X":
			draw_texture(STEP_EXIT if vault.shortcut_open else RAIL,p,Color("#aa8e98"))

		"W", "V":
			var lit := vault.bleed_ticks > 0 or vault.service_open
			draw_texture(COFFER,p,Color("#c4e1c3") if lit else Color("#af896b"))
			if vault.bleed_ticks > 0:
				draw_rect(Rect2(p+Vector2(3,27),Vector2(26,2)),Color("#382e35"))
				draw_rect(Rect2(p+Vector2(3,27),Vector2(ceilf(26.0*vault.bleed_ticks/Vault.BLEED_WINDOW),2)),Color("#d1e4a7"))
		"G":
			draw_texture(STEP_EXIT,p,Color("#a5c19e"))
		"M":
			draw_texture(OPEN_COFFER if vault.register_saved else COFFER,p,Color("#bfa399"))
			draw_texture(SCROLL_ICON,(p+Vector2(16,11)-SCROLL_ICON.get_size()/2).floor(),Color("#f3d6aa"))

func draw_vault_collars(vault: Vault) -> void:
	for i in range(2):
		var at := Vault.NORTH if i == 0 else Vault.SOUTH
		var tone := Color("#635353") if vault.severed(i) else (Color("#f0d4a6") if vault.exposed(i) else Color("#a96f79"))
		if vault.flash_block[i] > 0:
			tone = Color("#cd93a1")
		var elbow := Vector2(270,at.y)
		var line := PackedVector2Array([at,elbow,Vector2(270,Vault.LOCK.y),Vault.LOCK])
		draw_polyline(line,Color("#382a35"),6,false)
		draw_polyline(line,tone,1,false)
		draw_texture(GRATE,at-Vector2(16,16),tone)
		draw_texture(ASH_EYE,at-Vector2(16,21),tone)
		var label := "CUT" if vault.severed(i) else ("PALE" if vault.exposed(i) else "CHARGED")
		draw_string(font,at+Vector2(-21,26),label,HORIZONTAL_ALIGNMENT_LEFT,-1,11,tone)
		if not vault.severed(i):
			var meter := float(Vault.WINDOW-vault.remaining(i))/Vault.WINDOW if vault.exposed(i) else 1.0-float(vault.next_exposure(i))/(Vault.CYCLE-Vault.WINDOW)
			draw_rect(Rect2(at+Vector2(-16,14),Vector2(32,3)),Color("#423039"))
			draw_rect(Rect2(at+Vector2(-15,15),Vector2(roundi(clampf(meter,0.0,1.0)*30),1)),tone)
		for j in range(5 if vault.sparks[i] > 0 else 0):
			var v := Vector2.from_angle(j*TAU/5.0)
			var point := (at+v*float(30-vault.sparks[i])).round()
			draw_rect(Rect2(point,Vector2(2,2)),Color("#e7ab89"))


func draw_throne_tile(throne: Throne,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x+y*3)%5 == 0 else WALL,p,Color("#93818e"))
		return
	draw_texture(FLOOR if (x+y)%5 < 2 else FLOOR_PLAIN,p,Color("#ad96a0"))
	match t:
		"E":
			draw_texture(STEP_EXIT,p,Color("#b8a6a5"))
		"K":
			draw_texture(BANNER,p,Color("#aa748d"))
		"L":
			draw_texture(COFFER,p,Color("#b4939a"))
			if throne.confession_known:
				draw_texture(SCROLL_ICON,(p+Vector2(16,11)-SCROLL_ICON.get_size()/2).floor(),Color("#edd1b1"))
		"W":
			draw_texture(GRATE,p,Color("#a28793"))
			draw_texture(ASH_EYE,p+Vector2(0,-3),Color("#a19374") if throne.names_known else Color("#71616a"))
		"B":
			draw_texture(GRATE,p,Color("#a28793"))
			var tone := Color("#f6d397") if throne.crew_brake_ready() else (Color("#af9f7f") if throne.crew_brake_known and not throne.crew_brake_spent else Color("#71616a"))
			draw_texture(ASH_EYE,p+Vector2(0,-3),tone)
		"D":
			draw_texture(STEP_EXIT if throne.shortcut_open else RAIL,p,Color("#d1abb4"))

func draw_king_effects(throne: Throne) -> void:
	if throne.act in [Throne.Act.BINDING,Throne.Act.LAST,Throne.Act.RELEASED]:
		for index in range(2):
			var cut := throne.north_cut if index == 0 else throne.south_cut
			var p := Throne.NORTH_LINK if index == 0 else Throne.SOUTH_LINK
			var tone := Color("#7d626f") if cut else (Color("#f2cfab") if throne.foe_state == Route.Sentry.RECOVER else Color("#a97692"))
			var elbow := Vector2(throne.enemy.x-30,p.y)
			if not cut:
				draw_polyline(PackedVector2Array([p,elbow,throne.enemy]),Color("#442c40"),4,false)
				draw_polyline(PackedVector2Array([p,elbow,throne.enemy]),tone,1,false)
			draw_texture(GRATE,p-Vector2(16,16),tone)
			if not cut: draw_texture(ASH_EYE,p-Vector2(16,21),tone)
	if throne.flash_ticks > 0:
		draw_circle(throne.flash_at.round(),throne.flash_radius,Color(0.71,0.31,0.43,0.27),true,-1,false)
		draw_arc(throne.flash_at.round(),throne.flash_radius,0,TAU,42,Color("#ffb0a2"),2,false)
	if (throne.flash_ticks > 0 and throne.shelter_flash) or throne.witness_ready():
		var center := Throne.WITNESS
		var lit := (throne.flash_ticks > 0 and throne.shelter_flash) or (throne.foe_state == Route.Sentry.WINDUP and throne.attack == Throne.Attack.REPLY)
		# The ring describes the exact shelter radius, not the size of the prop.
		draw_arc(center,Throne.WITNESS_RADIUS,0,TAU,24,Color("#fff0ad") if lit else Color("#998766"),2 if lit else 1,false)
	if throne.foe_state != Route.Sentry.WINDUP:
		return
	if throne.attack == Throne.Attack.BLADE:
		var a := throne.foe_direction.angle()
		var half := acos(Throne.SLASH_ARC)
		var p := throne.enemy.round()
		draw_arc(p,Throne.SLASH_REACH,a-half,a+half,17,Color("#e9b0a7"),2,false)
		for angle in [a-half,a+half]:
			draw_line(p,(p+Vector2.from_angle(angle)*Throne.SLASH_REACH).round(),Color("#a87582"),1,false)
		return
	var c := throne.mark.round()
	var radius := throne.mark_radius()
	draw_circle(c,radius,Color(0.56,0.35,0.45,0.22),true,-1,false)
	draw_arc(c,radius,0,TAU,42,Color("#deacb7"),2,false)
	draw_arc(c,radius-4,-PI/2,-PI/2+TAU*maxf(0.02,1.0-float(throne.foe_ticks)/44.0),34,Color("#f5ccbe"),1,false)


func draw_keeper_bench(at: Vector2) -> void:
	draw_texture(CRATE,at-Vector2(16,16),Color("#a2bab0"))
	draw_texture(Pack.ARMOUR,at-Vector2(10,25),Color("#a5c5bc"))

func draw_oven(at: Vector2, bread := true) -> void:
	var p := at-Vector2(16,17)
	draw_texture(WALL,p,Color("#a98c72"))
	draw_rect(Rect2(p+Vector2(7,12),Vector2(18,13)),Color("#3d2928"))
	draw_rect(Rect2(p+Vector2(9,19),Vector2(14,5)),Color("#d89352"))
	for i in 4:
		var rise := posmod(floori(clock/7.0)+i*9,17)
		draw_rect(Rect2(p+Vector2(10+i*4,22-rise),Vector2(2,2)),Color(0.91,0.65,0.33,1.0-float(rise)/18))
	if bread:
		draw_texture(RATION,p+Vector2(27,3),Color("#ecd09c"))
	else:
		draw_texture(BLANK_ICON,p+Vector2(27,3),Color("#e8a56e"))

func draw_quarry_tile(room: Quarry,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(VINES if (x+y)%9 == 0 else WALL,p,Color("#a0a18a"))
		return
	if t in ["~","w","e"]:
		draw_rect(Rect2(p,Vector2(32,32)),Color("#17191c"))
		draw_line(p+Vector2(6,0),p+Vector2(6,32),Color("#34322d"),1,false)
		if t != "~":
			var which := Quarry.Beam.WEST if t == "w" else Quarry.Beam.EAST
			if room.span_open(which):
				draw_texture(GRATE,p,Color("#cfbf98"))
				draw_line(p+Vector2(0,3),p+Vector2(32,3),Color("#a08864"),2,false)
				draw_line(p+Vector2(0,28),p+Vector2(32,28),Color("#806746"),2,false)
				for rivet in [6,22]:
					draw_rect(Rect2(p+Vector2(rivet,6),Vector2(2,19)),Color("#68553f"))
			elif room.motion > 0 and room.beam in [which,Quarry.Beam.BOTH]:
				var lift := roundf(float(room.motion)/3.0)
				draw_texture(GRATE,p+Vector2(0,-lift),Color("#806f55"))
		return
	draw_texture(FLOOR_PLAIN if (y+x)%4 != 0 else FLOOR,p,Color("#aaa88c"))
	match t:
		"E": draw_texture(STEP_EXIT,p,Color("#c8b897"))
		"D": draw_texture(STEP_EXIT if room.shortcut_open else RAIL,p,Color("#c5b697"))
		"C": draw_texture(OPEN_COFFER if room.claimed else COFFER,p,Color("#bdb297"))

func draw_quarry_effects(room: Quarry) -> void:
	draw_ratchet(Quarry.WEST_WINCH,0,room.span_open(Quarry.Beam.WEST))
	draw_ratchet(Quarry.MIDDLE_WINCH,1,room.span_open(Quarry.Beam.EAST))
	draw_signal_latch(Quarry.ANCHOR,room.pinned)
	if room.pinned and not room.claimed:
		draw_field_marker(Quarry.REGISTER)

func draw_watch_loft_tile(room: Loft,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(VINES if (x*3+y)%7 < 2 else WALL,p,Color("#a8a78e"))
		return
	draw_texture(FLOOR if (x+y*2)%5 < 2 else FLOOR_PLAIN,p,Color("#acaa91"))
	match t:
		"E": draw_texture(STEP_EXIT,p,Color("#c2b49a"))
		"Q": draw_texture(STEP_EXIT if room.claimed else RAIL,p,Color("#bfb28e"))
		"P": draw_texture(GRATE,p,Color("#b7a994"))
		"D": draw_texture(STEP_EXIT if room.shortcut_open else RAIL,p,Color("#d2c099"))
		"C": draw_texture(OPEN_COFFER if room.claimed else COFFER,p,Color("#d9be94"))
		"X": draw_texture_rect(ARCHER,Rect2(p-Vector2(8,23),Vector2(48,48)),false,Color("#b2bab3"))

func draw_watch_loft_effects(room: Loft) -> void:
	for i in range(2):
		var plate: Vector2 = Loft.BAITS[i]
		var rope: Vector2 = Loft.ROPES[i]
		var ready := not room.cut[i]
		draw_rect(Rect2(plate-Vector2(12,10),Vector2(24,20)),Color("#d9b989") if ready else Color("#716d58"),false,1)
		if ready or room.rope_flash[i] > 0:
			var arm := rope-Vector2(0,19)
			draw_line(arm,rope+Vector2(0,11),Color("#f0d08b") if ready else Color("#8f7761"),2,false)
			draw_rect(Rect2(arm-Vector2(3,1),Vector2(6,4)),Color("#ac8967"))
		if room.rope_flash[i] > 0:
			for j in range(3):
				var v := Vector2(j*2-2,-1)*(24.0-room.rope_flash[i])*0.5
				draw_rect(Rect2((rope+v).round(),Vector2(2,2)),Color("#f5cd8a"))
	if room.warning > 0:
		var y: float = Loft.LAUNCH[room.focus].y
		draw_rect(Rect2(Loft.LEFT_STOP,y-12,Loft.LAUNCH[room.focus].x-Loft.LEFT_STOP,24),Color(0.77,0.27,0.15,0.21))
		draw_line(Vector2(Loft.LEFT_STOP,y),Loft.LAUNCH[room.focus],Color("#e39c70"),1,false)
	if room.live:
		var tip := room.bolt.round()
		draw_line(tip,tip+Vector2(16,0),Color("#f6ca89"),2,false)
		draw_rect(Rect2(tip-Vector2(2,2),Vector2(4,4)),Color("#ffedbd"))
	if room.latch_flash > 0:
		draw_field_marker(Loft.GATE)

func draw_freight_tile(room: Freight,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x*3+y)%5 == 0 else WALL,p,Color("#aba09b"))
		return
	draw_texture(FLOOR if (x+y*2)%5 < 2 else FLOOR_PLAIN,p,Color("#a99e9d"))
	if y == 5 and x >= 3 and x <= 16:
		draw_texture(RAIL,p,Color("#b7a28f"))
	match t:
		"E": draw_texture(STEP_EXIT,p,Color("#c3b59d"))
		"G": draw_texture(GRATE,p,Color("#896f5c"))
		"L":
			draw_ratchet(p+Vector2(16,15),0,room.started)
			if room.recorded:
				draw_texture(SCROLL_ICON,p+Vector2(21,0),Color("#ebcc86"))
		"A":
			draw_texture(COFFER,p,Color("#a48b73") if room.severed[int(x > 10)] else Color("#d4a57f"))

func draw_freight_effects(room: Freight) -> void:
	for i in range(2):
		draw_ratchet(Freight.LEVERS[i],int(room.armed == i),room.armed == i)
		if not room.severed[i]:
			var color := Color("#fff0aa") if room.slack == i else Color("#826c65")
			draw_texture(ASH_EYE,Freight.BRAKES[i]-Vector2(16,22),color)
			if room.slack == i:
				draw_field_marker(Freight.BRAKES[i])
	if room.charge_flash > 0 and room.side >= 0:
		var at: Vector2 = Freight.BUMPERS[room.side]
		draw_arc(at,20-room.charge_flash,0,TAU,24,Color("#ddad73"),2,false)
	if room.foe_state != Route.Sentry.WINDUP:
		return
	if not room.core:
		var lane := room.locked_lane()
		draw_rect(lane,Color(0.78,0.33,0.13,0.25))
		draw_rect(lane,Color("#ffc198"),false,2.0)
	else:
		var a := room.foe_direction.angle()
		var p := room.enemy.round()
		var half := acos(0.42)
		draw_arc(p,61,a-half,a+half,20,Color("#ebba88"),2,false)
		for edge in [a-half,a+half]:
			draw_line(p,(p+Vector2.from_angle(edge)*61.0).round(),Color("#ac6f59"),1,false)

func draw_shift_tile(shift: Shift,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x*2+y)%7 < 2 else WALL,p,Color("#b19585"))
		return
	draw_texture(FLOOR if (x+y*2)%5 < 2 else FLOOR_PLAIN,p,Color("#b3a094"))
	match t:
		"E": draw_texture(STEP_EXIT,p,Color("#c3b59d"))
		"G": draw_texture(GRATE,p,Color("#896f5c"))
		"R":
			draw_texture(OPEN_COFFER,p,Color("#c4a586"))
			draw_texture(SCROLL_ICON,p+Vector2(12,2),Color("#ead1a9"))
		"P":
			draw_ratchet(p+Vector2(16,15),shift.wave,shift.active or shift.mastered)
			if shift.recorded:
				draw_texture(SCROLL_ICON,p+Vector2(20,0),Color("#ebcc86"))

func draw_shift_board(shift: Shift) -> void:
	var panel := Rect2(63,46,514,269)
	draw_rect(Rect2(0,26,640,294),Color(0.08,0.06,0.08,0.72))
	draw_rect(panel,Color("#252129"))
	draw_rect(panel,Color("#a28565"),false,2)
	draw_string(font,Vector2(82,75),"SECOND SHIFT  /  PERSONAL BESTS",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#efd4a4"))
	draw_string(font,Vector2(84,104),"WEAPON / TEMPER",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#b99c83"))
	draw_string(font,Vector2(403,104),"CLEAR",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#b99c83"))
	draw_string(font,Vector2(487,104),"NO HIT",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#b99c83"))
	for i in range(shift.table.size()):
		var line := shift.table[i]
		var y := 125+i*20
		if line.current:
			draw_rect(Rect2(75,y-14,490,19),Color("#49393a"))
		var color := Color("#e3cfaf") if line.current else Color("#bdb0a1")
		draw_string(font,Vector2(84,y),String(line.weapon)+" / "+String(line.temper),HORIZONTAL_ALIGNMENT_LEFT,304,13,color)
		draw_string(font,Vector2(403,y),Shift.Records.label(line.best),HORIZONTAL_ALIGNMENT_LEFT,-1,13,color)
		draw_string(font,Vector2(487,y),Shift.Records.label(line.clean),HORIZONTAL_ALIGNMENT_LEFT,-1,13,color)
	draw_string(font,Vector2(84,299),"E / B: Close   |   Only time spent in the trial counts",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#c8b18f"))

func draw_shift_warning(shift: Shift) -> void:
	if shift.foe_state != Route.Sentry.WINDUP:
		return
	if shift.pattern == Shift.Move.STRIPE:
		var area := shift.stripe_rect()
		draw_rect(area,Color(0.85,0.26,0.10,0.23))
		draw_rect(area,Color("#eea272"),false,2.0)
		return
	var angle := shift.foe_direction.angle()
	var half := acos(Shift.FAN_DOT)
	var p := shift.enemy.round()
	draw_arc(p,Shift.FAN_REACH,angle-half,angle+half,18,Color("#f2c48e"),2,false)
	for border in [angle-half,angle+half]:
		draw_line(p,(p+Vector2.from_angle(border)*Shift.FAN_REACH).round(),Color("#c88760"),1,false)

func draw_home_tile(home: Home,t: String,p: Vector2,x: int,y: int) -> void:
	if t == "#":
		draw_texture(ASH_WALL if (x+y*4)%9 == 0 else WALL,p,Color("#b49a7c"))
		return
	if t == "g":
		draw_texture(HOME_GRASS,p,Color("#9da981") if (x+y)%4 < 2 else Color("#a9b284"))
		return
	draw_texture(FLOOR if (x+y*2)%5 < 2 else FLOOR_PLAIN,p,Color("#bfb097"))
	match t:
		"E":
			draw_texture(STEP_EXIT,p,Color("#c8bb9e"))
		"U":
			draw_texture(RAIL if not home.shift_mastered else STEP_EXIT,p,Color("#c1a58e"))
			if home.freight_mastered:
				draw_texture(SCROLL_ICON,p+Vector2(18,0),Color("#ebcc86"))
		"T":
			draw_texture(RAIL if not home.finished else STEP_EXIT,p,Color("#bdb6a1"))
			if home.shift_mastered:
				draw_texture(SCROLL_ICON,p+Vector2(18,0),Color("#ebcc86"))
		"W":
			draw_texture(OPEN_COFFER,p,Color("#c4ad98"))
			if home.unbound_names:
				draw_texture(SCROLL_ICON,p+Vector2(20,-3),Color("#c1d7ad"))
			draw_texture(SCROLL_ICON,(p+Vector2(16,10)-SCROLL_ICON.get_size()/2).floor(),Color("#f8d4a6"))
		"F":
			draw_texture(GRATE,p,Color("#b5b1a3"))
			draw_texture(AXE_ICON,(p+Vector2(16,9)-AXE_ICON.get_size()/2).floor(),Color("#ead1a9"))
		"C":
			draw_texture(CRATE,p,Color("#c2a18c"))
		"P":
			if home.keeper_workbench:
				draw_keeper_bench(p+Vector2(16,16))
		"O":
			if home.common_oven:
				draw_oven(p+Vector2(16,16))
		"B":
			draw_texture(BANNER,p,Color("#c8a273"))
			var v := int((home.bell_ticks/5)%3)-1 if home.bell_ticks > 0 else 0
			draw_rect(Rect2(p+Vector2(6,4),Vector2(20,2)),Color("#a27d58"))
			draw_rect(Rect2(p+Vector2(11+v,7),Vector2(10,9)),Color("#d5aa66"))
			draw_rect(Rect2(p+Vector2(9+v,16),Vector2(14,2)),Color("#cb9a56"))
			draw_rect(Rect2(p+Vector2(15+v,18),Vector2(2,3)),Color("#e4b879"))

func draw_home_crowd(home: Home) -> void:
	for i in range(3):
		var p: Vector2 = [Vector2(247,104),Vector2(389,110),Vector2(256,246)][i]
		var tone: Color = [Color("#b8b8a7"),Color("#dec2a3"),Color("#a7b7c3")][i]
		var nod := int((clock+i*9)/44)%2
		draw_texture_rect(HOME_CITIZEN,Rect2(p-Vector2(25,43+nod),Vector2(50,50)),false,tone)
	if home.keeper_workbench:
		var nod := int(clock/44)%2
		draw_texture_rect(HOME_CITIZEN,Rect2(Home.WORKBENCH+Vector2(-12,-50-nod),Vector2(50,50)),false,Color("#a5c5bc"))
	if home.bell_ticks > 0:
		var age := float(64-home.bell_ticks)
		draw_arc(Home.BELL-Vector2(0,6),10+age*0.63,PI,TAU,24,Color(0.84,0.66,0.40,float(home.bell_ticks)/105),1,false)

func draw_ending_panel(home: Home) -> void:
	draw_rect(Rect2(0,26,640,294),Color(0.05,0.05,0.07,0.79))
	draw_rect(Rect2(65,56,510,226),Color("#202025"))
	draw_rect(Rect2(65,56,510,226),Color("#c8a779"),false,1)
	draw_rect(Rect2(70,61,500,216),Color("#614c42"),false,1)
	var heading: String
	var lines: Array[String]
	match home.page:
		0:
			heading = "The first bell"
			lines = ["Ironhold always rang once for a royal order.", "This time it rang until someone laughed.", "Then they went inside for breakfast."]
		1:
			heading = "What they kept"
			lines = [home.witness_line(), home.smith_line().trim_prefix("SMITH: "), home.clinic_line()]
		2:
			heading = "IRONBEARD"
			lines = ["Kingdom Beneath", "Project direction: danrigor-ops", "Design, writing, programming and build: Cody"]
		_:
			heading = "With thanks"
			lines = ["Dungeon Crawl Stone Soup tile artists (CC0)", "SpriteCook free inventory icons (CC0)", "To everyone who brings the next shift home."]
	draw_string(font,Vector2(86,110),heading,HORIZONTAL_ALIGNMENT_CENTER,468,29,Color("#f0d3a0"))
	draw_line(Vector2(143,126),Vector2(497,126),Color("#806659"),1,false)
	for i in range(lines.size()):
		draw_string(font,Vector2(86,163+i*25),lines[i],HORIZONTAL_ALIGNMENT_CENTER,468,14,Color("#e5c4a1"))
	draw_string(font,Vector2(86,257),"%s / %s    %s" % [home.page+1,Home.LAST_PAGE+1,home.hint()],HORIZONTAL_ALIGNMENT_CENTER,468,13,Color("#cda878"))
