extends SceneTree
const Main = preload("res://scenes/fallen_gate.tscn")
const Memorial = preload("res://world/sunken_memorial.gd")

func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	root.size = Vector2i(640,360)
	var game := Main.instantiate()
	game.save_path = "user://render-memorial-%s" % OS.get_process_id()
	root.add_child(game)
	game.set_physics_process(false)
	var r := Memorial.new()
	game.expedition.route = r
	game.route = r
	var path := OS.get_cmdline_user_args()[0]
	for i in range(4):
		if i == 0:
			r.has_names = true
			r.player = Memorial.NAMES+Vector2(0,18)
			r.interact()
		if i == 1:
			r.player = Vector2(431,148)
			r.next_attack = Memorial.Attack.TIDE
			r.step(Vector2.ZERO)
		if i == 2:
			r.foe_ticks = 1
			r.step(Vector2.ZERO)
		if i == 3:
			r.foe_state = Memorial.Sentry.WATCH
			r.foe_hp = 72
			r.next_attack = Memorial.Attack.TIDE
			r.player = Vector2(446,188)
			r.step(Vector2.ZERO)
			r.player = Vector2(446,164)
			r.foe_ticks = 1
			r.step(Vector2.ZERO)
		game.clock = i*22
		game.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.get_size() != Vector2i(640,360) or frame.save_png(path.path_join("memorial_%s.png"%i)) != OK:
			printerr("FAIL: native memorial frame ",i)
			quit(1)
			return
	print("Drowned King Memorial: captured 4 native gameplay frames (640x360).")
	quit()
