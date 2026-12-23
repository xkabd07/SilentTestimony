extends "res://ui/ink.gd"
# Apartment variations use the same world coordinates in talk, walk and recall.
# Only the rooms belonging to the same family share construction details.
const FLATS={
	"loft":{"100":"twinhooks","013":"accountdesk"},
	"kitchen":{"009":"luhome","013":"yuhome","015":"yuliving","076":"lowcell","091":"threebowls","100":"windowmeal"}}
const VISITED=["accountdesk","twinhooks","luhome","yuhome","yuliving","threebowls","windowmeal","workpapers","twoslips","homeport","lowcell","earlyvisitor","apronporch","aprondetail"]
var civic
var panorama
func moving():
	if not panorama:panorama=preload("res://world/civic_motion.gd").new(g)
	return panorama
func choose(id):
	if g.s.is_empty():return id
	var c=g.s.chapter
	if c=="036" and g.s.get("mode","")=="talk" and g.flow.active().get("corridor_clear25",false):
		# Reveal the opened lane only after the player has reconstructed
		# the work order, including on a reload between lines of the result.
		return "seedopen25"
	var proposed=FLATS.get(id,{}).get(c,id)
	var loc=g.s.get("loc","")
	if c=="053" and loc=="宁川 · 静水公寓门房":return "stillexit25"
	if c=="042" and loc in ["槐安 · 边区保障站中车台","槐安 · 中车台等候区"]:
		var part=g.flow.active()
		if part.has("watch_room25") or (part.get("huai25",-1)==6 and g.s.get("mode","")=="talk" and g.s.get("dialogue",[])==part.get("done",[])):
			return "fleetout25"
	if c=="041":
		if loc=="槐安 · 北门管理房":return "nightticket25"
		if loc=="槐安 · 司法纸卷保全台":return "nightroll25"
		if loc=="槐安 · K-17 代投亭":return "nightbooth25"
		if loc in ["槐安 · 安渡第二医院后门","槐安 · 医院后街","槐安 · 医院后街夜窗","槐安 · 安渡第二医院交班栅","槐安 · 安渡医院换班侧廊","槐安 · 医院与司法柜共用侧巷"]:return "huainight25"
	if c in ["030","031","034","035","036","037"] and loc in ["深井 · 生活区医疗室","深井 · 生活区医疗帘外","深井 · 外窗病床","深井 · 站医疗留观床","深井 · 医疗留观区外帘","深井 · 病区边的街坊复核组","深井 · 病区外侧园艺接应桌"] and g.s.get("mode","")!="field":return "polarward25"
	if civic==null:civic=g.files.read_json("res://data/districts.json")
	if id in civic and loc in civic[id]:
		var room=civic[id][loc]
		if g.has_tex(room):return room
	if proposed in ["yuhome","yuliving"] and not loc.begins_with("余家"):proposed=id
	if proposed=="luhome" and not "陆家老宅" in loc:proposed=id
	if proposed=="threebowls" and not "白序家" in loc:proposed=id
	if proposed=="twinhooks" and not ("两人的家" in loc or "新住处" in loc or "预约归还" in loc):proposed=id
	if id=="kitchen" and "白序家门" in loc:
		if c in ["023","076"] and g.has_tex("homeport"):return "homeport"
		if c=="015" and g.has_tex("apronporch"):
			if "她把城里留港信箱" in g.s.get("quote","") and g.has_tex("aprondetail"):return "aprondetail"
			return "apronporch"
		if g.has_tex("earlyvisitor"):return "earlyvisitor"
	if c=="015" and id=="loft" and "白序家" in loc:proposed="workpapers" if g.s.beat<2 else "twoslips"
	if c=="100" and id=="kitchen" and not "第一夜" in g.s.loc:proposed=id
	if c=="100" and id=="loft" and ("楼道" in g.s.loc or "归还工具" in g.s.loc) and g.has_tex("visitshoes"):
		proposed="visitshoes" if g.s.get("line",0)>=8 else "twinhooks"
	return proposed if proposed!=id and g.has_tex(proposed) else id

func last_night():
	return g.s.get("chapter","")=="100" and "合住后的夜晚" in g.s.get("loc","")

func home_cel(who,index):
	if not last_night(): return []
	if who=="j" and g.has_tex("jhome"):
		var ends=[0.,615.,1266.,1902.]
		if g.s.who=="j" and g.s.line==1:index=1
		return ["jhome",Rect2(ends[index],0,ends[index+1]-ends[index],825),false]
	if who=="b" and g.has_tex("bsleep"):
		var ends=[0.,623.,1277.,1902.]
		if g.s.who=="b" and g.s.line==2:index=0
		return ["day23",Rect2(ends[index],0,ends[index+1]-ends[index],825),false]
	return []

func portrait_slice(info,dst,color,flip):
	if info[0]!="jhome" or info[1].position.x>=1200 or flip:return false
	# The loose hair of the middle head reaches over the shoulder line of the first
	# cell. Change the cut between the hair and the shoulder, in the clear area.
	var src=info[1]
	var top=src.position.x<1
	var xr=0. if top else 593.
	var xr2=593. if top else src.end.x
	var a=Rect2(xr,0.,xr2-xr,461.)
	var b=Rect2(src.position.x,461.,src.size.x,src.end.y-461.)
	var ratio=dst.size/src.size
	for patch in [a,b]:
		image_part("jhome",patch,Rect2(dst.position+(patch.position-src.position)*ratio,patch.size*ratio),color)
	return true

func focal(id):
	var s=g.s
	if s.get("mode","")!="talk" or s.get("who","")!="n" or s.shot!="":return []
	var q=s.quote
	if id=="polarward25":
		if "画的轨道" in q:return [.784,.406,3.04]
		if "水杯" in q or "杯子" in q:return [.501,.638,2.44]
		if "帘" in q or "门" in q or "走廊" in q:return [.89,.49,1.97]
		if "夹" in q or "桌" in q:return [.589,.628,2.31]
		return []
	if not id in VISITED:return moving().focus(id,q)
	match id:
		"twinhooks":
			if "挂钩" in q or "门槛" in q:return [.23,.41,1.31]
			if "借书证" in q:return [.40,.592,1.24]
			if "玻璃" in q:return [.75,.44,1.19]
		"windowmeal":
			if "灯熄" in q:return [.318,.307,1.68]
			if "剩饭" in q:return [.706,.621,1.25]
			if "窗闩" in q:return [.25,.338,1.62]
		"luhome":
			if "钉" in q or "抽屉" in q or "纸背" in q:return [.739,.57,1.69]
			if "葱" in q or "锅里" in q:return [.479,.587,1.47]
			if "白雾" in q:return [.361,.341,1.59]
		"accountdesk":
			if "瓶" in q or "罐" in q or "杯" in q:return [.613,.555,1.58]
		"yuhome":
			if "薄荷" in q:return [.432,.39,1.61]
			if "根" in q or "编目卡" in q or "借笔" in q:return [.526,.57,1.32]
		"yuliving":
			if "毯子" in q:return [.552,.534,1.39]
			if "笔停" in q:return [.752,.588,1.56]
		"threebowls":
			if "矮凳" in q or "凳面" in q:return [.246,.668,1.48]
			if "只碗" in q or "盐" in q:return [.38,.547,1.55]
		"lowcell":
			if "晚饭" in q:return [.303,.543,1.53]
			if "嗡声" in q or "波形" in q:return [.50,.522,1.89]
			if "挂灯" in q:return [.324,.312,1.59]
			if "锅盖" in q:return [.40,.551,2.05]
		"apronporch":
			if "订金" in q:return [.432,.51,2.38]
			if "别针" in q:return [.41,.63,1.74]
			if "拍两下" in q:return [.358,.46,1.26]
		"aprondetail":return [.493,.465,1.08]
		"homeport":
			if "电池" in q:return [.438,.466,1.51]
		"workpapers","twoslips":
			return [.482,.564,1.38]
	return []

func closeup(id):
	var shot=focal(id)
	if shot.is_empty():return false
	var age=g.flow.char_time if g.cfg.motion else 1.57
	var t=1.-exp(-maxf(0.,age-.03)*1.28)
	var tx=g.tex(id)
	var size=tx.get_size()
	var wh=size*maxf(W/size.x,H/size.y)*(shot[2]+.076*t)
	var p=Vector2(W*.5,H*.453)-Vector2(shot[0],shot[1])*wh
	p=p.clamp(Vector2(W,H)-wh,Vector2.ZERO)
	var r=Rect2(p,wh)
	var dark=id=="windowmeal" and g.s.line==6
	var layer=Color.WHITE
	if dark:layer=layer.lerp(Color("405e94"),t)
	draw_tex(id,p.x,p.y,wh.x,wh.y,layer)
	g.stage.room_fx(id,r,layer)
	if dark:rect(0,0,W,H,fade(DEEP,.47*t))
	return true

func ambient(id,r,sec):
	if not id in VISITED:return moving().main(id,r,sec)
	var d=g.stage.layer
	if id in ["accountdesk","workpapers","twoslips"]:
		g.stage.drizzle(Rect2(r.position+r.size*Vector2(.357,.002),r.size*Vector2(.547,.354)),93,.67,1.12)
		d.wavelets(r,sec,Vector2(.661,.428),Vector2(.187,.045),Color("9bcbf8"),21)
		d.glow(r,sec,.575,.531,SUN,.012,1.67)
	elif id=="lowcell":
		d.wavelets(r,sec,Vector2(.44,.411),Vector2(.092,.033),Color("e0a198"),14)
		d.glow(r,sec,.329,.317,SUN,.014,1.4)
		var dot=r.position+r.size*Vector2(.5004,.53)
		if g.s.line>0 and g.s.line<7:
			var a=1.-pow(cos(sec*2.18),6.)
			disc(dot.x,dot.y,r.size.y*.004,fade(LIT,a))
			var nm=2 if g.s.line in [4,5] else 1
			for j in range(nm):
				# The short pair on the glass share a contour but NOT the same amplitude.
				var curve=PackedVector2Array()
				for k in range(54):
					var x=(k/53.-.5)*r.size.y*.054
					var amp=exp(-pow((k-25.)/15.,2.))
					var y=sin(k*.71+1.2*sec)*(.003+.001*j)*r.size.y*amp
					curve.append(dot+Vector2(x,y+r.size.y*(.014-j*.024)))
				g.draw_polyline(curve,MINT if j==0 else SUN,1.15,true)
	elif id in ["earlyvisitor","apronporch"]:
		g.stage.drizzle(Rect2(r.position+r.size*Vector2(.634,.026),r.size*Vector2(.37,.35)),72,.6,1.13)
		d.wavelets(r,sec,Vector2(.842,.489),Vector2(.121,.04),Color("91b6e6"),19)
		d.glow(r,sec,.255,.77,SUN,.013,1.21)
		if id=="apronporch":
			var note=r.position+r.size*Vector2(.434,.526)
			g.draw_set_transform(note,0.,Vector2.ONE*r.size.y/846.)
			center("收   布",-47,6,94,15,Color("643832"),"serif")
			g.draw_set_transform(Vector2.ZERO)
	elif id=="aprondetail":
		d.wavelets(r,sec,Vector2(.903,.328),Vector2(.084,.016),Color("84abe5"),14)
		var p=r.position+r.size*Vector2(.422,.584)
		g.draw_set_transform(p,0.,Vector2.ONE*r.size.y/900.)
		center("收   布",-103,-5,206,22,Color("623c45"),"serif")
		g.draw_set_transform(Vector2.ZERO)
	elif id=="homeport":
		d.wavelets(r,sec,Vector2(.855,.459),Vector2(.091,.041),Color("8986db"),19)
	elif id=="twinhooks":
		d.wavelets(r,sec,Vector2(.702,.387),Vector2(.104,.035),Color("ffb577"),21)
		d.passing(r,sec,.123,.723,.818,SUN,17.,1.38)
		g.stage.dust(Rect2(r.position+r.size*Vector2(.176,.259),r.size*Vector2(.34,.386)),SUN,16)
	elif id=="windowmeal":
		d.wavelets(r,sec,Vector2(.339,.405),Vector2(.085,.028),Color("94b6ff"),17)
		d.glow(r,sec,.414,.402,SUN,.011,.89)
		if g.cfg.motion:
			var k=fposmod(sec*.41,1.)
			var edge=r.position+r.size*Vector2(.895,.595+.018*k*k)
			disc(edge.x,edge.y,2.8,fade(LIT,.61*sin(PI*k)))
	elif id=="luhome":
		g.stage.steam(r.position+r.size*Vector2(.381,.494))
		g.stage.steam(r.position+r.size*Vector2(.457,.568))
		g.stage.steam(r.position+r.size*Vector2(.502,.568))
		d.glow(r,sec,.762,.572,SUN,.012,1.36)
		d.passing(r,sec,.211,.369,.444,SUN,12.3,1.6)
	elif id=="yuhome":
		g.stage.drizzle(Rect2(r.position+r.size*Vector2(.41,.002),r.size*Vector2(.313,.232)),78,.75,1.09)
		if g.cfg.motion:
			for i in range(3):
				for k in range(5):
					var phase=fposmod(sec*1.63+.24*k,.99)
					var p=r.position+r.size*Vector2(.101+i*.0525+k*.0019,.261+phase*.067)
					ln(p.x,p.y,p.x+1.,p.y+r.size.y*.015,fade(Color("cce6ff"),.49*sin(PI*phase)),1.3)
	elif id=="yuliving":
		g.stage.steam(r.position+r.size*Vector2(.79,.553))
		g.stage.drizzle(Rect2(r.position+r.size*Vector2(.083,.117),r.size*Vector2(.141,.403)),59,.65,1.08)
		d.passing(r,sec,.232,.078,.179,Color("ffabb8"),10.2,1.7)
	else:return false
	return true

func bedding():
	# Discrete action drawings. Cut on the two hands, then settle on the shared gaze.
	var age=g.stage.shot_age if g.cfg.motion else 4.
	var plate="linenoffer" if age<.93 else "linenshare" if age<1.72 else "halflinen"
	var crop=1.93 if age<.93 else (1.18 if age<1.72 else 1.025)
	var bias=Vector2(.282,1.) if age<.93 else Vector2(.5,.61) if age<1.72 else Vector2(.5,.32)
	if not g.has_tex(plate):plate="halflinen"
	photo(plate,Rect2(0,0,W,H),Color("eceffe"),crop,bias)
	if g.cfg.motion:
		var wave=sin(age*.83)
		for i in range(4):
			var x=28+54*i+wave*23.
			poly([Vector2(x,0.),Vector2(x+11.,0.),Vector2(x+441.,H),Vector2(x+417.,H)],fade(Color("9bc9ff"),.037+.019*wave))
	gradient(0,630,W,270,fade(DEEP,0.),fade(DEEP,.77))

