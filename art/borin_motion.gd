extends RefCounted
## Row selection is presentation-only. The fighter stays authoritative for contact.
const Fighter = preload("res://combat/fighter.gd")
const CELL := 72
enum Pose { IDLE, STRIDE_A, STRIDE_B, GUARD, WINDUP, SWING, RECOVER }
const WALK := [Pose.STRIDE_A,Pose.IDLE,Pose.STRIDE_B,Pose.IDLE]

static func column(facing: Vector2) -> int:
	if absf(facing.x) > absf(facing.y):
		return 3 if facing.x > 0.0 else 1
	return 2 if facing.y < 0 else 0

static func row(fighter: Fighter, moving: bool, steps: int) -> int:
	match fighter.phase:
		Fighter.Phase.GUARD: return Pose.GUARD
		Fighter.Phase.WINDUP: return Pose.WINDUP
		Fighter.Phase.ACTIVE: return Pose.SWING
		Fighter.Phase.RECOVERY:
			return Pose.RECOVER if fighter.tick < maxi(1,fighter.current.z-4) else Pose.IDLE
		Fighter.Phase.DODGE: return Pose.STRIDE_B if fighter.dodge_age < 9 else Pose.STRIDE_A
		_: return WALK[posmod(steps/5,WALK.size())] if moving else Pose.IDLE

static func frame(fighter: Fighter, moving: bool, steps: int) -> Rect2:
	return Rect2(column(fighter.facing)*CELL,row(fighter,moving,steps)*CELL,CELL,CELL)

static func arc_endpoints(fighter: Fighter) -> Vector2:
	var half_angle := acos(fighter.profile.arc_cosine[fighter.power])
	var facing := fighter.facing.angle()
	return Vector2(facing-half_angle,facing+half_angle)
