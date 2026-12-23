extends "res://ui/ink.gd"
# Every angle is an independently drawn cel. Never swap the fastening
# shoulder or the hairpin by flipping a directional view.
var series={}
func _init(game):
	super(game)
	series=g.files.read_json("res://data/pivots.json")

func angle_index(rig,facing):
	if rig.at_rest>=0 and rig.depth_sign==0 and rig.flip_time<=.0:return rig.at_rest
	if rig.depth_sign!=0:
		var centre=7 if rig.depth_sign>0 else 2
		if rig.depth_still>.031:return centre
		var beat=int(floor((rig.depth_steps+38.)/277.))%4
		return centre+[-1,0,1,0][beat]
	var u=1.-rig.flip_time/rig.PIVOT
	# A pivot interrupted at the outer angle stays on that cel when
	# reversed. A single frame of profile here would switch limbs twice.
	if u>.936 and rig.was_walking:return -1
	if u>.338 and u<.642:return 7 if rig.back_angle else 2
	var side=rig.old_facing if u<.5 else facing
	if rig.back_angle:return 5 if side<0 else 9
	return 4 if side<0 else 0

func render(rig,feet,height,shade,dir_):
	if not series.has(rig.rig_id):return ""
	var idx=angle_index(rig,dir_)
	if idx<0:return ""
	var key=series[rig.rig_id][idx]
	var atlas=g.tex(key[0])
	if not atlas:return ""
	var src=Rect2(key[1],key[2],key[3],key[4])
	var scale_=height/float(key[7])
	var anchor=Vector2(key[5],key[6])
	var pivot=feet
	if rig.depth_sign!=0:
		var sway=sin(TAU*rig.depth_steps/1108.)*(1.-smoothstep(.0,.217,rig.depth_still))
		pivot.x+=.011*height*sway
	elif rig.flip_time>0.:
		var progress=rig.flip_time/rig.PIVOT
		pivot.x+=height*.013*sin(TAU*progress)*dir_
	# Pelvis and soles are measured once per original cel. Scaling is
	# uniform in both axes and determined solely by depth + camera zoom.
	var dest=Rect2((pivot+(src.position-anchor)*scale_).round(),src.size*scale_)
	for foot in [-1.,1.]:
		var dz=.028 if idx in [0,4,5,9] else .046
		var at=feet+Vector2(foot*height*dz,.0)
		g.draw_set_transform(at,.0,Vector2(1.,.185))
		g.draw_circle(Vector2.ZERO,height*.055,fade(DEEP,.45),true,-1,true)
	g.draw_set_transform(Vector2.ZERO)
	g.draw_texture_rect_region(atlas,dest,src,shade,false,true)
	return rig.rig_id+"_"+str(idx)

