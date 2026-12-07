extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Bastion = preload("res://world/blackstone_bastion.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-blackstone-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var bastion := Bastion.new()
	game.route = bastion
	game.expedition.route = bastion
	bastion.player = Vector2(393,112)
	bastion.step(Vector2.ZERO)
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		if i == 1:
			bastion.player.y += 31
			for j in range(43): bastion.step(Vector2.ZERO)
		if i == 2:
			bastion.clear_watch()
			bastion.player = Bastion.RECORD
			bastion.interact()
		game.clock = i*23
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("blackstone_%s.png"%i)) != OK:
			printerr("FAIL: native Blackstone frame ",i)
			quit(1)
			return
	print("Blackstone Bastion: captured 3 native gameplay frames (640x360).")
	quit()
