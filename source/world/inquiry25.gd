extends "res://ui/ink.gd"
# Hearing and hospital inserts. No story state is mutated by the camera.
# Mounts are in the uncropped plate. They follow the same lens as the floor.
const DESKS={"model":.185,"final":.500,"schedule":.816}
const ROLES={"卢永见":"听证主持","俞檀":"当班护士","魏闻章":"影像科","余崇临":"家属","祁放":"院方","冯宜采":"家属方"}
const CUTS=["arbiter25","courtesy25"]

func desks(r):
	var s=g.s
	var seen=s.get("temp",{}).get("seen",[])
	var t=g.time if g.cfg.motion else .0
	for k in DESKS:
		var x=r.position.x+DESKS[k]*r.size.x
		var y=r.position.y+.659*r.size.y
		var done=seen.has(k)
		var half=.047*r.size.x
		ln(x-half,y,x+half,y,fade(DEEP,.8),r.size.y*.008)
		if done:
			ln(x-half,y,x+half,y,LIT,r.size.y*.005)
		elif g.cfg.motion and s.mode=="field":
			var i=x+sin(t*1.7+DESKS[k]*2.)*half*.82
			ln(i-half*.17,y,i+half*.17,y,SUN,r.size.y*.004)

func picture(id,zoom,bias):
	var size=g.tex(id).get_size()
	var fac=maxf(W/size.x,H/size.y)*zoom
	var r=Rect2((Vector2(W,H)-fac*size)*bias,fac*size)
	photo(id,Rect2(0,0,W,H),Color.WHITE,zoom,bias)
	return r

func desk_subtitle(s,sz):
	# The book and the pen occupy the centre of the bottom third. Keep
	# the lower-left quarter for the translucent caption, even at 125%.
	var x=66.
	var width=517.
	var count=text_lines(s.quote,width,sz,"serif").size()
	var y=789.-(count-1)*39.
	for strip in 36:
		var a=1.-smoothstep(28.,35.,float(strip))
		gradient(strip*19.,y-188.,19.,169.,fade(DEEP,0.),fade(DEEP,.94*a))
		rect(strip*19.,y-19.,19.,847.-y,fade(DEEP,.94*a))
	gradient(0,809,W,23,fade(DEEP,0.),fade(DEEP,.95))
	rect(0,832,W,68,fade(DEEP,.95))
	if s.who!="n":fit(g.flow.names.get(s.who,s.who),x,y-43.,width,24,SUN,"heading")
	para(s.quote,x,y,width,sz,39,PAPER,"serif",0,int(g.flow.visible))
	if g.flow.visible>=s.quote.length():dia(587,792,5,MINT,false)
	if g.flow.used_before:txt("已读",525,862,15,DIM)

func office(s,cue):
	var u=smoothstep(.0,.92,g.flow.char_time) if g.cfg.motion else 1.
	var spring=cue in ["spring","seal"]
	var who=s.who
	var detail=who=="n" and spring
	var r=picture("registrar25",2.53+.068*u if detail else 1.091,Vector2(.742,.48) if detail else Vector2(.5,.5))
	if detail:
		var c=r.position+r.size*Vector2(.704,.481)
		var k=(g.time if g.cfg.motion else .13)
		var tip=c+Vector2.from_angle(-1.14+.64*sin(k*TAU*2.)) * 51.
		ln(c.x,c.y,tip.x,tip.y,Color("713717"),3.)
		disc(c.x,c.y,5.,Color("fdc269"))
		if s.line==1:
			# This is a local image scan. It reads the scratches and
			# signatures, it does not grant access to a new archive.
			var pos=c+Vector2(-141.+282.*u,0.)
			if g.cfg.motion and u<.999:ln(pos.x,c.y-116,pos.x,c.y+126,LIT,3.)
			for i in 2:
				var p=c+Vector2(-77+i*34,82.)
				var a=smoothstep(.24+i*.21,.5+i*.21,u)
				ln(p.x,p.y,p.x+18.,p.y-4.,fade(DEEP,a),6.)
				ln(p.x,p.y-1.,p.x+18.,p.y-5.,fade(SUN,a),2.7)
				var off=c+Vector2(217.,-101.+i*64.)
				ln(p.x+12,p.y-3,off.x,off.y,fade(DEEP,a),2.)
				rect(off.x,off.y-23,224,48,fade(DEEP,.93*a))
				txt(("首次" if i==0 else "再次")+"校准　已签名",off.x+15,off.y+8,19,fade(MINT,a))
		return
	var label=["三家医院联名信","等待评估    300 000  例","六个星区合计　/　未附排期明细"]
	if cue=="letter" and s.line>=5:label=["会诊意见　 /　 原件比对","22:05:19　另存","末行改为「继续观察」　/　签名沿用早版"]
	if spring:label=["审批存根　 /　 附件","独立计时　　两次校准","保管柜　·　与院内计时系统分离"]
	if cue=="limits":
		label=["纪律办公室　 /　 调阅申请","往年疑难病例","家属私信　·　未开放"] if s.line<2 else ["症状表　 /　 调阅记录","经手人　·　收件时间","姓名、病症及通信内容均未开放"]
	var left=who=="b"
	if cue!="family":
		var p=[Vector2(.302,.059),Vector2(.748,.059),Vector2(.860,.46),Vector2(.18,.46)]
		for i in 4:p[i]=r.position+r.size*p[i]
		var a=smoothstep(.0,.25,g.flow.char_time) if s.line==0 and cue=="letter" and g.cfg.motion else 1.
		poly(p,fade(DEEP,.78*a))
		var l=730. if left else (340. if who!="n" else 536.)
		var y=157.
		var alpha=smoothstep(.1,.69,a)
		txt(label[0],l,y,19,fade(MINT,alpha),"bold")
		ln(l,y+25,l+465*a,y+25,fade(MINT,.56*alpha),2.)
		fit(label[1],l,y+90,474,31,fade(PAPER,alpha),"heading")
		fit(label[2],l,y+146,467,20,fade(PAPER,alpha))
	if who=="n":return
	gradient(0,0,W,H,fade(DEEP,.04),fade(DEEP,.51))
	g.stage.portrait(who,s.mood,441 if left else 1114,true,1.031,909)

func subtitle(s,sz):
	# Isolate the subtitle from both the strip and the proffered tissue.
	# This insert gets no duplicate centered dialogue pane.
	var chair=s.shot in ["arbiter25","librarypass25"]
	var x=750. if chair else 74.
	var w=764. if chair else 592.
	# Fade inside the negative space beside the hand without banding.
	var base=751. if chair else 0.
	var span=W-base if chair else 644.
	gradient(base,485,span,205,fade(DEEP,0.),fade(DEEP,.94))
	rect(base,690,span,142,fade(DEEP,.94))
	for strip in 56:
		var u=float(strip)/55.
		var a=.94*smoothstep(0.,1.,u if chair else 1.-u)
		var edge_x=(611. if chair else 644.)+strip*2.5
		gradient(edge_x,485,2.51,205,fade(DEEP,0.),fade(DEEP,a))
		rect(edge_x,690,2.51,142,fade(DEEP,a))
	gradient(0,803,W,26,fade(DEEP,.0),fade(DEEP,.94))
	rect(0,829,W,71,fade(DEEP,.94))
	if s.who!="n":fit(g.flow.names.get(s.who,s.who),x,673,258,24,SUN,"heading")
	para(s.quote,x,719,w,sz,39,PAPER,"serif",3,int(g.flow.visible))
	if g.flow.visible>=s.quote.length():dia(x+w,797,6,MINT,false)
	if g.flow.used_before:txt("已读",536,862,15,DIM)

func insert(s):
	var t=g.flow.char_time if g.cfg.motion else 2.
	var id=s.shot
	var r=picture(id,1.,Vector2(.5,.5))
	if id=="arbiter25":
		var p=r.position+r.size*Vector2(.315,.871)
		var spread=smoothstep(.06,.72,t)
		var a=maxf(0.,p.x-spread*W)
		var b=minf(W,p.x+spread*W)
		ln(a,p.y,b,p.y,LIT,5.)
		if g.cfg.motion:
			var k=1.-smoothstep(.22,.73,t)
			disc(p.x,p.y,14.,fade(LIT,k*.66))
			circle(p.x,p.y,12.+spread*27.,fade(LIT,k),2.3)
	else:
		g.stage.acting.in_shot(id,1.,Vector2(.5,.5),t)
		if g.cfg.motion and s.who=="俞檀" and t<.64:
			# The witness takes a beat before looking up. Use drawn eyelids,
			# never an elastic transform of the reflection or the jaw.
			for a in g.stage.acting.CG_PARTS[id][s.who].slice(0,2):
				var uv=Rect2(a[0],a[1],a[2],a[3])
				var k=r.size/g.tex(id).get_size()
				g.stage.acting.composite(g.tex(id+"speech"),uv,Rect2(r.position+uv.position*k,uv.size*k),Color.WHITE,false)

func plate(r):
	var at=r.position+r.size*Vector2(.0835,.453)
	var f=r.size.x/1903.
	g.draw_set_transform(at,0.,Vector2(f,f))
	center("东区   /   12",-106,-9,212,18,PALE,"bold")
	center("03",-105,37,210,41,LIT,"mono")
	g.draw_set_transform(Vector2.ZERO)

func hospital(s,house,preview):
	var t=smoothstep(.0,1.33,g.flow.char_time) if g.cfg.motion else 1.
	var booth=s.loc=="中央医疗中心 · 住院结算处"
	var focus=g.flow.active().get("reaction25",{}).get(str(int(s.line)),"")
	if preview:
		var early=int(s.flags.get("022.ward",1))==0
		house="patientleave25" if early else "admit25"
		focus="door" if early else "wait"
	var r
	if house=="patientleave25":
		match focus:
			"peel":r=picture(house,2.11+.046*t,Vector2(.96,.74))
			"door":r=picture(house,1.69+.041*t,Vector2(.0,.53))
			"berth":r=picture(house,1.02,Vector2(.006+.015*t,.44))
			_:r=picture(house,1.036,Vector2(.91,.48))
		plate(r)
		if g.cfg.motion:g.stage.drizzle(Rect2(r.position+r.size*Vector2(.623,.26),r.size*Vector2(.37,.26)),31,.51,.48)
	else:
		var bias=.99 if booth else .045
		r=picture(house,1.427 if booth else 1.04,Vector2(bias,.46))
		if g.cfg.motion:g.stage.drizzle(Rect2(r.position+r.size*Vector2(.365,.23),r.size*Vector2(.259,.29)),24,.49,.38)
		if booth:
			var p=r.position+r.size*Vector2(.905,.49)
			var v=smoothstep(.01,.57,t) if s.line==0 else 1.
			for i in 4:
				var y=p.y+(i-1.5)*r.size.y*.032
				var length=r.size.x*[.071,.064,.074,.044][i]
				ln(p.x-r.size.x*.037,y,p.x-r.size.x*.037+length*v,y,fade(SUN if i==3 else MINT,.68),2.)
	if preview or s.who in ["n","s"]:return
	gradient(0,0,W,H,fade(DEEP,.12),fade(DEEP,.31))
	var left=s.who=="b"
	g.stage.portrait(s.who,s.mood,542 if left else 1036,true,1.027,912)

func witness(s):
	var beat=g.flow.active()
	var who=s.who
	if who=="n":
		who=beat.get("reaction25",{}).get(str(int(s.line)),"room")
		if s.after=="field":who=s.temp.get("pending","room")
	var t=smoothstep(.0,1.23,g.flow.char_time) if g.cfg.motion else 1.
	if who in DESKS or who=="review" or who=="room":
		var r
		if who in DESKS:
			var bias=clampf((DESKS[who]-.16)/.68,0.,1.)
			r=picture("swornbay25",1.81+.04*t,Vector2(bias,.66))
		else:
			r=picture("swornbay25",1.05,Vector2(.48,.89))
		desks(r)
		return
	if g.stage.portrait_info(who,"calm").is_empty():return
	# Keep each speaker on their established side of the axis. Cut to
	# whoever actually answers, without treating a silent party as speaker.
	var left=who=="b"
	var center_chair=who=="卢永见"
	var x=822. if center_chair else (559. if left else (1058. if who in ["j","俞檀","冯宜采"] else 944.))
	var scale2=.807 if center_chair else (.735 if who not in ["b","j"] else .796)
	var bias=.54 if center_chair else (.151 if left else .919)
	picture("swornbay25",1.692,Vector2(bias,.305))
	rect(0,0,W,H,fade(DEEP,.34))
	g.stage.portrait(who,s.face.get(who,"calm") if s.who==who else "calm",x,true,scale2,724)
	# Continuous foreground ceramic rail. The lit span follows the actual
	# live source, not the person mentioned in a passing stage direction.
	var sz=g.tex("swornbay25").get_size()
	image_part("swornbay25",Rect2(sz*Vector2(.08,.639),sz*Vector2(.84,.15)),Rect2(-4,686,W+8,220),Color("c1c5d1"))
	if s.who==who:
		var a=1. if not g.cfg.motion else smoothstep(.0,.23,g.flow.char_time)
		ln(x-164.*a,716,x+164.*a,716,LIT,5.)
		if who in ROLES:
			var role=ROLES[who]
			center(role,x-132,752,264,17,Color("cde0e5"),"bold")

const EXHIBITS={"phys":Vector2(.17,.447),"bio":Vector2(.50,.505),"end":Vector2(.825,.472)}

# A perspective projection onto the two halves of the facsimile. Its
# imprint date must never be presented as the date of the original consent.
func facsimile(r,focus):
	var ink=Color("544034")
	var scale=r.size.x/1858.
	for side in 2:
		var origin=r.position+r.size*Vector2(.429 if side==0 else .508,.458)
		var matrix=Transform2D(Vector2(scale,0.),Vector2((-.24 if side==0 else .08)*scale,scale*.74),origin)
		g.draw_set_transform_matrix(matrix)
		txt("撤除同意书" if side==0 else "归档件",2,16,17,ink,"bold")
		ln(1,22,117,22,fade(ink,.65),1.7)
		txt("11 月 3 日" if side==0 else "11 月 4 日",2,43,14,ink)
		txt("余崇临" if side==0 else "补印",2,72,21,ink,"serif")
		g.draw_set_transform(Vector2.ZERO)
	if focus=="bio":
		var start=r.position+r.size*Vector2(.413,.538)
		var u=smoothstep(.0,.67,g.flow.char_time) if g.cfg.motion else 1.
		ln(start.x,start.y,start.x+72.*scale*u,start.y,Color("ad412a"),2.)

func court_light(r,outside,focus=""):
	var t=g.time if g.cfg.motion else .0
	var pivot=Vector2(.284,.167) if outside else Vector2(.499,.154)
	var c=r.position+pivot*r.size
	var rad=r.size.y*(.081 if outside else .116)
	if focus in ["ring","eclipse"]:
		var u=smoothstep(.04,1.31,g.flow.char_time) if g.cfg.motion else 1.
		if u>.0:
			g.draw_arc(c,rad,-PI*.5,-PI*.5+TAU*u,96,fade(SUN,.91),r.size.y*.004,true)
			var p=c+Vector2.from_angle(-PI*.5+TAU*u)*rad
			disc(p.x,p.y,7.,fade(SUN,.7))
	if outside:
		if g.cfg.motion:
			g.stage.layer.wavelets(r,t,Vector2(.833,.388),Vector2(.126,.043),Color("cfecff"),29)
		return
	facsimile(r,focus)
	# Handled exhibits light up in the order the player actually visited them.
	var seen=g.s.get("temp",{}).get("seen",[])
	for item in EXHIBITS:
		var p=r.position+EXHIBITS[item]*r.size
		if item in seen or item==focus or focus=="confirm":
			var w=r.size.x*.037
			var a=smoothstep(.0,.63,g.flow.char_time) if g.cfg.motion and focus=="confirm" else 1.
			var y=r.position.y+r.size.y*.565
			ln(p.x-w,y,p.x-w+2.*w*a,y,fade(MINT,.92),3.)
		if item=="phys" and g.cfg.motion:
			var y=p.y+sin(t*1.44)*r.size.y*.066
			ln(p.x-r.size.x*.027,y,p.x+r.size.x*.027,y,fade(PAPER,.58),2.)

func ruling(s,house):
	var outside=house=="hollycourt25"
	var beat=g.flow.active()
	var who=s.who
	var focus=beat.get("reaction25",{}).get(str(int(s.line)),"") if who=="n" else ""
	if s.after=="field":focus=s.temp.get("pending","")
	var u=smoothstep(.0,2.35,g.flow.char_time) if g.cfg.motion else 1.
	var bias=Vector2(.50,.35)
	var zoom=1.
	if outside:
		if s.loc.ends_with("冬青院"):
			bias=Vector2(.96,.517)
			zoom=1.42
		elif focus=="ring":
			bias=Vector2(.176,.008)
			zoom=1.89+.035*u
		elif focus=="entry":
			bias=Vector2(.074,.29)
			zoom=1.02+.035*u
		else:
			bias=Vector2(.41,.36)
			zoom=1.226
	elif focus in EXHIBITS:
		zoom=1.83+.032*u
		bias=Vector2(clampf((EXHIBITS[focus].x-.135)/.73,0.,1.),.50)
	elif focus=="eclipse":
		zoom=1.31+.052*u
		bias=Vector2(.5,.0)
	elif focus=="confirm":
		bias=Vector2(.42,.556)
		zoom=1.124
	elif who!="n":
		zoom=1.326
		bias=Vector2(.31 if who in ["b","冯宜采","魏闻章"] else .7,.17)
	var r=picture(house,zoom,bias)
	court_light(r,outside,focus)
	if focus=="appendix":
		gradient(0,0,W,H,fade(DEEP,.5),fade(DEEP,.94))
		var alpha=smoothstep(0.,.23,g.flow.char_time) if g.cfg.motion else 1.
		txt("《遗忘权》    /    初稿附注",373,285,26,fade(MINT,alpha),"bold")
		ln(374,315,374+769*alpha,315,fade(MINT,.68*alpha),2.)
		txt("11839 年通信事故",375,401,46,fade(PAPER,alpha),"heading")
		txt("D-9",379,506,59,fade(SUN,alpha),"mono")
		return
	if focus in EXHIBITS and s.line==0:return
	if who=="n":who=focus
	if who=="" or who in EXHIBITS or g.stage.portrait_info(who,s.mood).is_empty():return
	var left=who in ["b","冯宜采","魏闻章","余禾"]
	var x=489. if left else 1072.
	if focus in EXHIBITS:x=1049. if EXHIBITS[focus].x<.5 else 509.
	if who=="邱闻岚" and not focus in EXHIBITS:x=800.
	gradient(0,0,W,H,fade(DEEP,.079),fade(DEEP,.42))
	g.stage.portrait(who,s.mood,x,true,1.048 if s.who!="n" else 1.105,927)

func film(s,house):
	if s.shot in CUTS:
		insert(s)
		return true
	if s.shot!="" or s.who=="s":return false
	if house in ["hollycourt25","eclipsegallery25"] and s.chapter=="024":
		ruling(s,house)
		return true
	var preview=g.flow.active().get("door_visit",false)
	if preview or house in ["admit25","patientleave25"]:
		hospital(s,house,preview)
		return true
	if house!="swornbay25":return false
	if s.who!="n" and g.stage.portrait_info(s.who,s.mood).is_empty():return false
	witness(s)
	return true
