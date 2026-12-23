extends RefCounted
# Distances in millimetres in the actor's local sagittal plane.
# The floor is y=0. Joint lengths never depend on camera scale.
const H=1746.
const UPPER=274.
const LOWER=241.
const PALM=133.
const OPEN_PALM=145.
const BASE=-925.
const LOOK=["rlglass","window","e_door","e_back","e_return"]
static func consider(id):
	return id.trim_prefix("inspect_") in LOOK

static func spacing(id):
	var obj=id.trim_prefix("inspect_")
	if obj in ["seal","body","ledger_ship","ledger_lu","bag","read_dental"]:return 29.
	if obj in ["boots","palm","heater","leak","homebook","chair"]:return 5.
	if obj.begins_with("e_"):return 13.
	return 18.

static func style(which):
	if which=="sleeprig":return Vector2(-91.,-425.)
	if which=="trig":return Vector2(-32.,-410.)
	return Vector2(-28.,-406.)

static func posture(height,which,id=""):
	# Tall targets are observed from below with the shoulder lifted.
	# Mid-height targets use a hip hinge. A deep knee fold is reserved
	# for details below the shin. Keep the heel directly under the pelvis.
	var normalized=clampf(height/H,.0,1.09)
	var bend=clampf((.565-normalized)/.495,.0,1.)
	var deep=1.-smoothstep(.04,.205,normalized)
	var overhead=smoothstep(.74,.988,normalized)
	var rotation=.178+.562*bend+.235*deep-.208*overhead
	var sink=466.*bend+131.*deep-12.*overhead
	var shift= -15.-76.*bend+17.*deep+26.*overhead
	if which=="sleeprig" and id.trim_prefix("inspect_")=="homebook":
		# Keep the wrist clear of the low ceramic reader.
		rotation+=.149
		sink+=43.
		shift-=13.
	var joint=style(which).rotated(rotation)+Vector2(24.*overhead,-33.*overhead)
	var pelvis=Vector2(shift,BASE+sink)
	return [pelvis,rotation,joint,bend,deep,overhead]

static func distance_to_prop(y,which,id):
	if consider(id):return .289
	if which=="sleeprig" and id.trim_prefix("inspect_")=="homebook":return 422./H
	var pose=posture(y,which,id)
	var pivot=pose[0]+pose[2]
	var dy=-y-pivot.y
	var reach=(OPEN_PALM if which=="sleeprig" else PALM)+spacing(id)
	# Reserve a little flexion so straightening the forearm does not
	# pop the elbow when the viewer changes angle during the last step.
	var aim=reach+426.+48.*pose[3]
	var dx=sqrt(maxf(128.*128.,aim*aim-dy*dy))
	var x=clampf(pivot.x+dx,238.,665.)
	return x/H

# The bare wrist has no gauntlet to hide an excessive bend. Solve with
# the finger pad and radius as a rigid pair, then bend the elbow. The
# requested point and arm lengths stay unchanged at all camera scales.
static func open_hand(dst,anchor,id):
	var delta=dst-anchor
	var d=delta.length()-spacing(id)
	var wrist=.14 if id.trim_prefix("inspect_") in ["homebook","leak"] else .22
	var fore=LOWER+OPEN_PALM*cos(wrist)
	var tip=OPEN_PALM*sin(wrist)
	var second=sqrt(fore*fore+tip*tip)
	var reach=clampf(d,absf(UPPER-second)+.5,UPPER+second-.5)
	var flex=acos(clampf((reach*reach-UPPER*UPPER-second*second)/(2.*UPPER*second),-1.,1.))
	var offset=atan2(second*sin(flex),UPPER+second*cos(flex))
	var first=wrapf(delta.angle()-PI*.5+offset,-PI,PI)
	return Vector3(first,-flex-atan2(tip,fore),wrist)

static func solve(dst,anchor,which,id):
	if which=="sleeprig":return open_hand(dst,anchor,id)
	var arm=dst-anchor
	var direction=arm.normalized()
	var fingers=(OPEN_PALM if which=="sleeprig" else PALM)
	var lean=clampf(arm.length()-fingers-spacing(id),128.,UPPER+LOWER-1.8)
	# Elbow trails the hand. Align fingers to the surface normal in
	# the work plane. Never compensate by stretching a forearm.
	var flex=acos(clampf((lean*lean-UPPER*UPPER-LOWER*LOWER)/(2.*UPPER*LOWER),-1.,1.))
	var offset=atan2(LOWER*sin(flex),UPPER+LOWER*cos(flex))
	var humerus=wrapf(direction.angle()-PI*.5+offset,-PI,PI)
	var wrist=clampf(flex-offset,-.08,.86)
	return Vector3(humerus,-flex,wrist)

static func fingertip(anchor,m,which):
	var elbow=anchor+Vector2.DOWN.rotated(m.x)*UPPER
	var hand=elbow+Vector2.DOWN.rotated(m.x+m.y)*LOWER
	return hand+Vector2.DOWN.rotated(m.x+m.y+m.z)*(OPEN_PALM if which=="sleeprig" else PALM)

