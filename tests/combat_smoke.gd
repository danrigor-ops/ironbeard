extends SceneTree
const Fighter = preload("res://combat/fighter.gd")
const Axe = preload("res://combat/vanguard.tres")
const Hammer = preload("res://combat/berserker.tres")
const Rune = preload("res://combat/guardian.tres")
var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		printerr("FAIL: " + label)
		failed += 1
	else:
		passed += 1

func _initialize() -> void:
	var f := Fighter.new(Axe)
	f.aim(Vector2.RIGHT)
	check(f.attack(0) and f.stamina == 86,"attack pays resource immediately")
	check(not f.attack(1) and f.strike(Vector2.RIGHT*20,0) == 0,"wind-up commits and cannot hit")
	for i in range(Axe.light.x): f.step()
	check(f.phase == Fighter.Phase.ACTIVE,"exact wind-up boundary")
	check(f.strike(Vector2.LEFT*12,1) == 0,"no reverse hit")
	check(f.strike(Vector2.RIGHT*52,1) == 0,"out-of-reach attack fails")
	check(f.strike(Vector2.RIGHT*35,1) == 16 and f.strike(Vector2.RIGHT*35,1) == 0,"one successful hit per swing and target")
	check(f.strike(Vector2.RIGHT*36,2) == 16,"different target can get hit")
	for i in range(Axe.light.y): f.step()
	check(f.phase == Fighter.Phase.RECOVERY and not f.dodge(Vector2.UP),"recovery is committed")
	for i in range(Axe.light.z-6): f.step()
	check(not f.attack(1) and f.buffered == 1,"late recovery accepts a buffer")
	for i in range(6): f.step()
	check(f.phase == Fighter.Phase.WINDUP and f.power == 1 and f.stamina == 59,"buffered heavy starts once")
	var g := Fighter.new(Axe)
	g.aim(Vector2.RIGHT)
	g.guard(true)
	check(g.take_damage(30,Vector2.RIGHT) == "perfect" and g.hp == 100,"timed front block negates hit")
	for i in range(Fighter.PARRY_TICKS): g.step()
	g.guard(true)
	check(g.take_damage(30,Vector2.RIGHT) == "blocked" and g.hp == 94 and g.stamina == 85,"holding block doesn't renew the perfect window")
	check(g.take_damage(20,Vector2.LEFT) == "hit" and g.hp == 74,"rear hit bypasses guard")
	g.stamina = 0
	check(g.take_damage(20,Vector2.RIGHT) == "hit" and g.phase == Fighter.Phase.IDLE,"guard breaks without stamina")
	check(not g.dodge(Vector2.UP),"no free dodge at zero stamina")
	var d := Fighter.new(Rune)
	check(d.dodge(Vector2.DOWN) and d.take_damage(12,Vector2.DOWN) == "hit","dodge has startup before safety")
	d.step()
	d.step()
	check(d.take_damage(12,Vector2.DOWN) == "evaded","dodge active window evades hit")
	for i in range(8): d.step()
	check(d.take_damage(12,Vector2.DOWN) == "hit","dodge recovery can be punished")
	for i in range(8): d.step()
	check(d.phase == Fighter.Phase.IDLE,"dodge recovers on time")
	check(Hammer.heavy.x > Axe.heavy.x and Hammer.heavy.w > Axe.heavy.w and Hammer.arc_cosine.y > Axe.arc_cosine.y,"hammer trades startup and coverage for impact")
	check(Rune.heavy.y > Axe.heavy.y and Rune.stamina_cost.x < Axe.stamina_cost.x,"rune profile has different timing and costs")
	print("Combat model: %d passed, %d failed" % [passed,failed])
	quit(int(failed > 0))
