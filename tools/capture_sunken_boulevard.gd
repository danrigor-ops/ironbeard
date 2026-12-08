extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Boulevard = preload("res://world/sunken_boulevard.gd")
const Sluice = preload("res://world/sunken_sluice.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-boulevard-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var street := Boulevard.new()
	game.expedition.route = street
	game.route = street
	var path := OS.get_cmdline_user_args()[0]
	for i in range(5):
		if i == 0:
			street.player = Vector2(298,83)
			street.tide_tick = Boulevard.TIDE_RISE
			street.step(Vector2.RIGHT,"",true)
		if i == 1:
			street.configure(Sluice.DRAINED,false,false)
			street.fighter.guard(false)
			street.player = Boulevard.REFUGE+Vector2(0,21)
			street.interact()
		if i == 2:
			street.player = Boulevard.BRIDGE_WINCH+Vector2(0,20)
			street.interact()
		if i == 3:
			street.player = Vector2(226,240)
			street.jet_tick = Boulevard.JET_WARN
		if i == 4:
			street.player = Vector2(312,240)
			street.jet_tick = Boulevard.JET_ON-Boulevard.JET_OFFSET[1]
		game.clock = i*22
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("boulevard_%s.png"%i)) != OK:
			printerr("FAIL: native boulevard frame ",i)
			quit(1)
			return
	print("Flooded Boulevard: captured 5 native gameplay frames (640x360).")
	quit()
