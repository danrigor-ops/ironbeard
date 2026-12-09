extends SceneTree
const Pack = preload("res://scenes/field_pack.gd")
const Game = preload("res://scenes/fallen_gate.tscn")
const Expedition = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Gear = preload("res://progression/field_gear.gd")
const Store = preload("res://progression/checkpoint_store.gd")
const Route = preload("res://world/fallen_route.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Lift = preload("res://world/lift_landing.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Mine = preload("res://world/mine_pumpworks.gd")

var good := 0
var bad := 0
func check(ok: bool, label: String) -> void:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: "+label)

func arrive(ex: Expedition) -> Court:
	ex.enter_gallery()
	ex.route.player = Gallery.LANDING_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Lift.COURT_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Court

func tap(action: String, frames := 1) -> void:
	Input.action_press(action)
	for i in range(frames+1):
		await physics_frame
	Input.action_release(action)
	await physics_frame

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var path := "user://pack-%s-%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	var old := Ledger.DEFAULTS.duplicate()
	for k in ["sentinel","cache","returned","signal","shift_log","gatekeeper"]:
		old[k] = true
	old.version = 27
	for version in range(28,Ledger.VERSION+1):
		for k in Ledger.ADDITIONS[version]:
			old.erase(k)
	var migrated := Ledger.normalize(old)
	check(migrated.version == Ledger.VERSION and migrated.gatekeeper and not migrated.gatewatch_loot and migrated.body_armour == Gear.NONE,"v27 resumes with victory but no free loot")
	var malformed := migrated.duplicate()
	malformed.body_armour = Gear.HAUBERK
	check(not Ledger.valid(malformed),"unowned armour cannot be equipped in save")
	malformed.gatewatch_loot = true
	malformed.gatekeeper = false
	check(not Ledger.valid(malformed),"treasure requires a legitimately cleared court")
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var ex := Expedition.new(path)
	check(not ex.equip_body_armour(Gear.HAUBERK),"forge rejects unknown items from the pack")
	var court := arrive(ex)
	check(court != null and not court.rack_empty and court.foe_state == Route.Sentry.DEAD,"reachable court still holds optional loot after migration")
	if court == null:
		quit(1)
		return
	court.player = Court.ARMOUR_RACK
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(path+".new"))
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not court.rack_empty and not ex.ledger.data.gatewatch_loot,"failed checkpoint leaves armour on rack")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".new"))
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(court.rack_empty and ex.ledger.data.gatewatch_loot and court.fighter.body_armour == Gear.NONE,"actual loot interaction acquires once without auto-equipping")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.body_armour_ids().size() == 2 and ex.ledger.iron() == 1,"repeated use does not duplicate or consume unrelated stock")
	check(ex.equip_body_armour(Gear.HAUBERK) and court.fighter.dodge_cost() == 28,"equip in cleared court changes the live roll cost")
	var f := court.fighter
	var pack := Pack.new()
	var stamina_before := f.stamina
	for id in [Gear.NONE,Gear.HAUBERK,Gear.JACK,Gear.MANTLE,Gear.COAT,Gear.PLATE,Gear.HARNESS]:
		var comparison := pack.stamina_comparison(ex,id)
		check(ThemeDB.fallback_font.get_string_size(comparison,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x <= 505,"comparison fits the native 640px panel: "+id)
	check(pack.stamina_comparison(ex,Gear.NONE) == "Stamina   Roll 28 > 24   |   Heavy %d > %d   |   Guard¹ 12 > 12" % [f.attack_cost(1),f.attack_cost(1)],"comparison reflects current armour and selected stock cost")
	check(pack.stamina_comparison(ex,Gear.MANTLE).contains("Heavy %d > %d" % [f.attack_cost(1),f.attack_cost(1)-3]),"comparison shows selected heavy discount")
	check(pack.stamina_comparison(ex,Gear.PLATE).ends_with("Guard¹ 12 > 7"),"plate preview shows actual normal guard cost against example hit")
	check(pack.stamina_comparison(ex,Gear.HARNESS).ends_with("Guard¹ 12 > 16"),"harness preview exposes the guard tradeoff")
	check(f.body_armour == Gear.HAUBERK and f.stamina == stamina_before,"preview does not alter live gear or stamina")
	f.aim(Vector2.RIGHT)
	f.guard(true)
	for i in range(10):
		f.step()
	check(f.take_damage(24,Vector2.RIGHT) == "blocked" and f.hp == 99 and f.stamina == 88,"normal frontal block takes one instead of four chip damage")
	f.guard(false)
	f.guard(true)
	check(f.take_damage(24,Vector2.RIGHT) == "perfect" and f.hp == 99,"perfect guard is unchanged")
	f.guard(false)
	check(f.take_damage(24,Vector2.ZERO) == "hit" and f.hp == 75,"no general damage reduction or protection from hazards")
	court.player = Court.STAIRS
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Mine and ex.route.fighter == f and not ex.equip_body_armour(Gear.NONE),"armour carries forward; cannot swap gear in the mines")
	ex = Expedition.new(path)
	check(ex.at_forge and ex.route.fighter.body_armour == Gear.HAUBERK and ex.ledger.data.gatewatch_loot,"cold save restores won and equipped armour")
	court = arrive(ex)
	check(court.rack_empty and not court.hint().contains("Check armour"),"returning to cleared court does not respawn loot")

	var game := Game.instantiate()
	game.save_path = path
	root.add_child(game)
	await physics_frame
	await tap("field_pack")
	check(game.pack.open and game.pack.selected == 1,"mapped pack action highlights the worn item")
	await tap("move_up")
	check(game.pack.selected == 0 and game.expedition.at_forge,"navigation in pack does not control forge")
	await tap("interact")
	check(game.expedition.ledger.data.body_armour == Gear.NONE and game.route.fighter.dodge_cost() == 24,"remove armour through actual confirm input")
	await tap("field_pack")
	check(not game.pack.open and game.expedition.at_forge,"close pack without acting on the forge")
	game.queue_free()
	await process_frame
	for suffix in ["",".new",".previous",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Field pack and rack loot: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
