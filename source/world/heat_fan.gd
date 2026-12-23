extends "res://ui/ink.gd"
# Colour-changing finish on the heat spreader and the insulated outer tile.
# The decay below is relative artwork, never saved or treated as a clock.
const PLATE="dovetail22"
const COAT=Vector2(596.,340.)
const HATS=[Vector2(688.,617.),Vector2(953.,617.)]
const UNDER=Vector2(820.,713.)
const POS=[COAT,Vector2(953.,617.),UNDER]
const CELL=Color("ffd198")
const STEEL=Color("edfbff")
var trails=[]
var seam=.0
var cool=.0
var hush=.0
var capture=Vector2.ZERO
var stripe=0

static func fresh():return {"tips":[-1,-1,-1]}

static func here(n:int) -> Vector2:
	return Vector2(n%1600,n/1600)
static func cell(p):
	var v=p-HATS[0]
	var r=p-HATS[1]
	if p.y>=682 and p.y<=756 and p.x>=391 and p.x<=1244 and (p.x<543 or absf(p.x-819)<82. or p.x>1085 or p.y>740):return 2
	if p.y>=188 and p.y<=470 and absf(p.x-817)<695.-.686*(p.y-186.):return 0
	if (absf(v.x)+absf(v.y)<181 and maxf(absf(v.x),absf(v.y))<=126) or (absf(r.x)+absf(r.y)<181 and maxf(absf(r.x),absf(r.y))<=126):return 1
	return -1

static func check(a,items):
	if a.size()!=2 or not a.get("tips") is Array or a.tips.size()!=3:return false
	for i in 3:
		var id=a.tips[i]
		if not id is int or id< -1 or id>=1440000 or (i in items)!=(id>=0):return false
		if id>=0 and cell(here(id))!=i:return false
	return true

func aim(id):return POS[int(id.get_slice(":",1))]

func rebuild(b):
	trails.clear()
	seam=0.
	hush=0.
	cool=0.
	stripe=0
	if 2 in b.tapped:capture=here(b.air.tips[2])

func touch(_id,p,b):
	cool=.0
	hush=.0
	if cell(p)==2:
		capture=p
		seam=1.
	if b.tapped.is_empty():b.note=""

func contact(host,b,raw,full=false):
	var p=raw.round()
	var k=cell(p)
	if k<0:return
	var first=k not in b.tapped
	if first or full or cool<=0.:
		if k!=2:
			trails.append([p,.0,k,.89 if full else .58,full or first])
			if trails.size()>36:trails.pop_front()
		if first or full:
			g.sound.fx(["fin22","cap22","sill22"][k],.83 if first else .59)
		elif hush<=0. and k in [0,1]:
			hush=.44
			g.sound.fx("cloth22",.33,1.1 if k==1 else .93)
		cool=.049
	if k==2:
		capture=p
		seam=1.
		stripe=1
	if first:
		b.air.tips[k]=int(p.x+1600*p.y)
		host.mark(k,b)
	if full:host.finger=p

func move_tip(host,b,a,p):
	var steps=mini(137,ceili(a.distance_to(p)/12.))
	for j in range(steps):contact(host,b,a.lerp(p,(j+1.)/steps))

func drop(_host,b,_id):
	if b.tapped.is_empty():b.note="试试聚拢到下端的白瓷，或它下面的两枚金属帽。"

func tap(host,b,id,p):
	if id in host.TAPS and cell(p.round())<0:p=aim(id)
	if cell(p.round())<0:
		b.note="墙板是干的。摸摸白瓷和金属帽，再看两帽之间的暗缝。"
		return
	contact(host,b,p,true)

func update(dt,b):
	cool=maxf(.0,cool-dt)
	hush=maxf(.0,hush-dt)
	seam=maxf(.0,seam-dt*.45)
	for i in range(trails.size()-1,-1,-1):
		var t=trails[i]
		var rate=.41 if t[2]==0 else 1.24
		t[1]+=dt*rate
		if t[1]>1.:trails.remove_at(i)
	if not g.cfg.motion and 2 in b.tapped:seam=1.

func warmth(t,last=[]):
	var p=t[0]
	var a=(1.-t[1])*.95
	var r=t[3]*(1.+.17*t[1])
	if t.size()>4 and not t[4]:
		if last.size()>0 and last[0].distance_to(p)<64. and last[2]==t[2]:
			for j in 3:
				g.draw_line(last[0],p,fade(Color("ffb367"),a*(.14-.024*j)),(25.-j*6.)*r*1.6,true)
		else:disc(p.x,p.y,12.,fade(CELL,a*.27))
		return
	g.draw_set_transform(p,clampf((p.x-825)*.00067,-.39,.23),Vector2(r,r*1.24))
	for k in 5:
		disc(0,0,31.-k*4.,fade(Color("ffac64"),a*.239))
	# Broken arcs are heat-responsive ink. Never retain a print in the notebook.
	for i in range(7):
		var off=i*.46
		g.draw_arc(Vector2(0,off+1.),4.+i*2.9,-2.60-.15*i,1.29-.053*i,24,fade(Color("a3462a"),.55*a),1.45,true)
		g.draw_arc(Vector2(-off,2.),5.+i*2.9,1.63,2.69,15,fade(CELL,.85*a),1.8,true)
	g.draw_set_transform(Vector2.ZERO)

func dry_detail(lit):
	# The eye follows the notch. Light from the floor grazes *dry* dust,
	# not a line of water. No texture is wiped from the evidence here.
	for z in 2:
		var a=Vector2([373.,1070.][z],710.)
		var b=Vector2([577.,1260.][z],710.)
		ln(a.x,a.y,b.x,b.y,fade(Color("101738"),.45),1.9)
		for k in range(65):
			var t=fposmod(.6273*k,1.)
			var p=a.lerp(b,t)
			p.y+=1.+3.8*cos(145.*k)
			disc(p.x,p.y,1.+.7*sin(k*5.9),fade(DEEP,.55))
	if lit<.015:return
	var v=clampf(capture.x,419.,1230.)
	var high=Color("ffe6bb")
	for j in 8:
		var width1=18.+j*8.
		gradient(v-width1,706.-j*.9,width1*2.,11.+j,fade(high,.0),fade(high,.059*lit))
	for x in [778.,862.]:
		ln(x-16.,710.,x+16.,710.,fade(high,.84*lit),1.45)
		ln(x,715.,x,725.,fade(high,.62*lit),1.3)

func trace_mark(k,p,inset,a,show_name):
	var c=fade(PAPER,a)
	var right_edge=inset.x>0.
	var q=p+inset
	var outer=q+Vector2(109. if right_edge else -109.,0.)
	ln(p.x,p.y,q.x,q.y,c,1.25)
	ln(q.x,q.y,outer.x,outer.y,c,1.25)
	dia(p.x,p.y,4.,c)
	if show_name:
		var x0=q.x+5. if right_edge else outer.x+3.
		txt(["白瓷","金属","底缝"][k],x0+1.,q.y-9.,20,fade(DEEP,a),"bold")
		txt(["白瓷","金属","底缝"][k],x0,q.y-10.,20,c,"bold")

func caption(b):
	var q=b.tapped
	if q.size()==3:return "轮供已停    /    瓷面比金属留色久，底缝还是干的"
	if 0 in q and 1 in q:return "同一双手，留下的颜色却不同时退"
	if q.is_empty():return "卧室    /    两点起停暖"
	if q.back()==0:return "白瓷    /    指印一时还在"
	if q.back()==1:return "金属    /    指印很快就淡了"
	return "底缝    /    两枚新帽之间有一截没积灰"

func instruction(b):
	if b.tapped.size()==3:return "靠余温，推不准供暖停下的时刻。还可以再摸一次。"
	if 0 in b.tapped and 1 in b.tapped:return "往下看。两枚新帽之间，有水沿墙根渗过来吗？"
	if 0 in b.tapped:return "摸一摸下边的金属帽，看看感温釉退色的快慢。"
	if 1 in b.tapped:return "指腹贴上白瓷，看看感温釉留色多久。"
	return "用指腹从白瓷滑到金属帽，再看看底缝。各处都能点按。"

func display(host,b):
	draw_tex(PLATE,0,0,W,H)
	hit("ma:field",0,154,1600,608)
	hit("ma:0",391,231,409,207)
	hit("ma:1",861,532,184,170)
	hit("ma:2",765,688,108,58)
	dry_detail(seam)
	if g.cfg.motion:
		var last=[]
		for t in trails:
			warmth(t,last)
			last=t
	else:
		for k in [0,1]:
			if k in b.tapped:warmth([here(b.air.tips[k]),.78 if k==1 else .15,k,.84])
	var target=cell(g.mouse) if not g.keyboard else host.TAPS.find(g.focus_id)
	for k in [0,1,2]:
		var key=host.TAPS[k]
		var bright=target==k
		if bright and g.keyboard:
			circle(POS[k].x,POS[k].y,32.,DEEP,4.)
			circle(POS[k].x,POS[k].y,32.,LIT,2.)
		if bright or (k==2 and b.tapped.size()==2 and k not in b.tapped):
			var delta=[Vector2(-171.,67.),Vector2(207.,-68.),Vector2(-158.,-8.)][k]
			var q=POS[k]
			if k==1 and bright and not g.keyboard and g.mouse.x<820:
				q=HATS[0]
				delta.x*=-1.
			if k==0 and not g.keyboard:
				q=g.mouse
				delta.x=-delta.x if q.x<414. else delta.x
			trace_mark(k,q,delta,.94 if bright else .66,true)
