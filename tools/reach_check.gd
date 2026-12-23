extends SceneTree
const Reach=preload("res://world/reach.gd")
func _init():
	var peak=0.
	var mean=.0
	var n=0
	var worst=""
	var saturated=0
	var collision=0
	for rig in ["sleeprig","homerig","articulation","trig","jrig"]:
		for id in ["chair","e_obs0","body"]:
			for i in range(0,1061):
				var y=Reach.H*i*.001
				var pos=Reach.posture(y,rig)
				var anchor=pos[0]+pos[2]
				var x=Reach.distance_to_prop(y,rig,id)*Reach.H
				var target=Vector2(x,-y)
				var motion=Reach.solve(target,anchor,rig,id)
				var point=Reach.fingertip(anchor,motion,rig)
				var dist=point.distance_to(target)
				var diff=absf(dist-Reach.spacing(id))
				assert(motion.is_finite() and point.is_finite())
				if diff>peak:
					worst="%s %s %.1f  offset %.1f  end %.1f  %.1f deg"%[rig,id,y,x,dist,rad_to_deg(motion.y)]
					peak=diff
				mean+=diff
				if motion.y>-.23:saturated+=1
				if (target-point).dot(target-anchor)<-0.01:collision+=1
				n+=1
	print("REACH ",n," poses / max err ",peak," mm at ",worst," mean ",mean/n," / saturated ",saturated," through ",collision)
	quit(1 if peak>12. or collision>0 else 0)
