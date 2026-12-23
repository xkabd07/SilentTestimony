extends "res://ui/ink.gd"
# Keep the eyelines, wrists and kit in one painted coordinate system. Only
# replace inked features. Camera motion never changes the shape of a joint.
const DOCTOR="袁医官"
const WARD="polarward25"
const TRAY="mendtray25"

func high_caption(s):
	var k=int(g.flow.active().mending25)
	return (k==0 and s.line in [5,9]) or (k==6 and s.line in [4,8]) or (k==9 and s.line in [2,4]) or (s.shot=="rainbrothers25" and s.line==2)

func caption(s,sz):
	if s.chapter=="035" and g.flow.active().get("mending25",-1)==9 and s.line==2:
		# Empty wall between the window and the basin, away from the face and wrist.
		gradient(0,384,818,245,fade(DEEP,.77),fade(DEEP,.0),true)
		para(s.quote,77,464,608,sz,40,PAPER,"serif",3,int(g.flow.visible))
		if g.flow.visible>=s.quote.length():dia(658,579,6,MINT,false)
		return
	# The wrist and the scanned sleeve pattern reach the lower edge of frame.
	gradient(0,76,W,147,fade(DEEP,.96),fade(DEEP,0.))
	var start=106.
	if s.who!="n":
		fit(g.flow.names.get(s.who,s.who),106,129,112,23,SUN,"heading")
		start=232.
	para(s.quote,start,129,1495.-start,sz,35,PAPER,"serif",2,int(g.flow.visible))
	if g.flow.visible>=s.quote.length():dia(1512,128,6,MINT,false)
	gradient(0,810,W,90,fade(DEEP,0.),fade(DEEP,.95))

func water(d,t,wide):
	if not g.cfg.motion:return
	var span=31 if wide else 11
	for i in span:
		var x=.191+fposmod(.287*i,.423)
		var v=fposmod(t*(.13+.019*(i%9))+.727*i,1.)
		var p=d.at(x,.012+.437*v*v)
		var z=d.loc.size.y/941.
		var power=sin(PI*v)
		ln(p.x,p.y,p.x,p.y-z*(2.+13.*v),fade(Color("b9deff"),power*.41),1.15*z)
		disc(p.x,p.y,1.21*z,fade(PAPER,power*.72))
	if not wide:return
	# Run-off follows the two bends in the transparent channel and exits left of the table.
	for i in 7:
		var v=fposmod(t*.51+.147*i,1.)
		var p=d.at(lerpf(.106,.184,smoothstep(.10,.62,v)),.46*v)
		disc(p.x,p.y,2.,fade(Color("c9e6ff"),.65*sin(v*PI)))

func memory(d,n,t):
	var u=smoothstep(.04,2.85,t)
	var gallery=g.shell.panel=="picture"
	var act=g.stage.acting
	if n in [0,1,2]:
		match n:
			0:d.draw_cel("rainledge25",.286,.392+.051*u,1.35-.176*u,.413)
			1:d.draw_cel("rainledge25",.73,.581,1.32+.043*u,.462)
			2:d.draw_cel("rainledge25",.782,.837,1.893+.048*u,.594)
		water(d,d.now,true)
		return
	if n==5:
		d.draw_cel("rainjoin25",.526,.502,1.079+.066*u,.416)
		# Thermobonded filament loses its bright blue sheen as it cools.
		var cool=smoothstep(.18,2.23,t)
		for i in range(11):
			var x=861.-i*28.6
			var y=476.+(i*4.1)+i*i*.154
			var p=d.at(x/1672.,y/941.)
			var q=d.at((x-19.)/1672.,(y+3.4+.375*i)/941.)
			ln(p.x,p.y,q.x,q.y,fade(Color("b1e7ff"),(1.-cool)*.54),1.38)
		return
	if n>=8:
		d.draw_cel("rainfit25",.638 if n==8 else .51,.404 if n==8 else .518,1.247-.036*u if n==8 else 1.016,.411 if n==8 else .493)
		var closed=act.blink_at("x") if not gallery else fposmod(d.now,4.96)<.116
		if g.cfg.motion and (closed or (n==9 and t>1.02 and t<1.52)):
			d.pose_layer("rainfitrest25",Rect2(974,245,178,91))
		d.pose_layer("rainfitrest25",Rect2(1077,349,73,45))
		if g.cfg.motion and n==9:g.stage.steam(d.at(.917,.812))
		return
	match n:
		3:d.draw_cel("rainbrothers25",.5,.5,1.,.5)
		4:d.draw_cel("rainbrothers25",.699,.378,1.483+.042*u,.421)
		6:d.draw_cel("rainbrothers25",.308,.283,2.146+.019*u,.547)
		7:d.draw_cel("rainbrothers25",.719,.305,2.05-.054*u,.486)
	# A wafer has left the box. The remaining one stays visible whenever the UI is hidden.
	d.pose_layer("rainrest25",Rect2(1341,821,46,52))
	for i in 2:
		var who=["b","x"][i]
		var blink=act.blink_at(who) if not gallery else fposmod(d.now+1.39*i,4.67)<.119
		if g.cfg.motion and blink:
			var lids=[[Rect2(585,210,113,65),Rect2(716,277,59,49)],[Rect2(1122,311,73,45),Rect2(1232,280,72,47)]][i]
			for patch in lids:d.pose_layer("rainrest25",patch)
		var speak=g.cfg.motion and not gallery and act.utter(who)
		if speak==(i==0):
			d.pose_layer("rainrest25",[Rect2(601,347,94,58),Rect2(1213,387,65,40)][i])

func dressing(d,who,t,insert):
	var u=smoothstep(.01,2.79,t)
	if insert:d.draw_cel("cotbrace25",.535,.779,1.927+.04*u,.582)
	elif who=="b":d.draw_cel("cotbrace25",.239,.398,1.79+.032*u,.441)
	elif who==DOCTOR:d.draw_cel("cotbrace25",.816,.353,1.733+.044*u,.42)
	else:d.draw_cel("cotbrace25",.5,.5,1.,.5)
	# The final anatomy cel has the arm resting on its support and a fully
	# visible wrist. Use the first performance cel only for open eyes and lips.
	for k in 2:
		var actor=["b",DOCTOR][k]
		var eyes=[Rect2(394,337,124,61),Rect2(1278,328,110,43)][k]
		var mouth=[Rect2(409,416,59,37),Rect2(1316,400,58,36)][k]
		if not g.cfg.motion or not g.stage.acting.blink_at(actor):d.pose_layer("cotside25",eyes)
		if not g.cfg.motion or not g.stage.acting.utter(actor):d.pose_layer("cotside25",mouth)

func supper(d,t):
	# First the hand on the rim, then the patient's reaction, then
	# both at rest. Each cut has a fixed wrist and a real support point.
	if t<1.19:
		d.draw_cel("soupward25",.649,.735,2.46-.084*smoothstep(.05,1.19,t),.486)
	elif t<2.09:
		d.draw_cel("soupsettle25",.242,.332,2.13-.043*smoothstep(1.19,2.09,t),.459)
		if t>1.34 and t<1.73:d.pose_layer("souplift25",Rect2(423,288,111,55))
		return
	else:
		d.draw_cel("soupsettle25",.5,.5,1.024-.024*smoothstep(2.09,4.24,t),.5)
		if g.cfg.motion:
			for i in 2:
				var shut=g.stage.acting.blink_at(["b","j"][i]) if g.shell.panel!="picture" else fposmod(d.now+i*1.6,5.19)<.13
				if shut:d.pose_layer("souplift25",[Rect2(423,288,111,55),Rect2(1181,229,140,58)][i])
	g.stage.steam(d.at(.55,.72))

const DROP_TIMES=[.91,2.74]
const FALL=.395

# These sounds follow the player's text clock. They pause with the log, and
# leaving mid-shot never schedules a drop in a different room.
func cue(beat,i,lo,hi):
	if g.fast:return
	if (beat==0 and i==9) or (beat==9 and i==4):
		for hit_at in DROP_TIMES:
			if lo<hit_at and hit_at<=hi:g.sound.fx("water",.29 if beat==0 else .54,.89 if beat==0 else 1.13)
	if beat==9 and i==4 and lo<.16 and .16<=hi:g.sound.fx("bowl",.24,.81)
	if beat==9 and i==6 and lo<.25 and .25<=hi:g.sound.fx("pencil",.33,.94)
	if beat==5 and i==8 and lo<.48 and .48<=hi:g.sound.fx("tap",.18,1.12)
	if beat==6 and i==8 and lo<1.37 and 1.37<=hi:g.sound.fx("cloth21",.34,.89)
	if beat==7 and i==2 and lo<.56 and .56<=hi:g.sound.fx("tap",.31,.91)

# The receipt never lists what was inside the coat. Only the wearer, seal and
# outer garment can be checked against the bag. Keep the two numbers coupled.
const GARMENT_SEAL="衣  ·  071"
const RECEIPT_INK=Color("1e3453")
const RECEIPT_TEAL=Color("125d68")

func receipt(d,t):
	var u=smoothstep(.04,2.74,t)
	d.draw_cel("cotslip25",.465-.038*u,.512,1.05+.125*u,.446)
	g.draw_set_transform(d.loc.position,.0,d.loc.size/Vector2(1672.,941.))
	txt("深井救援组    /    衣物移交联",396,311,32,RECEIPT_INK,"bold")
	txt("本人留存",913,310,27,RECEIPT_TEAL,"bold")
	ln(331,348,1071,348,RECEIPT_TEAL,2.)
	txt("物主",349,423,30,RECEIPT_TEAL,"ui")
	txt("白序",504,424,38,RECEIPT_INK,"serif")
	txt("封号",719,423,30,RECEIPT_TEAL,"ui")
	txt(GARMENT_SEAL,873,424,36,RECEIPT_INK,"bold")
	ln(331,460,1071,460,fade(RECEIPT_INK,.33))
	txt("单独封存",349,528,30,RECEIPT_TEAL,"ui")
	txt("旧外衣一件，衣上有胶布",504,528,34,RECEIPT_INK,"serif")
	ln(331,572,1071,572,fade(RECEIPT_INK,.33))
	txt("请隔袋核对封号，勿拆封",349,635,26,RECEIPT_INK,"ui")
	g.draw_set_transform(Vector2.ZERO)

func custody(d,t,release):
	var u=smoothstep(.02,2.76,t)
	# Cut back to Bai while the bag is collected. A hard cut from fingers
	# touching the knot to an empty tray would make his hand pop out.
	if release and g.cfg.motion and t>=1.37:
		patient(d,t-1.37,6,8)
		return
	if release:d.draw_cel("cotcord25",.502,.653,1.445+.052*u,.486)
	else:d.draw_cel("cotseal25",.457-.059*u,.604,1.021+.213*u,.519)
	g.draw_set_transform(d.loc.position,.0,d.loc.size/Vector2(1672.,941.))
	txt("白序",368,648,36,RECEIPT_INK,"serif")
	ln(487,609,487,658,fade(RECEIPT_TEAL,.63),2.)
	txt(GARMENT_SEAL,529,646,34,RECEIPT_INK,"bold")
	g.draw_set_transform(Vector2.ZERO)

func condensation(d,t,caught):
	var u=smoothstep(.01,3.26,t)
	d.draw_cel("cotbare25",.465,.567,1.091+.064*u if caught else 1.024+.044*u,.532)
	if caught:
		# Keep the dry membrane from the clean plate. The lower half changes
		# only after the reverse shot of Ji placing the basin.
		d.pose_layer("cotdrip25",Rect2(0,508,1672,433))
	var top=d.at(748./1672.,282./941.)
	var bottom=d.at(748./1672.,(699. if caught else 822.)/941.)
	var scale_=d.loc.size.y/941.
	var play=t if g.cfg.motion else .43
	var prior=-1.
	var upcoming=4.45
	for h in DROP_TIMES:
		if play<h-FALL:
			upcoming=h
			break
		prior=h
	var age=play-prior
	var size_=smoothstep(-.28,.94,age)
	if upcoming-play<FALL+.23:size_=maxf(size_,1.-smoothstep(FALL,FALL+.23,upcoming-play))
	var edge=Color("caebff")
	var dark=Color("4762a2")
	if size_>.04:
		var size=scale_*size_
		var q=top+Vector2.DOWN*(13.*size)
		poly([top+Vector2(-4,0)*size,top+Vector2(4,0)*size,q+Vector2(9,0)*size,q-Vector2(9,0)*size],dark)
		for dir in [-1,1]:ln(top.x+4.*size*dir,top.y,q.x+8.*size*dir,q.y,edge,1.5)
		disc(q.x,q.y,8.9*size,dark)
		g.draw_arc(q,8.9*size,-.09,PI+.09,20,edge,1.8,true)
		disc(q.x-3*size,q.y-2*size,2.2*size,Color.WHITE)
	if not g.cfg.motion:return
	if age>=-FALL and age<0.:
		# The fall accelerates until the drop intersects the inside, not the rim.
		var time_=(age+FALL)/FALL
		var center_=top.lerp(bottom,time_*time_)+Vector2.DOWN*scale_*15.*(1.-time_*time_)
		g.draw_set_transform(center_,0.,Vector2(scale_,scale_*(1.1+.51*time_)))
		disc(0,0,7.,dark)
		circle(0,0,7.,edge,1.7)
		disc(-2.,-2.,2.,Color.WHITE)
		g.draw_set_transform(Vector2.ZERO)
	elif age>=0. and age<.72:
		var k=age/.72
		g.draw_set_transform(bottom,0.,Vector2(scale_,scale_*.145))
		circle(0,0,5.+107.*k,fade(edge,.95*(1.-k)),2.6)
		if age>.08:circle(0,0,3.+76.*(k-.11),fade(edge,.56*(1.-k)),2.2)
		g.draw_set_transform(Vector2.ZERO)
		for i in 4:
			var a=age/(.21+.032*i)
			if a>=1.:continue
			var p=bottom+Vector2((i-1.5)*a*33.,-(91.+15.*i)*a*(1.-a))*scale_
			disc(p.x,p.y,2.7*scale_*(1.-a),edge)

func signed_page(d,t):
	var u=smoothstep(.0,2.58,t)
	d.draw_cel("cotsign25",.464-.036*u,.473,1.093+.091*u,.444)
	var ratio=d.loc.size/Vector2(1672.,941.)
	g.draw_set_transform(d.loc.position,.0,ratio)
	var ink=Color("233254")
	txt("深井　　现场笔录",201,292,19,ink,"bold")
	txt("01",743,292,19,ink,"mono")
	ln(191,307,779,307,fade(ink,.6))
	for i in 2:txt(g.flow.active().statement25[i],187.-i*5.,351.+50.*i,26,ink,"serif")
	ln(177,419,778,419,fade(ink,.29))
	txt("本人签名",540,484,20,ink,"ui")
	# Ink rests at the nib. No automatic pen stroke over a stationary hand.
	for stroke in [
		[684,434,675,446,662,449],[658,447,654,489],[659,450,700,444,695,487],
		[658,468,686,464],[655,486,695,482],[745,429,753,436],[720,446,786,440],
		[724,446,719,469,709,489],[734,456,771,451,753,464],[745,460,757,467],
		[724,473,786,465,776,476],[754,471,752,491,742,486,748,492,780,489,801,485]]:
		var a=PackedVector2Array()
		for i in range(0,stroke.size(),2):a.append(Vector2(stroke[i],stroke[i+1]))
		g.draw_polyline(a,ink,3.15,true)
	g.draw_set_transform(Vector2.ZERO)

func patient(d,t,beat,i):
	var u=smoothstep(.01,3.8,t)
	if beat==9 and i==0:d.draw_cel("cotlisten25",.036,.774,2.148-.246*u,.46)
	elif beat==9 and i==3:d.draw_cel("cotlisten25",.502,.407,1.015+.014*u,.422)
	elif beat==9 and i==5:d.draw_cel("cotlisten25",.509,.399,1.371+.143*u,.393)
	else:d.draw_cel("cotlisten25",.469 if i%2 else .557,.393,1.318+.048*u,.377)
	if g.cfg.motion:
		if g.stage.acting.blink_at("b") or (beat==9 and i==5 and .98<t and t<1.39):
			d.pose_layer("cottell25",Rect2(748,337,114,44))
			d.pose_layer("cottell25",Rect2(907,337,69,44))
		if g.stage.acting.utter("b"):d.pose_layer("cottell25",Rect2(816,445,90,56))

func review_high(s):
	if s.key in ["reunion","callback"]:return false
	var k=int(g.flow.active().examine37)
	return (k==0 and s.line==5) or (k==1 and s.line==0) or (k==3 and s.line==4) or (k==8 and s.line==7)

# The two photographs contain one mark on a single post. This overlay
# belongs to the reader. Neither file gets a fabricated exposure time.
func rail_comparison(d,t,marked):
	d.draw_cel("railprints25",.5,.5,1.,.5)
	ln(800,0,800,H,DEEP,5.)
	if g.text_hidden:return
	var color_=Color("bcffef")
	for k in 2:
		var pos=d.at([488.,1250.][k]/1672.,[525.,592.][k]/941.)
		var u=smoothstep(.09,.89,t-k*.34) if marked else .0
		if u>.001:
			var r=[49.,61.][k]+12.*(1.-u)
			g.draw_arc(pos,r,PI*.22,PI*(.22+1.99*u),64,fade(DEEP,.7),6.5,true)
			g.draw_arc(pos,r,PI*.22,PI*(.22+1.99*u),64,color_,2.7,true)
		var x=101.+k*800.
		var y=234. if not marked else 164.
		gradient(x-27,y-48,406,77,fade(DEEP,.94),fade(DEEP,0.),true)
		ln(x-10,y-27,x-10,y+4,color_,3.)
		txt(["栈桥   /   俯拍","栈桥   /   贴近桥面"][k],x+10,y,24,PAPER,"bold")

func review(s,b):
	if s.mode!="talk" or s.key in ["reunion","callback"]:return false
	var d=g.stage.directing
	var t=g.flow.char_time if g.cfg.motion else 3.
	var i=int(s.line)
	var k=int(b.examine37)
	var u=smoothstep(.05,2.81,t)
	if k==1:
		if s.dialogue==b.branches[0]:
			rail_comparison(d,t,i==1)
			return true
		if i==0:
			receipt(d,t)
			return true
	if s.who in [DOCTOR,"潘翎"]:
		g.stage.ambient_frame(s.bg,true)
		g.stage.portrait(s.who,s.mood,686 if s.who==DOCTOR else 911,true,1.11 if k in [4,8] else 1.054,928)
		return true
	if s.who not in ["b","j","n"]:return false
	if k==0 and i==5:
		d.draw_cel("reviewroom25",.712,.821,2.12+.083*u,.618)
		var p=d.at(1237./1672.,792./941.)
		var btm=d.at(1009./1672.,797./941.)
		var ray=p.lerp(btm,smoothstep(.38,1.56,t))
		ln(p.x,p.y,ray.x,ray.y,Color("a6faff"),2.35)
		disc(ray.x,ray.y,3.,PAPER)
		return true
	if k==3 and i==4 or k==8 and i==7:
		d.draw_cel("reviewroom25",.348+.034*u,.859,2.014+.064*u,.648)
		return true
	if k==0 and i==0:
		d.draw_cel("reviewroom25",.50,.5,1.041-.041*u,.5)
	elif s.who=="b":
		d.draw_cel("reviewroom25",.32 if i%2==0 else .29,.262,1.881+.045*u if k in [3,7,8] else 1.617+.027*u,.403)
	elif s.who=="j":
		d.draw_cel("reviewroom25",.691,.373,1.827-.042*u if k in [6,7,10] else 1.614+.033*u,.404)
	else:
		d.draw_cel("reviewroom25",.50,.482,1.065+.025*u,.48)
	var a=g.stage.acting
	for actor in ["b","j"]:
		if g.cfg.motion and (a.blink_at(actor) or (actor=="b" and k==7 and i==3 and 1.17<t and t<1.67)):
			var eyes=[Rect2(404,216,66,30),Rect2(497,214,57,30)] if actor=="b" else [Rect2(1103,332,57,32),Rect2(1175,318,70,38)]
			for part in eyes:d.pose_layer("reviewblink25",part)
		var speaking=g.cfg.motion and a.utter(actor)
		if speaking==(actor=="b"):
			d.pose_layer("reviewblink25",Rect2(451,294,68,34) if actor=="b" else Rect2(1166,398,54,40))
	return true

func visitor(d,t,i):
	# Keep the table out of this reverse angle. Tea only arrives on the 31st.
	var u=smoothstep(.015,3.16,t)
	d.draw_cel("soupsettle25",.723 if i%2==0 else .792,.302,1.99+.079*u,.391)
	if g.cfg.motion and g.stage.acting.blink_at("j"):d.pose_layer("souplift25",Rect2(1181,229,140,58))

func bedside(s,beat):
	var d=g.stage.directing
	var t=g.flow.char_time if g.cfg.motion else 3.
	var i=int(s.line)
	var u=smoothstep(.05,2.54,t)
	if beat==4 and i<10:
		d.scene("rainbrothers25",i,t,g.stage.shot_age)
		return true
	if beat==0 and i==0:
		d.draw_cel(WARD,.911,.477,1.944-.14*u,.425)
		return true
	if beat==0 and i==4 or beat==1 and s.who=="j":
		# The visitor has stepped outside the screen before records are opened.
		d.draw_cel(WARD,.785,.421,1.905+.054*u,.395)
		return true
	if beat==0 and i==9:
		condensation(d,t,false)
		return true
	if beat==0 and i in [1,2,3,5,6,7,8] or beat==1 and s.who=="b" or beat==2 and s.who in ["b",DOCTOR]:
		dressing(d,s.who,t,beat==0 and i==5)
		return true
	if beat==4 and i==10:
		d.draw_cel(TRAY,.784,.52,1.865+.038*u,.407)
		return true
	if beat==5 and i==8:
		d.draw_cel("cotgive25",.582-.065*u,.4,1.061+.074*u,.456)
		return true
	if beat==6 and i==0:
		receipt(d,t)
		return true
	if beat==6 and i in [4,8]:
		custody(d,t,i==8)
		return true
	if beat==7 and i==2:
		d.draw_cel("cotlid25",.57,.44,1.044+.112*u,.438)
		return true
	if beat==5 and i==0:
		d.draw_cel(WARD,.882-.106*u,.45,1.867-.193*u,.422)
		return true
	if beat==2 and i in [0,5,7]:
		if i==5:patient(d,t,beat,i)
		elif i==7:d.draw_cel(WARD,.921,.521,1.68+.057*u,.433)
		else:d.draw_cel(TRAY,.475,.395,2.02+.032*u,.462)
		return true
	if beat==5 and i==4:
		d.draw_cel(WARD,.53,.283,1.842+.037*u,.412)
		return true
	if beat in [5,6,7,8] and s.who in ["b","j"]:
		if s.who=="j":visitor(d,t,i)
		else:patient(d,t,beat,i)
		return true
	if beat==6 and s.who==DOCTOR:
		dressing(d,s.who,t,false)
		return true
	if beat==9:
		match i:
			0,3,5:patient(d,t,beat,i)
			1:dressing(d,s.who,t,false)
			2:
				d.draw_cel("cotbasin25",.503,.5,1.018-.017*u,.5)
				if g.cfg.motion and (t<.135 or g.stage.acting.blink_at("j")):
					d.pose_layer("cotquiet25",Rect2(911,274,84,52))
					d.pose_layer("cotquiet25",Rect2(1005,230,103,62))
				if not g.cfg.motion or t<.54 or t>1.97 or fmod(t,.33)<.14:d.pose_layer("cotquiet25",Rect2(1006,351,81,47))
			4:condensation(d,t,true)
			6:signed_page(d,t)
			_:return false
		return true
	return false
