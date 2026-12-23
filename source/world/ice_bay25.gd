extends "res://ui/ink.gd"
# Everything on the read-only desk is registered in full-plate coordinates,
# both in a close lens and while the investigator walks past it.
const BAY="readbay25"
const PLATE="xshaft25"
const APRICOT=Color("ffc976")
const INDIGO=Color("102149")
const TITANIUM=Color("4c6389")

func bay(r,shade):
	var sec=g.time if g.cfg.motion else 1.3
	var unit=r.size.x/1860.
	var phase=fposmod(sec*.275,1.)
	var emitted=g.s.ev.has("receipt")
	var pulse=smoothstep(.05,.88,phase)
	for k in 2:
		var center_=r.position+r.size*Vector2(.449 if k==0 else .554,.489)
		var a=1.-absf(float(k)-pulse)
		var tone=LIT if k==0 else APRICOT
		circle(center_.x,center_.y,unit*(21.+6.*a),fade(tone*shade,.1+.5*a),1.4*unit)
	if emitted:
		# Only the outbound packet is documented. No simulated incoming
		# message until the player explicitly reconstructs that lower bound.
		var spot=r.position+r.size*Vector2(.449+pulse*.105,.489)
		var strength=sin(PI*pulse)
		ln(spot.x-17*unit,spot.y,spot.x,spot.y,fade(LIT,.93*strength),unit*3.)
		disc(spot.x,spot.y,5*unit,fade(PAPER,.85*strength))
	var blip=pow(maxf(.0,sin(sec*2.3)),5.)
	for point in [Vector2(.188,.137),Vector2(.731,.12),Vector2(.261,.202)]:
		var p=r.position+r.size*point
		disc(p.x,p.y,10*unit,fade(APRICOT,.27*blip))
		disc(p.x,p.y,2.8*unit,fade(PAPER,.79*blip))
	if g.s.ev.has("suggest"):
		var p=r.position+r.size*Vector2(.162,.514)
		ln(p.x,p.y,p.x+102*unit,p.y-42*unit,fade(LIT,.75),2.8*unit)
	if g.s.ev.has("work"):
		var pin=r.position+r.size*Vector2(.809,.528)
		for j in range(-1,2):disc(pin.x+j*11*unit,pin.y,2.6*unit,APRICOT)

func record(index,t):
	var cam=smoothstep(.08,2.55,t)
	var w=lerpf(3470.,3720.,cam)
	var viewport=Rect2(clampf(750.-[.19,.50,.809][index]*w,1600.-w,0.),432.-w*.4543*.49,w,w*.4543)
	draw_tex(BAY,viewport.position.x,viewport.position.y,viewport.size.x,viewport.size.y)
	bay(viewport,Color.WHITE)
	var a=1. if not g.cfg.motion else .74+.26*smoothstep(.04,.34,t)
	var x=81. if index==2 else 1053.
	var title=["维护建议   /   随单读数","本站提交联   /   发出","阵列处置   /   开工"][index]
	var number=["0.79 s","23:28","23:41"][index]
	var detail=["公示阈值       0.80 s","单程       14 分钟","工号       未显示"][index]
	var tone=APRICOT if index==2 else MINT
	gradient(x-18,241,450,245,fade(DEEP,a*.95),fade(INDIGO,a*.76),true)
	ln(x-16,241,x+104,241,fade(tone,a),3.)
	txt(title,x+12,292,23,fade(tone,a),"bold")
	txt(number,x+9,391,74,fade(PAPER,a),"mono")
	txt(detail,x+14,448,23,fade(PALE,a))

func insert(s,b,place):
	if s.mode!="talk" or s.key in ["reunion","callback"]:return false
	var t=g.flow.char_time if g.cfg.motion else 2.81
	var i=int(s.line)
	if b.get("shaft_station25",false) and i==0:
		for e in b.spots:
			if s.dialogue==e.get("lines",[]):
				var w=3040.+smoothstep(.03,2.14,t)*126.
				var plate_size=g.tex(place).get_size()
				var h=w*plate_size.y/plate_size.x
				var posx=clampf(810.-e.at[0]*w,W-w,.0)
				var rect_=Rect2(posx,clampf(394-e.at[1]*h,H-h,.0),w,h)
				draw_tex(place,posx,rect_.position.y,w,h)
				station(place,rect_,Color.WHITE)
				return true
	if place==BAY and b.has("originals25") and i==0:
		for n in b.spots.size():
			if s.dialogue==b.spots[n].get("lines",[]):
				record(n,t)
				return true
	if b.get("deck_records25",false) and i==0:
		for n in b.spots.size():
			if s.dialogue==b.spots[n].get("lines",[]):
				close_reader(n,t)
				return true
	var cue=b.get("shaft25","")
	var director=g.stage.directing
	if s.chapter=="030" and b.get("wardrobe","") in ["rail","seat","sign","receipt","lock"]:
		if s.who in ["b","j"] and b.wardrobe!="lock":
			director.scene("lampside30",1 if s.who=="b" else 2,t,g.stage.scene_age)
			return true
		if b.wardrobe=="lock":
			# His voice comes from outside. Do not show him by the bed.
			photo("polarward25",Rect2(0,0,W,H),Color.WHITE,2.35+.06*smoothstep(.2,2.41,t),Vector2(.989,.41))
			return true
	if s.chapter=="030" and (b.get("fork","")=="i32" or b.get("arc_title","")=="白梨留在井下") and s.who in ["b","j"]:
		director.scene("lampside30",1 if s.who=="b" else 2,t,g.stage.scene_age)
		return true
	if cue=="at_door":
		# Keep the patient on the deck until the two have stood up.
		if s.who=="b":waking(6,t)
		else:
			g.stage.ambient_frame(s.bg,true)
			g.stage.portrait("j","focus",900,true,1.163,934)
		return true
	if not b.has("shaft25") or s.dialogue!=b.get("lines",[]):return false
	if cue=="passage":
		if s.who=="岑砾":
			g.stage.ambient_frame("well",true)
			g.stage.portrait(s.who,s.mood,988,true,1.112,912)
		else:
			director.scene("passageguard30",3 if s.who=="j" else 5 if s.who=="b" else 0,t,g.stage.scene_age)
		return true
	if cue=="triage" and i in [4,5,6]:
		if i==5:
			g.stage.ambient_frame("ward",true)
			g.stage.portrait("袁医官","focus",608,true,1.096,923)
		else:
			photo("polarward25",Rect2(0,0,W,H),Color.WHITE,1.69+.046*smoothstep(0.,3.,t),Vector2(.996 if i==4 else .619,.55))
		return true
	if b.shaft25=="collapse" and i!=11:return rupture(i,t)
	if b.shaft25=="warning" and i in [5,6]:
		close_reader(1,t)
		return true
	if b.shaft25=="cold" and i in [0,3,4,5,6,7]:
		if i==3:
			grating(3.,true)
			rect(.0,.0,W,H,fade(INDIGO,.59))
			gradient(0,0,W*.71,H,fade(DEEP,.91),fade(DEEP,0.),true)
			txt("智核     /     站内应急",143,278,26,MINT,"bold")
			txt("医疗请求已发出",139,383,48,PAPER,"heading")
			ln(144,416,577,416,LINE,2.)
			txt("站内     等待签收记录",143,478,26,PALE)
			txt("站外     尚无回执",143,538,26,APRICOT)
		elif i==4:
			photo(NAV,Rect2(0,0,W,H),Color.WHITE,2.37-.11*smoothstep(.1,1.6,t),Vector2(.0,.40))
		elif i in [5,7]:
			g.stage.ambient_frame(s.bg,true)
			g.stage.portrait("j","focus",849,true,1.20,935)
		else:
			waking(i,t)
		return true
	if b.shaft25=="ladder":
		var k=smoothstep(.05,2.74,t)
		match i:
			0:
				# Establish the scale of the shaft before the close-up.
				g.stage.cinema().cut(PLATE,0,1.027+.035*k,.31,.84)
			1:g.stage.cinema().cut(PLATE,1,1.015+.04*k,.47,.33)
			2:
				# Rung and weight-bearing foot only, no cut across the face.
				# Position the bearing foot above captions and keep the HUD
				# clear of the ladder. Continue the same sight line.
				var view=Rect2(453,267+10*k,335,188.44)
				image_part(PLATE,view,Rect2(0,-112,W,H))
				rect(0,788,W,112,DEEP)
			6:g.stage.cinema().cut(PLATE,3,1.064-.045*k,.33,.19)
			7:
				# Stay on the mark across his knuckles as the camera changes focus.
				g.stage.cinema().cut(PLATE,2,1.85+.18*k,.487,.36+.1*k)
			_:return false
		return true
	if b.shaft25=="collapse" and i==11:
		grating(3.,true)
		rect(.0,.0,W,H,fade(Color("101735"),.21))
		gradient(0.,0.,W,H,fade(DEEP,.09),fade(DEEP,.64))
		if g.cfg.motion:rect(0.,0.,W,H,fade(Color.BLACK,smoothstep(1.41,3.21,t)*.94))
		return true
	if b.shaft25=="cold" and i==1:
		grating(3.,true)
		rect(0.,0.,W,H,fade(Color("8ca6cc"),.23))
		gradient(0.,0.,W,H,fade(Color("e7ffff"),.4),fade(DEEP,.13))
		return true
	if b.shaft25=="tape":
		if i==6 or i==8:
			grating(minf(1.17,t) if i==6 else t+1.17,i==8 or t>=1.17)
			return true
		if i==7:
			g.stage.cinema().cut(PLATE,1,1.11,.58,.47)
			return true
	return false

func station(id,r,shade):
	var t=g.time if g.cfg.motion else 1.41
	var u=r.size.x/1921.
	var base=r.position
	var ev=g.s.ev
	var active=g.s.get("temp",{}).get("pending","")
	if id=="deedhall25":
		# The green seam is the condition of the link only. Never paint
		# three successful signatures on these receivers.
		var a=base+Vector2(1024.,279.+167.*(.5+.5*sin(t*1.63)))*u
		disc(a.x,a.y,u*3.3,shade*MINT)
		if ev.has("old") or active=="old":
			var p=base+Vector2(440.,411.)*u
			g.draw_arc(p,45.*u,t*.35,t*.35+4.9,36,fade(APRICOT*shade,.86),2.2*u,true)
		if ev.has("gap") or active=="gap":
			for j in 3:
				var p=base+Vector2(1456.+70.*j,430.-13.*j)*u
				var len_=u*(10.+15.*(.5+.5*sin(2.*t+j)))
				ln(p.x-len_,p.y,p.x+len_,p.y,shade*(INDIGO if j==1 else TITANIUM),2.*u)
				if j!=1:disc(p.x,p.y,4.8*u,shade*PAPER)
	elif id=="beaconbay25":
		# Two differently timed views of the same light. Only the near
		# light moves. The fourth, fainter reference star stays registered.
		for i in 2:
			var a=base+Vector2(400.,405.+42.*i)*u
			disc(a.x-38.*u,a.y+4.*u,1.4*u,shade*PAPER)
			var offset=Vector2(-20.+40.*i,-7.+i*5.)*u
			var phase=fposmod(t+.246*i,1.82)
			var live=not g.cfg.motion or phase<.57 or phase>.90 and phase<1.17
			disc(a.x+offset.x,a.y+offset.y,u*(3.9 if live else 1.6),shade*SUN)
			var hub=base+Vector2(896.+129.*i,447.)*u
			var ang=-PI/2.+fposmod(t*.4+.7*i,1.)*TAU
			var col=MINT if ev.has("broadcast") else APRICOT
			g.draw_arc(hub,u*34.,ang,ang+.895,19,fade(shade*col,.83),2.2*u,true)
		var buoy=base+Vector2(1697.,229.)*u
		if ev.has("yardbits") and (not g.cfg.motion or fposmod(t,1.82)<.57 or fposmod(t,1.82)>.90 and fposmod(t,1.82)<1.17):
			disc(buoy.x,buoy.y,3.5*u,MINT*shade)
	elif id=="hearingloop25":
		var origin=base+u*Vector2(533,460)
		var playing=g.s.get("who","")=="x" or active=="full"
		for n in range(13):
			var p=origin+u*Vector2((n-6)*4.,0.)
			var hh=u*(3.+(sin(t*11.-n*.83)+1.)*(9.2 if playing else 1.51))
			ln(p.x,p.y-hh,p.x,p.y+hh,shade*LIT,1.6*u)
		if ev.has("independent"):
			var hinge=base+Vector2(930.,499.)*u
			circle(hinge.x,hinge.y,14.*u,shade*PAPER,u*1.5)
	elif id=="triagevault25":
		for i in 2:
			var p=base+Vector2(907.+67.*i,449.)*u
			var y=p.y+(.5-fposmod(.72*t+i*.39,1.))*56.*u
			ln(p.x-18.*u,y,p.x+18.*u,y,MINT*shade,2.7*u)
		if ev.has("access") or active=="access":
			var route=[Vector2(1478,486),Vector2(1533,484),Vector2(1593,499),Vector2(1630,479)]
			var travel=fposmod(t*.78,3.)
			var n=floori(travel)
			var point=base+u*route[n].lerp(route[n+1],travel-n)
			disc(point.x,point.y,4.4*u,shade*PAPER)

func grating(t,rolling):
	# Close to deck level. The low-g drop over 0.6 m takes 0.64 s.
	# Each contact loses normal kinetic energy. The last stretch rolls
	# without slip until the lower rim meets the flush retaining stud.
	var dark=Color("081325")
	g.stage.cinema().cut(PLATE,0,2.34,.0,.8)
	gradient(0,.0,W,488,fade(INDIGO,.3),fade(dark,.79))
	poly([Vector2(0,350),Vector2(W,310),Vector2(W,H),Vector2(0,H)],Color("304267"))
	ln(0,351,W,311,TITANIUM,8.)
	for i in 6:
		var y=410.+59*i+5*i*i
		ln(0,y,W,y-40.,dark,9.+i*3.)
		ln(0,y+6+i*1.4,W,y-34+i*1.4,TITANIUM,2.5)
	for i in range(-2,9):
		var x=95.+i*210.
		var reach=x+(x-740.)*.26
		ln(x,350-x*.025,reach,900,dark,13.)
		ln(x+8,350-x*.025,reach+12,900,fade(PALE,.38),2.5)
	for i in 5:
		var x=60.+i*351.
		ln(x,378.-x*.025,x+123,375.-x*.025,APRICOT,6.)
	var radius=73.
	var seconds=clampf(t,0.,4.)
	var e=.0
	if seconds<.638:e=.6-1.4715*seconds*seconds
	elif seconds<.983:
		var a=seconds-.638
		e=.508*a-1.4715*a*a
	elif seconds<1.116:
		var a=seconds-.983
		e=.196*a-1.4715*a*a
	if not g.cfg.motion:e=.0
	var height=maxf(.0,e)*711.
	var roll=minf(1.,maxf(.0,(seconds-.64)/2.22)) if g.cfg.motion else 1.
	var travel=156.*minf(seconds/.64,1.)+616.*(1.-pow(1.-roll,1.39))
	if not rolling:travel=minf(355.,travel)
	var x=345.+travel
	var y=581.-x*.025
	# The front and rear rims project as two circles offset by the
	# width of the roll, with an open centre through which steel is seen.
	g.draw_set_transform(Vector2(x+4,y+4),-.025,Vector2(1.,.14))
	disc(0,0,101,fade(dark,.54-.35*clampf(height/460.,.0,1.)))
	g.draw_set_transform(Vector2(x,y-radius-height),-.025)
	for dx in range(-21,1):
		circle(dx,0,52,Color("364764") if dx<0 else INDIGO,39.)
	circle(0,0,53,Color("728cb1"),37.)
	circle(0,0,68,Color("b7c9d9"),6.)
	circle(0,0,34,Color("e5e0d1"),7.)
	for j in 4:
		var theta=travel/radius+1.57*j
		g.draw_arc(Vector2.ZERO,55.,theta,theta+.34,14,Color("aebed1"),24.,true)
	g.draw_set_transform(Vector2.ZERO)
	var bolt=1190.
	var foot=581.-bolt*.025
	g.draw_set_transform(Vector2(bolt,foot),0.,Vector2(1.,.57))
	disc(0,4,42,dark)
	disc(0,0,37,TITANIUM)
	disc(0,-17,28,dark)
	disc(0,-24,28,Color("90a4b8"))
	ln(-12,-31,12,-16,INDIGO,6.)
	g.draw_set_transform(Vector2.ZERO)

const FRACTURE="fracture25"
const NAV="navbridge25"
const CENTRES=[Vector2(.127,.225),Vector2(.500,.428),Vector2(.874,.53)]
const REPORT=["属实","相反","无法确认"]

func deck(area,shade,labels=true):
	var u=area.size.x/1860.
	var gate=area.position+area.size*CENTRES[0]
	var ring=area.position+area.size*CENTRES[1]
	var station=area.position+area.size*CENTRES[2]
	var evac=g.s.chapter in ["029","030"]
	var readout=Color("e2f5ff")*shade
	var now=g.time if g.cfg.motion else 1.
	if labels:
		var line="生活区清点" if evac else "生活区"
		center(line,gate.x-84*u,gate.y+9*u,168*u,roundi(24*u),readout,"bold")
		center("站内    接通" if evac else "站内通信",station.x-110*u,station.y-11*u,220*u,roundi(22*u),MINT*shade,"bold")
		if evac:center("外线    中断",station.x-110*u,station.y+30*u,220*u,roundi(22*u),APRICOT*shade,"bold")
	var speak=evac and g.s.who=="s"
	var speed=now*(4.3 if speak else 1.8)
	for k in range(2):
		var gain=fposmod(speed*.33+.5*k,1.)
		g.draw_set_transform(ring,0.,Vector2(1.,.455))
		circle(0.,0.,(92.+gain*(42. if speak else 18.))*u,fade(MINT,.47*(1.-gain)),1.75*u)
		g.draw_set_transform(Vector2.ZERO)
	if evac:
		var progress=fposmod(now*.73,1.)
		var foot=area.position+area.size*Vector2(.119,.718)
		for k in range(3):
			var v=fposmod(progress+k/3.,1.)
			var col=fade(LIT,.88*sin(v*PI))
			var pos=foot+Vector2(76.*v,-122.*v)*u
			var span=(46.-27.*v)*u
			ln(pos.x-span,pos.y,pos.x,pos.y-span*.39,col,u*5.)
			ln(pos.x,pos.y-span*.39,pos.x+span,pos.y,col,u*5.)

func close_reader(n,t):
	var zoom=smoothstep(.12,2.23,t)
	var w=(3270. if n==0 else 3750.)+175.*zoom
	var h=w*845./1860.
	var anchor=CENTRES[n]
	var r=Rect2(clampf((794. if n!=2 else 945.)-w*anchor.x,W-w,0.),clampf(327.-h*anchor.y,H-h,0.),w,h)
	draw_tex(NAV,r.position.x,r.position.y,w,h)
	deck(r,Color.WHITE)
	if n==1:
		var center_=r.position+r.size*anchor
		var px=center_.x-91
		rect(px,center_.y+116,182,51,fade(INDIGO,.94))
		center("M-13",px,center_.y+153,182,31,PALE,"mono")
	if n==0:
		gradient(837,127,751,451,fade(DEEP,.01),fade(DEEP,.91),true)
		right("上行白灯通道",954,274,533,30,PAPER,"bold")
		right("到生活区后，按户清点人数。",872,342,615,25,LIT)

func dispatch(a,t):
	var m=t.minutes
	var n=t.selected
	var sz=[20,22,24][int(g.cfg.size)]
	var count=m.marks.count(-1)
	# Actual instruments at their physical x coordinate. Every click
	# reads the original by id; moving a correction cannot mutate it.
	var w=1600.
	var r=Rect2(0,24,w,w*845./1860.)
	draw_tex(NAV,0,24,w,r.size.y)
	deck(r,Color.WHITE)
	gradient(0,84,W,86,fade(INDIGO,.37),fade(INDIGO,.0))
	gradient(0,334,W,115,fade(DEEP,.0),DEEP)
	rect(0,449,W,451,DEEP)
	for k in 3:
		var pos=r.position+r.size*CENTRES[k]
		var x=pos.x
		var hover=hit("leaf:"+str(k),x-140,123,280,331,not m.ready)
		var lit=m.open==k
		var ink=SUN if lit else MINT if hover else PAPER
		var y=[176.,299.,343.][k]
		var hh=[87,71,66][k]
		if lit or hover:corner(x-126,y-hh,252,2*hh,ink,20,2.)
		var a_y=397.
		var top=y+hh
		if top<a_y:
			ln(x,top,x,a_y,fade(ink,.64),1.6)
			dia(x,top,6,ink)
		rect(x-116,a_y,232,48,ink if lit else fade(DEEP,.935))
		if hover:ln(x-115,a_y+48,x+115,a_y+48,ink,2.)
		center("甲乙丙"[k]+"   "+a.tags[k],x-115,a_y+32,230,21,INK if lit else ink,"bold")
	ln(65,463,1535,463,LINE,1.)
	txt(a.title,73,501,23,LIT,"bold")
	right("%02d / 05"%(5-count),626,501,121,19,SUN,"mono")
	for i in 5:
		var idx=int(t.order[i])
		var y=515.+53*i
		var pick=idx==n
		var hover=hit("item:"+str(idx),65,y,705,51)
		if pick or hover:
			gradient(69,y,695,51,fade(MINT,.21 if pick else .13),fade(MINT,.012),true)
			rect(65,y+4,4,43,MINT)
		ln(72,y+52,770,y+52,fade(PALE,.18))
		txt("%02d"%(i+1),80,y+34,16,DIM,"mono")
		fit(a.rows[idx][0],129,y+35,476,sz,LIT if pick else PAPER)
		if m.marks[idx]>=0:
			var text="甲乙丙"[m.links[idx]]+" · "+REPORT[m.marks[idx]]
			right(text,610,y+34,149,18,RED if m.issue==idx else SUN,"bold")
	ln(802,486,802,774,LINE)
	if m.open<0:
		txt("这条消息能发出去吗？",846,532,27,PAPER,"heading")
		para(a.rows[n][0],848,592,651,sz+1,38,SUN)
		para("点上方的实物听广播、看撤离牌或读取值班台。再判断这条消息是否可靠。",848,680,633,sz,35,PALE)
	else:
		var ev=g.s.ev[a.sources[m.open]]
		txt(ev.name,848,507,24,LIT,"bold")
		para(ev.note,848,554,654,sz,32,PAPER,"ui",4)
		if m.ready:
			txt("核对依据   /   "+REPORT[m.marks[n]],848,685,21,SUN,"bold")
			para(a.rows[n][3],848,731,657,sz,30,PALE)
		else:
			txt("这句话和这份记录相符吗？",848,691,19,DIM)
			for z in 3:
				pill("judge:"+str(z),REPORT[z],847.+z*226.,714,213,55,m.links[n]==m.open and m.marks[n]==z,true,sz)
	ln(65,801,1535,801,LINE)
	if m.ready:
		fit("已更正错误，未证实的消息暂缓发送。点任一句可复查。",74,850,962,sz,MINT)
		pill("handoff","发给生活区",1221,819,308,58,true,true,22)
	else:
		var hint_=t.memo if m.issue>=0 else a.task
		if m.issue<0 and count==0:hint_="复核前可以修改。切换实物后，重新选择判断才会改动引用。"
		fit(hint_,74,854,879,sz,RED if m.issue>=0 else PAPER)
		pill("erase","撤销此句",965,819,221,58,false,m.links[n]>=0,21)
		pill("submit","复核通报" if count==0 else "下一条未核消息",1202,819,327,58,count==0,true,22)

func rupture(i,t):
	var frame=g.stage.cinema()
	var f=smoothstep(.1,2.8,t)
	match i:
		0:
			frame.cut(FRACTURE,0,1.04-.033*f,.79,.54)
		1,3:
			frame.cut(FRACTURE,0,1.46+.022*f,.1,.88)
		2,4:
			frame.cut(FRACTURE,1,1.01+.123*(1. if i==4 else .1)+.024*f,.63,.43)
		5:
			# Cut on the power drop. Do not tween unrelated silhouettes.
			frame.cut(FRACTURE,1,1.48,.54,.58)
			rect(0,0,W,H,fade(INDIGO,.21))
			if g.cfg.motion:rect(0,0,W,H,fade(DEEP,smoothstep(.42,.72,t)))
		6,8,9,10:
			# Wide insert for the hand taking weight. Keep it above captions.
			if i==6 or i==8:
				rect(0,0,W,H,DEEP)
				var width=1296.
				image_part(FRACTURE,Rect2(4,475,828,461),Rect2((W-width)/2.,18,width,721))
			else:
				frame.cut(FRACTURE,2,1.39+.028*f,.50,.1)
			if i==6 and g.cfg.motion:rect(0,0,W,H,fade(DEEP,1.-smoothstep(.1,.58,t)))
			if i==10:
				rect(0,0,W,H,fade(INDIGO,.42))
				gradient(0,0,741,400,fade(DEEP,.95),fade(DEEP,0.),true)
				txt("站内  /  紧急频道",95,169,23,LIT,"bold")
		7:frame.cut(FRACTURE,1,1.081,.51,.51)
		_:return false
	return true

func waking(i,t):
	# On this close-up the barrette and the beauty mark must be on
	# the detective's own RIGHT. There are no hands, labels or uniform
	# fasteners in this crop. The unflipped take has both on his left.
	var p=smoothstep(.0,3.1,t)
	var src=Rect2(851,486,808,451)
	if i==6:src=Rect2(996,531,581,324)
	image_part(FRACTURE,src,Rect2(0,-109,W,H),Color.WHITE,true)
	rect(0,791,W,109,DEEP)
	if i==0:
		gradient(0,0,W,303,fade(INDIGO,.38),fade(INDIGO,.0))
		if g.cfg.motion:rect(0,0,W,H,fade(DEEP,1.-smoothstep(.12,1.12,t)))
