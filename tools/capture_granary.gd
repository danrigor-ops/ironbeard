extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Granary = preload("res://world/blackstone_granary.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-granary-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var g := Granary.new()
	game.expedition.route = g
	game.route = g
	g.player = g.cell_center(Granary.CRATE_START+Vector2i.LEFT)
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 1:
			g.restore_scale()
			g.player = g.cell_center(Granary.WEIGH_CELL+Vector2i.DOWN)
		if i == 2:
			g.player = Granary.DISPATCH+Vector2(0,26)
			g.interact()
		game.clock = i*21
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("granary_%s.png"%i)) != OK:
			printerr("FAIL: native Granary frame ",i)
			quit(1)
			return
	print("Blackstone Granary: captured 3 native gameplay frames (640x360).")
	quit()
