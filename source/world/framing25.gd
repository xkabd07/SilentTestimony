extends RefCounted
# A camera move follows actual displacement on the floor. The first few
# centimetres are weight transfer. A change of facing alone is never a pan.
var aim=-1.
var pan_speed=.0
var pending=.0
var pause=.0
const FREE=28.
const ROOM=142.

func clear():
	pan_speed=.0
	aim=-1.
	pending=.0
	pause=.0

func follow(camera,actor,dx,width,span,dt,motion,detail=null):
	if not motion:
		clear()
		return actor
	if aim<.0 or absf((camera-actor)*width)>420.:
		pan_speed=.0
		aim=camera
		pending=.0
	if detail!=null:
		aim=actor+clampf((detail-actor)*width*.43,-105.,105.)/width
		pending=.0
	elif absf(dx)>.001:
		pause=.0
		if dx*pending<0.:pending=.0
		var travel=maxf(.0,absf(pending)+absf(dx)-FREE)
		pending=clampf(pending+dx,-FREE,FREE)
		if travel>.0:
			var extra=signf(dx)*travel
			var offset=(aim-actor)*width+extra
			# Ease into the look-ahead once, over distance. No separate
			# screen-space offset which would lead the camera on a reversal.
			offset=lerpf(offset,signf(dx)*span,1.-exp(-travel/275.))
			aim=actor+offset/width
	else:
		pause+=dt
		if pause>.08:pending=.0
	aim=clampf(aim,actor-ROOM/width,actor+ROOM/width)
	# Exact critically damped response for a held target. Stop at the
	# target on a reversal. A short tap alone can't start a pan.
	aim=clampf(aim,.0,1.)
	var error=(camera-aim)*width
	if absf(error)<.06:
		pan_speed=.0
		return aim
	if error*pan_speed>.0:pan_speed=.0
	var omega=15.5 if detail!=null else (21. if pause<.055 else 24.)
	var decay=exp(-omega*dt)
	var slope=pan_speed+omega*error
	var next_error=(error+slope*dt)*decay
	pan_speed=(pan_speed-omega*slope*dt)*decay
	if next_error*error<.0:
		pan_speed=.0
		return aim
	return clampf(aim+next_error/width,.0,1.)
