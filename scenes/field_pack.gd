extends RefCounted
## Small pause overlay with one swappable equipment slot and bound progression materials.
const Gear = preload("res://progression/field_gear.gd")
const Expedition = preload("res://progression/expedition.gd")
const Fittings = preload("res://combat/shield_fitting.gd")
const ARMOUR = preload("res://art/vendor/spritecook/armour.png")
const AXE = preload("res://art/vendor/spritecook/axe.png")
const SHIELD = preload("res://art/vendor/spritecook/shield.png")
const CUBE = preload("res://art/vendor/spritecook/cube.png")
const GOLD := Color("#efc58b")
const PALE := Color("#ede0ce")
const MUTED := Color("#c2aba0")
var open := false
var selected := 0

func start(ex: Expedition) -> void:
	open = true
	selected = maxi(0,ex.ledger.body_armour_ids().find(ex.ledger.data.body_armour))

func input(ex: Expedition) -> void:
	var ids := ex.ledger.body_armour_ids()
	if Input.is_action_just_pressed("move_up") and ids.size() > 1:
		selected = posmod(selected-1,ids.size())
	elif Input.is_action_just_pressed("move_down") and ids.size() > 1:
		selected = (selected+1)%ids.size()
	elif Input.is_action_just_pressed("interact"):
		ex.equip_body_armour(ids[selected])

func title(id: String) -> String:
	return "No body armour" if id == Gear.NONE else Gear.BODY[id].name

func line(canvas: Node2D,x: int,y: int,message: String,size := 14,color := PALE) -> void:
	canvas.draw_string(ThemeDB.fallback_font,Vector2(x,y),message,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func paint(canvas: Node2D,ex: Expedition) -> void:
	var ids := ex.ledger.body_armour_ids()
	canvas.draw_rect(Rect2(0,0,640,360),Color(0.03,0.03,0.05,0.74))
	canvas.draw_rect(Rect2(48,34,544,292),Color("#241d22"))
	canvas.draw_rect(Rect2(48,34,544,292),Color("#8d6e59"),false)
	canvas.draw_rect(Rect2(52,38,536,284),Color("#4e3d37"),false)
	line(canvas,67,65,"FIELD PACK",24,GOLD)
	line(canvas,438,63,"I / R3  Close",14,MUTED)
	canvas.draw_rect(Rect2(65,77,510,1),Color("#675349"))
	line(canvas,67,105,"BODY ARMOUR",13,GOLD)
	for i in range(ids.size()):
		var y := 113+i*36
		var worn: bool = ids[i] == ex.ledger.data.body_armour
		canvas.draw_rect(Rect2(65,y,240,32),Color("#472e28") if i == selected else Color("#30252b"))
		if i == selected:
			canvas.draw_rect(Rect2(65,y,2,32),GOLD)
		if ids[i] != Gear.NONE:
			canvas.draw_texture(ARMOUR,Vector2(75,y+6),Color("#a5c5bc") if ids[i] == Gear.JACK else Color.WHITE)
		line(canvas,103,y+21,title(ids[i]),14)
		if worn:
			line(canvas,253,y+21,"WORN",10,GOLD)
	var id := ids[selected]
	canvas.draw_texture(AXE,Vector2(333,113))
	line(canvas,368,128,ex.ledger.equipped().label,14)
	canvas.draw_texture(SHIELD,Vector2(335,148))
	line(canvas,368,164,Fittings.label(ex.ledger.data.fitting),14)
	canvas.draw_texture(CUBE,Vector2(335,187))
	line(canvas,368,193,"Royal Forge Iron  %d" % ex.ledger.iron(),13)
	line(canvas,368,212,"Blacksteel  %d" % ex.ledger.blacksteel_stock(),13)
	canvas.draw_rect(Rect2(65,226,510,1),Color("#675349"))
	if id != Gear.NONE:
		var item: Dictionary = Gear.BODY[id]
		var less: bool = item.chip_reduction > 0
		line(canvas,67,249,"%s   •   %d %s damage through a normal guard" % [item.tier,absi(item.chip_reduction),"less" if less else "more"],14,GOLD)
		line(canvas,67,270,"Rolls cost %d %s stamina. Perfect guards are unchanged." % [absi(item.roll_cost),"less" if item.roll_cost < 0 else "more"],13,MUTED)
	else:
		line(canvas,67,249,"Stock protection   •   No extra roll cost",14,GOLD)
		line(canvas,67,270,"Fit armour at the forge, cleared Gate Court, or canal banks.",13,MUTED)
	var footer := "W / S or stick: Select   ·   E / B: Equip" if ex.armour_changes_safe() else "Fit armour at the forge, cleared Gate Court, or canal banks."
	if not ex.note.is_empty() and (ex.note.contains("checkpoint") or ex.note.contains("Checkpoint")):
		footer = ex.note
	line(canvas,67,303,footer,13,MUTED)
