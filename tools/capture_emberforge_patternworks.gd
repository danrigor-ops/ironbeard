extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Patterns = preload("res://world/emberforge_patternworks.gd")
const Temper = preload("res://combat/weapon_temper.gd")
const Axe = preload("res://combat/vanguard.tres")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-patterns-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var r := Patterns.new()
	game.expedition.route = r
	game.route = r
	var path := OS.get_cmdline_user_args()[0]
	for i in range(3):
		var mode: String = Temper.QUICK if i < 2 else Temper.LONG
		r.fighter.profile = Temper.apply(Axe,mode)
		r.confirm_temper(mode)
		if i == 0:
			r.player = Patterns.QUICK_STATION+Vector2(0,19)
		else:
			r.player = Patterns.MARK
			r.hits = [0,0,0]
			r.fighter.phase = r.fighter.Phase.IDLE
			r.fighter.stamina = 100
			r.fighter.aim(Vector2.RIGHT)
			r.step(Vector2.ZERO,"heavy")
			for j in range(36):
				if r.hits[0] > 0: break
				r.step(Vector2.ZERO)
		game.clock = i*21
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("patterns_%s.png"%i)) != OK:
			printerr("FAIL: native Patternworks frame ",i)
			quit(1)
			return
	print("Patternworks: captured 3 native gameplay frames (640x360).")
	quit()
