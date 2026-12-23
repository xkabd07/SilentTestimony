extends "res://ui/ink.gd"
# The interactive surface is the patient's own desk. No actor moves or
# changes permission. The underlying evidence and inspection paths remain
# shared with the walkable investigation so old partial saves can resume.
var chosen=""
var elapsed=.0
var axis_held=false

func reset():
	chosen=""
	elapsed=.0
	axis_held=false

func station_window(s):
	# The clerk remains in the front office. A real-time local feed
	# carries no implication that a message has reached the tug.
	photo("polarward25",Rect2(0,0,W,H),Color(.57,.65,.79),1.25,Vector2(.82,.6))
	var cell="焦綝" if s.who=="n" else s.who
	if s.who=="n" and "虞暮" in s.quote:cell="虞暮"
	var st=g.stage
	var off=st.portrait_info(cell,s.mood)
	var view=Rect2(315,116,970,560)
	g.draw_set_transform(view.position,0.,Vector2.ONE)
	photo("wellcare",Rect2(0,0,view.size.x,view.size.y),Color(.61,.73,.91),1.54,Vector2(.67,.44))
	g.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	if not off.is_empty():
		var cut=off[1]
		var scale_=view.size.y/(cut.size.y*.842)
		cut.size.y=view.size.y/scale_
		var area=Rect2(Vector2(800-cut.size.x*scale_*.5,116),cut.size*scale_)
		image_part(off[0],cut,area,Color.WHITE,off[2])
		st.acting.overlay(cell,[off[0],cut],area,Color.WHITE,off[2],s.who==cell)
	for n in range(109):rect(view.position.x,121+n*5.,970,1.,fade(LIT,.062))
	corner(314,115,972,562,MINT,22.,2.)
	rect(330,133,201,43,fade(DEEP,.86))
	disc(350,155,4,MINT)
	txt("站内连线　/　主区",366,161,17,LIT)
	gradient(0,535,W,255,fade(DEEP,.0),fade(DEEP,.8))

func advance(dt):
	elapsed+=dt
	if not g.is_replay and Input.is_joy_known(0):
		var x=Input.get_joy_axis(0,JOY_AXIS_LEFT_X)
		if absf(x)<.30:axis_held=false
		if absf(x)>.6 and not axis_held:
			shift(1 if x>0 else -1)
			axis_held=true

func next_id(b):
	if g.keyboard and g.focus_id.begins_with("spot:"):
		var focused=g.focus_id.trim_prefix("spot:")
		if b.bedtray25.labels.has(focused):return focused
	if chosen!="" and b.bedtray25.labels.has(chosen):return chosen
	for e in b.spots:
		if e.id not in g.s.temp.seen:return e.id
	return ""

func shift(d):
	var b=g.flow.active()
	var k=next_id(b)
	var keys=b.bedtray25.labels.keys()
	keys.sort_custom(func(a,z):return b.bedtray25.labels[a][0]<b.bedtray25.labels[z][0])
	var i=keys.find(k)
	if i<0 and d<0:i=0
	chosen=keys[posmod(i+d,keys.size())]
	g.reset_focus()
	g.sound.fx("tap",.44)

func track(direction,r,dt):
	# Local video selector: the camera can stop, pan and return to an exact
	# memory point. Do not invoke walking, foot IK or arrival footsteps.
	var st=g.stage
	var s=g.s
	if direction!=0:
		st.target=-1.
		st.approaching=""
	if st.target>=0:
		var travel=st.target-s.stage_x
		var braking=sqrt(2.*4100.*absf(travel)*r.size.x)
		st.stroll_speed=move_toward(st.stroll_speed,signf(travel)*minf(1280.,braking),dt*5200.)
		var dx=st.stroll_speed*dt/r.size.x
		if not g.cfg.motion or (absf(travel)<.0007 or (dx*travel>0 and absf(dx)>=absf(travel))):
			s.stage_x=st.target
			st.stroll_speed=.0
			st.target=-1.
		else:s.stage_x=clampf(s.stage_x+dx,.045,.955)
	else:
		st.stroll_speed=move_toward(st.stroll_speed,direction*725.,dt*5400.)
		s.stage_x=clampf(s.stage_x+dt*st.stroll_speed/r.size.x,.045,.955)
	st.camera=s.stage_x
	if st.target<0. and st.approaching!="":
		var id=st.approaching
		st.approaching=""
		st.approach_done(id)

func badge():
	rect(61,103,316,43,fade(DEEP,.9))
	disc(83,124,5.,MINT)
	txt("站内连线    /    病区阅件台",101,131,18,LIT,"bold")
	corner(39,92,1522,690,fade(MINT,.77),26.,2.)

func monitor(r):
	var cx=r.position.x+g.s.stage_x*r.size.x
	gradient(0,707,W,96,fade(DEEP,.0),fade(DEEP,.9))
	badge()
	var st=g.stage
	var id=st.nearby()
	var cy=429.
	if not id.is_empty():cy=r.position.y+st.spot_from_id(id).at[1]*r.size.y
	ln(cx,747,cx,766,LIT,2.)
	for i in range(-11,12):
		var at=cx+16.*i
		if at<64 or at>1536:continue
		ln(at,754,at,760 if i%5 else 766,fade(MINT,.7))
	corner(cx-44,cy-40,88,80,fade(LIT,.81),13.,1.5)
	var line="点已查的物件可以再看" if st.ready_to_exit() else ("A  /  D    移镜　　　　E    调阅" if id!="" else "A  /  D    移镜　　　　Q    扫视")
	center(line,491,713,618,19,PAPER,"bold")

func instruments(id,r,shade):
	var u=r.size.x/1920.
	var t=g.time if g.cfg.motion else 2.66
	if id=="heatgarden25":
		# Distances are qualitative. The two paths have no clock until
		# the signed observations are picked up by the player.
		var ring=r.position+Vector2(1397,510)*u
		g.draw_arc(ring,71*u,t*1.5,t*1.5+.65,22,fade(SUN*shade,.70),4*u,true)
		for k in 2:
			var p=r.position+Vector2(921,505+72*k)*u
			circle(p.x,p.y,u*(16.+sin(t*2.5+k)*3.),fade(PAPER*shade,.82),u*2.)
	elif id=="dyewaste25":
		for k in 6:
			var at=r.position+Vector2(275.+54.4*k,514.)*u
			for i in 2:
				var f=fposmod(t*.42+.24*k+.5*i,1.)
				disc(at.x+9.*u*sin(k+f*3.4),at.y+(16.-31.*f)*u,2.5*u,fade(LIT*shade,.83*sin(f*PI)))
		var heat=.35+.12*cos(t*1.4)
		for i in 6:
			var p=r.position+Vector2(256+i*52,393)*u
			rect(p.x,p.y,37.*u,9.*u,fade(SUN*shade,heat))
	elif id=="nurseryphoto25":
		for n in 3:
			var p=r.position+[Vector2(798,321),Vector2(967,282),Vector2(1129,322)][n]*u
			var sec=fposmod(t*.26-.32*n,1.)
			g.draw_arc(p,18*u,sec*TAU,sec*TAU+1.7,19,fade(LIT*shade,.73),u*2.,true)
	else:
		for j in 22:
			var f=fposmod(t*.12+j*.613,1.)
			var x=147.+sin(j*17.4)*101.
			var y=74.+f*f*207.
			var p=r.position+Vector2(x,y)*u
			ln(p.x,p.y,p.x,p.y+(6.+8.*f)*u,fade(PAPER*shade,.41*sin(f*PI)),1.4*u)
		if id=="seedtransit25":
			var p=r.position+Vector2(325.,600.)*u
			ln(p.x-16*u,p.y,p.x+16*u,p.y-u,fade(SUN*shade,.63+.31*cos(t*2.2)),5*u)

func phone(s,b):
	if b.get("type","")=="field" and s.line==0 and s.temp.get("pending","")!="":
		var e=g.stage.spot_from_id(s.temp.pending)
		if not e.is_empty() and s.dialogue==e.get("lines",[]):
			var t=g.flow.char_time if g.cfg.motion else 2.08
			var w=3280.+smoothstep(.0,2.02,t)*121.
			var h=w*819./1920.
			var r=Rect2(clampf(786.-e.at[0]*w,W-w,0.),clampf(389.-e.at[1]*h,H-h,0.),w,h)
			var place=g.stage.residence(s.bg)
			draw_tex(place,r.position.x,r.position.y,w,h)
			instruments(place,r,Color.WHITE)
			if not g.text_hidden:badge()
			return true
	if s.who in ["b","j"]:
		g.stage.directing.scene("testimony25",-1 if s.who=="b" else -2,g.flow.char_time,g.stage.scene_age)
		if not g.text_hidden:badge()
		return true
	var st=g.stage
	st.ambient_frame(s.bg,true)
	if s.who!="n" and not st.portrait_info(s.who,s.mood).is_empty():
		st.portrait(s.who,s.mood,799,true,.99,912)
	if not g.text_hidden:badge()
	return true

func use(token):
	var b=g.flow.active()
	if token=="scan":
		g.stage.scan()
		return
	if token=="leave" or (token=="act" and next_id(b)==""):
		if g.stage.ready_to_exit():g.flow.next()
		return
	var id=next_id(b) if token=="act" else token.trim_prefix("spot:")
	if not b.bedtray25.labels.has(id):return
	chosen=""
	g.reset_focus()
	# The old field handlers own the paper clips, pending ID, collection,
	# open-note on replay, achievement, dialogue and checkpoint.
	g.stage.approach_done(id)

func lettering(art,r):
	# Anonymous local boarding numbers and vessel callsigns belong only
	# to this investigation. Patient names and ward numbers stay covered.
	if art not in ["visithat25","visitstock25"]:return
	var ink=Color("293453")
	var stamp=Color("90391d")
	var notes=[]
	if art=="visithat25":
		notes=[[325,521,"家属报到　江萤",23,ink],
			[1350,461,"寻人台　/　首日",25,ink],
			[1350,511,"聂　·　尾号 072",28,ink],
			[1350,558,"合并刊登　1 人",25,stamp],
			[1350,602,"来船　—",24,ink]]
		for i in 2:
			var x=[711,964][i]
			notes.append_array([[x,468,["江萤","江鹭"][i],32,[MINT,SUN][i]],
				[x,522,"聂　□□",24,PAPER],[x,583,["41-072","63-072"][i],29,LIT]])
	else:
		notes=[[376,515,"栏岗　已签收",26,ink],[376,571,"计划板　1 块",29,stamp],[376,617,"待二次接驳",23,ink],
			[850,559,"急救辅库　/　逐箱点收",29,PAPER],[850,618,"封存待运",31,SUN],
			[1417,409,"辅库　·　值守签入",25,ink],[1417,452,"本批已入库",23,ink],
			[1420,563,"主区　·　另批收货",25,ink],[1420,610,"本批未登记",24,stamp]]
		for i in 3:notes.append([690+156*i,504,"H–0"+str(i+1),26,LIT])
	var scale_=r.size/Vector2(1672,941)
	for item in notes:
		var p=r.position+Vector2(item[0],item[1])*scale_
		var size=roundi(scale_.y*item[3])
		var width=ceilf(measure(item[2],size,"bold"))+6.
		if p.x+width<0 or p.x-width>W or p.y<0 or p.y-size>H:continue
		center(item[2],p.x-width*.5,p.y,width,size,item[4],"bold")

func detail(b):
	var id=g.s.temp.get("pending","")
	if not b.bedtray25.labels.has(id):return false
	var o=b.bedtray25.labels[id]
	var t=g.flow.char_time if g.cfg.motion else 2.
	var z=1.886+.084*smoothstep(0.,2.36,t)
	# Reserve the lower third for the actual witness's caption.
	var focus=Vector2(o[0]+o[2]*.5,o[1]+o[3]*.5)
	var delta=focus*z-Vector2(800,349)
	var bias=(delta/(Vector2(W,H)*(z-1.))).clamp(Vector2.ZERO,Vector2.ONE)
	photo(b.bedtray25.art,Rect2(0,0,W,H),Color.WHITE,z,bias)
	lettering(b.bedtray25.art,Rect2(Vector2(W,H)*(1.-z)*bias,Vector2(W,H)*z))
	if b.bedtray25.art=="poguangtray25":
		# Use the original writing surface; never add the receiver's
		# annotation to the sender's copy when inspecting in reverse.
		var canvas=Vector2(W,H)*(1.-z)*bias
		if id=="receiver":
			var mark=canvas+Vector2(643.,582.)*z
			center("收件后附注　·　敌意",mark.x-155.,mark.y+7.,310.,22,Color("5e251d"),"bold")
			var p=canvas+Vector2(642.,421.)*z
			center("停止抵抗",p.x-180.,p.y+7.,360.,23,PAPER,"bold")
			center("人员待撤",p.x-180.,p.y+42.*z,360.,23,PAPER,"bold")
		if id=="send":
			var p=canvas+Vector2(217.,413.)*z
			var ink=Color("303154")
			for k in 5:
				var sign_line=k==3
				center(["泊光号","16:06","停止抵抗","签名　勾钰","人员待撤"][k],p.x-121.,p.y+k*52.,242.,20 if sign_line else 26,Color("9f3b32") if sign_line else ink,"bold")
		var caption={"send":"船方存根","receiver":"接收原件","orderold":"旧件外封","act":"执行记录"}
		var x=1140. if id=="send" else 65.
		gradient(x,167,368,152,fade(DEEP,.97),fade(DEEP,.73),true)
		txt(caption[id],x+24.,213.,23,MINT,"bold")
		txt(o[5],x+21.,278.,32,PAPER,"bold")
	gradient(0,441,W,459,fade(DEEP,0.),fade(DEEP,.74))
	return true

func paint(b):
	var desk=b.bedtray25
	var st=g.stage
	var s=g.s
	draw_tex(desk.art,0,0,W,H)
	lettering(desk.art,Rect2(0,0,W,H))
	st.pos.clear()
	var selected=next_id(b)
	var over_id=g.focus_id if g.keyboard else g.hover
	if over_id.begins_with("spot:"):selected=over_id.trim_prefix("spot:")
	var count=0
	for e in b.spots:
		var o=desk.labels[e.id]
		var r=Rect2(o[0],o[1],o[2],o[3])
		var c=r.get_center()
		st.pos[e.id]=c
		var done=e.id in s.temp.seen
		if done:count+=1
		var active=selected==e.id
		var id="spot:"+e.id
		hit(id,r.position.x,r.position.y,r.size.x,r.size.y)
		var color=MINT if done else SUN
		var tx=c.x
		var ty=r.position.y-27.
		var label=o[5] if done else o[4]
		var fontsize=21 if g.cfg.size==2 else 19
		var w=measure(label,fontsize,"bold")+58.
		var left=clampf(tx-w*.5,12.,W-w-12.)
		if active or done or g.cfg.help or st.scanning>.0:
			rect(left,ty-22,w,43,fade(DEEP,.94 if active else .83))
			ln(left,ty+21,left+w,ty+21,color,2. if active else 1.)
			hit(id,left,ty-22,w,44)
			if done:
				ln(left+15,ty,left+21,ty+6,color,2.5)
				ln(left+21,ty+6,left+31,ty-6,color,2.5)
			else:dia(left+22,ty,6,color,active)
			txt(label,left+41,ty+7,fontsize,color,"bold")
			ln(tx,ty+21,tx,ty+41,fade(DEEP,.9),4.)
			ln(tx,ty+21,tx,ty+41,color,1.6)
		disc(tx,ty+43,8.,fade(DEEP,.84))
		dia(tx,ty+43,5.,color,active or done)
		if active:
			var pulse=sin(elapsed*3.) if g.cfg.motion else .0
			circle(tx,ty+43,12.+pulse*2.,color,1.7)
		if g.cfg.motion and st.beam>0.:
			var scan_y=r.end.y-r.size.y*st.beam
			ln(r.position.x,scan_y,r.end.x,scan_y,fade(LIT,.80),2.)
			gradient(r.position.x,scan_y-38,r.size.x,38,fade(MINT,.0),fade(MINT,.35))
	gradient(0,750,W,150,fade(DEEP,0.),fade(DEEP,.97))
	rect(0,801,W,99,fade(DEEP,.87))
	ln(0,801,W,801,fade(MINT,.56))
	txt("%02d  /  %02d"%[count,b.spots.size()],64,859,22,MINT,"mono")
	txt(desk.role,239,859,21,PAPER,"bold")
	txt("A  D　换一件",684,858,18,PALE)
	tab("scan","Q","扫视",882,829,124)
	var key=next_id(b)
	if key!="" and not st.ready_to_exit():
		pill("act","E    "+desk.labels[key][4],1101,821,401,57,true)
	else:
		if key!="":pill("act","E    再看",1045,821,164,57)
		pill("leave","继续核对" if key!="" else "E    继续核对",1230,821,279,57,true)
