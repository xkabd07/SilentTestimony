extends "res://world/reader_parts.gd"
# The transcript is one continuous paragraph. A hit is a real span on that
# line, never a paraphrase or a list of fabricated alternatives.
const PARCH=Color("f5edda")
const DARK_TINT=Color("242348")
const THIN=Color("acd8d1")
var key_cache={}

func partition(note,v):
	if key_cache.has(v.digest):return key_cache[v.digest]
	var src=0
	var runs=[]
	for i in v.anchors.size():
		var word=v.anchors[i]
		var left=note.find(word,src)
		assert(left>=src,"citation mismatch for "+v.digest)
		if left>src:
			for c in note.substr(src,left-src):runs.append([c,-1])
		runs.append([word,i])
		src=left+word.length()
	for c in note.substr(src):runs.append([c,-1])
	var grid=[]
	var y=0
	var x=.0
	var base=24
	for run in runs:
		var width=measure(run[0],base,"ui")
		var trail=16. if run[1]>=0 else .0
		if x+width+trail>686. and not run[0] in ["，","。","、","；","’","」","】"]:
			x=.0
			y+=1
		grid.append([Vector2(211.+x,y*61.),width,run[0],run[1]])
		x+=width
	assert(y<=4,"overlong observation "+v.digest)
	key_cache[v.digest]=[grid,427.-minf(y*26.,87.)]
	return key_cache[v.digest]

func read(d,e,v,b):
	var r=b.rdg
	var digital=d.prism.active(b)
	var finish=d.ready()
	var head="勘验摘录"
	var a=v.way
	if a in ["echo","record","strip"]:head="听记摘录" if a=="echo" else "记录摘抄"
	if a in ["frame","polar","shadow"]:head="观察记录"
	var col=MARINE if a in ["polar","shadow","flip","fold","foil","stamp"] else DARK_TINT
	var band=Color("266662") if col==MARINE else Color("574378")
	var optical=a in ["frame","shadow","polar","foil"]
	var teeth=a in ["strip","echo","record"]
	var media="scopeplate" if optical else "tapepage" if teeth else "ledgerpad"
	if digital:
		rect(113.,187.,853.,482.,Color("0d2035f6"))
		corner(112.,186.,855.,484.,MINT,21.,2.)
		band=TINT25
		head="限阅副本"
	elif optical:
		# The blue glass is clear. Paper behind it must cover the aperture.
		edge(134.,210.,823.,449.,48.,Color("d6e7e9"))
		draw_tex(media,114.,179.,864.,507.)
		band=Color("155773")
	elif teeth:
		draw_tex(media,115.,173.,858.,529.)
		band=Color("5d3262")
	else:
		draw_tex(media,116.,189.,855.,483.)
	fit(head,210.,268.,123.,22,band,"bold")
	ln(342.,245.,342.,271.,band,1.6)
	fit(e.name,364.,268.,406.,25,PAPER if digital else NIB,"heading")
	if digital:right("只读",768.,267.,111.,18,MINT,"bold")
	else:piece(e,Vector2(838.,262.),68.,-.08)
	ln(207.,297.,874.,297.,band,1.7)
	var layout=partition(e.note,v)
	var floor_y=layout[1]
	for row in layout[0]:
		var px=row[0].x
		var py=row[0].y+floor_y
		var end=px+row[1]
		var i=row[3]
		var ink=PAPER if digital else NIB
		if i>=0:
			var selected=r.quoted.find(i)
			var active=false
			if not finish and selected<0:
				active=hit("rc:q"+str(i),px,py-34.,row[1],49.)
			ink=band if selected<0 else SUN if digital else CARDINAL
			if selected>=0:
				var anchor=Vector2(px+10.,py-35.)
				var line_y=anchor.y
				ln(anchor.x,line_y,end-9.,line_y,fade(ink,.56),1.35)
				if digital:disc(anchor.x,anchor.y,10.,SUN)
				else:nail(anchor,10.,band)
				center(str(selected+1),px-1.,line_y+5.,22.,14,INDIGO if digital else BONE,"bold")
				ln(px,py+9.,end-2.,py+9.,ink,2.5)
			else:
				if active or d.grabbed=="clip" and over("rc:q"+str(i)):
					rect(px-1.,py-28.,row[1]+1.,39.,fade(SUN,.74))
					ink=INDIGO
				g.draw_dashed_line(Vector2(px+1.,py+9.),Vector2(end-2.,py+9.),band,1.65,4.)
		txt(row[2],px,py,24,ink,"ui")
	ln(205.,589.,859.,589.,fade(CELL,.52),1.25)
	fit("摘自    "+e.source,241.,618.,497.,21,PALE if digital else INK2,"ui")
	right("%d / %d"%[r.quoted.size(),v.need.size()],740.,618.,110.,21,band,"mono")
	if digital:
		if not finish:
			var lit=hit("rc:clip",338.,675.,172.,66.)
			var pt=d.tip if d.grabbed=="clip" else Vector2(423.,708.)
			circle(pt.x,pt.y,21.,SUN if lit else TINT25,2.)
			dia(pt.x,pt.y,7.,LIT,true)
			center("拖动光标",200,716,168,20,TINT25)
			txt("或点选虚线上的原词",496,716,21,PAPER)
		else:center("已标出原句　/　原件仍由保管人封存",138,716,800,21,MINT,"bold")
	elif not finish:
		var cradle=Vector2(424.,707.)
		dia(209.,701.,5.,BEIGE,true)
		fit("从这里取夹",228.,708.,144.,18,CHALK,"bold")
		if hit("rc:clip",338.,661.,172.,85.) or d.grabbed=="clip":
			seam(cradle,Vector2(568.,693.))
		if d.grabbed!="clip":kit(1,cradle,155.,-.12)
		else:
			var grip=d.tip
			kit(1,grip+Vector2(-67.,21.),145.,-.28)
			circle(grip.x,grip.y,10.,GOLD,2.)
		fit("或点虚线留取原词",535.,709.,331.,19,THIN,"ui")
	else:
		stamp_oval(Vector2(876.,584.),"引",CARDINAL)
		center("副本摘录已扣合     /     原件另存",155.,714.,760.,20,LIT,"bold")

const TINT25=Color("97e7f7")

func guides(d,e,v,b,taking):
	var r=b.rdg
	var digital=d.prism.active(b)
	var mark=["智核阅件",d.prism.SOURCES[r.key][8]] if digital else d.HOW[v.way]
	var done=d.ready()
	gradient(971.,78.,226.,708.,fade(BACK,.0),fade(BACK,.951),true)
	rect(1197.,78.,403.,708.,fade(BACK,.95))
	gradient(993.,52.,607.,26.,fade(BACK,.0),fade(BACK,.9))
	gradient(1087.,786.,513.,58.,fade(BACK,.87),fade(BACK,.0))
	var px=1125.
	var len_=403.
	var tint_=SKYBLUE if v.way in ["echo","frame","record","strip","split"] else SUN
	fit(e.source,px,172.,317.,22,tint_,"bold")
	var count=2+v.need.size()
	right("%d/%d"%[mini(b.step+1,count),count],1447.,172.,82.,18,OPAL,"mono")
	for i in count:
		var x=px+i*len_/count
		ln(x,198.,x+len_/count-7.,198.,tint_ if i<b.step else BONE if i==b.step else LINE,2.75)
	var subtitle="核对摘录" if done else ("留取第一处" if r.quoted.is_empty() and v.need.size()>1 else ("留取下一处" if not r.quoted.is_empty() else "夹住原词"))
	if digital:subtitle=subtitle.replace("夹住","标出")
	if not taking:subtitle=mark[0] if b.step>=2 else d.MOVE[d.current()][1]
	fit(subtitle,px,253.,len_,30,PAPER,"heading")
	var body=v.ask if b.step>=2 else d.MOVE[d.current()][2]
	if digital:body=body.replace("夹","标")
	para(body,px,305.,len_,21,33,OPAL,"ui",4)
	ln(px,432.,1528.,432.,fade(tint_,.46),1.5)
	if r.info:
		para(mark[1],px,478.,len_,19,30,CHALK,"ui",5)
	elif done:
		para(v.why,px,478.,len_,20,31,MINT,"ui",5)
	elif r.view:
		para("可重新核对取件位置。已夹的词句仍留在副本上。",px,479.,len_,20,32,CHALK,"ui",4)
	elif taking:
		if r.quoted.size()>0:
			txt("先取",px,479.,19,tint_,"bold")
			fit("「"+v.anchors[r.quoted[0]]+"」",px,519.,len_,22,LIT,"bold")
			para("再按问题的次序找一处。",px,561.,len_,19,30,OPAL)
		elif r.miss.size()>0:para(v.why,px,478.,len_,20,32,CHALK,"ui",5)
		else:para("直接点虚线选词。记号只留在阅件副本上。" if digital else "把夹子拖到文中短线，也可直接选词。只在阅读副本上留记号。",px,478.,len_,20,32,CHALK,"ui",5)
	else:
		fit("核查    /    "+mark[0],px,479.,len_,19,tint_,"bold")
		para(v.ask,px,523.,len_,19,30,OPAL,"ui",4)
	if b.step>=2:
		if hit("rc:item",px,627.,174.,50.):ln(px,674.,1280.,674.,MINT,2.)
		txt("回到摘录" if r.view else ("重看取景" if r.has("trace") else "回看原件"),px+5.,659.,20,LIT,"bold")
		if taking and not r.quoted.is_empty():
			if hit("rc:backclip",1332.,627.,182.,50.):ln(1336.,674.,1496.,674.,MINT,2.)
			txt("撤销标记" if digital else "取下末夹",1351.,659.,20,tint_,"bold")
	dia(px+10.,718.,6.,MINT,r.info)
	if hit("rc:info",px,687.,len_,57.):ln(px,746.,1523.,746.,MINT,2.)
	fit("合上注释" if r.info else mark[0]+"怎样用",px+31.,725.,365.,20,MINT,"bold")
	if digital and b.note=="":
		fit("原句已对照完毕，确认后收入线索簿。" if done else "回看原件可检查出处，撤销标记可重新选择。",250.,844.,908.,19,PALE,"ui")
	elif b.note=="":
		fit("请核对需要证明的范围，取件只留副本。" if done else ("夹错可以重选。划线属于观察记录，原件保持封存。" if taking else "拖动活动件，或点按走到止口。方向键选中，确认键操作。"),250.,844.,908.,19,PALE,"ui")


