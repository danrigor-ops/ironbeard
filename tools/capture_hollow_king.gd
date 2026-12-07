extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Throne = preload("res://world/throne_hollow_king.gd")
const Route = preload("res://world/fallen_route.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-hollow-king-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var path := OS.get_cmdline_user_args()[0]
	var room := Throne.new()
	game.expedition.route = room
	game.route = room
	for i in range(4):
		match i:
			0:
				room.confession_known = true
				room.player = Throne.LECTERN
				room.interact()
			1:
				room.foe_state = Route.Sentry.RECOVER
				room.resolve_hit(500,true)
				room.player = Throne.NORTH_LINK-Vector2(32,0)
			2:
				room.act = Throne.Act.LAST
				room.north_cut = true
				room.south_cut = true
				room.foe_hp = Throne.LAST_HP
				room.player = room.enemy+Vector2(-58,30)
				room._call_sigil()
				room.foe_ticks = 1
				room.step(Vector2.DOWN)
			3:
				room.restore_victory()
				room.player = Throne.OUTLET+Vector2(0,26)
		game.clock = i*30
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("king_%s.png"%i)) != OK:
			printerr("FAIL: native Hollow King frame ",i)
			quit(1)
			return
	print("Throne Hollow King: captured 4 native gameplay frames (640x360).")
	quit()
