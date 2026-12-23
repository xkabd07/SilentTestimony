extends "res://ui/ink.gd"
# The unit of staging is a place and a beat. Never reuse a speaker or a
# partner from the previous cut, or take over a callback/archival insert.
const MARINE=Color("102036")
const WATER=Color("87c4ea")
var plate=Rect2()
func panel(id,part,z=1.,fx=.5,fy=.5,light=Color.WHITE):
	var size=g.tex(id).get_size()*.5
	var src=Rect2(size*Vector2(part%2,floori(part/2.))+Vector2(4,4),size-Vector2(8,8))
	var bias=Vector2(fx,fy)
	var frac=Vector2.ONE/maxf(z,1.)
	var at=(bias-frac*.5).clamp(Vector2.ZERO,Vector2.ONE-frac)
	plate=Rect2(-at*Vector2(W,H)*z,Vector2(W,H)*z)
	image_part(id,Rect2(src.position+src.size*at,src.size*frac),Rect2(0,0,W,H),light)
func showers(t,l,r,top,base):
	if not g.cfg.motion:return
	for k in 137:
		var x=lerpf(l,r,fposmod(k*.693737+.21,1.))
		var y=lerpf(top,base,fposmod(k*.1137+t*(.81+.40*sin(k*.55)),1.))
		var pos=plate.position+Vector2(x,y)*plate.size
		if pos.x<-6. or pos.x>W+6. or pos.y<0. or pos.y>H:continue
		ln(pos.x,pos.y,pos.x-1.3,pos.y+4.+8.*fposmod(.77*k,1.),fade(WATER,.15+.43*fposmod(.53*k,1.)),1.37)
func person(s,x,z=1.063,base=942):
	if s.who in ["n","s",""] or g.stage.portrait_info(s.who,s.mood).is_empty():return
	g.stage.portrait(s.who,s.mood,x,true,z,base)
func scene(s,b,room):
	if s.mode!="talk" or s.key in ["callback","reunion"] or s.shot!="" or s.get("remote","")!="":return false
	var t=g.flow.char_time if g.cfg.motion else 4.
	var u=smoothstep(.0,2.95,t)
	var i=int(s.line)
	if b.has("lastshot25"):
		last_shot(s,b,i,u)
		return true
	if b.has("threshold25"):
		var k=int(b.threshold25)
		if not s.get("director",{}).get("gate",false) and k>=12:
			if k==12 and i<6:return false
			aftermath(s,k,i,t,u)
			return true
		if k in [1,2,4,9,10]:return vestibule(s,k,i,u,room)
	if b.has("south_gate25") or b.has("stone25"):
		stones(s,int(b.get("stone25",b.get("south_gate25",0))),i,t,u)
		return true
	if b.has("north25"):return radio_desk(s,int(b.north25),i,u,room)
	if b.has("east25"):return clock_visit(s,int(b.east25),i,t,u,room)
	if b.has("lab25"):return relay_visit(s,int(b.lab25),i,t,u,room)
	if b.has("rain25"):
		if int(b.rain25)==8:
			panel("eastclock25",0,1.025+.044*u,.52,.42)
			showers(g.stage.scene_age,.63,.994,.18,.85)
			if s.who=="n" and i in [0,5]:g.stage.portrait("搬运工应宪","calm",572,true,1.018,937)
			else:person(s,499 if s.who=="b" else 1080,1.073)
			return true
		return rain_visit(s,int(b.rain25),i,t,u,room)
	return false

func rain_visit(s,k,i,t,u,room):
	var atlas="registryrain25"
	var sec=g.stage.scene_age if g.cfg.motion else .0
	var voice=s.who not in ["n","s"]
	var c=Color("9faaba") if voice else Color.WHITE
	match k:
		0,1,5:
			var ledger=(k==0 and i in [3,7,12]) or (k==1 and i in [6,8])
			var detail=ledger or (k==1 and i==0)
			var scale_=1.46+.052*u if detail else 1.012+.043*u if not voice else 1.18
			panel(atlas,0,scale_,.34 if ledger else .25 if detail else .5,.735 if detail else .45,c)
			showers(sec,.337,.67,.07,.417)
			if k==0 and i==3:g.stage.portrait("简冬青","focus",1158,true,1.155,986)
			elif k==1 and i==6:g.stage.portrait("木匠石牧","focus",1117,true,1.094,946)
			elif voice:
				var side=514 if s.who in ["木匠石牧","b"] else 1105
				if k==1 and i in [1,2,3]:
					if s.who=="木匠石牧":g.stage.portrait("简冬青","calm",1138,false,.98,930)
					else:
						g.stage.portrait("木匠石牧","calm",460,false,1.02,941)
						side=1129
				person(s,side,1.12 if k==0 and i in [4,11] else 1.06)
		6,8,12:
			var stall=k==12
			var rain=3 if stall else 1
			var near=stall and i in [0,4]
			panel(atlas,rain,1.63+.08*u if near else 1.27 if k==8 else 1.032+.033*u,.245 if near else .63 if k==8 else .46,.502,c)
			showers(sec,.612 if stall else .36,.994,.227,.77)
			if not voice and k==6 and i==0:g.stage.portrait("j","calm",475,true,1.013,927)
			if not voice and k==8 and i in [0,5]:g.stage.portrait("搬运工应宪","calm",555,true,1.088,954)
			if voice:
				if k==6 and i in [1,2]:
					var listener="b" if s.who=="j" else "j"
					g.stage.portrait(listener,"focus",1171 if listener=="j" else 445,false,1.,930)
				person(s,488 if s.who in ["b","搬运工应宪"] else 1123,1.126 if k==12 or s.who=="搬运工应宪" else 1.045)
		7:
			var detail=not voice and i in [4,9]
			panel(atlas,2,1.47+.067*u if detail else 1.03+.04*u,.448 if detail else .5,.68 if detail else .5,c)
			var light=plate.position+plate.size*Vector2(.881,.432)
			disc(light.x,light.y,6.,fade(MINT,.65+.21*sin(sec*2.)))
			if detail:receipts(u,i==9)
			if voice:person(s,509 if s.who=="b" else 1110,1.17 if i in [5,12] else 1.079,948.)
		9,10,11:
			if s.who=="范伯":
				g.stage.ambient_frame(room,true)
				person(s,1064,1.074)
			elif k==9 and s.temp.get("pending","")=="stamp" and i==0:
				var d=g.stage.directing
				d.draw_cel(room,.692,.627,2.51+.11*u,.46)
			else:return false
		_:return false
	return true

func receipts(u,reverse):
	# Paid receipts and numbered but unissued slips never share a pile.
	gradient(0,0,W,H,fade(DEEP,.13),fade(DEEP,.78))
	for j in 2:
		var px=510.+604.*j
		var n=7 if j else 14
		var ink=Color("683e2e") if not j else Color("475775")
		for a in n:
			var f=a/float(n-1)
			var angle=lerpf(-.15,.08,f) if not j else -.023
			var pt=Vector2(px+(.2+u*.8)*(f-.5)*(359 if j==0 else 80),406.-f*46)
			g.draw_set_transform(pt,angle,Vector2.ONE)
			rect(-162,-99,344,231,fade(DEEP,.46))
			rect(-171,-106,342,218,Color("ede1bf") if not j else Color("c8d6da"))
			frame(-158,-96,312,196,ink,1.)
			if reverse and not j:
				for ring in 14:
					var dots=PackedVector2Array()
					for step in 46:
						var t2=.17*ring+step*.128
						dots.append(Vector2(18.+(6.+ring*2.28)*sin(t2)+3.1*sin(t2*3.),9.+(9.+ring*3.67)*cos(t2)))
					g.draw_polyline(dots,Color("a85942"),1.5,true)
				continue
			for row in 3:ln(-137,-22+row*37,130,-22+row*37,fade(ink,.65))
			fit("保管费    收讫" if not j else "预开    未收款",-132,-49,238,24,ink,"bold")
			if not j:
				circle(84,34,32,Color("a5493c"),2.1)
		g.draw_set_transform(Vector2.ZERO)
		var label="收讫联   42 张" if not reverse else "背面   左拇指"
		rect(px-158,537,316,59,fade(DEEP,.9))
		center("预开联   7 张" if j else label,px-158,577,316,24,MINT if j else SUN,"bold")

func clock_visit(s,k,i,t,u,room):
	if k in [2,3,4,6,7,8]:return false
	var speaking=s.who not in ["s","n",""]
	var detail=(k==10 and i in [0,1,5]) or (k in [0,1,5] and not speaking and i>0)
	var section=3 if k==11 else 2 if k>=9 else 1
	var pos=493 if s.who in ["b","袁顺生"] else 1122
	var light=Color("a2b2c5") if speaking and not detail else Color.WHITE
	panel("eastclock25",section,1.55+.078*u if detail else 1.17 if speaking else 1.009+.042*u,.43 if detail else .52,.696 if detail else .46,light)
	if k==10 and i in [0,1,5]:return true
	if k==11 and i==0:g.stage.portrait("蒲砚","focus",1119,true,1.036,925)
	if speaking:
		if k==9 and i in [1,2,3]:
			var other="b" if s.who=="j" else "j"
			g.stage.portrait(other,"focus",1144 if other=="j" else 464,false,1.023,928)
		person(s,pos,1.111 if k==11 or (k==9 and i>=7) else 1.057,946)
	return true

func relay_visit(s,k,i,t,u,room):
	if k in [1,4,11,12]:return false
	if k==8:
		hang_key(i,t)
		return true
	var voice=s.who not in ["s","n",""]
	var close=(k==0 and i in [5,6]) or (k==2 and i in [3,6]) or (k==3 and not voice) or (k==5 and i in [0,4,7]) or (k==13 and i==1)
	var side=466 if s.who=="x" else 1117
	if k==7:
		var cell=[0,1,0,2,2,3,3][clampi(i,0,6)]
		var zoom=[1.01,1.015,1.15,1.01,1.157,1.105,1.01][clampi(i,0,6)]
		var center_x=.67 if i in [2,5] else .34 if i==4 else .5
		panel("keyservice25",cell,zoom+.028*u,center_x,.43)
		window_faces(s,cell)
		if i in [0,1,2,5,6]:showers(g.stage.scene_age,.13 if i==1 else .34,.311 if i==1 else .56,.18,.66)
		if i==3 and g.cfg.motion:
			var rail=plate.position+Vector2(.846,.163)*plate.size
			disc(rail.x,rail.y,125.,fade(SUN,.05*smoothstep(.0,.6,t)))
		return true
	else:
		var z=1.88+.095*u if close else 1.105 if voice else 1.001+.055*u
		var size=g.tex("shafttest25").get_size()
		var frac=Vector2((W*size.y)/(H*size.x),1.)/z
		var focus=Vector2(.688 if k==5 and i==4 else .494,.52 if close else .485)
		var at=(focus-frac*.5).clamp(Vector2.ZERO,Vector2.ONE-frac)
		plate=Rect2(-at*Vector2(W,H)/frac,Vector2(W,H)/frac)
		image_part("shafttest25",Rect2(size*at,size*frac),Rect2(0,0,W,H),Color("97abc4") if voice and not close else Color.WHITE)
		showers(g.stage.scene_age,.386,.929,.088,.35)
		if k==2 and i==6:
			for a in 3:
				var p=plate.position+plate.size*Vector2(.476+.018*a,.605)
				var lit=t>.2+.38*a and (a==2 or t<.42+.38*a)
				if lit:disc(p.x,p.y,12.,SUN)
	if k==0 and i==0:g.stage.portrait("x","focus",450,true,1.016,934)
	elif voice and not close:
		if k==6 and i in [0,1] and s.who in ["易泉","x"]:
			var listener="x" if s.who=="易泉" else "易泉"
			g.stage.portrait(listener,"calm",453 if listener=="x" else 1102,false,1.01,920)
		person(s,side,1.147 if k in [6,13] else 1.087,948)
	return true

# A torsional pendulum on the empty hook. The metal bow and teeth are
# independent geometry. The painted hand is never bent, mirrored or warped.
func latch_fixture(t,shadow=false):
	var pos=plate.position+Vector2(.53,.308)*plate.size
	var a=-.212*exp(-2.72*t)*sin(11.5*t) if g.cfg.motion else .0
	var z=plate.size.x/828.
	g.draw_set_transform(pos,a,Vector2(z,z))
	var shade=Color("99a6bf") if shadow else Color.WHITE
	var brass=Color("ad7738")*shade
	var edge=Color("57351f")*shade
	var high=Color("ffe6a4")*shade
	var shape=[Vector2(-10,104),Vector2(10,104),Vector2(10,200),Vector2(-9,200),Vector2(-9,185),Vector2(-21,185),Vector2(-21,178),Vector2(-9,178),Vector2(-9,167),Vector2(-18,167),Vector2(-18,159),Vector2(-9,159),Vector2(-9,148),Vector2(-22,148),Vector2(-22,140),Vector2(-9,140)]
	for j in 2:
		if j==0:g.draw_set_transform(pos+Vector2(5.,7.)*z,a,Vector2(z,z))
		else:g.draw_set_transform(pos,a,Vector2(z,z))
		var color=brass if j else fade(DEEP,.82)
		poly(shape,color)
		poly([Vector2(-36,67),Vector2(-17,46),Vector2(17,46),Vector2(35,67),Vector2(35,93),Vector2(16,112),Vector2(-18,112),Vector2(-36,93)],color)
		ln(0,16,0,52,color,4.)
	ln(-34,68,-16,48,high,2.)
	ln(-8,114,-8,139,high,2.4)
	ln(9,114,9,200,edge,3.4)
	ln(-31,94,-13,111,high,1.4)
	ln(16,48,34,67,high,1.6)
	ln(34,67,34,94,edge,2.4)
	ln(34,94,16,111,edge,2.4)
	ln(-12,78,12,78,edge,26.)
	ln(-11,81,11,81,high,21.)
	ln(-12,78,12,78,MARINE,22.)
	disc(-12,78,11.,MARINE)
	disc(12,78,11.,MARINE)
	disc(0,57,7.,edge)
	ln(0,23,0,57,brass,5.)
	ln(-1,24,-1,56,high,1.2)
	circle(0,19,9,brass,3.)
	g.draw_set_transform(Vector2.ZERO)

func hang_key(i,t):
	var u=smoothstep(.0,3.4,t)
	if i==0:
		panel("dutykey25",1,1.036+.098*u,.527,.45)
	elif i==1:
		if t<1.04 and g.cfg.motion:
			panel("dutykey25",2,1.54+.056*u,.325,.373)
		else:
			panel("dutykey25",1,1.196-.049*u,.531,.5)
			latch_fixture(maxf(.0,t-1.04))
	elif i==2:
		panel("dutykey25",3,1.013+.047*u,.435,.438)
		var x=lerpf(-850.,2030.,smoothstep(.09,1.78,t))
		gradient(x,0,410,H,fade(PAPER,0.),fade(PAPER,.115),true)
		gradient(x+410,0,355,H,fade(PAPER,.115),fade(PAPER,0.),true)
	else:
		panel("dutykey25",1,1.129-.11*u,.52,.51,Color("99a6bf"))
		latch_fixture(6.,true)

func vestibule(s,k,i,u,room):
	var toward=k==10 and i>=6
	var wide=(k==1 and i<5) or (k==2 and i==0)
	var light=Color("9aa6c4") if wide else Color("687992")
	var near=s.who in ["b","j","x","韩远","t"]
	photo("root",Rect2(0,0,W,H),light,(1.065 if wide else 1.58 if toward else 1.276)+.019*u,Vector2(.82 if toward else .15 if k==2 else .496,.53))
	if k==4 and i==9:
		gradient(0,0,W,575,fade(PAPER,.19*u),fade(PAPER,.0))
	if s.who=="n" and (k==10 and i==0 or k==4 and i==6):
		g.stage.portrait("x","focus",1068,true,1.12,933)
	elif near:
		person(s,480 if s.who in ["b","t"] else 1082,1.159 if toward or k==4 else 1.058,960)
	elif not g.stage.portrait_info(s.who,s.mood).is_empty():
		person(s,1088,1.09,950)
	else:
		if k==9:panel("stillroom25",3,1.232+.055*u,.604,.385)
	return true

func aftermath(s,k,i,t,u):
	var atlas="stillroom25"
	if k==12:
		if i in [6,7]:
			panel(atlas,0,1.024+.041*u,.51,.5)
			interval_dial()
		elif i in [8,9]:
			panel(atlas,1,1.012+.034*u if i==8 else 1.211+.016*u,.625,.499)
		else:
			g.stage.directing.draw_cel("laystill",.829,.785,2.34-.048*u,.51)
			gradient(0,0,W,H,fade(DEEP,.05),fade(DEEP,.3*u))
		return
	var desk=k==16 or k==14 and i in [1,3,4,6,7,8] or k==15 and i in [1,5,6]
	var voice=s.who not in ["s","n",""]
	var close=k==16 and i in [0,2,4] or k==14 and i in [4,6]
	var tint=Color("9fa9bd") if voice else Color.WHITE
	panel(atlas,3 if desk else 2,(1.36 if close else 1.076 if voice else 1.007)+.028*u,.35 if k==16 and i==2 else .55,.54 if close else .47,tint)
	if k==13 and i==2 and s.who=="n":g.stage.portrait("j","soft",1094,true,1.048,939)
	if voice:
		if s.who=="b" and k in [13,14,15] and i in [0,2,5]:
			panel(atlas,1,1.079+.023*u,.58,.471)
		elif s.who!="x":person(s,495 if s.who=="b" else 1123,1.103 if k==15 else 1.061,942)

# A mechanical elapsed-time dial, never a wall clock or a time of death.
# Use one clock across the edit, the gallery and the two spoken lines.
func interval_dial():
	var pivot=plate.position+Vector2(.829,.519)*plate.size
	var r=plate.size.y*.154
	var ink=Color("292638")
	disc(pivot.x,pivot.y,r,Color("d9bba6"))
	circle(pivot.x,pivot.y,r,Color("916f72"),2.2)
	for j in 60:
		var axis=Vector2.UP.rotated(.11+TAU*j/60.)
		var a=pivot+axis*r*(.775 if j%5==0 else .9)
		var d=pivot+axis*r*.981
		ln(a.x,a.y,d.x,d.y,ink,3.8 if j%5==0 else 1.43)
	var elapsed=g.stage.scene_age if g.cfg.motion else .0
	var hand=Vector2.UP.rotated(.11+TAU*fposmod(floor(elapsed)+27.,60.)/60.)*r
	ln(pivot.x-hand.x*.158,pivot.y-hand.y*.158,pivot.x+hand.x*.867,pivot.y+hand.y*.867,Color("972e30"),3.75)
	disc(pivot.x,pivot.y,r*.076,ink)
	disc(pivot.x,pivot.y,r*.032,Color("db9845"))

func radio_desk(s,k,i,u,room):
	if k in [1,4] and s.get("temp",{}).has("probe"):return false
	var there=(k==3 and i>=3) or k==4 or (k==5 and i<4)
	var local_gate=s.who in ["门房茅莉","周末值守"]
	var is_remote=(there and s.who=="郁乔") or (not there and local_gate)
	var plate_name="northyard25" if (there and not is_remote or local_gate) else "radiobooth25"
	var voice=s.who not in ["n","s",""]
	var topic=s.temp.get("pending","")
	var detail=not voice and (i>0 or k in [5,7,8])
	var focus=.53
	if plate_name=="northyard25":
		focus={"schools":.138,"minute":.298,"loop2":.503,"guard":.68,"ear":.891}.get(topic,.499 if k==5 else .685 if local_gate or i==3 else .3)
	else:
		focus={"loop":.145,"school":.398,"capacity":.611,"sign":.848}.get(topic,.389 if k in [3,16] else .85 if k in [13,14,15] else .16 if k in [0,6,8] else .49)
	if not detail and voice:focus=clampf(focus,.341,.659)
	var zoom=(1.61 if detail else 1.111 if voice else 1.009)+u*(.048 if detail else .024)
	var size=g.tex(plate_name).get_size()
	var frac=Vector2((W*size.y)/(H*size.x),1.)/zoom
	var at=(Vector2(focus,.612 if detail else .496)-frac*.5).clamp(Vector2.ZERO,Vector2.ONE-frac)
	plate=Rect2(-at*Vector2(W,H)/frac,Vector2(W,H)/frac)
	image_part(plate_name,Rect2(size*at,size*frac),Rect2(0,0,W,H),Color("a9b9cc") if voice else Color.WHITE)
	if plate_name=="northyard25":showers(g.stage.scene_age,.29,.72,.006,.419)
	else:showers(g.stage.scene_age,.19,.826,.18,.433)
	if voice:
		person(s,493 if s.who in ["x","周末值守"] else 1118,1.098 if is_remote else 1.071,948)
		if is_remote and not g.text_hidden:
			rect(656,114,280,46,fade(DEEP,.884))
			center("通话中   /   "+("北坡小学" if local_gate else "中继站"),656,145,280,22,WATER,"bold")
	return true

func stones(s,k,i,t,u):
	var south=k<2
	var waiting=k==13 or (k==14 and i<3)
	var cell=0 if south else 1 if k==12 else 2 if waiting else 3
	var voice=s.who not in ["n","s",""]
	var detail=k==1 and i in [0,5] or k==12 and i in [4,6] or k==13 and i==4
	var magnify=1.75 if detail else 1.22 if voice else 1.015
	var fx=.251 if south or waiting else .548 if k==12 else .293
	var fy=.635 if detail else .483
	var tint=Color("acb5c8") if voice else Color.WHITE
	if waiting and k==14:tint*=Color("b0b4cb")
	panel("ginkgoquay25",cell,magnify+u*(.055 if detail else .025),fx,fy,tint)
	var now=g.stage.scene_age if g.cfg.motion else .0
	if cell in [0,3] and g.cfg.motion:
		for j in 11:
			var leaf=Vector2(fposmod(.217*j+now*.032,.99),fposmod(.329*j+now*.085,.78))
			leaf.x+=.028*sin(now*.88+j)
			var p=plate.position+plate.size*leaf
			var dir=Vector2.from_angle(sin(j*.283+now*1.235))
			var width=2.8+2.4*sin(now*2.+j)
			var normal=dir.orthogonal()*width
			if p.x<0 or p.x>W or p.y<0 or p.y>H:continue
			poly([p+dir*8.,p+normal,p-dir*5.,p-normal],fade(Color("fadc72"),.69))
	if k==12 and i in [4,6]:
		var p=plate.position+plate.size*Vector2(.619,.513)
		for j in 16:
			var a=Vector2(-.32-j*.037,.28)*minf(t,.53)*(35.+1.7*j)
			var pt=p+a
			disc(pt.x,pt.y,1.+.97*sin(j),fade(PAPER,.57*(1.-smoothstep(.175,.61,t))))
	if k==14 and i==10:return
	if voice:
		var left=s.who=="b"
		var side=471 if left else 1117
		if k==0 and i in [1,2]:
			g.stage.portrait("l" if left else "b","calm",1117 if left else 463,false,1.013,922)
		if k==14 and i in [7,8,9] and s.who in ["b","j"]:
			g.stage.portrait("j" if left else "b","soft",1117 if left else 465,false,1.018,932)
		person(s,side,1.073 if k==14 else 1.109,947)

# Only eyes and lips change. All source rectangles are in the full sheet.
func window_faces(s,cell):
	var a=g.stage.acting
	var animated=g.cfg.motion and g.shell.panel==""
	var spots=[
		[["x",[204,185,44,34]],["运纸员胡尾",[517,212,23,32],[537,208,36,30]]],
		[["运纸员胡尾",[1134,177,50,40],[1193,144,74,55]]],
		[["x",[207,664,66,43]]],
		[["x",[1023,663,34,33]],["胡尾",[1414,635,28,29],[1441,641,36,27]]]]
	for entry in spots[cell]:
		var actor=entry[0]
		var blinking=animated and a.blink_at(actor)
		if blinking:
			for j in range(1,entry.size()):window_patch(cell,entry[j])
		if cell==0 or s.who!=actor:continue
		var talking=animated and a.utter(actor)
		if (cell==1 and not talking) or (cell>1 and talking):
			window_patch(cell,[[0,0,0,0],[1197,246,71,40],[264,722,41,36],[1428,673,32,25]][cell])
		if g.is_replay:
			if a.last_stamp!=g.time:
				a.evidence.clear()
				a.last_stamp=g.time
			var key="keyservice25_"+actor
			if blinking:a.evidence["blink_"+key]=true
			if talking:a.evidence["speech_"+key]=true

func window_patch(cell,coords):
	var texture=g.tex("keyservice25speech")
	var half=texture.get_size()*.5
	var orig=half*Vector2(cell%2,floori(cell/2.))+Vector2(4,4)
	var scale_=plate.size/(half-Vector2(8,8))
	var patch=Rect2(coords[0],coords[1],coords[2],coords[3])
	var dest=Rect2(plate.position+(patch.position-orig)*scale_,patch.size*scale_)
	g.stage.acting.composite(texture,patch,dest,Color.WHITE,false)

func last_shot(s,b,i,u):
	var frame=int(b.lastshot25)
	var talking=s.who not in ["n","s",""]
	var tint=Color("a1adc2") if talking else Color.WHITE
	var actor_x=453 if s.who in ["b","程律师"] else 1118
	match frame:
		0:
			# Cut from the case to its owner, never leave a second case behind him.
			var detail=(i in [0,4,9] and int(b.last25)==0)
			var scale_=1.15+.053*u if detail else 1.58 if talking else 1.04
			panel("lastshift25",0,scale_,.28 if detail else .774,.76 if detail else .46,tint)
			if talking:person(s,actor_x,1.12 if i==8 else 1.062)
		1:
			var close_watch=i>=6 or int(b.last25)==8
			var scale_=1.44+.061*u if not talking else 1.19
			panel("lastshift25",1,scale_,.81 if close_watch else .308,.556,tint)
			if talking:person(s,actor_x,1.075)
		2:
			var rail=i==6
			panel("lastshift25",2,1.46+.04*u if rail else 1.07+.055*u,.08 if rail else .47,.854 if rail else .5,tint)
			if talking:
				if i in [4,5]:
					g.stage.portrait("j" if s.who=="b" else "b","soft",1137 if s.who=="b" else 459,false,1.01,919)
				person(s,actor_x,1.075)
		3:
			var start_press=str(b.loc).contains("印刷厂") and b.lines[0].contains("飞轮")
			panel("lastshift25",3,1.298+.072*u if i==0 else 1.047+.036*u,.21 if i==0 else .57,.51,tint)
			if start_press and not talking and i in [0,1] and g.cfg.motion:
				# A specular reflection travels across the roller as it starts.
				var at=plate.position+plate.size*Vector2(.37+.214*u,.331)
				var width=plate.size.x*.062
				gradient(at.x-width,at.y,width,plate.size.y*.046,fade(SUN,0.),fade(SUN,.27),true)
				gradient(at.x,at.y,width,plate.size.y*.046,fade(SUN,.27),fade(SUN,0.),true)
			if talking:person(s,actor_x,1.048)
