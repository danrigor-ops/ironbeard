extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Works = preload("res://world/forgotten_first_works.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-first-works-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var path := OS.get_cmdline_user_args()[0]
	var works := Works.new()
	game.expedition.route = works
	game.route = works
	for i in range(3):
		match i:
			0:
				works.player = Works.SOUTH+Vector2(-23,0)
				works.interact()
			1:
				works.player = Works.NORTH+Vector2(-23,0)
				works.interact()
				works.interact()
				works.player = Works.BRIDGE
			2:
				works.player = Works.WITNESS+Vector2(-24,0)
				works.interact()
		game.clock = i*30
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("works_%s.png"%i)) != OK:
			printerr("FAIL: native First Works frame ",i)
			quit(1)
			return
	print("Forgotten First Works: captured 3 native gameplay frames (640x360).")
	quit()
