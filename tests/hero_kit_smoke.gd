extends SceneTree
const Fighter = preload("res://combat/fighter.gd")
const Kit = preload("res://combat/hero_kit.gd")
const Lab = preload("res://scenes/forge_lab.tscn")
const VANGUARD = preload("res://combat/vanguard.tres")
const BREAKER = preload("res://combat/berserker.tres")
const RUNE = preload("res://combat/guardian.tres")
var good := 0
var bad := 0

func check(ok: bool, label: String) -> void:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: "+label)

func _initialize() -> void:
	run.call_deferred()

func swing(f: Fighter, power: int) -> void:
	while f.phase != Fighter.Phase.IDLE:
		f.step()
	for i in range(300):
		f.step()
	f.aim(Vector2.RIGHT)
	f.attack(power)
	for i in range(f.profile.timings(power).x):
		f.step()

func select_next() -> void:
	Input.action_press("switch_profile")
	for i in range(2):
		await physics_frame
	Input.action_release("switch_profile")
	await physics_frame

func run() -> void:
	var d := Fighter.new(BREAKER,Fighter.Fittings.NONE,Fighter.Gear.NONE,0,Kit.DURGAN)
	swing(d,0)
	check(d.strike(Vector2(-40,0),1) == 0 and d.kit.fury == 0,"swinging at empty air does not build Fury")
	check(d.strike(Vector2(40,0),1) == 23 and d.kit.fury == 1,"real light contact builds the first charge")
	check(d.strike(Vector2(45,0),2) == 23 and d.strike(Vector2(40,0),1) == 0 and d.kit.fury == 1,"one charge per swing, not per hitbox")
	check(d.take_damage(12,Vector2.RIGHT) == "hit" and d.kit.fury == 2,"unblocked weapon blow builds Fury")
	d.take_damage(12,Vector2.ZERO)
	check(d.kit.fury == 2,"floor hazards do not fuel retaliation")
	swing(d,0)
	d.strike(Vector2(40,0),1)
	check(d.kit.fury == Kit.FULL_FURY,"third light contact reaches Full Fury")
	swing(d,1)
	check(d.strike(Vector2(78,0),1) == 0 and d.kit.fury == Kit.FULL_FURY,"heavy whiff does not consume Full Fury")
	check(d.strike(Vector2(65,0),1) == BREAKER.heavy.w+Kit.FURY_BONUS and d.kit.fury == 0,"actual heavy contact cashes in Full Fury")
	check(d.strike(Vector2(65,0),2) == BREAKER.heavy.w,"secondary target does not get the spent bonus")
	var t := Fighter.new(RUNE,Fighter.Fittings.NONE,Fighter.Gear.NONE,0,Kit.THRAIN)
	swing(t,0)
	t.strike(Vector2(40,0),1)
	check(not t.kit.ward,"light attacks do not inscribe the ward")
	swing(t,1)
	check(t.strike(Vector2(60,0),1) == RUNE.heavy.w and t.kit.ward,"heavy contact inscribes the ward")
	t.take_damage(14,Vector2.ZERO)
	check(t.hp == 86 and t.kit.ward,"ground damage does not consume or benefit from the weapon ward")
	t.take_damage(14,Vector2.RIGHT)
	check(t.hp == 80 and not t.kit.ward,"ward mitigates eight from one unguarded blow")
	t.take_damage(14,Vector2.RIGHT)
	check(t.hp == 66,"ward cannot mitigate the next hit without a new inscription")
	swing(t,1)
	t.strike(Vector2(55,0),1)
	while t.phase != Fighter.Phase.IDLE:
		t.step()
	t.guard(true)
	check(t.take_damage(14,Vector2.RIGHT) == "perfect" and t.kit.ward and t.hp == 66,"perfect guard preserves the stored ward")
	var b := Fighter.new(VANGUARD)
	swing(b,1)
	check(b.strike(Vector2(60,0),1) == VANGUARD.heavy.w and not b.kit.ward and b.kit.fury == 0,"Borin’s normal stock attack is unchanged")
	var lab := Lab.instantiate()
	root.add_child(lab)
	await physics_frame
	check(lab.fighter.kit.id == Kit.BORIN,"lab opens on stock Borin")
	await select_next()
	check(lab.selected == 1 and lab.fighter.kit.id == Kit.DURGAN and lab.fighter.profile == BREAKER,"actual class swap selects Durgan’s hammer and Fury")
	lab.fighter.kit.fury = Kit.FULL_FURY
	await select_next()
	check(lab.selected == 2 and lab.fighter.kit.id == Kit.THRAIN and not lab.fighter.kit.ward and lab.fighter.kit.fury == 0,"class changes do not transfer transient resources")
	await select_next()
	check(lab.selected == 0 and lab.fighter.kit.id == Kit.BORIN,"the rotate action returns to Borin")
	lab.queue_free()
	await process_frame
	print("Hero kits: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))
