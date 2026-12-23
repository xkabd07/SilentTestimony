extends "res://ui/ink.gd"
# Ningchuan, 059. Film the visitor through the glass. The listening
# position stays on Bai's side even when Yuan stops speaking.
const NIGHT=Color("13203d")
const DIAL=Color("49323c")
const FACE=[Rect2(480,313,89,44),Rect2(572,314,32,40),Rect2(550,401,58,37),
	Rect2(1138,287,41,40),Rect2(1187,255,82,55),Rect2(1178,361,64,45)]
const YUAN=[Rect2(957,274,92,47),Rect2(1074,257,88,46),Rect2(1003,365,147,52)]

func face(key,who,patches,first=0):
	if not g.cfg.motion or g.shell.panel!="":return
	var c=g.stage.directing
	if g.stage.acting.blink_at(who):
		for offset in 2:c.pose_layer(key,patches[first+offset])
	if g.stage.acting.utter(who):c.pose_layer(key,patches[first+2])

func inset(k,z=1.,x=.5,y=.5):
	exhibit25("ownword25",k,Rect2(0,0,W,H),z,Vector2(x,y))

func glass(i,t,u):
	var c=g.stage.directing
	if i in [5,8]:
		# Restrict to the switch on Bai's side. The empty chair on the
		# reference plate would imply that Yuan has already left.
		inset(0,2.62,.5,.825)
		var a=clampf(1.-t*2.7,0.,1.) if i==8 else .67+.23*sin(t*8.)
		if not g.cfg.motion:a=0. if i==8 else .8
		gradient(0,0,W,H,fade(NIGHT,.62*(1.-a)),fade(NIGHT,.84*(1.-a)))
		if i==8:rect(0,0,W,H,fade(DEEP,(1.-a)*.54))
		rect(672,201,256,53,fade(NIGHT,.87))
		center("通话结束" if i==8 else "通话延长",672,237,256,26,LIT,"bold")
		return
	var tight=i in [3,4,6,7]
	var zoom=(1.43 if tight else 1.044)+u*(.023 if tight else .037)
	c.draw_cel("visitorpane25",.608 if tight else .493,.339 if tight else .407,zoom,.408)
	face("visitorpane25speech","袁长顺",YUAN)
	if g.cfg.motion:
		var p=c.at(.201+.011*sin(g.time*.41),.097)
		ln(p.x,p.y,p.x-19.,p.y+640.,fade(LIT,.16),1.4)

func drip(t):
	# Keep the droplet painted on the outlet as the meniscus. A single
	# released drop accelerates into the dish. No repeating splash.
	inset(2,1.4,.477,.593)
	if not g.cfg.motion:return
	var a=clampf((t-.55)*3.3,0.,1.)
	if a>0. and a<1.:
		var y=506.+a*a*163.
		disc(786,y,6.8,LIT)
		disc(785,y-1.,3.4,Color("517dcc"))

func threshold(i,t,u):
	var b=g.stage.shore().bridge()
	if i<5:
		b.room(1,1.,.5,.5)
		return
	var a=smoothstep(.08,.77,t) if i==5 else 1.
	b.room(0,1.22+.04*u,.591,.504)
	if a<1.:
		image_part("roomservice25",Rect2(851,10,401,451),Rect2(-a*808.,0,801,900))
		image_part("roomservice25",Rect2(1252,10,401,451),Rect2(800+a*808.,0,800,900))

func watch(t,morning=false):
	# The clip and dial share the very same projection. Keep the watch
	# crown above the dialogue band. The patient and city clocks are
	# separate and are deliberately never read from this timepiece.
	var box=Rect2(0,0,1600,711)
	rect(0,0,W,H,NIGHT)
	var tx=g.tex("ownword25")
	if not tx:return
	var src=Rect2(Vector2(844,489),Vector2(820,364.3875))
	image_part("ownword25",src,box)
	var center_pt=(Vector2(1278,695)-src.position)*box.size/src.size
	var r=Vector2(151.,134.)
	for j in 60:
		var a=TAU*j/60.-PI*.5-.13
		var v=Vector2(cos(a),sin(a))*r
		g.draw_line(center_pt+v*(.833 if j%5==0 else .921),center_pt+v*.957,DIAL,4. if j%5==0 else 1.4,true)
	var sec=floorf(g.time) if g.cfg.motion and g.shell.panel=="" else 0.
	var hour=7.03 if morning else 10.63
	for hand in [[hour/12.,.49,7.],[.033 if morning else .633,.76,4.4],[sec/60.,.848,2.4]]:
		var a=hand[0]*TAU-PI*.5-.13
		var v=Vector2(cos(a),sin(a))*r
		g.draw_line(center_pt-v*.104,center_pt+v*hand[1],DIAL if hand[2]>3. else Color("aa4d29"),hand[2],true)
	disc(center_pt.x,center_pt.y,9.,DIAL)
	disc(center_pt.x,center_pt.y,4.5,SUN)
	gradient(0,615,W,96,fade(NIGHT,0.),NIGHT)

func table(i,t,u):
	if i==0:
		drip(t)
		return
	if i in [8,11]:
		watch(t)
		return
	var c=g.stage.directing
	# Once the watch is on the table, cut above the tabletop.
	if i in [2,7,9]:c.draw_cel("tomorrow25",.353,.365,1.84+.022*u,.412)
	elif i in [3,6,10]:c.draw_cel("tomorrow25",.692,.325,1.778+.024*u,.395)
	else:c.draw_cel("tomorrow25",.498,.372,1.02+.032*u,.397)
	face("tomorrow25speech","b",FACE)
	face("tomorrow25speech","j",FACE,3)
	if i>=4:
		var a=smoothstep(.05,.744,t) if i==4 else 1.
		gradient(0,0,W,H,fade(NIGHT,.106*a),fade(NIGHT,.185*a))
	# Glass rain. Only the negative space in the two-shot is unobstructed.
	if g.cfg.motion and i in [1,4,5]:
		for k in 19:
			var x=.414+fmod(k*.1381,.195)
			var y=.047+fposmod(k*.3471+g.time*(.032+.013*(k%4)),.584)
			var p=c.at(x,y)
			g.draw_line(p,p+Vector2(.1,7.+3.*(k%4)),fade(LIT,.32),1.24,true)

func decision(b):
	if b.get("intercept25",false):
		g.stage.shore().drawing("redress20",.48,.548,1.429)
	else:inset(1,1.236,.452,.562)
	rect(0,0,W,H,fade(NIGHT,.38))
	g.stage.portrait("b","focus",392,true,1.067,963)

func scene(s,b,i,t,u,part):
	var south=g.stage.shore().south()
	if b.get("invite25",false):table(i,t,u)
	elif b.get("intercept25",false):
		match part:
			0:
				south.room("coveward",.287 if i in [0,4] else .474,.55,1.32+.05*u)
				south.show(s,474 if s.who!="j" else 1154,1.121)
			1:return south.examine(s,b,u,"redress20")
			_:
				south.room("redress20",.448,.527,1.413+.066*u)
				south.show(s,431 if s.who=="b" else 1158)
	else:
		match part:
			0:glass(i,t,u)
			1:
				inset(0,1.331+.056*u,.467,.326)
				rect(0,0,W,H,fade(NIGHT,.34))
			2,4:
				south.room("sourcepair20",.401 if i<4 else .726,.468,1.351+.059*u)
				south.show(s,1104 if s.who=="j" else 522,1.063 if part==2 else 1.169)
			3:return south.examine(s,b,u,"sourcepair20")
			5,6,7,8,9:
				var waiting=part==5 and i<5
				# Keep the outgoing sealed envelope out of view until the
				# delivery chime. Only the lunch case is here at first.
				if s.who not in ["n","s"]:
					# Keep the lunch case in insert shots only. The standing
					# actors belong at the public counter, not atop the lid.
					south.room("seaclerk25",.702 if s.who=="j" else .369,.31,1.91+.026*u)
				elif waiting:inset(1,2.168+.052*u,.818,.517)
				elif part==7 and i==3:inset(1,2.322+.046*u,.794,.476)
				else:inset(1,1.024+.072*u,.356,.54)
				south.show(s,446 if waiting or s.who=="b" else 1184)
			10:
				south.exhibit(3,1.177+.065*u,.679 if i in [4,6] else .473,.453)
				rect(0,0,W,H,fade(NIGHT,.17))
				south.show(s,481 if s.who=="b" else 1106,1.091 if i==3 else 1.032)
			11:
				if i==0:south.room("palminn25",.735+.078*u,.484,1.089+.157*u)
				else:
					threshold(i,t,u)
					south.show(s,424 if s.who=="b" else 1151,1.078)
			_:return false
	return true
