extends "res://world/binder.gd"
# The tool stays in the same local coordinates when moving from the drawer
# to a hand. Only the pads move under pressure; the pin cannot project.
const AT=Vector2(660.,459.)
const ANG=-.164
const SLOT=253.
const REACH=Vector2(0.,170.)
const STAND=Vector2(638.,417.)
const MAG=1.27
const PLANE=417.+112.*200./208.5*MAG
const LOOP=Vector2(1119.,619.)
const ROOT=Vector2(348.,308.)
const POCKET=Vector2(983.,321.)
const WATCH=Vector2(1340.,367.)
const CYAN=Color("a2f8ff")
const APRICOT=Color("ffbb70")
const COVER=Color("24234b")
const TAPE=Color("ffac4e")
var clocks
func _init(game):
	super(game)
	clocks=preload("res://world/watch_pair.gd").new(game)

func palm_zone(p):
	var u=(p-AT).rotated(-ANG)
	if absf(absf(u.x)-SLOT)>73. or absf(u.y)>64.:return 0
	return 1 if u.x<0. else 2

func fits(d):
	return absf(d.x)<32. and absf(d.y-REACH.y)<30.

func in_nest(d):
	return (WATCH+d).distance_to(POCKET)<51.

func trace_matches(i,p):
	return clocks.trace_matches(i,p)

func show_scene(m):
	var q=m.record()
	var action=g.s.mode=="handling"
	var live=action and m.anim==""
	if q.id=="001":palm(m,q,live)
	elif q.id=="pair":cloth(m,q,live)
	else:clocks.scene(m,q,live,ROOT,POCKET,WATCH)
	if not action:return
	gradient(0.,694.,W,122.,fade(BACK,.0),fade(BACK,.95))
	rect(0.,816.,W,84.,fade(BACK,.95))
	var t=m.age>0.
	var stowing=m.closing(q)
	var step=q.phase+1+(q.get("stow",0)-1 if stowing else 0)
	var total=m.LAST[q.id]+(2 if q.id=="pair" and q.v>=3 else 0)
	for i in total:
		dia(94.+i*22.,781.,6. if step==i+1 else 4.,SUN if step==i+1 else MINT if step>i else DIM,step>=i+1)
	fit(m.grasp_link(q)[0] if stowing else m.POINTS[q.id][q.phase],119.+total*22.,791.,1041.,28,PAPER,"bold")
	var sub=m.notice if t else m.grasp_link(q)[1] if stowing else m.TIPS[q.id][q.phase]
	fit(sub,88.,849.,1175.,21,SUN if t else PALE)
	var hot=hit("hf:leave",1310.,782.,220.,78.)
	ln(1314.,793.,1314.,840.,MINT if hot else LINE,1.7)
	arrow(1354.,815.,MINT if hot else SUN,1.15,true)
	txt("放回抽屉" if q.id=="001" else "回到章末",1381.,823.,22,MINT if hot else PAPER,"bold")

func dot_light(p,a,c,size=22.):
	var r=size+4.*a
	g.draw_arc(p,r,-.14,1.35,22,c,2.1,true)
	g.draw_arc(p,r,PI-.14,PI+1.35,22,c,2.1,true)
	disc(p.x,p.y,3.,c)

func palm(m,q,live):
	if q.part=="finish" and g.s.line>0:
		photo("restlens",Rect2(0,0,W,H))
		return
	env("palmrest21")
	var show=q.part=="finish"
	var pressure=m.pressure if q.phase==1 else .0
	var pivot=AT+Vector2(.0,pressure*6.)
	for i in [3,2,1]:
		place(pivot+Vector2(1.+3.*i,8.+i*4.),ANG,1.+.007*i)
		image_part("gauge",g.gauge.IMAGE_CLOSED,Rect2(-330.,-115.,660.,230.),fade(Color("422135"),.15))
	place(pivot,ANG)
	var cutout=g.gauge.IMAGE_CLOSED
	# Leave the central blue glass rigid. The two grip pads have 8 px of play.
	image_part("gauge",Rect2(cutout.position+Vector2(105.,0.),Vector2(325.,187.)),Rect2(-201.,-115.,402.,230.))
	for i in 2:
		var side=2.*i-1.
		var src=Rect2(cutout.position+Vector2(429.*i,0.),Vector2(106.,187.))
		image_part("gauge",src,Rect2((-330. if i==0 else 199.)-side*pressure*8.,-115.,131.,230.))
		var x=side*(SLOT-pressure*8.)
		var marked=q.marks&(1<<i)
		var tint_=APRICOT if i==0 else MINT
		g.gauge.Bed.grooves(g,side,x,1.,SNOW if marked else BRONZE)
		if marked:ln(x-7.,22.,x+7.,22.,tint_,2.9)
	restore()
	if q.phase==0:
		hit("hf:body",481.,372.,358.,168.,live)
		for i in 2:
			var pos=pivot+Vector2(SLOT*(2.*i-1.),0.).rotated(ANG)
			var token="hf:"+("left" if i==0 else "right")
			var hot=hit(token,pos.x-79.,pos.y-63.,158.,126.,live)
			var done=q.marks&(1<<i)
			if not live:continue
			if done:
				var card=pos+Vector2(-30.+60.*i,92.)
				ln(pos.x,pos.y+37.,card.x,card.y-11.,PAPER,1.45)
				optic_mark(card,14.,MINT,true)
			elif hot or palm_zone(m.cursor)==(1<<i) and m.held!="":
				dot_light(pos,.23,SNOW,36.)
			elif m.elapsed>3.4 and g.cfg.motion:
				var f=smoothstep(.0,.8,fmod(m.elapsed-3.4,3.))
				if f<1.:
					var ray=AT.lerp(pos,.18+f*.82)
					disc(ray.x,ray.y,4.,fade(SNOW,sin(PI*f)))
		if m.held!="":
			dot_light(m.cursor,.6,MINT if palm_zone(m.cursor)>0 else SUN)
	elif not show:
		# A second hand pinches the copper at the same contact points.
		var k=(SLOT-8.*pressure)/g.gauge.grip.OFFSET
		g.gauge.grip.grasp(pivot,1.36,ANG,true,.0,k/1.36,false,false,true)
		if live:
			for i in 2:
				var side=i*2.-1.
				var pos=pivot+Vector2(SLOT*side,0.).rotated(ANG)
				var on=hit("hf:press",pos.x-103.,pos.y-81.,206.,162.)
				if m.held=="press" or on or g.cfg.motion and m.elapsed>2.5:
					arrow(pos.x-side*69.,pos.y+8.,CYAN if pressure>.76 else PAPER,1.42,side>0.)
	if not live:return
	gradient(1097.,.0,503.,900.,fade(BACK,.0),fade(BACK,.68),true)
	var x=1239.
	var y=546.
	var a="闭合" if q.phase==0 else "空程"
	txt(a,x,y,23,PAPER,"bold")
	ln(x,y+17.,1498.,y+17.,fade(PALE,.61),1.6)
	if q.phase==0:
		for j in 2:
			var set_=q.marks&(1<<j)
			dia(x+9.+110.*j,y+55.,5.,MINT if set_ else DIM,set_>0)
			txt("左翼" if j==0 else "右翼",x+27.+110.*j,y+62.,19,MINT if set_ else PALE)
	else:
		ln(x,y+48.,x+193.,y+48.,DIM,1.7)
		ln(x,y+48.,x+pressure*193.,y+48.,MINT,4.)
		ln(x+148.,y+36.,x+148.,y+60.,SUN,2.5)
		dia(x+193.*pressure,y+48.,7.,PAPER)

func who(m,q,live):
	# Tight two-shot at the question. The wider shot at the end discloses
	# the pocket and both hands instead of cutting away from the gesture.
	var bias=Vector2(.098,.025)
	photo("seamclosing21",Rect2(0,0,W,H),Color.WHITE,1.49,bias)
	g.stage.acting.in_shot("seamclosing21",1.49,bias,m.elapsed)
	if not live:return
	for i in 2:
		var who_="j" if i==0 else "b"
		var p=Vector2(547.+527.*i,328.+76.*i)
		var hot=hit("hf:"+who_,p.x-214.,p.y-175.,433.,510.)
		var lx=p.x-67. if i==0 else p.x+37.
		var tint_=MINT if i==1 else SUN
		ln(lx-106.,633.,lx+106.,633.,tint_,3. if hot else 1.8)
		edge(lx-104.,590.,208.,43.,9.,fade(BACK,.9))
		dia(lx-73.,611.,6.,tint_,hot)
		center(("纪行舟" if i==0 else "白序")+"来牵",lx-64.,619.,157.,22,tint_ if hot else PAPER,"bold")

func seam_y(u,d):
	# The support strips do not slide with the live weave. Height at either
	# embossed impression is invariant even at maximum tension.
	var span=200.*MAG
	var f=clampf(absf(u-STAND.x)/span,.0,1.)
	return PLANE+d*pow(1.-f*f,2.)+maxf(.0,absf(u-STAND.x)-span)*.23

func stitch(points,color,thickness):
	for j in range(0,points.size()-1,2):
		g.draw_line(points[j],points[j+1],color,thickness,true)

func sheath(d,pull,jitter):
	var x1=161.
	var x2=1040.+pull*105.
	var top=PackedVector2Array()
	var hem=PackedVector2Array()
	var glint=PackedVector2Array()
	var gold=PackedVector2Array()
	var bottom_=PackedVector2Array()
	var sideloop=LOOP+Vector2(162.*pull,jitter)
	for j in 121:
		var f=j/120.
		var x=lerpf(x1,x2,f)
		var y=seam_y(x,d)+smoothstep(.82,1.,f)*jitter
		var a=Vector2(x,y)
		top.append(a)
		hem.append(a+Vector2(-3.,18.+12.*sin(f*PI)))
		# The underside follows the pulled end, not the entire hem. Clamp
		# the witness seam inside both bindings during an off-axis pull.
		var line_y=699.+9.*cos(f*PI*2.)+smoothstep(.61,1.,f)*jitter
		var depth=maxf(60.,line_y-y)
		gold.append(a+Vector2(.0,minf(38.+16.*sin(f*PI),depth-22.)))
		glint.append(a+Vector2(-4.,6.))
		bottom_.append(Vector2(x,y+depth))
	var reverse_=PackedVector2Array(bottom_)
	reverse_.reverse()
	var base=top+reverse_
	var shadow=PackedVector2Array()
	for p in base:shadow.append(p+Vector2(-22.,14.))
	poly(shadow,fade(BACK,.51))
	poly(base,Color("171a39"))
	outline(base,Color("090e2b"),3.5)
	poly(hem+reverse_,Color("302e62"))
	var back=PackedVector2Array(hem)
	back.reverse()
	poly(glint+back,Color("4b477f"))
	path(top,Color("a59fc1"),2.7)
	path(glint,Color("69608e"),2.4)
	stitch(gold,Color("daa578"),2.)
	# A fold terminates in a triangle at its own seam. The old quad crossed
	# itself when the free end was taut and its lower edge was high.
	for i in 15:
		var j=5+i*8
		var p=hem[j]+Vector2(0.,3.)
		var end=bottom_[j]+Vector2(.0,-3.)
		var span=clampf(end.y-p.y,4.,140.)
		var dz=clampf((p.x-STAND.x)*.052,-span*.17,span*.17)
		var w=clampf(19.+9.*sin(i*1.8)-pull*5.,5.,span*.34)
		var e=Vector2(end.x+dz,end.y)
		poly([p,e+Vector2(-w,0.),e],fade(Color("aba6ea"),.17 if i%2 else .092))
		poly([p,e,e+Vector2(w*.3,0.)],fade(Color("0d1337"),.26))
	# The second hem follows the cloth. Even in a rejected crooked pull
	# its stitches must not drift onto the table.
	var lower=PackedVector2Array()
	for v in bottom_:lower.append(v+Vector2(0.,-11.))
	stitch(lower,Color("9287b5"),1.5)
	path(bottom_,Color("131432"),3.8)
	for i in [2,3,4,116,117,118]:
		var a=hem[i]
		var b=bottom_[i]
		ln(a.x,a.y,b.x,b.y,fade(Color("9287b5"),.4),1.8)
	# Amber facing, folded around the open side and hemmed in a contrasting colour.
	var backedge=Vector2(x2-50.,top[-1].y+14.)
	for dy in [21.,.0]:
		var tip=sideloop+Vector2(.0,dy)
		var a=backedge+Vector2(7.,dy)
		var middle=a.lerp(tip,.58)+Vector2(1.,(1.-pull)*14.)
		var knots=[a,middle,tip,tip+Vector2(1.,18.),middle+Vector2(-2.,20.),a+Vector2(-3.,16.)]
		poly(knots,TAPE if dy==.0 else Color("bd6142"))
		outline(knots,Color("572554"),1.7)
		if dy==.0:path([a+Vector2(0.,2.),middle+Vector2(0.,2.),tip+Vector2(0.,2.)],SUN,2.5)
	# The return fold sits against the thumb. Tension reveals the inside.
	var a0=sideloop
	poly([a0+Vector2(-2.,1.),a0+Vector2(13.,4.),a0+Vector2(20.,17.),a0+Vector2(11.,36.),a0+Vector2(-4.,38.),a0+Vector2(-4.,25.),a0+Vector2(5.,24.),a0+Vector2(5.,18.),a0+Vector2(-2.,17.)],Color("bd6542"))
	path([a0+Vector2(-6.,2.),a0+Vector2(10.,4.),a0+Vector2(18.,16.)],TAPE,4.)
	var mark=loop_mark(pull,jitter)
	ln(mark.x-.5,mark.y,mark.x,mark.y+18.,Color("662648"),4.)
	ln(mark.x+2.,mark.y+1.,mark.x+2.5,mark.y+16.,Color("ffe8ae"),1.7)
	for side in [-1.,1.]:
		var x=STAND.x+200.*MAG*side
		ln(x-22.,PLANE,x+22.,PLANE,BACK,5.)
		ln(x-21.,PLANE+4.,x+21.,PLANE+4.,SUN,2.)
		for dx in [-24.,24.]:ln(x+dx,PLANE-2.,x+dx,PLANE+8.,SUN,2.)

# The strip and the brass contact pads lie on the same short work surface.
# Match the visible nail width in the two drawings, not atlas width. The
# crease sitting between the two pads stays pinned during wrist rotation.
const LOOP_PADS=[Vector2(311.,339.),Vector2(311.,338.)]
const LOOP_SCALE=[.973,1.011]
const WITNESS=48.
func loop_mark(pull,skew):
	var t=.58
	var start_x=1040.+pull*105.
	var a=Vector2(start_x-43.,seam_y(start_x,76.-38.*pull)+skew+14.)
	var b=LOOP+Vector2(162.*pull,skew)
	var mid=a.lerp(b,t)+Vector2(1.,(1.-pull)*14.)
	var x=b.x-WITNESS
	var left=a if x<mid.x else mid
	var right=mid if x<mid.x else b
	return left.lerp(right,inverse_lerp(left.x,right.x,x))
func pull_hand(q,p,pull,skew):
	var actor=1 if q.actor=="j" else 0
	var sheet=g.tex("drawloop21")
	if sheet==null:return
	var pad=LOOP_PADS[actor]
	var magnify=LOOP_SCALE[actor]
	var half=Rect2(0.,445. if actor else .0,1774.,436.)
	var incline=clampf(skew/490.,-.105,.105)+.047-.076*pull
	var grasp=Transform2D(incline,Vector2.ONE*magnify,0.,p)
	var local=Rect2(-pad,half.size)
	# The near finger occludes the orange cloth. Its witness line stays
	# visible on the left; the strap bends at the last stitch.
	for n in [2.,1.]:
		var off=Vector2(-5.*n,11.+4.*n)
		g.draw_set_transform_matrix(Transform2D(0.,off)*grasp)
		g.draw_texture_rect_region(sheet,local,half,fade(Color("171332"),.079),false,true)
	g.draw_set_transform_matrix(grasp)
	g.draw_texture_rect_region(sheet,local,half,Color.WHITE,false,true)
	restore()

func cloth(m,q,live):
	if q.phase==0:
		if q.part=="intro" and g.s.line<2:env("hushbench21")
		else:who(m,q,live)
		return
	if q.get("stow",0)==1:
		put_away(m,live)
		return
	if q.get("stow",0)>=2:
		slip_into_case(m,q,live)
		return
	if q.part=="finish" and g.s.line>=2:
		photo("seamclosing21",Rect2(0.,0.,W,H))
		g.stage.acting.in_shot("seamclosing21",1.,Vector2(.5,.5),m.elapsed)
		return
	env("hushbench21",.085)
	var pre=q.phase==1
	var tug=m.held=="loop" or m.anim.begins_with("return")
	var pull=m.pressure if tug and not pre else .0
	var skew=clampf(m.delta().y,-58.,58.) if m.held=="loop" and not pre else .0
	if q.part=="finish":
		if g.s.line==0:pull=1.
		elif g.s.line==1 and g.cfg.motion:pull=1.-smoothstep(.0,.74,m.elapsed-m.return_at)
	var d=76.-38.*pull
	sheath(d,pull,skew)
	var p=STAND
	if pre:
		p-=REACH
		if m.anim=="lower_auto":p+=REACH*m.pressure
		if m.held=="lower":p+=m.delta().clamp(Vector2(-192.,-60.),Vector2(208.,170.))
		if q.part=="wrong":p=STAND+Vector2(-52.,-26.)
	var locked=pre and q.part!="wrong"
	# Permit the centre probe to descend only after the feet seat.
	var settle=.0 if locked else (smoothstep(.14,.53,m.elapsed) if q.part=="touch" and g.cfg.motion else 1.)
	if q.part=="wrong":settle=.39
	for v in [-1,1]:
		var x=p.x+v*MAG*200.
		place(Vector2(x,PLANE+3.))
		g.draw_set_transform(Vector2(x,PLANE+3.),.0,Vector2(1.,.14))
		disc(.0,.0,24.,fade(BACK,.24+.51*settle))
		restore()
	g.gauge.shell(p.x,p.y,settle,{},d,1.,MAG,.0,.0,locked)
	var line_x=p.x-56.+112.*pull
	var a=fade(MINT,.89) if not pre else fade(DIM,.5)
	var n=p.y+1.
	for j in 15:
		var x=p.x+(j-7.)*14.
		ln(x,n+22.,x,n+22.-(10. if j%3==1 else 4.),fade(SNOW,.78),1.7)
	if not pre:
		for x in [p.x-56.,p.x+56.]:
			ln(x,n-20.,x,n+29.,fade(BRONZE,.74),2.4)
		ln(line_x,n-26.,line_x,n+31.,a,6.)
		ln(line_x,n-26.,line_x,n+31.,SNOW,2.2)
		dia(line_x,n-26.,4.5,SNOW)
	g.gauge.grip.grasp(p,MAG,.0,true,.0,1.,false,q.actor=="b")
	var tip=LOOP+Vector2(162.*pull,skew)
	if (q.phase==2 and (q.part!="touch" or g.s.line>0)) or q.part=="wrong" or q.part=="finish" and g.s.line<=1:
		pull_hand(q,tip+Vector2(0.,8.),pull,skew)
	if not live:return
	var label=("白序" if q.actor=="b" else "纪行舟")+"牵布耳"
	var keeper="纪行舟" if q.actor=="b" else "白序"
	g.gauge.grip.badge(Vector2(1366.,190.),keeper+"扶尺    ·    "+label,PALE,19)
	if pre or q.phase==2:
		var lower=hit("hf:lower",p.x-254.,p.y-75.,508.,150.)
		var loop=hit("hf:loop",tip.x-101.,tip.y-22.,154.,90.)
		if pre:
			for side in [-1.,1.]:
				var into=Vector2(STAND.x+side*MAG*200.,PLANE)
				var from=Vector2(p.x+side*MAG*200.,p.y+PLANE-STAND.y)
				if from.distance_to(into)>33.:
					g.draw_dashed_line(from+Vector2(0.,6.),into,fade(PAPER,.83),2.4,9.,false,true)
				dot_light(into,1.,MINT if fits(p-STAND+REACH) else SUN,21.)
			if lower:g.gauge.grip.badge(p+Vector2(.0,134.),"两足一起落",PAPER,18)
		else:
			var end=LOOP+Vector2(162.-WITNESS,0.)
			var now=tip.x-WITNESS
			ln(end.x,LOOP.y+35.,end.x,LOOP.y+81.,SUN,3.)
			ln(LOOP.x-WITNESS,LOOP.y+62.,end.x+55.,LOOP.y+62.,PALE,1.6)
			dia(now,LOOP.y+62.,7.,RED if m.memo>0 or pull>1.125 else MINT if pull>=.89 else SUN)
			arrow(end.x+27.,LOOP.y+62.,PAPER,1.3)
			if loop or m.held=="loop":dot_light(loop_mark(pull,skew)+Vector2(.0,10.),.12,APRICOT,22.)
	else:
		for i in 2:
			var x=p.x-56.+112.*i
			var hot=hit("hf:"+("rest" if i==0 else "pulled"),x-49.,n-35.,98.,79.)
			var c=SUN if hot else MINT
			var at=Vector2(x+(2.*i-1.)*51.,n+93.)
			ln(x,n+34.,at.x,at.y-24.,c,1.7)
			g.gauge.grip.badge(at,"原位" if i==0 else "牵紧时",c,19)
			hit("hf:"+("rest" if i==0 else "pulled"),at.x-51.,at.y-35.,102.,47.)
		pill("hf:again","再牵一次",1220.,569.,198.,55.)


# The two ridges were inspected in profile. We now look along the opening.
# One projection for the gold lip and the front occlusion curve. No change
# in scale or shape as the shuttle disappears behind the stitched face.
const HAND_ORIGIN=Vector2(627.,-4.)
const SIZE_=Vector2(1536.,1024.)
const SLEEVE_SCALE=.64
const SLOT_IN=Vector2(398.,496.)
const SLIP_WIDTH=574.
const RUN=686.
const ACTUAL_TIP=Vector2(2112.,263.)
const PALM_SIZE=Vector2(2172.,724.)
const PUT_SCALE=.394

func put_away(m,live):
	env("hushbench21",.035)
	sheath(76.,.0,.0)
	var f=m.pressure
	var p=STAND-Vector2(.0,smoothstep(.24,1.,f)*144.)
	var clear_=smoothstep(.03,.35,f)
	var lock_=f>=.43
	var fold=1.-.24*smoothstep(.30,.44,f)-.76*smoothstep(.46,.98,f)
	if fold<.015:
		var width=412.*MAG
		var height=width*187./535.
		image_part("gauge",g.gauge.IMAGE_CLOSED,Rect2(p.x-.5*width,p.y-.5*height,width,height))
	else:g.gauge.shell(p.x,p.y,1.-clear_,{},76.,fold,MAG,.0,.0,lock_)
	g.gauge.grip.grasp(p,MAG)
	for side in [-1,1]:
		var x=STAND.x+side*MAG*200.
		place(Vector2(x,PLANE+3.))
		g.draw_set_transform(Vector2(x,PLANE+3.),.0,Vector2(1.,.14))
		disc(.0,.0,24.,fade(BACK,.59-.47*f))
		restore()
	var mark="中针抵布" if clear_<.1 else "回针" if not lock_ else "合足" if fold>.05 else "两翼已合"
	edge(1159.,361.,253.,242.,22.,fade(BACK,.86))
	ln(1196.,439.,1375.,439.,fade(BRONZE,.56),1.8)
	center(mark,1171.,416.,226.,23,APRICOT,"heading")
	for i in 3:
		var y=477.+i*41.
		var set_=[lock_,fold<=.35,fold<=.05][i]
		dia(1204.,y-5.,5.,MINT if set_ else PALE,set_)
		txt(["中针入壳","右足入槽","左足入槽"][i],1225.,y,18,MINT if set_ else PALE,"bold")
	if not live:return
	var focus=hit("hf:pinhome",p.x-255.,p.y-82.,510.,177.)
	hit("hf:block",195.,584.,1000.,111.)
	if m.held=="":
		for side in [-1.,1.]:
			var x=p.x+side*MAG*157.
			circle(x,p.y,28.,MINT if focus else PAPER,1.8)
		var h=p+Vector2(292.,14.)
		path([h,h+Vector2(0.,-140.),h+Vector2(7.,-130.)],MINT,2.1)
		path([h+Vector2(.0,-140.),h+Vector2(-7.,-130.)],MINT,2.1)

func mouth_x(y,at):
	var dy=(y-at.y)/SLEEVE_SCALE-785.
	# White tip passes behind the front lip, above the rear fold.
	return at.x+SLEEVE_SCALE*(239.5-.00164*dy*dy)

func behind_lip(pos,origin):
	var sz=Vector2(SLIP_WIDTH,SLIP_WIDTH*187./535.)
	var corner=pos-sz*.5
	var t=g.tex("gauge")
	if not t:return
	var source=g.gauge.IMAGE_CLOSED
	var factor=source.size/sz
	var colors=PackedColorArray([Color.WHITE])
	for j in 32:
		var y1=corner.y+sz.y*j/32.
		var y2=corner.y+sz.y*(j+1)/32.
		var x1=minf(corner.x+sz.x,mouth_x(y1,origin))
		var x2=minf(corner.x+sz.x,mouth_x(y2,origin))
		if x1<=corner.x and x2<=corner.x:continue
		var points=PackedVector2Array([Vector2(corner.x,y1),Vector2(maxf(x1,corner.x),y1),Vector2(maxf(x2,corner.x),y2),Vector2(corner.x,y2)])
		var uv=PackedVector2Array()
		for xy in points:uv.append((source.position+(xy-corner)*factor)/t.get_size())
		g.draw_primitive(points,colors,uv,t)

func slip_into_case(m,q,live):
	env("hushbench21",.035)
	var packed=q.stow==3
	var progress_=1. if packed else m.pressure
	var pullback=(smoothstep(.24,1.08,m.elapsed) if g.cfg.motion else 1.) if packed else .0
	var dy=clampf(m.delta().y,-61.,61.) if m.held=="nestslide" else .0
	var bump=smoothstep(.0,.18,progress_)*(1.-smoothstep(.8,1.,progress_))
	var at=HAND_ORIGIN+Vector2(.0,-5.2*bump)
	var p=SLOT_IN+Vector2(progress_*RUN,dy-5.2*bump)
	var tip=p+Vector2(-SLIP_WIDTH*.5+8.,.0)
	# The bound edge never intersects the fingertip. The mouth catches
	# the last twenty pixels of travel after the brass pad leaves the nail.
	tip.x=minf(tip.x,mouth_x(tip.y,at)-4.)
	var off=tip-Vector2(92.*pullback,5.-12.*pullback)-ACTUAL_TIP*PUT_SCALE
	for j in [5,3,1]:
		var a=Vector2(5.,j*5.)
		draw_tex("pocketlip21",at.x-a.x,at.y+a.y,SIZE_.x*SLEEVE_SCALE,SIZE_.y*SLEEVE_SCALE,fade(Color("0a102c"),.074))
		if progress_<.91:
			g.draw_set_transform(p+Vector2(-5.,86.+a.y),.0,Vector2(1.,.123))
			disc(.0,.0,260.,fade(BACK,(1.-progress_)*.071))
			restore()
	draw_tex("pocketlip21",at.x,at.y,SIZE_.x*SLEEVE_SCALE,SIZE_.y*SLEEVE_SCALE)
	behind_lip(p,at)
	draw_tex("fingerpath21",off.x,off.y,PALM_SIZE.x*PUT_SCALE,PALM_SIZE.y*PUT_SCALE)
	if not live:return
	var hot=hit("hf:nestslide",tip.x-85.,p.y-101.,SLIP_WIDTH+79.,200.)
	hit("hf:latch",858.,373.,630.,248.)
	if m.held=="":
		circle(tip.x,tip.y,25.,MINT if hot else PAPER,2.)
		ln(tip.x+5.,p.y+127.,741.,p.y+127.,fade(PAPER,.77),1.5)
		arrow(743.,p.y+127.,MINT,1.35)
		var bead=tip.x+fmod(m.elapsed*.30,1.)*593.
		if g.cfg.motion:dia(bead,p.y+127.,4.7,APRICOT)
	elif m.memo!=0:
		g.gauge.grip.badge(Vector2(554.,652.),"碰到包边",APRICOT,20)

