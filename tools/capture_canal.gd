extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Canal = preload("res://world/mine_lower_canal.gd")
const Cable = preload("res://world/mine_cable_gallery.gd")
const Mine = preload("res://world/mine_pumpworks.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-canal-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var ex = game.expedition
	ex.ledger.capture_route(true,true,true,true)
	ex.ledger.capture_signal()
	ex.ledger.capture_shift_log()
	ex.ledger.capture_gatekeeper()
	ex.ledger.capture_pump(true,false)
	ex.ledger.capture_rescue(true)
	ex.at_forge = true
	ex.enter_gallery()
	ex.route.player = Gallery.LANDING_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Landing.COURT_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Court.STAIRS
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Mine.CABLE_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Cable.CANAL_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	game.route = ex.route
	var canal := game.route as Canal
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 0:
			canal.player = Canal.WEST
		if i == 1:
			ex.field_tick(Vector2.ZERO,"interact",false)
			for j in range(29): ex.field_tick(Vector2.ZERO,"",false)
		if i == 2:
			for j in range(40): ex.field_tick(Vector2.ZERO,"",false)
			canal.player = Canal.RETURN_CRANK
			ex.field_tick(Vector2.ZERO,"interact",false)
		game.clock = 20*i
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("canal_%s.png"%i)) != OK:
			printerr("FAIL: native canal frame ",i)
			quit(1)
			return
	print("Lower Canal: captured 3 native gameplay frames (640x360).")
	quit()
