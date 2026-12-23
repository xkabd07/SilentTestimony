extends "res://world/optic_objects.gd"
# Close-ups, hand work and archive prints share one registration table.
var dry

func sheet(b):
	var v=b.scope
	var good=b.step==2
	var moved=motion_drag and pick==0
	var from=Vector2(1339.,390.)
	var place_=Print.LEFT_PAGE
	var selected=v.picked!=-1 or moved
	var into=not good and hit("lc:empty",MEMO.position.x-50.,MEMO.position.y,MEMO.size.x+72.,MEMO.size.y)
	var here=false
	if not good:
		here=hit("lc:old" if selected else "lc:lift:0",SOURCE.position.x,SOURCE.position.y-15.,SOURCE.size.x,SOURCE.size.y+26.)
		if selected and not moved:
			hit("lc:lift:0",1290.,262.,94.,79.)
	if not good:
		var u=1. if into else (.7+.23*sin(clock()*2.))
		place(place_,.143)
		corner(-89,-68,178,134,fade(VERDIGRIS,u),14.,2.6)
		center("夹在这里",-93.,10.,186.,22,VERDIGRIS,"heading")
		restore()
	if selected or good:
		for p in DOTS:circle(p.x,p.y,10.,RUBY,2.)
	var f=1.-smoothstep(.08,.56,effect) if good and g.cfg.motion else 1.
	var dst=release_at.lerp(place_,f) if good else cursor.clamp(Vector2(152,176),Vector2(1456,673)) if moved else from-Vector2(0.,29. if selected else 0.)
	sheets.leaf(dst,lerpf(.054,.155,f) if good else -.052 if moved else .057,lerpf(.93,.718,f) if good else .93,here or selected,good,good and f>.93)
	if not good and not moved:
		txt("取下描片" if not selected else "放回原页",1268.,262.,19,STRIP,"bold")
		if selected:
			var pt=Vector2(1220.,214.)
			arrow(pt.x,pt.y,VERDIGRIS,1.,true)

func apartment(b):
	if not dry:dry=preload("res://world/dry_case.gd").new(g)
	sheets.prior(false)
	if not b.scope.open or shutter<.999:
		var active=not b.scope.open and hit("lc:flap",227.,153.,375.,173.)
		dry.canopy(shutter,active)
		if not b.scope.open:
			var p=dry.rail(.5,minf(.94,shutter+.066))
			if p.y<590.:
				var high=48.+(4.*sin(3.*clock()))
				path([p+Vector2(-11.,high),p+Vector2(0.,high+8.),p+Vector2(11.,high)],LIT,2.)
			return
	if b.step==0:
		if 1 not in b.tapped:put_pins(b,DOTS)
		if 0 in b.tapped or effect>0. and b.selected==0:
			var a=Vector2(170.,514.)
			var d=Vector2(533.,552.)
			if g.cfg.motion:
				var u=1.-clampf(effect/.73,.0,1.)
				a.y+=u*104.
				d.y+=u*93.
			path([a,d],fade(SNOW,.78),2.2)
		if 1 in b.tapped:
			for p in DOTS:circle(p.x,p.y,12.,RUBY,2.)
	else:sheet(b)

func scene_markers(b):
	var v=b.scope
	hit("lc:plate",34.,127.,1532.,602.)
	if v.kind=="palm":hit("lc:nail",Palm.NAIL.x-89.,Palm.NAIL.y-48.,178.,96.)
	for i in 2:
		if v.kind=="homebook" and i==1 and i not in b.tapped:continue
		var p=target(i)
		var r=radii(i)
		var taken=i in b.tapped
		var hot=hit("lc:sample:"+str(i),p.x-r.x,p.y-r.y,r.x*2.,r.y*2.)
		if taken:
			var dir=Vector2(-1.,-1.) if i==1 else Vector2(1.,-1.)
			if v.kind=="homebook":dir=Vector2(1.,1.)
			var q=p+dir*r*.79
			tracer(p+dir*13.,q,MINT)
			optic_mark(q,11.,MINT,true)
		elif g.hint_depth>0 or g.cfg.help and dwell>8.:
			var alpha=.72+.23*cos(clock()*3.)
			for j in 2:
				var a=.65+j*PI
				g.draw_arc(p,maxf(35.,r.y*.85),a,a+1.63,21,fade(BACK,alpha),4.,true)
				g.draw_arc(p,maxf(35.,r.y*.85),a,a+1.63,21,fade(SUN,alpha),1.8,true)
		elif hot and g.keyboard:circle(p.x,p.y,maxf(28.,r.y*.88),LIT,2.)
	if not g.keyboard and not lens and b.selected==-1 and dwell>6.:
		var m=Vector2(81.,675.)
		optic_mark(m,11.,LIT)
		txt("按住物面移动，松手留影",107.,682.,17,PAPER,"bold")

func overlay(b):
	var v=b.scope
	var k=v.kind
	gradient(0.,675.,W,227.,fade(DEEP,.0),fade(DEEP,1.))
	gradient(0.,783.,W,119.,fade(DEEP,.11),DEEP)
	gradient(0.,0.,W,182.,fade(DEEP,.91),fade(DEEP,.0))
	if b.step==1:
		gradient(0.,91.,W,133.,fade(DEEP,.68),fade(DEEP,.0))
		fit(QUESTION[k],76.,147.,804.,26,PAPER,"heading")
	elif b.step==0 and v.open:
		txt("观察   /   %d  ·  2"%b.tapped.size(),76.,141.,19,LIT,"bold")
		if k=="seal":txt("双菱中心距    20 mm",263.,141.,18,PAPER,"bold")
		tag("zoom","移镜   × "+("3.8" if b.q else "2.25"),1340.,103.,184.,49.,b.q==1,19)
	if b.step==0:
		if b.selected!=-1:
			var pt=entry.targets[b.selected]
			var text_width=minf(1330.,measure(pt[5],20,"bold")+measure(pt[4],23,"heading")+112.)
			edge(64.,718.,text_width,60.,10.,fade(BACK,.9))
			txt(pt[4],89.,757.,23,LIT,"heading")
			var sx=114.+measure(pt[4],23,"heading")
			ln(sx,733.,sx,762.,LINE,1.6)
			fit(pt[5],sx+22.,755.,text_width-sx+18.,20,PAPER,"bold")
		elif not v.open:
			var line={"palm":"一层护膜把顶灯映进了近照。两张附片各记一只手，放大倍数不同。","homebook":"滑片护住陶足，抽屉里的潮气会从旁槽排走。","seal":"门上另嵌一片陶标，两菱心相距 20 毫米。纸会起皱，标尺要另放。","boots":"右靴的承力层可以单独更换。先找磨薄的地方，再看凹槽里留下了什么。"}[k]
			edge(64.,720.,minf(1250.,measure(line,20,"bold")+54.),56.,9.,fade(BACK,.86))
			txt(line,91.,756.,20,PAPER,"bold")
	elif b.step==2:
		var left=83.
		var info={"palm":"分开记录     /     右甲缝的粉末 · 左虎口的旧茧","homebook":"平校片     /     上月两处足印","seal":"同框     /     骑缝印 · 下沿灰絮 · 双菱陶标","boots":"分别留存     /     外缘原照 · 钉槽送检范围"}[k]
		edge(left-14.,717.,measure(info,21,"bold")+75.,58.,11.,fade(BACK,.93))
		optic_mark(Vector2(left+15.,747.),12.,LIT,true)
		txt(info,left+41.,754.,21,LIT,"bold")
	if b.note=="":
		fit(tutorial(b),248,844,996,20,LIT if b.step==2 else PAPER,"bold")

func draw():
	var b=g.s.bag
	if not b.has("scope") or entry!=live():start()
	var v=b.scope
	photo(entry.art,Rect2(.0,.0,W,H))
	if b.step==0 and v.open:scene_markers(b)
	if not v.open:hit("lc:plate",32.,110.,1536.,601.)
	match v.kind:
		"homebook":apartment(b)
		"palm":
			if b.step==0:palm.flare(self,b)
			else:palm.print_edge(self,b)
		"seal":
			twin_witness(b)
			if b.step==1:finder(b)
			if b.step==2:
				corner(FRAME.position.x,FRAME.position.y,FRAME.size.x,FRAME.size.y,LIT,21.,2.1)
				if glint>.22 and g.cfg.motion:rect(0,0,W,H,fade(PAPER,(glint-.22)*1.19))
		"boots":
			if b.step==0:shoe_light(b)
			else:pack(b)
	if b.step==0:magnifier(b)
	overlay(b)


