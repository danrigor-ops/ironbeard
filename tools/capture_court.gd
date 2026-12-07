extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Court = preload("res://world/gatekeeper_court.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-court-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var ex = game.expedition
	ex.ledger.capture_route(true,true,true,true)
	ex.ledger.capture_signal()
	ex.ledger.capture_shift_log()
	ex.at_forge = true
	ex.enter_gallery()
	ex.route.player = Gallery.LANDING_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Landing.CREW_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	game.route = ex.route
	var court := game.route as Court
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		court.player = court.enemy+Vector2(-63,27)
		court.foe_direction = Vector2(-0.94,0.34).normalized()
		court.pattern = Court.Pattern.HAMMER_LINE if i == 0 else Court.Pattern.CHAIN_SWEEP
		court.foe_state = court.Sentry.WINDUP
		court.status = "Hammer line: step across it." if i == 0 else "Chain sweep: retreat or catch it with a timed block."
		if i == 2:
			court.restore_victory()
			court.player = Court.STAIRS
			ex.field_tick(Vector2.ZERO,"interact",false)
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("court_%s.png"%i)) != OK:
			printerr("FAIL: native court frame ",i)
			quit(1)
			return
	print("Gate Court: captured 3 native gameplay frames (640x360).")
	quit()
