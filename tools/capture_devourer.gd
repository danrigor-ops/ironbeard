extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Den = preload("res://world/mine_devourer_den.gd")
const Expedition = preload("res://progression/expedition.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-devourer-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var den := Den.new()
	game.expedition.route = den
	game.route = den
	den.player = Vector2(320,180)
	den.step(Vector2.ZERO)
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 0:
			den.player += Vector2(-29,0)
		if i == 1:
			den.player = den.target+Vector2(-46,0)
			for j in range(39): den.step(Vector2.ZERO)
		if i == 2:
			den.restore_victory()
			den.player = Den.OUTLET
			den.interact()
		game.clock = i*21
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("devourer_%s.png"%i)) != OK:
			printerr("FAIL: native Devourer frame ",i)
			quit(1)
			return
	print("Devourer Den: captured 3 native gameplay frames (640x360).")
	quit()
