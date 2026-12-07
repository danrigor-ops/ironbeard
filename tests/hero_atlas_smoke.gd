extends SceneTree
const Art = preload("res://art/hero_motion.gd")
const Motion = preload("res://art/borin_motion.gd")
const Lab = preload("res://scenes/forge_lab.tscn")
const Kit = preload("res://combat/hero_kit.gd")

var good := 0
var bad := 0
func check(ok: bool, label: String) -> void:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: "+label)

func same_visible_pixels(a: Image, b: Image) -> bool:
	# PNG importer may extend opaque colours into transparent edge pixels.
	for y in range(a.get_height()):
		for x in range(a.get_width()):
			var c := a.get_pixel(x,y)
			var d := b.get_pixel(x,y)
			if c.a != d.a or (c.a > 0 and c != d):
				return false
	return true

func _initialize() -> void:
	var cell := Vector2i(Motion.CELL,Motion.CELL)
	check(Art.texture(Kit.DURGAN) != Art.texture(Kit.THRAIN),"two bespoke atlas textures instead of a recolour load")
	for id in [Kit.DURGAN,Kit.THRAIN]:
		var image := Art.texture(id).get_image()
		check(image.get_size() == cell*Vector2i(4,7) and image.detect_alpha() == Image.ALPHA_BIT,"seven clean transparent rows and four directions for "+id)
		for row in range(7):
			var east := image.get_region(Rect2i(3*cell.x,row*cell.y,cell.x,cell.y))
			var west := image.get_region(Rect2i(cell.x,row*cell.y,cell.x,cell.y))
			east.flip_x()
			check(same_visible_pixels(east,west),"west/east mirror agrees in row %d of %s" % [row,id])
			for col in range(4):
				var rect := Rect2i(col*cell.x,row*cell.y,cell.x,cell.y)
				var sprite := image.get_region(rect)
				var area := sprite.get_used_rect()
				check(area.size.x >= 34 and area.size.y >= 44 and Rect2i(Vector2i(1,1),cell-Vector2i(2,2)).encloses(area),"full chunky pose without clipping: %s %d/%d" % [id,row,col])
		var front := image.get_region(Rect2i(Vector2i.ZERO,cell))
		var back := image.get_region(Rect2i(2*cell.x,0,cell.x,cell.y))
		var raised := image.get_region(Rect2i(0,4*cell.y,cell.x,cell.y))
		check(front.get_data() != back.get_data() and raised.get_used_rect().position.y < front.get_used_rect().position.y,"authored back and raised weapon are distinct for "+id)
	var lab := Lab.instantiate()
	check(lab.Art.texture(Kit.DURGAN) == Art.Atlas[Kit.DURGAN] and lab.Art.texture(Kit.THRAIN) == Art.Atlas[Kit.THRAIN],"lab uses actual runtime kit textures")
	lab.free()
	print("Dwarf runtime atlases: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
