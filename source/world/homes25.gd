extends "res://ui/ink.gd"

# The same two shots are reachable through the album and the two endings.
# The chapter clock is authoritative, no autonomous looping on a held line.
const GALLEY="radish25"
const MOVING="bookmove25"
const EDGE=Color("504359")
const LIP=Color("ead6ce")
var at=Vector3.ZERO
var yaw=.0

func panel(name,index,zoom=1.,anchor=Vector2(.5,.5),lower=false):
	var tex=g.tex(name)
	var half=Vector2(tex.get_size().x*.5,floorf(tex.get_size().y*.5))
	var xy=half*Vector2(index%2,floori(index/2.))+Vector2(4,4)
	var usable=half-Vector2(8,8)
	var src=usable/zoom
	var top=-108. if lower else 0.
	var clip=Rect2(xy+(usable-src)*anchor,src)
	image_part(name,clip,Rect2(0.,top,W,H))
	if name=="redwork23":g.stage.acting.insert_face(name,clip,Rect2(0.,top,W,H))
	if lower:rect(.0,H+top,W,-top,DEEP)

func meal(n,t):
	if n<8:
		panel(GALLEY,0,1.+.027*smoothstep(.0,3.,t),Vector2(.52,.48))
		g.stage.drizzle(Rect2(245,0,456,193),34,.62,.66)
		g.stage.steam(Vector2(259,639))
	elif t<.34:
		panel(GALLEY,0,1.67,Vector2(.47,1.),true)
	elif t<.90:
		# Cut across the axis of the spoon, never mirror the hand.
		panel(GALLEY,2,1.02+.055*smoothstep(.34,.9,t),Vector2(.47,.82),true)
	elif t<2.14 or not g.cfg.motion:
		panel("redwork23",3,1.085-.084*smoothstep(.9,2.14,t),Vector2(.56,1.),true)
	else:
		panel(GALLEY,3,1.01+.024*smoothstep(2.14,5.,t),Vector2(.63,.33))
		g.stage.drizzle(Rect2(140,0,313,235),28,.62,.66)

func project(x,y,z):
	var v=at+Vector3(x,y,z).rotated(Vector3.UP,yaw)
	return Vector2(800.,153.)+Vector2(v.x,.472-v.y)*1790./v.z

func panel_edge(a,b,c,w=1.6):
	g.draw_line(a,b,c,w,true)

func tray(h,hx,hz):
	return [project(-hx,h,-hz),project(hx,h,-hz),project(hx,h,hz),project(-hx,h,hz)]

func sides(bottom,top,col,shade):
	for k in [0,1]:
		var j=k+1
		var face=col if k==0 else shade
		var points=PackedVector2Array([bottom[k],bottom[j],top[j],top[k]])
		var colors=PackedColorArray([face*Color("e2dbe9"),face*Color("ded7e6"),face,face.lerp(Color("ffe5cb"),.17)])
		g.draw_polygon(points,colors)
		panel_edge(bottom[k],top[k],EDGE,2.3)
		panel_edge(bottom[k],bottom[j],EDGE,2.1)
		panel_edge(top[k],top[j],EDGE,2.)
	panel_edge(bottom[2],top[2],EDGE,1.9)

func lettering(origin,x_axis,y_axis):
	g.draw_set_transform_matrix(Transform2D(x_axis,y_axis,origin))
	txt("常用书",0,0,42,Color("443752"),"serif")
	g.draw_set_transform(Vector2.ZERO)

func carton(t):
	# A sliding, closed box, not an open carton in the reverse angle.
	# Motion is in metres on a common ground plane. The short push ends
	# just off camera. Friction brings the crate to rest short of the toes.
	var u=clampf(t/1.28,.0,1.)
	var d=(1.-u)*(1.-u)
	at=Vector3(-.086-1.195*d,.0,1.706+.094*d)
	yaw=.31-.148*d
	var base=tray(.0,.233,.162)
	var rim=tray(.231,.233,.162)
	var band=tray(.222,.239,.168)
	var lid=tray(.259,.239,.168)
	for k in 7:
		var dark=Vector2(4.+k*2.,2.+k)
		var ray=Vector2(.132,.037)*1050.
		var shade=[base[0]-dark,base[1]+dark,base[1]+ray+dark,base[2]+ray+dark,base[3]-dark]
		poly(shade,fade(Color("37233f"),.078))
	for k in 5:
		var pad=tray(-.002*k,.233+.003*k,.162+.002*k)
		poly(pad,fade(Color("251935"),.16))
	sides(base,rim,Color("c0aaba"),Color("907d96"))
	# Warm reflection from the port opening and the occlusion under the lid.
	var lit=Color("ffce99")
	panel_edge(base[0]+Vector2(2.,-2.),rim[0]+Vector2(2.,0.),lit,2.4)
	for edge_index in [0,1]:
		var face=[rim[edge_index],rim[edge_index+1]]
		for j in [edge_index+1,edge_index]:face.append(rim[j].lerp(base[j],.116))
		poly(face,fade(Color("412a4e"),.24))
	poly([project(-.23,.215,-.162),project(-.119,.215,-.162),project(-.231,.075,-.162)],fade(lit,.22))
	panel_edge(base[0]+Vector2(.0,-4.),base[1]+Vector2(.0,-4.),Color("bd9da3"),1.7)
	for side in [-1,1]:
		var crease=project(.166*side,.157,-.162)
		panel_edge(crease,project(.231*side,.22,-.162),Color("887585"),1.6)
		panel_edge(crease,project(.166*side,.0,-.162),Color("9f8c9b"))
		panel_edge(crease+Vector2(2,0),project(.166*side,.0,-.162)+Vector2(2,0),Color("dbc1bf"),1.6)
	for zz in [-.16,.16]:
		var crease=project(.233,.158,zz*.67)
		panel_edge(crease,project(.233,.22,zz),Color("53415c"),1.6)
		panel_edge(crease,project(.233,.0,zz*.67),Color("796578"),1.7)
	# Die-cut grip and its return lip.
	var o=project(-.004,.164,-.162)
	var u_axis=(project(.076,.164,-.162)-o)/80.
	var v_axis=(project(-.004,.124,-.162)-o)/40.
	g.draw_set_transform_matrix(Transform2D(u_axis,v_axis,o))
	for j in 3:
		var pen=[Color("efd9c7"),EDGE,Color("382b40")][j]
		g.draw_line(Vector2(-40.,2.-j),Vector2(40.,2.-j),pen,27.-j*2.,true)
		for i in [-1.,1.]:disc(i*40.,2.-j,13.5-j,pen)
	g.draw_set_transform(Vector2.ZERO)
	sides(band,lid,Color("dbc8ca"),Color("ad99ad"))
	g.draw_polygon(PackedVector2Array(lid),PackedColorArray([Color("ffe5c8"),Color("d2becb"),Color("b9aabe"),Color("f8dfcc")]))
	for i in 4:panel_edge(lid[i],lid[(i+1)%4],LIP if i==0 else EDGE,2.)
	panel_edge(lid[3]+Vector2(1,1),lid[0],Color("f7d09a"),3.)
	panel_edge(lid[0],lid[1],Color("fff4d7"),2.4)
	var label=tray(.26,.115,.065)
	poly(label,Color("fff2df"))
	for i in 4:panel_edge(label[i],label[(i+1)%4],Color("ba978f"),1.3)
	var start=project(-.056,.26,-.018)
	lettering(start,(project(.056,.26,-.018)-start)/126.,(start-project(-.056,.26,.033))/42.)

func keys(n,t):
	if n==7:
		if t<1.12:
			panel("satchel23",3,1.+.043*smoothstep(.0,1.12,t),Vector2(.64,.465))
		elif t<1.96:
			panel(MOVING,0,1.19-.15*smoothstep(1.12,1.96,t),Vector2(.52,.65),true)
		else:
			panel(MOVING,1,1.035+.055*smoothstep(1.96,5.84,t),Vector2(.85,.86))
	else:
		if t<1.87:
			panel(MOVING,2,1.,Vector2(.5,.5),true)
			if t>.49:
				# Pen tip is at x=504 on the lower-left animation cel.
				lettering(Vector2(844.,653.),Vector2(.842,.054),Vector2(-.429,.471))
		else:
			draw_tex("entryfeet25",.0,.0,W,H)
			carton(t-1.87)

func scene(id,n,t):
	if id=="cg_lastmeal":meal(n,t if g.cfg.motion else 1.65)
	elif id=="cg_home":keys(n,t if g.cfg.motion else 4.)
