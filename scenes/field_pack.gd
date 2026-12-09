extends RefCounted
## Small pause overlay with one swappable equipment slot and bound progression materials.
const Clinic = preload("res://progression/clinic_kit.gd")
const Journal = preload("res://progression/contract_journal.gd")
const SCROLL = preload("res://art/vendor/spritecook/scroll.png")
const Fighter = preload("res://combat/fighter.gd")
const Gear = preload("res://progression/field_gear.gd")
const Discipline = preload("res://progression/discipline.gd")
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
var journey_page := false
var training_page := false
var journal_page := false
var journal_selection := 0
var training_selection := 0
var reset_pending := false
var clinic_page := false
var clinic_selection := 0

func start(ex: Expedition) -> void:
	open = true
	reset_pending = false
	journey_page = false
	training_page = false
	journal_page = false
	clinic_page = false
	clinic_selection = maxi(0,Clinic.CHOICES.find(ex.ledger.data.clinic_kit))
	selected = maxi(0,ex.ledger.body_armour_ids().find(ex.ledger.data.body_armour))

func input(ex: Expedition) -> void:
	if not training_page or Input.is_action_just_pressed("light") or Input.is_action_just_pressed("heavy") or Input.is_action_just_pressed("dodge") or Input.is_action_just_pressed("bell_dressing") or Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down") or Input.is_action_just_pressed("interact"):
		reset_pending = false
	if Input.is_action_just_pressed("dodge"):
		journey_page = not journey_page
		training_page = false
		journal_page = false
		clinic_page = false
		return
	if journey_page:
		return
	if Input.is_action_just_pressed("bell_dressing") and ex.ledger.data.triage_rescued:
		clinic_page = not clinic_page
		training_page = false
		journal_page = false
		return
	if Input.is_action_just_pressed("light"):
		clinic_page = false
		training_page = not training_page
		journal_page = false
		return
	if Input.is_action_just_pressed("heavy"):
		clinic_page = false
		journal_page = not journal_page
		training_page = false
		return
	if clinic_page:
		if Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down") or Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
			clinic_selection = 1-clinic_selection
		elif Input.is_action_just_pressed("interact"):
			ex.pack_clinic_kit(Clinic.CHOICES[clinic_selection])
		return
	if journal_page:
		var count := Journal.ids(ex.ledger.data).size()
		if Input.is_action_just_pressed("move_up"):
			journal_selection = posmod(journal_selection-1,count)
		elif Input.is_action_just_pressed("move_down"):
			journal_selection = (journal_selection+1)%count
		return
	if training_page:
		if Input.is_action_just_pressed("guard") and ex.at_forge and ex.ledger.data.discipline_mask != 0:
			if reset_pending:
				ex.reset_training()
				reset_pending = false
			else:
				reset_pending = true
		elif Input.is_action_just_pressed("move_up"):
			training_selection = posmod(training_selection-1,Discipline.IDS.size())
		elif Input.is_action_just_pressed("move_down"):
			training_selection = (training_selection+1)%Discipline.IDS.size()
		elif Input.is_action_just_pressed("interact"):
			ex.learn_discipline(Discipline.IDS[training_selection])
		return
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

## Use the same combat cost functions as the active fighter, without mutating it.
func stamina_comparison(ex: Expedition, armour_id: String) -> String:
	var data := ex.ledger.data
	var worn := Fighter.new(ex.ledger.equipped(),data.fitting,data.body_armour,data.discipline_mask,data.hero)
	var candidate := Fighter.new(ex.ledger.equipped(),data.fitting,armour_id,data.discipline_mask,data.hero)
	return "Stamina   Roll %d > %d   |   Heavy %d > %d   |   Guard¹ %d > %d" % [worn.dodge_cost(),candidate.dodge_cost(),worn.attack_cost(1),candidate.attack_cost(1),worn.normal_guard_cost(24),candidate.normal_guard_cost(24)]

func paint(canvas: Node2D,ex: Expedition) -> void:
	var ids := ex.ledger.body_armour_ids()
	canvas.draw_rect(Rect2(0,0,640,360),Color(0.03,0.03,0.05,0.74))
	canvas.draw_rect(Rect2(48,34,544,292),Color("#241d22"))
	canvas.draw_rect(Rect2(48,34,544,292),Color("#8d6e59"),false)
	canvas.draw_rect(Rect2(52,38,536,284),Color("#4e3d37"),false)
	line(canvas,67,65,"TRIP LOG" if journey_page else "NERA’S CLINIC" if clinic_page else ("JOURNAL" if journal_page else ("TRAINING" if training_page else "FIELD PACK")),24,GOLD)
	if journey_page:
		line(canvas,255,63,"SPACE / A  Pack   ·   I / R3  Close",12,MUTED)
		paint_journey(canvas,ex)
		return
	line(canvas,255,63,"J / X  %s   ·   K / Y  %s   ·   I / R3  Close" % ["Pack" if training_page else "Training","Pack" if journal_page else "Journal"],12,MUTED)
	canvas.draw_rect(Rect2(65,77,510,1),Color("#675349"))
	if clinic_page:
		paint_clinic(canvas,ex)
		return
	if journal_page:
		paint_journal(canvas,ex)
		return
	if training_page:
		paint_training(canvas,ex)
		return
	line(canvas,67,105,"BODY ARMOUR",13,GOLD)
	line(canvas,448,100,"SPACE / A  Trip log",11,MUTED)
	line(canvas,335,102,"%s   •   LEVEL %d" % [ex.ledger.Kit.NAMES[ex.ledger.data.hero].get_slice(" ",0).to_upper(),ex.ledger.level()],12,GOLD)
	for i in range(ids.size()):
		var compact := ids.size() > 4
		var y := 111+i*(16 if ids.size() > 6 else (19 if ids.size() > 5 else (22 if compact else 28)))
		var height := 15 if ids.size() > 6 else (18 if ids.size() > 5 else (20 if compact else 26))
		var worn: bool = ids[i] == ex.ledger.data.body_armour
		canvas.draw_rect(Rect2(65,y,240,height),Color("#472e28") if i == selected else Color("#30252b"))
		if i == selected:
			canvas.draw_rect(Rect2(65,y,2,height),GOLD)
		if ids[i] != Gear.NONE:
			var tint := Color("#d6a06d") if ids[i] == Gear.PLATE else (Color("#a5c5bc") if ids[i] in [Gear.JACK,Gear.COAT] else Color.WHITE)
			if ids.size() > 5:
				canvas.draw_texture_rect(ARMOUR,Rect2(75,y+1,mini(height-2,16),mini(height-2,16)),false,tint)
			else:
				canvas.draw_texture(ARMOUR,Vector2(75,y+(0 if compact else 3)),tint)
		line(canvas,103,y+height-(3 if ids.size() > 6 else 5),title(ids[i]),12 if ids.size() > 6 else 14)
		if worn:
			line(canvas,253,y+height-5,"WORN",10,GOLD)
	var id := ids[selected]
	canvas.draw_texture(AXE,Vector2(333,113))
	line(canvas,368,128,ex.ledger.equipped().label,14)
	canvas.draw_texture(SHIELD,Vector2(335,148))
	line(canvas,368,164,Fittings.label(ex.ledger.data.fitting),14)
	canvas.draw_texture(CUBE,Vector2(335,187))
	line(canvas,368,193,"Royal Forge Iron  %d" % ex.ledger.iron(),13)
	line(canvas,368,212,"Blacksteel  %d" % ex.ledger.blacksteel_stock(),13)
	if ex.ledger.data.triage_rescued:
		line(canvas,470,212,"CLINIC  C / L3",10,GOLD)
	elif ex.ledger.data.bell_restored and not ex.ledger.data.bell_dressing_used:
		line(canvas,490,212,"DRESSING C / L3",10,GOLD)
	canvas.draw_rect(Rect2(65,226,510,1),Color("#675349"))
	if id == Gear.HARNESS:
		line(canvas,67,249,"RARE  •  Heavy swings cost 6 less stamina.",14,GOLD)
		line(canvas,67,270,"Normal blocks cost up to 4 more. Rolls and parries unchanged.",13,MUTED)
	elif id == Gear.PLATE:
		line(canvas,67,249,"RARE  •  Normal blocks cost up to 5 less stamina.",14,GOLD)
		line(canvas,67,270,"Rolls cost 5 more stamina. Chip damage and parries unchanged.",13,MUTED)
	elif id == Gear.COAT:
		var coat: Dictionary = Gear.BODY[id]
		line(canvas,67,249,"%s  •  Evading a hit refunds %d stamina, once per roll." % [coat.tier,coat.evade_refund],14,GOLD)
		line(canvas,67,270,"Heavy swings cost %d more stamina. Empty rolls get no refund." % -coat.heavy_reduction,13,MUTED)
	elif id == Gear.MANTLE:
		line(canvas,67,249,"UNCOMMON  •  Heavy swings cost 3 less stamina.",14,GOLD)
		line(canvas,67,270,"Rolls cost 2 more stamina. Guard and light strikes are unchanged.",13,MUTED)
	elif id != Gear.NONE:
		var item: Dictionary = Gear.BODY[id]
		var less: bool = item.chip_reduction > 0
		line(canvas,67,249,"%s   •   %d %s damage through a normal guard" % [item.tier,absi(item.chip_reduction),"less" if less else "more"],14,GOLD)
		line(canvas,67,270,"Rolls cost %d %s stamina. Perfect guards are unchanged." % [absi(item.roll_cost),"less" if item.roll_cost < 0 else "more"],13,MUTED)
	else:
		line(canvas,67,249,"Stock protection   •   No extra roll cost",14,GOLD)
		line(canvas,67,270,"Fit armour at the forge, cleared Gate Court, or canal banks.",13,MUTED)
	line(canvas,67,287,stamina_comparison(ex,id),12,PALE)
	line(canvas,67,300,"¹ Normal block of a 24-damage hit. Perfect guards excluded.",10,MUTED)
	var footer := "W / S or stick: Select   ·   E / B: Equip" if ex.armour_changes_safe() else "Fit armour at the forge, cleared Gate Court, or canal banks."
	if not ex.note.is_empty() and (ex.note.contains("checkpoint") or ex.note.contains("Checkpoint")):
		footer = ex.note
	line(canvas,67,315,footer,12,MUTED)


func paint_clinic(canvas: Node2D,ex: Expedition) -> void:
	line(canvas,67,103,"ONE SHARED DOSE",13,GOLD)
	line(canvas,335,103,Clinic.status_label(ex.ledger.data),13,GOLD)
	for i in Clinic.CHOICES.size():
		var id: String = Clinic.CHOICES[i]
		var x := 65+i*255
		var selected_choice := i == clinic_selection
		var tone := Color("#e0ae8c") if id == Clinic.WRAP else Color("#bad2af")
		canvas.draw_rect(Rect2(x,115,246,85),Color("#49362f") if selected_choice else Color("#332a2c"))
		canvas.draw_rect(Rect2(x,115,246,85),tone if selected_choice else Color("#675349"),false)
		canvas.draw_texture(CUBE,Vector2(x+10,126),tone)
		line(canvas,x+36,145,Clinic.LABEL[id],19,tone)
		var effect := "Restores up to %d %s" % [Clinic.AMOUNT[id],"health" if id == Clinic.WRAP else "stamina"]
		line(canvas,x+13,170,effect,14)
		if id == ex.ledger.data.clinic_kit:
			line(canvas,x+13,187,"PACKED",11,GOLD)
	canvas.draw_rect(Rect2(65,211,510,1),Color("#675349"))
	line(canvas,67,235,"Refills after the Ash General and Ancient Warden fights.",14,GOLD)
	line(canvas,67,256,"C / L3 in the field uses the kit, then falls back to a Bell dressing.",12,PALE)
	line(canvas,67,278,"Change treatment at Ironhold. Swapping does not refill it.",13,MUTED)
	var message := "A / D or stick: Select   ·   E / B: Pack   ·   C / L3: Back" if ex.at_forge else "Return to Ironhold’s First Forge to change treatment.   ·   C / L3: Back"
	if not ex.note.is_empty():
		message = ex.note
	line(canvas,67,305,message,12,MUTED)

static func journal_range(count: int, selection: int) -> Vector2i:
	var first := clampi(selection-5,0,maxi(0,count-6))
	return Vector2i(first,mini(first+6,count))

func paint_journal(canvas: Node2D,ex: Expedition) -> void:
	var data := ex.ledger.data
	var entries := Journal.ids(data)
	journal_selection = clampi(journal_selection,0,entries.size()-1)
	line(canvas,67,103,"IRONHOLD NOTICE BOARD" if ex.at_forge else "EXPEDITION NOTES",13,GOLD)
	var visible := journal_range(entries.size(),journal_selection)
	if entries.size() > 6:
		line(canvas,501,103,"%d / %d" % [journal_selection+1,entries.size()],11,MUTED)
	for i in range(visible.x,visible.y):
		var record := Journal.entry(entries[i],data)
		var compact := entries.size() > 4
		var tight := entries.size() > 5
		var height := 17 if tight else (21 if compact else 26)
		var y := 111+(i-visible.x)*(19 if tight else (23 if compact else (28 if entries.size() > 3 else 34)))
		var state: String = record.state
		canvas.draw_rect(Rect2(65,y,510,height),Color("#4d352a") if i == journal_selection else Color("#32292a"))
		if i == journal_selection:
			canvas.draw_rect(Rect2(65,y,2,height),GOLD)
		var ink := Color("#9d8d82") if state == "LOCKED" else Color.WHITE
		if tight:
			canvas.draw_texture_rect(SCROLL,Rect2(77,y,15,17),false,ink)
		else:
			canvas.draw_texture(SCROLL,Vector2(77,y+(1 if compact else 3)),ink)
		line(canvas,110,y+height-5,record.title,13 if tight else 14,MUTED if state == "LOCKED" else PALE)
		line(canvas,464,y+height-6,state,11,Color("#b3c8a1") if state == "DONE" else (MUTED if state == "LOCKED" else GOLD))
	var chosen := Journal.entry(entries[journal_selection],data)
	canvas.draw_rect(Rect2(65,226,510,1),Color("#675349"))
	line(canvas,67,250,chosen.first,14,GOLD)
	line(canvas,67,271,chosen.second,13,PALE)
	line(canvas,67,304,"W / S or stick: Read   ·   Optional jobs never block the main route",13,MUTED)


func paint_training(canvas: Node2D,ex: Expedition) -> void:
	var level := ex.ledger.level()
	var xp := ex.ledger.experience()
	var next := Discipline.cost_to_level(level+1)
	var base := Discipline.cost_to_level(level)
	var points := ex.ledger.training_points()
	line(canvas,67,104,"LEVEL %d   •   %d XP" % [level,xp],15,GOLD)
	line(canvas,365,104,"%d training %s" % [points,"point" if points == 1 else "points"],14,GOLD)
	canvas.draw_rect(Rect2(67,113,505,5),Color("#493530"))
	var fill := 505.0 if level >= Discipline.CAP else 505.0*clampf(float(xp-base)/float(next-base),0.0,1.0)
	canvas.draw_rect(Rect2(67,113,roundi(fill),5),Color("#c28d60"))
	var first := clampi(training_selection-5,0,maxi(0,Discipline.IDS.size()-6))
	for i in range(first,mini(first+6,Discipline.IDS.size())):
		var id: int = Discipline.IDS[i]
		var y := 126+(i-first)*22
		var learned := (int(ex.ledger.data.discipline_mask) & id) != 0
		canvas.draw_rect(Rect2(67,y,505,20),Color("#472e28") if i == training_selection else Color("#30252b"))
		if i == training_selection:
			canvas.draw_rect(Rect2(67,y,2,20),GOLD)
		var badge := [SHIELD,ARMOUR,AXE,AXE,ARMOUR,ARMOUR,SHIELD,CUBE][i] as Texture2D
		canvas.draw_texture(badge,Vector2(78,y+2))
		line(canvas,110,y+16,Discipline.details(id,ex.ledger.data.hero)[0],15)
		var unlocked := Discipline.unlocked(id,ex.ledger.data.hero,ex.ledger.data.discipline_mask)
		line(canvas,450,y+16,"LEARNED" if learned else ("1 POINT" if unlocked else "LOCKED"),12,GOLD if learned else MUTED)
	line(canvas,497,103,"%d/%d" % [training_selection+1,Discipline.IDS.size()],11,MUTED)
	var selected: int = Discipline.IDS[training_selection]
	line(canvas,67,271,Discipline.details(selected,ex.ledger.data.hero)[1],14,PALE)
	var footer := "W / S or stick: Select   ·   E / B: Learn at the forge" if ex.at_forge else "Train with the smith at Ironhold."
	if not Discipline.unlocked(selected,ex.ledger.data.hero,ex.ledger.data.discipline_mask):
		footer = "First learn "+Discipline.details(Discipline.required(selected,ex.ledger.data.hero),ex.ledger.data.hero)[0]+"."
	elif int(ex.ledger.data.discipline_mask) == Discipline.ALL:
		footer = "All current techniques learned."
	elif points == 0:
		footer = "Earn more XP from new victories, discoveries and rescues."
	if not ex.note.is_empty() and (ex.note.contains("checkpoint") or ex.note.contains("Checkpoint")):
		footer = ex.note
	if ex.at_forge and ex.ledger.data.discipline_mask != 0:
		line(canvas,67,289,"L / LB again: Reset all and refund %d points" % Discipline.invested(ex.ledger.data.discipline_mask) if reset_pending else "L / LB: Respec training (free)",12,GOLD)
	line(canvas,67,310,footer,13,MUTED)

func paint_journey(canvas: Node2D,ex: Expedition) -> void:
	var times: Array = ex.ledger.data.journey_ms
	var timer = ex.ledger.Journey
	canvas.draw_rect(Rect2(65,77,510,1),Color("#675349"))
	line(canvas,67,103,"CAMPAIGN TIME  •  "+timer.label(timer.elapsed(times)),16,GOLD)
	line(canvas,67,126,"Partial log: earlier play on this save was not tracked." if ex.ledger.data.journey_partial else "Counts active play since this expedition began.",12,MUTED)
	for i in range(times.size()):
		var col := 0 if i < 5 else 1
		var x := 67+col*257
		var y := 152+(i if col == 0 else i-5)*23
		canvas.draw_rect(Rect2(x-2,y-15,240,21),Color("#30252b"))
		line(canvas,x+4,y,timer.LABELS[i],13,PALE)
		line(canvas,x+168,y,timer.label(int(times[i])) if times[i] > 0 else "-",13,GOLD)
	line(canvas,67,282,"Stops after the ending and skips long idle periods and practice trials.",12,MUTED)
	line(canvas,67,303,"Saved with checkpoints. Local only. No timings are sent.",12,MUTED)
