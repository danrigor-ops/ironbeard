extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Vault = preload("res://world/throne_binding_vault.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-binding-vault-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var path := OS.get_cmdline_user_args()[0]
	var room := Vault.new()
	game.expedition.route = room
	game.route = room
	for i in range(3):
		match i:
			0:
				room.player = Vault.NORTH-Vector2(34,0)
				room.timing = 23
			1:
				room.fighter.aim(Vector2.RIGHT)
				room.step(Vector2.ZERO,"light")
				for f in range(17): room.step(Vector2.ZERO)
			2:
				room.restore_cuts(true,true)
				room.player = Vault.SLATE+Vector2(0,22)
				for f in range(3): room.interact()
		game.clock = i*30
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("vault_%s.png"%i)) != OK:
			printerr("FAIL: native Binding Vault frame ",i)
			quit(1)
			return
	print("Throne Binding Vault: captured 3 native gameplay frames (640x360).")
	quit()
