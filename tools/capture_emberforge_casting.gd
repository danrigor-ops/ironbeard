extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Casting = preload("res://world/emberforge_casting.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-casting-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var r := Casting.new()
	game.expedition.route = r
	game.route = r
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 0:
			r.player = r.enemy-Vector2(50,0)
			r.step(Vector2.ZERO)
		if i == 1:
			r.foe_state = r.Sentry.WATCH
			r.player = r.enemy-Vector2(69,0)
			r.step(Vector2.ZERO)
		if i == 2:
			r.foe_ticks = 1
			r.step(Vector2.ZERO)
			for j in range(10): r.step(Vector2.ZERO)
		game.clock = i*23
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("casting_%s.png"%i)) != OK:
			printerr("FAIL: native casting frame ",i)
			quit(1)
			return
	print("Iron Colossus: captured 3 native gameplay frames (640x360).")
	quit()
