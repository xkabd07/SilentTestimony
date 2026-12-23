extends "res://ui/ink.gd"
# Evidence carriers. The miniature is a category symbol, not another photograph
# or an extra fact for the deduction. The source and verbatim observation are separate.
const COLORS=["f2c593","87d2cb","90c9f2","ffae92","a7e7eb"]
var catalogue={}
const PHOTOS={
	"window":["rainsound22", Rect2(430,93,814,587),"雾中缆灯"],
	"heater":["sling23", Rect2(50,228,690,430),"舱壁供暖带"],
	"chair":["cradle22", Rect2(241,63,1183,850),"垫面留影"],
	"body":["bodycg", Rect2(141,141,822,541),"B-114"],
	"boots":["tidestep22", Rect2(801,138,747,662),"右工靴"],
	"palm":["fingerprint22", Rect2(856,151,632,632),"左虎口"],
	"seal":["witness22", Rect2(534,292,603,392),"骑缝印"],
	"homebook":["pulse23", Rect2(170,78,1316,660),"同径管段"],
	"delta":["pulse23", Rect2(600,289,474,358),"三号接头"]}
# Each region uses the original pixel grid. Notes, table and in-hand inspection
# refer to the same carrier, including while revisiting an earlier chapter.
const MAIN={
	"p7":["touchbase20",0,"时间页"],
	"stub":["touchbase20",1,"摘要带"],
	"dental":["touchbase20",2,"船医日志"],
	"local":["touchbase20",3,"齿面复形"],
	"twins":["touchproof20",0,"公示片"],
	"chair":["touchproof20",1,"垫面复形"],
	"contract":["touchproof20",2,"契约副页"],
	"statement":["touchproof20",3,"修订录音"],
	"rlplate":["touchalley20",0,"门牌图"],
	"rlstub":["touchalley20",1,"回执"],
	"rlcab":["touchalley20",2,"饭盒"]
}
func exhibit(key):
	var a=MAIN[key]
	var unit=g.tex(a[0]).get_size()*.5
	var at=Vector2(int(a[1])%2,floori(float(a[1])*.5))*unit
	return [a[0],Rect2(at,unit),a[2],Color(COLORS[1 if a[0]=="touchalley20" else 0])]
func cell(id,n):
	var picture=g.tex(id)
	if not picture:return Rect2()
	var size=picture.get_size()/Vector2(3.,2.)
	return Rect2(Vector2(float(int(n)%3),floorf(float(n)/3.))*size,size).grow(-1.5)
var tag_cache={}
var root_view=Rect2()

func observed(e):
	if not e.has("id") or not e.has("note") or g.bench==null or g.bench.reading==null:return []
	var ch=e.get("chapter",g.s.get("chapter",""))
	if ch=="001":return []
	var reader=g.bench.reading
	var ref=reader.mark_for(ch,e.id)
	if ref=="":return []
	# Old saves can contain a different piece of evidence with the same local id.
	var m=reader.entries[ref]
	if tag_cache.has(ref) and tag_cache[ref][0]==e.note:return tag_cache[ref][1]
	if m.digest!=e.note.sha256_text().left(16):return []
	var alt=m.model
	var a=alt[1]
	var hue=1 if m.way in ["frame","polar","record","echo"] else 2 if m.way in ["strip","fold","split"] else 0
	var icon=[alt[0],Rect2(a[0],a[1],a[2],a[3]),alt[2],Color(COLORS[hue])]
	tag_cache[ref]=[e.note,icon]
	return icon

# The evidence board and the scene share the same physical features.
const HARBOR25={
	"086.meet":["clearance25",Rect2(362,343,231,199),"改址联"],
	"086.seal":["clearance25",Rect2(639,355,221,187),"护送单"],
	"086.exit":["clearance25",Rect2(906,337,378,204),"北楼副门"],
	"086.joint":["clearance25",Rect2(1321,330,181,216),"双签两联"],
	"086.notice":["silverbook",Rect2(1355,447,338,112),"转交岗"],
	"086.register":["silverbook",Rect2(175,437,361,117),"接返簿"],
	"086.audit":["silverbook",Rect2(1077,452,126,102),"退回联"],
	"087.tape":["coverdesk25",Rect2(203,484,224,116),"核封原表"],
	"087.desk":["coverdesk25",Rect2(565,467,237,135),"在场笔录"],
	"087.other":["coverdesk25",Rect2(994,503,187,95),"三号窗"],
	"087.copies":["coverdesk25",Rect2(1294,456,412,150),"三联空册"],
	"086.admit":["silverbook",Rect2(605,469,335,94),"供述"],
	"085.vfold":["mendingbay25",Rect2(522,515,171,105),"灰箱补缝"],
	"085.vcarry":["mendingbay25",Rect2(805,411,379,194),"领运单"],
	"085.vlog":["mendingbay25",Rect2(1280,402,484,192),"同车货签"],
	"085.vident":["linerroom25",Rect2(534,563,162,115),"橙线"],
	"085.vfract":["linerroom25",Rect2(829,375,256,263),"衬套豁口"],
	"085.vpermit":["linerroom25",Rect2(1223,420,518,269),"暂存联"],
	"085.vslit":["switchlid25",Rect2(1629,476,142,102),"双缝"],
	"085.vschool":["switchlid25",Rect2(748,362,470,228),"学员中心"],
	"085.vtime":["switchlid25",Rect2(175,351,418,264),"换扣"],
	"085.vfilled":["linerroom25",Rect2(754,274,390,417),"试配台"],
	"085.vistore":["linerroom25",Rect2(92,406,617,278),"封存袋"],
	"085.vworker":["linerroom25",Rect2(1223,421,519,262),"轻岗排班"],
	"085.bank":["eastpier25",Rect2(243,476,110,115),"收线盘"],
	"085.dock":["eastpier25",Rect2(623,425,98,133),"吊机存根"],
	"085.plan":["eastpier25",Rect2(1070,465,207,134),"原单和附页"],
	"085.cargo":["eastpier25",Rect2(1471,456,198,182),"空箱交接牌"],
	"084.film":["emulsionglass20",Rect2(243,401,218,161),"水渍边缘"],
	"084.reading":["emulsionglass20",Rect2(642,552,107,128),"校读票"],
	"084.draw":["emulsionglass20",Rect2(884,367,425,193),"旧街道口"],
	"084.pair":["emulsionglass20",Rect2(1421,366,222,234),"门板拓印"],
	"084.stair":["stairfive25",Rect2(145,525,187,95),"原五梯"],
	"084.arrival":["stairfive25",Rect2(628,337,164,179),"收条夹"],
	"084.actual":["stairfive25",Rect2(954,391,104,107),"门锁"],
	"084.lines":["stairfive25",Rect2(1280,368,184,119),"旧插销孔"],
	"084.chat":["stairfive25",Rect2(1585,333,156,106),"晾衣夹"],
	"084.rpbk":["bookkeep20",Rect2(248,357,218,222),"童书"],
	"084.rphas":["bookkeep20",Rect2(704,400,448,180),"实收册"],
	"084.rpsale":["bookkeep20",Rect2(1446,208,208,325),"出库清单"],
	"084.rkplate":["quayframe20",Rect2(228,391,332,174),"旧版"],
	"084.rkmeas":["quayframe20",Rect2(632,339,602,203),"查险手图"],
	"084.rkglue":["quayframe20",Rect2(1359,362,276,184),"标签"],
	"084.rlthread":["weft20",Rect2(401,457,135,132),"靛线"],
	"084.rlcloth":["weft20",Rect2(797,433,196,167),"帽样"],
	"084.rllamp":["weft20",Rect2(1407,379,248,187),"借还两联"],
	"083.i73tag":["aidclaims25",Rect2(53,51,734,369),"伸缩臂拐"],
	"083.i73log":["aidclaims25",Rect2(265,316,209,105),"归还联"],
	"083.i73gloves":["aidclaims25",Rect2(74,484,474,412),"九格柜"],
	"083.i73trans":["aidclaims25",Rect2(920,31,671,411),"油布票夹"],
	"083.i73coin":["aidclaims25",Rect2(1299,690,327,202),"出纳原联"],
	"083.grain":["greytable25",Rect2(86,365,369,217),"侧光台"],
	"083.search":["greytable25",Rect2(558,401,369,202),"调卷屏"],
	"083.stamp":["greytable25",Rect2(1038,304,244,289),"七号点残联"],
	"083.status":["greytable25",Rect2(1446,365,245,237),"失效回收签"],
	"078.tag":["courtslip25",Rect2(0,0,627,627),"遗物副联"],
	"078.civil":["courtslip25",Rect2(627,0,627,627),"红角回执"],
	"082.old":["relaydrawer25",Rect2(59,367,427,229),"收发联"],
	"082.receipt":["relaydrawer25",Rect2(543,298,341,287),"换班牌"],
	"082.raw":["relaydrawer25",Rect2(950,273,452,319),"港南收音匣"],
	"082.route":["relaydrawer25",Rect2(1440,352,306,239),"中继转运账"],
	"082.band":["relaydrawer25",Rect2(1042,425,250,126),"本台记录"],
	"078.map":["courtslip25",Rect2(0,627,627,627),"栏目对照膜"],
	"078.stamp":["courtslip25",Rect2(627,627,627,627),"公示牌"],
	"077.book":["policebay25",Rect2(142,438,417,220),"出港簿"],
	"077.cache":["policebay25",Rect2(737,493,361,152),"应急重印件"],
	"077.index":["policebay25",Rect2(1305,399,377,272),"核验车终端"],
	"076.vbox":["dockaid25",Rect2(264,440,162,121),"灰箱登记照"],
	"076.vloose":["dockaid25",Rect2(808,555,203,118),"空篮红签"],
	"076.vclock":["dockaid25",Rect2(1400,416,334,158),"二号闸"]
}
func sprite(e):
	var key25=str(e.get("chapter",""))+"."+str(e.get("id",""))
	if HARBOR25.has(key25):
		var place=HARBOR25[key25]
		return [place[0],place[1],place[2],Color(COLORS[1])]
	if e.get("chapter","")=="001" and PHOTOS.has(e.get("id","")):
		var print_=PHOTOS[e.id]
		return [print_[0],print_[1],print_[2],Color(COLORS[1])]
	if e.get("id","") in ["split_080_b","split_080_j"] and g.partners.rows.has("080"):
		for i in 4:
			if g.partners.rows["080"].sites[i].item==e.get("name","") or ["旧长方木托","门槛与两台","双钩提带","两只馒头包"][i]==e.get("name",""):
				return ["rationcuts25",g.partners.workshop.port.cell(i),["托盘","交饭口","提带","花卷"][i],Color(COLORS[i])]
	if e.get("id","") in ["split_001_b","split_001_j"] and g.partners.rows.has("001"):
		var lens=g.partners.workshop.lunch
		for i in range(4):
			if g.partners.rows["001"].sites[i].item==e.get("name",""):
				var item=lens.ITEMS[[0,1,3,4][i]]
				return [item[0],lens.cut(item[0],item[1]),["盒盖","提梁","锡片","布带"][i],Color(COLORS[i])]
	var specific=observed(e)
	if not specific.is_empty():return specific
	if catalogue.is_empty():catalogue=g.files.read_json("res://data/catalogue25.json")
	var n=int(catalogue.names.get(e.get("name",""),23))
	if e.get("chapter","")=="006" and e.get("id","") in g.bench.assay.TEACH:
		var t=g.bench.assay.tutor
		var ix=t.identifier(e.id)
		return ["calmkit",t.CELLS[ix],t.NAMES[ix],t.TONES[ix]]
	if e.get("chapter","")=="012" and e.get("id","") in g.bench.assay.COURT:
		var t=g.bench.assay.tribunal
		var ix=t.index(e.id)
		return ["votiveledger",t.CELLS[ix],t.NAMES[ix],t.TONES[ix]]
	if e.get("chapter","") in ["075","080"] and e.get("id","") in g.bench.assay.dock.KEYS:
		var t=g.bench.assay.dock
		var ix=t.KEYS.find(e.id)
		return [t.glyph(ix),t.CELLS[ix],t.NAMES[ix],t.COLORS[ix]]
	if e.get("chapter","")=="008" and e.get("id","") in g.bench.assay.PORTS:
		var ix=g.bench.assay.PORTS[e.id]
		var rc=g.bench.assay.KIT[ix]
		return ["assaykit",rc,["设备原页","采样附件","原垫切片"][ix],Color(COLORS[ix])]
	if e.get("chapter","")=="001" and MAIN.has(e.get("id","")):
		return exhibit(e.id)
	if tag_cache.has(n): return tag_cache[n]
	var row=floori(n/6.)
	var grid=catalogue.art[row]
	var sub=cell(grid,n%6)
	var info=[grid,sub,catalogue.titles[n],Color(COLORS[row])]
	tag_cache[n]=info
	return info

func stamp(e,at,side,scale_y=1.,tint_c=Color.WHITE,base=Vector2.ZERO,turn=.0):
	var data=sprite(e)
	var wh=Vector2(side,side*scale_y)
	if data[1].has_area():wh*=data[1].size/maxf(data[1].size.x,data[1].size.y)
	var dst=Rect2(at-wh*.5,wh)
	image_part(data[0],data[1],dst,tint_c)
	if e.get("chapter","") in ["084","085","086","087"] and HARBOR25.has(str(e.chapter)+"."+str(e.get("id",""))) and side>=60.:
		var sc=dst.size/data[1].size
		g.draw_set_transform(base+(dst.position-data[1].position*sc).rotated(turn),turn,sc)
		if e.chapter=="087":g.stage.night_shift().hall_marks(tint_c,e.id)
		elif e.chapter=="086":g.stage.night_shift().response_marks(data[0],.0,tint_c,e.id)
		elif e.chapter=="085" and str(e.id).begins_with("v"):g.stage.night_shift().liner_marks(data[0],.0,tint_c,e.id)
		elif e.chapter=="085":g.stage.night_shift().pier_marks(.0,tint_c,e.id)
		else:g.stage.night_shift().family_marks(data[0],.0,tint_c,e.id)
		g.draw_set_transform(base,turn)
	
func draw_layer(bg,r,spots,seen):
	var light=Color.WHITE
	if bg in ["tower","deep","morgue","archive","blackout","well","root","morilight","notaryice","silverbook","greyarchive","wellcare","bedwell","slope","harbormedic","protective","propbench"]: light=Color("b3c3e7")
	if bg in ["cafe","office","kitchen","hall","mandateseats","mandatewing","oathsilk","returnward","northticket","councilrepair","shaftglass"]: light=Color("ffdfb7")
	for e in spots:
		var m=e.get("mount","")
		if m=="" or m=="n" or not e.has("carrier"): continue
		var p=r.position+r.size*Vector2(e.at[0],e.at[1])
		if p.x< -105 or p.x>W+105: continue
		var z=r.size.y*(.095 if m=="v" else .104 if m=="f" else .078)
		if e.carrier in [10,11,13,14,20,22]: z*=.78
		if e.carrier==17: z*=1.12
		var bend=.62 if m=="f" else 1.
		var shift=Vector2(0.,-z*bend*(.25 if m!="m" else .04))
		var color=light*Color("c2cfdb") if e.id in seen else light
		if m!="m":
			g.draw_set_transform(p+Vector2(2,z*.116),-.05,Vector2(1.,.139))
			disc(0,0,z*.446,fade(DEEP,.40))
			g.draw_set_transform(Vector2.ZERO)
		else:
			stamp(e,p+shift+Vector2(3,3),z,bend,Color(.016,.034,.075,.65))
		stamp(e,p+shift,z,bend,color)
		if m=="m":
			var h=p.y-z*.329
			disc(p.x,h,4.5,Color("102235"))
			disc(p.x,h,3.35,Color("d06746"))
			disc(p.x-.86,h-.87,1.33,PAPER)

func note_icon(e,at,side):
	if not e.has("carrier") and not (e.get("chapter","")=="001" and (e.get("id","") in MAIN or e.get("id","") in PHOTOS)): return
	stamp(e,at,side)
