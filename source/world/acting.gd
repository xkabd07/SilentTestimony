extends "res://ui/ink.gd"
# Interchange only the inked features. Keep hair, clothing and outlines on the base cel.
var regions={}
var evidence={}
var last_stamp=-1.

func setup():
	regions=g.files.read_json("res://data/cels.json")

var phrasing=preload("res://world/phrasing26.gd").new()

func timed():
	return g.cfg.motion and g.shell.panel=="" and g.s.get("mode","")=="talk" and not (g.fast and (not g.cfg.skip_read or g.flow.used_before))

func blink_at(who):
	if not g.cfg.motion:return false
	var tick=-1.
	if timed() and g.s.who==who:
		phrasing.prepare(who,g.s.quote,g.s.get("mood",""))
		tick=g.flow.speech_clock
	return phrasing.blinking(who,g.time,tick)

func utter(who):
	if not timed() or g.s.who!=who or g.s.quote.is_empty() or g.flow.speech_clock<.0:return false
	if g.vocals.current!="":return g.vocals.moving()
	phrasing.prepare(who,g.s.quote,g.s.get("mood",""))
	return phrasing.parted(g.flow.speech_clock)

func offset(who,mood,place,active):
	if not timed():return Vector2.ZERO
	if active and g.s.who==who:phrasing.prepare(who,g.s.quote,g.s.get("mood",""))
	return phrasing.shift(who,mood,1. if place<810 else -1.,active,g.time,g.flow.lit_time,g.flow.speech_clock)

func held_eyes(plate,idx):
	return plate in ["red23","day23"] and idx==2

# Registration lives in the actual source sheet, including quadrant offsets.
# Last field = whether the base mouth is open. Use the resting drawing for
# listeners, even with motion switched off. The camera transform is shared.
const INSERTS={
	"rail23":[["b",[[473,248,69,35],[548,272,36,28]],[484,330,53,30],false],
		["t",[[884,248,51,33],[950,220,66,42]],[938,305,83,49],true]],
	"arrival23":[["x",[[794,266,103,60],[933,218,101,56]],[906,331,120,75],true]],
	"redwork23":[["x",[[454,87,41,30]],[],false],
		["x",[[379,553,49,47],[449,586,88,56]],[380,644,67,46],true],
		["x",[[1286,596,58,31],[1353,580,57,32]],[1341,645,47,31],false]]
}
func insert_face(name,source,screen):
	var tex=g.tex(name+"speech")
	if not tex:return
	var ratio=screen.size/source.size
	for row in INSERTS[name]:
		var eye=row[1][0]
		if not source.has_point(Vector2(eye[0],eye[1])):continue
		var blink=blink_at(row[0])
		var match_lip=row[3]!=utter(row[0])
		for coords in row[1]+[row[2]]:
			if coords.is_empty():continue
			if not (match_lip if coords==row[2] else blink):continue
			var area=Rect2(coords[0],coords[1],coords[2],coords[3])
			if not source.encloses(area):continue
			var dest=Rect2(screen.position+(area.position-source.position)*ratio,area.size*ratio)
			composite(tex,area,dest,Color.WHITE,false)

func insert_full(name,zoom,bias):
	var size=g.tex(name).get_size()
	var crop=Vector2(W,H)/(maxf(W/size.x,H/size.y)*zoom)
	var src=Rect2((size-crop)*bias,crop)
	var dst=Rect2(0,0,W,H)
	image_part(name,src,dst)
	insert_face(name,src,dst)

# The middle Bai Xu cel is inked with parted lips. Its alternate contains
# the resting mouth. Resolve this even for stills, menus and silent listeners.
func use_lips(plate,idx,speaking):
	return not speaking if (plate=="red23" and idx==1) or (plate=="day23" and idx==2) else speaking

# Registration of a separately inked blink/speech drawing in source pixels.
# Move only the destination. Sampling stays on the ink of the alternate cel.
func registration(plate,idx):
	if plate=="mailcrew25":return [Vector2(1,0),Vector2(6,0),Vector2(11,0)][idx]
	return Vector2.ZERO

func cell_index(plate,src,base):
	var count=regions.get(plate,[]).size()
	if count<=0:return 0
	var center=src.get_center()/base.get_size()
	if count==8:return clampi(floori(center.x*4.),0,3)+4*clampi(floori(center.y*2.),0,1)
	return clampi(floori(center.x*count),0,count-1)

func overlay(who,info,dst,c,flipped,active):
	var plate=info[0]
	if plate in ["x","xhome","bsleep"]:return
	if not regions.has(plate): return
	var animated=g.cfg.motion and g.shell.panel=="" and g.s.get("mode","")=="talk"
	if not animated and plate not in ["red23","day23"]:return
	var eyes=animated and blink_at(who)
	var speaking=animated and active and utter(who)
	if not eyes and not speaking and plate not in ["red23","day23"]:return
	var t=g.tex(plate+"speech")
	if not t: return
	var src=info[1]
	var cols=regions[plate].size()
	if cols==0:return
	var idx=cell_index(plate,src,t)
	var mouth=use_lips(plate,idx,speaking)
	if held_eyes(plate,idx):eyes=false
	if not eyes and not mouth:return
	var parts=regions[plate][idx]
	if parts.is_empty(): return
	var factor=dst.size/src.size
	for k in range(parts.size()):
		var lips=k==parts.size()-1
		if not (mouth if lips else eyes): continue
		var rect4=parts[k]
		if rect4.size()<4: continue
		var patch=Rect2(rect4[0],rect4[1],rect4[2],rect4[3])
		var adjustment=registration(plate,idx)
		var offset=patch.position-src.position+adjustment
		if flipped: offset.x=src.end.x-patch.end.x-adjustment.x
		var region=Rect2(dst.position+offset*factor,patch.size*factor)
		composite(t,patch,region,c,flipped)
		if g.is_replay:
			if last_stamp!=g.time:
				evidence.clear()
				last_stamp=g.time
			evidence[("speech_" if lips else "blink_")+plate+str(idx)]=true

# Zero alpha on the outside four source pixels avoids rectangular seams.
func composite(t,uv,screen,c,flip):
	var full=t.get_size()
	var pad=Vector2(4.,3.)/uv.size
	var xx=[0.,pad.x,1.-pad.x,1.]
	var yy=[0.,pad.y,1.-pad.y,1.]
	var clear=Color(c,0.)
	for y in range(3):
		for x in range(3):
			var vs=PackedVector2Array()
			var uvset=PackedVector2Array()
			var palette=PackedColorArray()
			for corner in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,1)]:
				var px=x+corner.x
				var py=y+corner.y
				var step=Vector2(xx[px],yy[py])
				vs.append(screen.position+screen.size*step)
				if flip: step.x=1.-step.x
				uvset.append((uv.position+uv.size*step)/full)
				palette.append(clear if px==0 or px==3 or py==0 or py==3 else c)
			g.draw_primitive(vs,palette,uvset,t)


# Full-frame poses have their own eyelines and independent, timed mouth cels.
# Feature rectangles are in source pixels, not normalized screen positions.
const CG_PARTS={
	"oldanswer25":{"黎少恒":[[946,323,113,70],[1133,289,125,75],[1051,494,168,61]]},
	"librarypass25":{"余禾":[[523,295,81,63],[638,292,91,64],[582,394,80,49]],"余崇临":[[1159,192,69,48],[1243,173,91,51],[1231,279,88,48]]},
	"deskread25":{"b":[[454,288,82,41],[565,299,39,38],[497,381,55,32]],"j":[[1126,255,46,43],[1199,257,93,50],[1171,353,64,37]]},
	"deskpair25":{"b":[[450,280,88,42],[562,289,43,44],[498,377,56,34]],"j":[[1132,299,61,40],[1213,257,89,60],[1220,369,71,40]]},
	"courtesy25":{"俞檀":[[1257,208,67,45],[1341,205,75,43],[1314,280,59,40]],"余崇临":[[374,265,78,44],[461,255,54,42],[401,340,78,39]]},
	"seamclosing21":{"j":[[386,211,124,52],[530,158,57,60],[455,310,92,53]],"b":[[735,255,126,67],[868,181,51,81],[864,333,83,63]]},
	"rightbrace21":{"b":[[711,253,103,64],[814,219,53,60],[795,327,83,51]],"j":[[1066,240,71,48],[1159,211,101,65],[1150,315,98,54]]},
	"caseheart":{"b":[[712,174,146,76],[891,251,87,65],[773,357,96,57]]},
	"hookcouple":{"b":[[826,342,112,76],[919,300,52,78],[935,420,61,61]],"j":[[916,148,59,67],[969,115,98,66],[987,217,81,56]]},
	"heshift":{"何盛然":[[246,210,94,57],[394,219,118,55],[313,336,86,48]]},
	"datumcg":{"b":[[546,418,191,61],[841,351,154,88],[709,603,134,49]]},
	"liaorecord":{"w":[[296,238,56,38],[394,214,60,39],[361,314,97,58]]},
	"lurecord":{"l":[[329,218,109,41],[469,202,45,38],[418,315,90,52]]},
	"echocg3":{"b":[[503,250,106,56],[638,289,62,45],[538,390,64,38]],"j":[[1071,265,68,44],[1161,221,96,62],[1187,365,66,40]]},
	"soupcg":{"x":[[538,291,117,73],[667,217,108,80],[644,348,136,96]]},
	"doorcg":{"t":[[922,141,69,64],[998,87,89,59],[975,182,127,75]]},
	"fishcg":{"b":[[398,193,89,60],[439,312,52,36]],"x":[[1244,315,68,52],[1332,291,84,62],[1336,392,77,39]]},
	"decreecg":{"邱闻岚":[[855,257,75,63],[965,181,110,74],[946,348,110,64]]},
	"valvecg":{"x":[[329,339,131,82],[511,269,106,79],[478,427,133,84]]},
	"proofcg":{"b":[[501,299,117,88],[528,465,81,43]],"j":[[1073,298,109,66],[1191,245,131,82],[1195,393,89,55]]}
}
func in_shot(id,zoom,bias,age,album=false):
	if id in ["soupcg","caseheart","seamclosing21","rightbrace21","supper20","dinnerlid20"] or preload("res://world/shifts.gd").CELL.has(id):return
	var tex=g.tex(id)
	if not tex: return
	var size=tex.get_size()
	var k=maxf(W/size.x,H/size.y)*zoom
	var base=(Vector2(W,H)-size*k)*bias
	var t=age if g.cfg.motion else 0.
	if g.cfg.motion and CG_PARTS.has(id) and g.shell.panel=="":
		var src=g.tex(id+"speech")
		if src:
			for who in CG_PARTS[id]:
				var bl=blink_at(who)
				var talking=not album and utter(who)
				var patches=CG_PARTS[id][who]
				for i in range(patches.size()):
					var lips=i==patches.size()-1
					if not (talking if lips else bl): continue
					var a=patches[i]
					var q=Rect2(a[0],a[1],a[2],a[3])
					composite(src,q,Rect2(base+q.position*k,q.size*k),Color.WHITE,false)
					if g.is_replay and id in ["seamclosing21","rightbrace21","oldanswer25"]:
						if last_stamp!=g.time:
							evidence.clear()
							last_stamp=g.time
						evidence[id+("_voice_" if lips else "_blink_")+who]=true
	if id=="rightbrace21" and g.cfg.motion:
		var frame=Rect2(base,size*k)
		g.stage.layer.wavelets(frame,t,Vector2(.12,.169),Vector2(.145,.151),Color("ffc384"),23)
		g.stage.layer.passing(frame,t,.153,.079,.284,Color("bcd9ff"),11.,1.34)
		g.stage.steam(base+Vector2(325.,857.)*k)
		g.stage.steam(base+Vector2(1290.,883.)*k)
	if id=="seamclosing21" and g.cfg.motion:
		var frame=Rect2(base,size*k)
		g.stage.layer.wavelets(frame,t,Vector2(.826,.289),Vector2(.165,.046),Color("c3ecff"),27)
		g.stage.layer.passing(frame,t,.108,.96,.849,Color("fff6c3"),14.,1.53)
	if id=="datumcg":g.gauge.face_in_cel(base,k,t)
	if id in TIMEPIECE:wrist(id,base,k,t)
	if id=="rackcg": rack(base,k,t if album else -1.)
	if id=="outsidecg":
		var r=Rect2(base,size*k)
		g.stage.layer.wavelets(r,t,Vector2(.466,.453),Vector2(.055,.22),Color("ffd790"),16)
		g.stage.layer.glow(r,t,.468,.414,Color("fff9c1"),.116,.74)
		for i in range(14):
			var h=fposmod(t*(.096+.021*(i%5))+i*.471,1.)
			var p=base+Vector2(-.41+fposmod(i*.197,1.29)+h*.98,.036+.85*h+.085*sin(i+h*9.))*size*k
			g.stage.layer.ginkgo(p,(4.+(i%7)*1.87)*k,4.*i+10.*h,sin(h*PI)*.83)
	if id=="stonecg":
		g.draw_set_transform(base,0.,Vector2(k,k))
		for i in range(2):
			center("陆衡"[i],359,326+i*129,132,94,Color("adabb8"),"title")
			center("陆衡"[i],356,323+i*129,132,94,Color("34334a"),"title")
		if g.cfg.motion:
			for j in range(3):
				var thread=PackedVector2Array()
				for z in range(47):
					var h=float(z)/46.
					thread.append(Vector2(282+j*20.+(sin(h*6.12+t*.87+j*1.7)*15.+sin(h*2.-t*.38)*21.)*h,747.-h*203.))
				g.draw_polyline(thread,fade(PAPER,.165),2.,true)
		g.draw_set_transform(Vector2.ZERO)
		for i in range(4):
			var h=fposmod(t*(.123+.013*i)+i*.317+.23,1.)
			var off=Vector2(90.+129*i+369*h+39.*sin(h*11.+i),-50.+h*1140.+16.*sin(h*13.))
			g.stage.layer.ginkgo(base+off*k,12.+i*2.1,h*9.+2.19*i,.85)
	if id=="fishcg":
		var bright=pow(maxf(0.,sin(2.5*t)),8.)
		for i in range(2):
			var center1=base+Vector2(833.+i*50.,152.)*k
			disc(center1.x,center1.y,4.5,fade(RED,bright*.89))
			disc(center1.x,center1.y,17.5,fade(RED,bright*.17))
	if id=="predawncg":
		# The player sees the same three columns later used to qualify the claim.
		var start=base+Vector2(963,351)*k
		for i in range(3):
			var p=start+Vector2(112,19.5)*i*k
			var defined=clampf((g.flow.visible-10.-i*5.)*.6,0.,1.) if not album and g.s.line==1 and g.cfg.motion else (1. if album or g.s.line>=1 else 0.)
			if defined<=0.: continue
			g.draw_set_transform(p,.17,Vector2(k,k))
			center(["事件实录","先后关系","行动者"][i],-45,8,90,18,fade(Color("342939"),defined),"serif")
			g.draw_set_transform(Vector2.ZERO)
		var on=pow(maxf(0.,cos(t*3.08)),4.)
		for i in range(2):
			var a=base+Vector2(1378.+i*53.,31.)*k
			disc(a.x,a.y,3.1*k,fade(Color("ff9a7c"),on*.96))
			disc(a.x,a.y,12.*k,fade(RED,on*.17))
		g.stage.layer.wavelets(Rect2(base,size*k),t,Vector2(.845,.186),Vector2(.086,.02),Color("ecc488"),9)
		var face=base+Vector2(1257.,642.)*k
		var phase=pow(maxf(0.,sin(2.06*t)),8.)
		ln(face.x-8*k,face.y-3*k,face.x+10*k,face.y+3*k,fade(Color("fffbdc"),.71*phase),1.5)
		if album or g.s.line>=2:
			var c=Color("38344f")
			for j in 3:
				var a=base+(Vector2(900,379)+Vector2(114,19)*j)*k
				g.draw_line(a,a+Vector2(-44,146)*k,fade(c,.48),1.56,true)
				for h in range(4+j):
					var b=a+Vector2(7-h*5.6,14+19*h)*k
					var l=45.+fmod(h*137.+j*9.,40.)
					g.draw_line(b,b+Vector2(l,l*.162)*k,fade(c,.4),1.4,true)
	if id=="valvecg":
		# The repaired pipe never drips again. Residual water only catches the lamp.
		var p=base+Vector2(1517.,518.)*k
		var v=pow(maxf(0.,sin(3.*t+.84)),9.)
		disc(p.x,p.y,3.8,fade(Color("fff0c3"),v*.87))
		var a=base+Vector2(426.,518.)*k
		disc(a.x,a.y,1.84,fade(LIT,v*.62))
	if id=="proofcg":
		# Same three discs, projected onto the table. No case timestamp is
		# inferred from this personal morning watch.
		if not g.stage.chronometer:g.stage.chronometer=preload("res://world/chronometer.gd").new(g)
		g.draw_set_transform(base+Vector2(682.,857.)*k,.023,Vector2(.306*k,.142*k))
		g.stage.chronometer.train(5.*3600.+t)
		g.draw_set_transform(Vector2.ZERO)
		var p=base+Vector2(1382.,338.)*k
		ln(p.x-1.,p.y-15,p.x-1.,p.y+15,fade(PAPER,pow(maxf(0.,sin(2.4*t)),8.)),1.8)
	g.draw_set_transform(Vector2.ZERO)


func rack(base,k,preview=-1.):
	var s=g.s
	var end=s.get("key","")=="shut_end"
	var t=g.flow.char_time
	var line=int(s.get("line",0))
	var turnoff=10. if end or line>2 else (-1. if line<2 else (t if g.cfg.motion else 10.))
	var amber=1. if not end else (clampf(1.-(t-.85)*4.,0.,1.) if g.cfg.motion else .0)
	if preview>=0:
		turnoff=preview-1.
		amber=clampf((5.4-preview)*4.,0.,1.)
	g.draw_set_transform(base,0.,Vector2(k,k))
	for i in range(2):
		center("A  ·  "+str(8-i),574+298*i,116,226,32,Color("34354a"),"en")
	for i in range(4):
		var y=231+i*52.
		for j in range(16):
			var x=518+j*42.
			var wait=.37+(absf(j-7.5)-.5)*.195+i*.169
			var a=clampf((wait-turnoff)*15.+.65,0.,1.)
			var c=Color("7ceea8")
			rect(x-14,y-10,28,20,Color("1c3244"))
			rect(x-12,y-8,24,16,Color("041b2a"))
			if a>.01:
				rect(x-10,y-6,20,12,fade(c,a*.91))
				rect(x-9,y-5,18,2,fade(Color("d1f0cd"),a))
				disc(x,y,17.,fade(c,.10*a))
				disc(x,y,23.,fade(c,.06*a))
	disc(837,440,10.5,Color("172838"))
	disc(837,440,7.7,Color("493330"))
	if amber>.01:
		disc(837,440,7.7,fade(Color("ffac4a"),amber))
		disc(837,439,5.,fade(Color("ffe8b7"),amber*.96))
		disc(837,440,18.,fade(SUN,.23*amber))
		disc(837,440,27.,fade(SUN,.09*amber))
		disc(837,440,37.,fade(SUN,.052*amber))
	g.draw_set_transform(Vector2.ZERO)

# All three tray poses use the same winged porcelain casing. The strap belongs
# to the sleeve cel, so the loose lugs are assembled over its anchor point.
const TIMEPIECE={"echocg3":[1236.8,707.2,1.01],"echogive":[1154.5,702.1,1.05],"echogaze":[1155.6,701.,1.06]}
func wrist_photo(key,area):
	if key not in TIMEPIECE: return
	var size=g.tex(key).get_size()
	var u=maxf(area.size.x/size.x,area.size.y/size.y)
	wrist(key,area.position+(area.size-size*u)*.5,u,.0)
func wrist(key,base,k,elapsed):
	var item=TIMEPIECE[key]
	var c=base+Vector2(item[0],item[1])*k
	var z=k*item[2]
	var sec=floorf(elapsed*6.)/6.+22.
	var face=Color("ffe6c9")
	var rim=Color("bc7c41")
	var midnight=Color("241d36")
	g.draw_set_transform(c,.19,Vector2(z,z))
	for i in range(2):
		g.draw_set_transform(c,.19+i*PI,Vector2(z,z))
		var wings=[Vector2(-28,12),Vector2(-7,-24),Vector2(14,-29),Vector2(31,-39),Vector2(46,-41),Vector2(40,-35),Vector2(34,-18),Vector2(31,-3),Vector2(22,13)]
		poly(wings,midnight)
		poly([Vector2(-22,8),Vector2(-5,-22),Vector2(16,-27),Vector2(32,-37),Vector2(42,-39),Vector2(36,-31),Vector2(29,-5),Vector2(23,6)],face)
		poly([Vector2(8,-20),Vector2(28,-27),Vector2(37,-36),Vector2(29,-18),Vector2(24,-1)],Color("33335d"))
		ln(24,-23,29,-24,rim,1.9)
		ln(12,-26,31,-35,PAPER,1.6)
	g.draw_set_transform(c,.19,Vector2(z,z))
	disc(0,0,28.6,midnight)
	disc(0,0,27.2,rim)
	disc(0,0,24.6,face)
	disc(0,0,14.,midnight)
	disc(0,0,10.,Color("404361"))
	for j in range(3):
		var r=22.-j*6.
		var theta=-TAU*[sec/60.,26./60.+sec/3600.,10./12.+26./720.][j]
		var col=[Color("943937"),Color("28565d"),SUN][j]
		circle(0,0,r,col,1.3)
		var v=Vector2.UP.rotated(theta)*r
		disc(v.x,v.y,2.3,col)
	for j in 12:
		var a=Vector2.UP.rotated(j*PI/6.)
		g.draw_line(a*20.,a*24.,midnight,1.,true)
	dia(0,-25.,2.7,SUN)
	disc(0,0,4.2,rim)
	disc(-1,-1,2.8,face)
	g.draw_arc(Vector2.ZERO,26,-2.8,-1.47,12,PAPER,1.45,true)
	g.draw_set_transform(Vector2.ZERO)
