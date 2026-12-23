extends "res://ui/ink.gd"
const LOGIC=preload("res://world/street_rules.gd")
const INLAY=Color("ffdaa2")
const C=Color("48262b")
const R=Color("a0322d")
const T=Color("176074")
const F=Color("fff3cf")
const SHADE=Color("713f32")
const WEAVE=[T,R,Color("764086"),Color("b27729")]
const STUDY=[
	[],
	[["翻转鱼样","抬向亮处"],["贴近纸幕","拉开燕影"],["松开页扣","翻开木页"]],
	[["垫在左鞋下","换到右鞋"],["按住伞边","抬起一角"],["盖住铜铃","松开指尖"]],
	[["拎起软木","沿内弧摸"],["放平木背","摸过断纹"],["拨动圆珠","让珠落停"]],
	[["推开拨片","沿轨送珠"],["送到近听点","推到远听点"],["轻放石珠","试过软托"]],
	[["松铺白霰","压出深浅"],["移近窗框","横齐低窗"],["托起浅霰","看掌边间隙"]],
	[["分开双圈","翻过旧样"],["捏住两叶","合拢横边"],["朝内收束","放开带尾"]],
	[["摸背面提口","沿尾分叉"],["提起皮耳","看底纹深浅"],["握住圆榫","推过斜棂"]],
	[["轻转木柄","沿双槽停住"],["摸到低节","试另一处"],["轻轻按住","松开末梢"]]
]
const FOOTSTEP=["shoe","canopy","bell"]
var rules=LOGIC.new()
var timer=.0
var hoverkey=-1
var peak=-1
var moving=false
var start=Vector2.ZERO
var cursor=Vector2.ZERO
var echo=.0
var playback=-1.
var index=-1
var failed=false
var affected=-1
var detail_tick=.0
var arm=-1
var roll_note=-1
var previous=[]
var scoop=-1
var rocker=-1
var plunger=-1
var down_y=.0
var ring_id=-1
var ring_angle=.0
var ring_span=.0

func fresh(v): return rules.fresh(v)
func solved(b): return rules.solved(b)
func valid(b): return rules.valid(b)

func reset():
	winding=false
	winding_motion=0.
	demonstration=-1
	manually_played=false
	note_afterglow=.0
	last_pitch=-1
	index=-1
	lever=false
	descent=.0
	shuttle=-1
	scoop=-1
	rocker=-1
	plunger=-1
	ring_id=-1
	ring_span=0.
	moving=false
	hoverkey=-1
	peak=-1
	playback=-1.
	arm=-1
	affected=-1
	roll_note=-1
	echo=.0
	failed=false
	detail_tick=.0
	previous=[]

func pos_for_item(i):
	return Vector2(1185.+i*143,352.)

func slot_pos(i):
	if g.street.active() and g.s.walk.board.v==8:return Vector2(338.+i*404.,330.-i*5.)
	if g.street.active() and g.s.walk.board.v==7:return Vector2(314.+i*415.,265.)
	if g.street.active() and g.s.walk.board.v==6:return Vector2(325.+i*477.,291.)
	if g.street.active() and g.s.walk.board.v==2: return Vector2(365.+i*407.,361.)
	return Vector2(346.+i*439.,328.)

func inspect_pos(i):
	return Vector2(342.+i*422.,565.)

func study_name(p):
	return STUDY[p.board.v][p.current]

func test(i):
	var p=g.s.walk
	if i not in [0,1] or p.step!="inspect": return
	var v=p.board.v
	var idx=int(p.current)
	var sfx=[
		[],["foil","slat","pencil"],["shoe","canopy","bell"],["clack","tile","bead"],
		["bead","copper","shoe"],["powder","clack","powder"],["canopy","canopy","canopy"],
		["slat","copper","clack"],["slat","tap","reed"]
	]
	g.sound.fx(sfx[v][idx],.86,(.84 if i==0 else 1.22) if v!=2 else [.72,1.17][i])
	if i==1 and p.practice==0:
		g.notify("先"+study_name(p)[0]+"，再"+study_name(p)[1]+"。")
		return
	p.practice=i+1
	p.tried+=1
	p.tested=p.practice>=2
	arm=i
	detail_tick=0.
	g.checkpoint()

func choose_piece(i):
	if i not in range(3): return
	var b=g.s.walk.board
	b.pick=i if b.pick!=i else -1
	g.sound.fx("foil",.43,.71+.19*i)

func place(i,x):
	var b=g.s.walk.board
	if not rules.place(b,i,x): return
	reset()
	g.sound.fx("latch",.61,1.03 if i==0 else .88)
	g.checkpoint()
	if b.v==8 and rules.filled(b): listen(b)

func click(id,_pos):
	var p=g.s.walk
	var b=p.board
	var i=int(id.get_slice(":",1))
	if p.step=="inspect":
		if id=="work_check": g.street.inspected()
		elif id.begins_with("study:"): test(i)
		elif id=="study_item": test(0 if p.practice!=1 else 1)
		return
	if p.step!="bench": return
	match id.get_slice(":",0):
		"piece": choose_piece(i)
		"socket":
			if b.pick>=0: place(i,b.pick)
			elif b.slots[i]>=0:
				b.pick=b.slots[i]
				g.sound.fx("foil",.44)
			else: g.notify("先点右边的一样，或把它直接拖进空位。")
		"work_clear":
			var next=rules.fresh(b.v)
			next.intro=true
			p.board=next
			reset()
			g.sound.fx("return",.67)
		"work_reset":
			reset()
			rules.start(b)
			g.sound.fx("stamp",.54)
		"work_undo":
			if rules.undo(b):
				reset()
				g.sound.fx("latch",.55,.7)
		"crank":
			if b.v==8:manual_note(b,1)
		"pitch":
			if b.v==8 and playback<0.:
				manually_played=true
				replay_note(i,b)
		"listen": listen(b)
		"scoop":
			if b.v==5 and rules.filled(b):
				if i==1: g.notify("从中舱向两边拖。每次只能运一勺。")
				else: turn(b,0 if i==0 else 1,1)
		"rocker":
			if b.v==4 and rules.filled(b): turn(b,i,1)
		"plunger":
			if b.v==3 and rules.filled(b): turn(b,i,1)
		"rim":
			if b.v==2 and rules.filled(b): turn(b,i,1)
		"spin": turn(b,i,int(id.get_slice(":",2)))
		"kiln":
			if b.v==7:fire_clay(b)
		"work_commit":
			if b.v==7:fire_clay(b)
			elif rules.solved(b): g.street.pair()
			elif not rules.filled(b): g.notify("两处都要放上物件。")
			else: g.notify(hint(false))
	g.checkpoint()

func turn(b,i,d):
	if playback>=0.:
		if b.v in [4,8]: return
		playback=-1.
	var was=rules.matches(b)
	previous=b.state.duplicate()
	if not rules.turn(b,i,d):
		if b.v in [3,5]: g.notify("已到边缘，试着往回调一格。")
		return
	echo=.25
	affected=i
	failed=false
	if b.v==8:
		manually_played=false
		demonstration=-1
		note(i)
		if rules.matches(b): b.checked=true
		elif b.state[0]==0:
			failed=true
			g.notify("这一拍没接上。从开头重新试，没有时间限制。")
	else: g.sound.fx(["","foil","wheel","powder","bead","powder","canopy","tile"][b.v],.71,.84+(i%4)*.145)
	if rules.matches(b) and not was:
		if b.v!=8: g.sound.fx("link",.43)
		g.notify("角度合适。试投一次。" if b.v==4 else "核对完毕。下拉木柄后，两块泥坯就定形了。" if b.v==7 else "两样都准备好了。可以确认，也可以换。")
	g.checkpoint()

func note(k):
	last_pitch=k
	note_afterglow=.57
	if k==3: g.sound.fx("tap",.71,.66)
	else: g.sound.fx("reed",.83,[.84,1.058,1.26][k])

func listen(b):
	if not rules.filled(b) or b.v not in [2,4,8]: return
	manually_played=false
	demonstration=-1
	playback=.0
	index=-1
	roll_note=-1
	failed=false
	if b.v==4: g.sound.fx("bead",.72)

func tick_beat(b,k):
	if b.v==8: note(b.target[k])
	if b.v==2:
		var side=0 if k<8 else 1
		var item=b.slots[side]
		if rules.BEATS[item][posmod(k+b.target[side]-b.state[side],8)]:
			g.sound.fx(FOOTSTEP[item],.72,1.+.067*(k%3))

func update(dt):
	note_afterglow=maxf(.0,note_afterglow-dt)
	echo=maxf(0.,echo-dt)
	detail_tick+=dt
	if playback<0.: return
	var b=g.s.walk.board
	playback+=dt
	if b.v==4:
		var count=0
		while count<3 and b.state[count]==b.target[count]: count+=1
		var section=mini(3,floori(playback/.59))
		if section>roll_note:
			if section>0: g.sound.fx("bead",.71,.85+section*.12)
			roll_note=section
		if playback>=.59*(count+1):
			playback=-1.
			failed=count<3
			b.checked=not failed
			g.sound.fx("clue" if b.checked else "shoe",.65)
			if failed: g.notify("珠子落在第 "+str(count+1)+" 处。将这一槽的白尖对准青圈。")
			g.checkpoint()
		return
	var length=16 if b.v==2 else 8
	var duration=.245 if b.v==2 else .66
	var i=floori(playback/duration)
	if i>=length:
		index=-1
		playback=-1.
		return
	if i!=index:
		index=i
		tick_beat(b,i)

func down(id,pt):
	winding=id=="crank"
	winding_motion=.0
	if winding:bearing=(pt-pivot8()).angle()
	lever=id=="kiln"
	descent=.0
	shuttle=-1
	if id.begins_with("strand:") and g.s.walk.board.v==6:
		shuttle=int(id.get_slice(":",1))
	scoop=-1
	if id.begins_with("scoop:") and g.s.walk.board.v==5:
		scoop=int(id.get_slice(":",1))
	rocker=-1
	if id.begins_with("rocker:") and g.s.walk.board.v==4:
		rocker=int(id.get_slice(":",1))
		down_y=pt.y
	plunger=-1
	if id.begins_with("plunger:") and g.s.walk.board.v==3:
		plunger=int(id.get_slice(":",1))
		down_y=pt.y
	ring_id=-1
	if id.begins_with("rim:") and g.s.walk.board.v==2:
		ring_id=int(id.get_slice(":",1))
		ring_angle=(pt-hub(ring_id)).angle()
		ring_span=.0
	start=pt
	cursor=pt
	moving=false
	hoverkey=-1
	peak=-1
	if id.begins_with("piece:"): hoverkey=int(id.get_slice(":",1))
	if id.begins_with("socket:"):
		peak=int(id.get_slice(":",1))
		hoverkey=g.s.walk.board.slots[peak]

func move(id,pt):
	cursor=pt
	if winding:
		turn_crank(g.s.walk.board,pt)
		return
	if lever:
		descent=clampf((cursor.y-start.y)/94.,.0,1.)
		if pt.distance_to(start)>9.: moving=true
		return
	if shuttle>=0:
		if start.distance_to(cursor)>9.: moving=true
		return
	if scoop>=0:
		if pt.distance_to(start)>10.: moving=true
		return
	if rocker>=0:
		var diff=pt.y-down_y
		if absf(diff)>9.: moving=true
		if absf(diff)>24.:
			var direction=1 if diff>.0 else -1
			down_y+=direction*39.
			turn(g.s.walk.board,rocker,direction)
		return
	if plunger>=0:
		var distance=pt.y-down_y
		if absf(distance)>9: moving=true
		if absf(distance)>30.:
			var direction=1 if distance>.0 else -1
			down_y+=direction*49.
			turn(g.s.walk.board,plunger,direction)
		return
	if ring_id>=0:
		var rel=pt-hub(ring_id)
		if rel.length()<42.: return
		var inc=angle_difference(ring_angle,rel.angle())
		ring_angle=rel.angle()
		if absf(inc)>1.4: return
		ring_span+=inc
		if absf(ring_span)>.12: moving=true
		if absf(ring_span)>PI*.14:
			var step1=1 if ring_span>0. else -1
			ring_span-=step1*PI*.25
			turn(g.s.walk.board,ring_id,step1)
		return
	if (hoverkey>=0 or id=="study_item" or id.begins_with("spin:")) and pt.distance_to(start)>11.: moving=true

func up(id,dest,pt):
	if winding:
		winding=false
		winding_motion=.0
		var rotated=moving
		moving=false
		return rotated
	if lever:
		lever=false
		var enough=pt.y-start.y>68.
		descent=.0
		if not moving:return false
		moving=false
		if enough:fire_clay(g.s.walk.board)
		else:g.notify("再往下拉一点，或直接点压柄。")
		return true
	if shuttle>=0:
		var source=shuttle
		shuttle=-1
		var dest1=roundi((pt.x-262.)/202.)
		var valid=absf(pt.y-560.)<156. and dest1 in range(4) and absi(source-dest1)==1
		if moving and valid:
			turn(g.s.walk.board,mini(source,dest1),1)
		elif moving:g.notify("只能换相邻的两股。要走两格，就分两次换。")
		else:g.notify("捏住绳头，拖到相邻位置。也可以按两股之间的双箭头。")
		moving=false
		return true
	if scoop>=0:
		var from=scoop
		scoop=-1
		if not moving:return false
		moving=false
		var where=-1
		for j in range(3):
			if dest=="scoop:"+str(j) or snowy(j).distance_to(pt)<133.: where=j
		if where!=from and where>=0 and (where==1 or from==1):
			var k=(2 if from!=1 else 0)+(1 if from==2 or where==2 else 0)
			turn(g.s.walk.board,k,1)
		else: g.notify("从中舱舀到左边或右边。多了可以送回中舱。")
		return true
	if rocker>=0:
		rocker=-1
		var touched=moving
		moving=false
		return touched
	if plunger>=0:
		plunger=-1
		var used=moving
		moving=false
		return used
	if ring_id>=0:
		ring_id=-1
		ring_span=.0
		var handled=moving
		moving=false
		return handled
	if not moving: return false
	moving=false
	if id=="study_item" and g.s.walk.step=="inspect":
		for i in range(2):
			if pt.distance_to(inspect_pos(i))<170 or dest=="study:"+str(i):
				test(i)
				return true
		g.notify("将物件移到下方标记，或直接点一次想试的动作。")
		return true
	if id.begins_with("spin:") and g.s.walk.step=="bench":
		var b=g.s.walk.board
		turn(b,int(id.get_slice(":",1)),1 if pt.x-start.x>0 else -1)
		return true
	if hoverkey>=0:
		var k=hoverkey
		hoverkey=-1
		for i in range(2):
			if dest=="socket:"+str(i) or pt.distance_to(slot_pos(i))<=155.:
				place(i,k)
				return true
		g.notify("拖到左、右两个托位之一。")
		return true
	return false

func key(code):
	var p=g.s.walk
	if p.step=="bench" and p.board.v==8 and rules.filled(p.board):
		var key_number=[KEY_D,KEY_F,KEY_J,KEY_K].find(code)
		if key_number>=0:
			if playback<0.:turn(p.board,key_number,1)
			return true
	if code in [KEY_1,KEY_2,KEY_3]:
		var k=code-KEY_1
		if p.step=="invite": g.activate("walk_host:"+str(k));return true
		elif p.step=="inspect" and k<2: test(k);return true
		elif p.step=="resolve" and k<2: g.street.action(k);return true
		elif p.step=="bench": choose_piece(k);return true
	if p.step=="bench" and code in [KEY_Z,KEY_R]:
		g.activate("work_undo" if code==KEY_Z else "work_reset")
		return true
	return false

func hint(deep):
	var p=g.s.walk
	if p.step=="inspect":
		var names=study_name(p)
		return "先"+names[0]+"，然后"+names[1]+"。直接点这两处标记也可以。"
	var b=p.board
	if not rules.filled(b): return "先点右侧一种图样，再点左或右的空托位。重复一次，放入另一种。也可以拖动。"
	if rules.matches(b): return "试投一次，让小珠走完全程。" if not b.checked and b.v==4 else "已经好了。确认会改变街坊各自的去向。"
	if deep:
		var tip=rules.advice(b)
		if tip.is_empty(): return "可以复位后再试。"
		if tip[0]==-1: return "先撤回刚才那一步。"
		var k=rules.MOVES[b.v][tip[0]]
		if b.v==3: return "在「"+k+"」"+("往下压一次，或点右侧的压。" if tip[1]>0 else "往上提一次，或点左侧的提。")
		if b.v==8: return "下一拍是「"+k+"」。摇动手柄，可以一拍一拍重听。"
		if b.v==7: return "在右盘的「"+k+"」按一下。凹点和周围一圈会一起变化。"
		if b.v==6: return "把第 %d、%d 个绳头互换。点两者间的「%s」也可以。"%[tip[0]+1,tip[0]+2,k]
		if b.v==4: return "在「"+k+"」点一次"+("右边的降。" if tip[1]>0 else "左边的升。")
		if b.v in [1,2]: return "可以先在「"+k+"」按一下"+("右侧加号。" if tip[1]>0 else "左侧减号。")
		return "下一步可以先按「"+k+"」。"
	return rules.DO[b.v]


func draw():
	var p=g.s.walk
	var a=g.street.current()
	var b=p.board
	var bench=p.step=="bench"
	var id="desk"+str(a.vol)
	if bench and g.has_tex(id): draw_tex(id,0,0,W,H)
	else:
		photo(g.street.art_id(p.place if not bench else 1),Rect2(0,0,W,H),Color("94909d"),1.09)
		if bench:
			rect(88,166,970,593,C)
			rect(97,173,954,578,F)
			corner(97,173,954,578,R,34,5)
		else:
			rect(0,0,W,H,fade(DEEP,.31))
			gradient(0,490,W,410,fade(DEEP,0.),fade(DEEP,.93))
	gradient(1187,0,413,H,fade(DEEP,.90),fade(DEEP,.985))
	gradient(1008,0,179,H,fade(DEEP,.0),fade(DEEP,.9),true)
	if bench: draw_board(p,a,b)
	else: draw_study(p,a)
	pill("walk_roam","回到街上",91,810,178,53)
	if bench:
		pill("work_undo","撤回    Z",294,810,149,53,false,not b.history.is_empty())
		pill("work_reset","复位    R",456,810,149,53,false,rules.filled(b))
		pill("work_clear","换样",617,810,124,53,false,b.slots!=[-1,-1])
		if rules.filled(b) and b.v in [2,4,8]:
			pill("listen","投珠" if b.v==4 else "重听" if b.v==8 else "试听",772,808,214,56,true,playback<0.)
	if moving and hoverkey>=0:
		g.street.lane.token(hoverkey,cursor.x+6,cursor.y+7,219.,162.,fade(DEEP,.83))
		g.street.lane.token(hoverkey,cursor.x,cursor.y,219.,162.)

func draw_study(p,a):
	var h=a.people[p.current]
	var v=a.vol
	var area=Rect2(142,121,851,509)
	var dt=minf(1.,detail_tick*2.67) if g.cfg.motion else 1.
	var ease=1.-pow(1.-dt,3.)
	var offset=Vector2((p.practice-1.5)*90.,-38 if p.practice==2 else 26) if p.practice>0 else Vector2.ZERO
	var center1=Vector2(563,354)
	var pt=center1+offset*ease
	if moving and g.down=="study_item": pt=cursor
	var art="relic"+str(v)
	var w=508.
	var ht=381.
	var t=g.time if g.cfg.motion else 0.
	var angle=(.1 if p.practice==1 else -.05)*(1.-ease) if g.cfg.motion else .0
	var bright=Color.WHITE if p.practice==2 else Color("bcc7d4") if p.practice==1 else Color("dee7ee")
	if v==1 and p.practice==1 and p.current==0: bright=Color("566376")
	var lane=g.street.lane
	var shadow=Vector2(13,22)
	if v==1 and p.current==1: shadow+=Vector2(98,8) if p.practice==2 else Vector2.ZERO
	disc(center1.x,center1.y,268.,fade(DEEP,.66))
	circle(center1.x,center1.y,252.,fade(PALE,.48),1.32)
	var col=SUN if p.tested else MINT
	for k in range(64):
		var dir=Vector2.RIGHT.rotated(k*TAU/64.)
		var f=center1+dir*252
		var e=center1+dir*(260 if k%4==0 else 255)
		ln(f.x,f.y,e.x,e.y,fade(col,.64),1.)
	if p.practice==2 and p.current==1 and v==1:
		disc(center1.x,center1.y,248.,Color("f5c780"))
	lane.item(art,p.current,pt+shadow,w,ht,Color("422737") if v==1 and p.current==1 and p.tested else fade(DEEP,.77),angle)
	lane.item(art,p.current,pt,w,ht,bright,angle)
	if p.practice==2 and v==1 and p.current==0:
		for j in range(3):
			var x=pt.x-81.+j*54.
			var y=pt.y+31.+cos(j*2.+t)*12.
			var size=9.+sin(t*3.4+j*1.2)*5.
			ln(x,y-size,x,y+size,PAPER,2.)
			ln(x-size,y,x+size,y,PAPER,2.)
			disc(x,y,3,LIT)
	if p.practice==2 and v==1 and p.current==2:
		var f=pt+Vector2(169,-58)
		circle(f.x,f.y,39,T,2.)
		ln(f.x+28,f.y-28,f.x+109,f.y-110,T,2.)
	if p.practice!=0 and v in [2,8]:
		var n=sin(t*7.)*.5+.5
		for k in range(3):
			g.draw_arc(pt+Vector2(182,0),pow(1.6,float(k))*32+n*24,-.59,.59,24,fade(SUN,.85-.21*k),2,true)
	if v in [3,4] and p.practice!=0:
		var x=pt.x+104.*(1 if p.practice==2 else -1)*ease
		if v==4 or p.current==2:
			disc(x,pt.y-28,22,C)
			disc(x,pt.y-30,19,PAPER)
			disc(x-5,pt.y-37,7,Color.WHITE)
	elif v==5 and p.practice==2 and g.cfg.motion:
		for i in range(39):
			var q=fposmod(t*.39+i*.371,1.)
			disc(pt.x+fmod(91.1*i,350.)-175.,pt.y-68.+q*180,2.+i%3,fade(PAPER,.87*(1.-q)))
	hit("study_item",area.position.x,area.position.y,area.size.x,area.size.y)
	var todo=study_name(p)
	for i in range(2):
		var pos=inspect_pos(i)
		var x=pos.x-141
		var y=pos.y+60
		var key1="study:"+str(i)
		var hot=hit(key1,x,y-21,282,125)
		var c=MINT if p.practice>i else (INLAY if i==p.practice else DIM)
		if hot: c=LIT
		rect(x,y,282,74,fade(DEEP,.945))
		corner(x,y,282,74,c,11.,2.)
		txt("0"+str(i+1),x+24,y+45,17,c,"mono")
		fit(todo[i],x+78,y+46,194,23,c,"bold")
		if p.practice>i: ln(x+3,y+71,x+279,y+71,MINT,4)
	txt("试 物    /    %02d"%int(1+p.current),1111,176,19,MINT,"bold")
	fit(h.item,1106,249,415,40,PAPER,"title")
	fit(h.name+"    ·    "+h.role,1110,307,423,19,SUN)
	ln(1113,355,1507,355,LINE)
	para("先"+todo[0]+"，再"+todo[1]+"。按顺序点击动作，或把物件拖到对应位置。",1115,421,385,21,37,PAPER,"ui",5)
	para("已经试过了。带上这件观察回去问问。" if p.tested else "键盘可按 1、2。试完后，再向街坊问问缘由。",1115,630,390,19,32,PALE,"ui",4)
	pill("work_check","看清了     ›",1111,785,407,69,true,p.tested,23)
	if p.tried>0: fit("已试  %02d / 02"%p.practice,1115,558,420,20,LIT,"bold")

func draw_board(p,a,b):
	var complete=rules.filled(b)
	var okay=rules.solved(b)
	var lane=g.street.lane
	fit("手 作    /    "+rules.TITLES[b.v],1113,142,397,19,SUN,"bold")
	fit(a.device,1109,202,406,37,PAPER,"title")
	para(a.limit,1113,245,418,18,26,PALE,"ui",3)
	for i in range(3):
		var xy=pos_for_item(i)
		var id="piece:"+str(i)
		var hot=hit(id,xy.x-66,313,131,137)
		var lit=b.pick==i or hot
		var color=SUN if lit else (MINT if i in b.slots else DIM)
		rect(xy.x-66,312,131,134,fade(INK,.846))
		if lit: rect(xy.x-66,312,131,135,fade(color,.21))
		corner(xy.x-66,312,131,135,color,11)
		lane.token(i,xy.x,xy.y+6,119.,79.,Color.WHITE if lit or i not in b.slots else Color("a5c7c9"))
		center(a.people[i].icon,xy.x-66,434,132,19,color,"bold")
		if i in b.slots:
			disc(xy.x+49,328,14,DEEP)
			center("左" if b.slots[0]==i else "右",xy.x+33,334,32,16,MINT,"bold")
	if complete:
		para(rules.DO[b.v],1112,496,418,19,30,PAPER,"ui",4)
		var absent=a.people[3-b.slots[0]-b.slots[1]]
		fit("暂未选中    /    "+absent.name,1114,647,412,20,SUN,"bold")
		para(absent.wish,1114,688,397,18,25,DIM,"ui",2)
		fit("可以定下了" if okay else ("试投一次" if b.v==4 and rules.matches(b) else "还可以调整"),1115,749,411,18,MINT if okay else PALE,"bold")
	else:
		para("从上方拿两样，分别放进左右托位。可以拖动，也可以点选后再点托位。",1113,502,411,20,32,PAPER,"ui",4)
		if b.pick>=0:
			var h=a.people[b.pick]
			fit(h.name+"     /    "+h.icon,1113,647,419,22,INLAY,"bold")
			para(h.wish,1113,693,398,20,31,PALE)
		else:
			para("同一件只能放一次。定下之前，随时可以换。",1113,652,390,19,29,DIM)
	pill("work_commit","下压木柄，定坯    ›" if b.v==7 else "装上两副簧片     ›" if b.v==8 else "定下这两样       ›",1110,788,416,68,true,okay and playback<0.,23)
	if b.v==8:
		music_box(b)
		return
	if b.v==7:
		impression(b)
		return
	if b.v==6:
		plait(b)
		return
	if b.v==5 and complete:
		snow(b)
		return
	if b.v==4 and complete:
		marble(b)
		return
	if b.v==3 and complete:
		pressure(b)
		return
	if b.v==2 and complete:
		rhythm(b)
		return
	var display=Color.WHITE if okay else Color("e4b491")
	for i in range(2):
		var pos=slot_pos(i)
		var id="socket:"+str(i)
		var hot=hit(id,pos.x-184,pos.y-124,366,242)
		var c=T if hot or b.pick>=0 else C
		var piece=b.slots[i]
		if piece<0 or not complete:
			circle(pos.x,pos.y,105,fade(c,.29),3.)
			circle(pos.x,pos.y,113,c,1.4)
			corner(pos.x-175,pos.y-116,350,233,c,29.,2.1)
		if piece>=0:
			var off=Vector2(4,5) if okay else Vector2(12,9)
			var red=0.
			if b.v==1 and complete:
				var k=2*i
				red=angle_difference(value(b,k)*TAU/8.,b.target[k]*TAU/8.)*.093
				off.x+=red*96.
				off.y+=sin(angle_difference(value(b,1)*TAU/8.,b.target[1]*TAU/8.))*17.
			lane.token(piece,pos.x+off.x,pos.y+off.y,250,177,fade(C,.69),red)
			lane.token(piece,pos.x,pos.y,250,177,display)
			fit(a.people[piece].name+"  ·  "+a.people[piece].icon,pos.x-177,pos.y+125,354,18,C,"bold",0)
		else:
			center("左" if i==0 else "右",pos.x-114,pos.y-6,228,31,c,"heading")
			center("将物件放入",pos.x-114,pos.y+37,228,18,c)
	if not complete:
		ln(191,535,951,535,fade(C,.37),1.4)
		center("为哪些人留下位置？",138,592,865,28,C,"heading")
		center("同一段时间，只够两样",137,654,865,19,C)
		return
	match b.v:
		1: lantern(b)

func value(b,i):
	var current=float(b.state[i])
	if echo<=0 or previous.size()!=b.state.size() or not g.cfg.motion: return current
	var delta=previous[i]-current
	var period=8 if b.v in [1,2] else 0
	if period>0: delta=wrapf(delta,-period*.5,period*.5)
	return current+delta*pow(echo/.25,2.)

func spin(k,d,x,y,w,h,label,accent=C,ready=false):
	var tagid="spin:"+str(k)+":"+str(d)
	var hot=hit(tagid,x,y,w,h)
	var flux=hot or (affected==k and echo>.11)
	rect(x,y,w,h,accent if flux else fade(accent,.145))
	frame(x,y,w,h,accent,1.45)
	var color=F if flux else accent
	fit(label,x+7,y+h*.5+7,w-14,19,color,"bold",0)
	if ready: dia(x+w-11,y+11,5,T)

func knobs(k,x,label,y=679.):
	spin(k,-1,x-117,y,56,45,"−")
	spin(k,1,x+61,y,56,45,"＋")
	center(label,x-60,y+30,120,17,C,"bold")

func lantern(b):
	for k in range(3):
		var x=266.+k*300
		var center1=Vector2(x,568.)
		var good=b.state[k]==b.target[k]
		var color=T if good else R
		var rod=Vector2.RIGHT.rotated(value(b,k)*TAU/8.-PI*.5)
		if k<2:
			ln(x+83,568,x+216,568,fade(C,.42),3)
			dia(x+150,568,4.5,C)
		disc(x,568,86,fade(SHADE,.21))
		disc(x,568,77,F)
		circle(x,568,78,color,3.)
		circle(x,568,51,fade(C,.58),1.6)
		for m in range(8):
			var d=Vector2.RIGHT.rotated(m*TAU/8.-PI*.5)
			var pt=center1+d*65
			var target=b.target[k]==m
			disc(pt.x,pt.y,11 if target else 3,color if target else fade(C,.71))
			if target:
				disc(pt.x,pt.y,7.,F)
				var l=center1+d*91
				dia(l.x,l.y,6.4,color)
		var to=center1+rod*65.
		ln(x,568,to.x,to.y,color,5.7)
		disc(x,568,10,C)
		disc(x,568,6,SUN)
		disc(to.x,to.y,7,color)
		if good: disc(to.x,to.y,4,F)
		hit("spin:"+str(k)+":1",x-81,485,162,167)
		knobs(k,x,rules.MOVES[1][k])


func hub(i): return Vector2(365.+407.*i,441.)

# A sound is punched into a flexible eight-notch ring. Turning a ring moves
# every sounding rest, the pickup reads what passes under it, in display order.
func rhythm(b):
	var brass=Color("ae653b")
	var gold=Color("ffcc63")
	var blue=Color("252650")
	var violet=Color("483a78")
	var sea=Color("80ebdc")
	for i in range(2):
		var p=hub(i)
		var align=b.state[i]==b.target[i]
		var idx=b.slots[i]
		var onbeat=index>=0 and int(index/8.)==i
		var blink=1.-fposmod(playback/.245,1.) if onbeat else 0.
		var offset=value(b,i)
		if i==ring_id: offset=b.state[i]+ring_span/(PI*.25)
		var live=hit("rim:"+str(i),p.x-163,p.y-163,326,326)
		var c=sea if align else gold
		disc(p.x+1,p.y+8,169,fade(C,.28))
		for layer in [[168,blue],[165,brass],[161,gold],[157,blue],[145,violet],[134,blue],[106,brass],[102,gold],[98,blue],[92,Color("fff0c6")]]:
			disc(p.x,p.y,layer[0],layer[1])
		circle(p.x,p.y,170,fade(T,.9 if live else .23),2.)
		for n in range(40):
			var u=Vector2.from_angle((n/5.+offset)*PI*.25-PI*.5)
			var a1=p+u*(139. if n%5==0 else 147.)
			var a2=p+u*155.
			ln(a1.x,a1.y,a2.x,a2.y,c,2.1 if n%5==0 else 1.25)
		for n in range(8):
			var u=Vector2.from_angle((n+offset)*PI*.25-PI*.5)
			var q=p+u*121.
			var beat=rules.BEATS[idx][posmod(n+int(b.target[i]),8)]
			disc(q.x+1,q.y+2,11,Color("121630"))
			circle(q.x,q.y,10,brass,1.8)
			if beat:
				disc(q.x,q.y,9,c)
				disc(q.x-2,q.y-4,3.2,LIT)
		var aim=float(b.target[i])*PI*.25-PI*.5
		var fixed=Vector2.from_angle(aim)
		var pivot=p+fixed*173.
		var mount=fixed.orthogonal()*13.
		poly([pivot+mount,pivot-mount,pivot-fixed*17.],T if align else R)
		circle(pivot.x,pivot.y,9,fade(C,.89),2.)
		var mover=Vector2.from_angle(offset*PI*.25-PI*.5)
		var flag=p+mover*144.
		dia(flag.x,flag.y,10.,R if not align else sea)
		dia(flag.x,flag.y,4.,PAPER)
		if onbeat:
			var rd=Vector2.from_angle((index%8)*PI*.25-PI*.5)
			var g1=p+rd*110.
			var g2=p+rd*154.
			ln(g1.x,g1.y,g2.x,g2.y,PAPER,3.)
			circle(g1.x+rd.x*11,g1.y+rd.y*11,14.+(1.-blink)*12.,fade(PAPER,blink),2.8)
		g.street.lane.token(idx,p.x,p.y-9+3*blink,123,105)
		center(g.street.current().people[idx].icon,p.x-88,p.y+65,176,20,T if align else C,"bold")
		knobs(i,p.x,"已接拍" if align else rules.MOVES[2][i],649.)
	# A physical bridge between the two shafts.
	for i in range(2):
		var x=535+i*66
		disc(x,441,8,C)
		disc(x,441,6,gold)
	ln(542,440,594,440,brass,5.)
	ln(542,440,594,440,gold,2.)
	dia(568,440,8,T if rules.matches(b) else C)

# Use the same height field for the pressed clay surface and the handles.
# The slope and displacement are legible before the depth numbers are needed.
func stamp_height(v):
	return 557.+46.*atan((float(v)-2.)*.25)

func piston_at(b,k):
	return Vector2(284.+k*282.,stamp_height(value(b,k))-60.)

func mark_cast(i,pt,w,h):
	var lane=g.street.lane
	lane.token(i,pt.x-1,pt.y-1,w,h,Color("813c29"))
	lane.token(i,pt.x+4,pt.y+6,w,h,Color("fff7ce"))
	lane.token(i,pt.x+1,pt.y+1,w,h,Color("e9a774"))

func pressure(b):
	var lane=g.street.lane
	var live=rules.matches(b)
	var copper=Color("ce7030")
	var block=Color("b5552e")
	var gold=Color("fbbc54")
	var heights=[]
	for k in range(3):
		heights.append(stamp_height(value(b,k)))
	var top=PackedVector2Array()
	# One continuous bed, rather than three separate gauges.
	for j in range(161):
		var x=147.+838.*j/160.
		var blend=clampf((x-284.)/282.,0.,2.)
		var section=mini(int(blend),1)
		var h=lerpf(heights[section],heights[section+1],smoothstep(.15,.85,blend-section))
		top.append(Vector2(x,h+2.*sin(x*.031)))
	var clay=PackedVector2Array(top)
	clay.append_array(PackedVector2Array([Vector2(985,629),Vector2(966,655),Vector2(172,655),Vector2(147,629)]))
	# No self intersection even if held at the software limit.
	for i in range(top.size()):
		clay[i].y=minf(clay[i].y,625.)
		top[i].y=clay[i].y
	g.draw_colored_polygon(clay,block)
	g.draw_polyline(top,C,11.,true)
	g.draw_polyline(top,copper,7.,true)
	g.draw_polyline(top,INLAY,3.,true)
	for m in range(6):
		var band=PackedVector2Array()
		for pt in top:
			if (pt.x<173. or pt.x>967.) and m>3: continue
			band.append(Vector2(pt.x,lerpf(pt.y,654.,.11+.15*m)+sin(pt.x*.045+m)*1.7))
		g.draw_polyline(band,fade(INLAY,.17 if m%2 else .27),1.6,true)
	ln(178,654,954,654,C,7.)
	ln(182,654,950,654,gold,2.)
	for i in range(2):
		var p1=Vector2(362.+408.*i,308.)
		var chosen=hit("socket:"+str(i),p1.x-157,218,314,172)
		var pos=p1+Vector2(0.,7. if live else 0.)
		var piece=b.slots[i]
		var pad=Color("e7ab74") if live else Color("f6cea1")
		for z in [0,1,2,3]:
			g.draw_set_transform(p1+Vector2(.0,10.-z*3.),0.,Vector2(1.,.56))
			disc(.0,.0,144.-z*2.,[C,block,gold,pad][z])
			g.draw_set_transform(Vector2.ZERO)
		if live: mark_cast(piece,pos,187,123)
		else:
			lane.token(piece,p1.x+3,p1.y+5,189,127,Color("99552f"))
			lane.token(piece,p1.x,p1.y,189,127)
		if chosen: g.draw_arc(p1,111.,-.44,.44,22,T,4.,true)
		var name1=g.street.current().people[piece]
		center(name1.name+" · "+name1.icon,p1.x-164,415,328,17,C,"bold")
	for k in range(3):
		var x=284.+282.*k
		var contact=minf(heights[k],625.)
		var y=contact-60.
		var target=stamp_height(b.target[k])
		var good=b.target[k]==b.state[k]
		var id="plunger:"+str(k)
		var active=hit(id,x-94,y-50,188,124) or plunger==k
		var shade2=T if active or good else C
		# Glazed piston with two matching blue stops on the surrounding rail.
		for side in [-1.,1.]:
			var xx=x+99.*side
			ln(xx,460.,xx,626,C,6.)
			ln(xx,460.,xx,626,gold,2.)
			for j in range(-3,10):
				var h=stamp_height(j)
				ln(xx,h,xx+side*(12 if j%2==0 else 7),h,C,1.5)
			ln(xx-14,target,xx+14,target,T,5.)
			dia(xx,target,7.3,T)
			dia(xx,target,3.,F)
		for m in [[C,52.],[gold,46.],[block,27.],[copper,21.]]:
			ln(x,y,x,contact-8.,m[0],m[1])
		for m in [[C,24.],[gold,18.],[copper,12.]]:
			ln(x-65.,contact-13.,x+65.,contact-13.,m[0],m[1])
		for sign2 in [-1,1]:
			var v=x+76.*sign2
			poly([Vector2(v,contact-18),Vector2(v+16.*sign2,contact),Vector2(v,contact+3)],C)
			poly([Vector2(v+1.*sign2,contact-11),Vector2(v+12.*sign2,contact-1),Vector2(v+1.*sign2,contact)],F)
		for m in [[C,27.],[copper,24.],[gold,18.],[INLAY,14.]]:
			ln(x-69,y,x+69,y,m[0],m[1])
		for xx in [x-69,x+69]:
			disc(xx,y,14.,C)
			disc(xx,y,11.,gold)
			dia(xx,y,6.,T)
		disc(x,y,31.,C)
		disc(x,y,28.,gold)
		disc(x,y,24.,shade2)
		center(str(int(b.state[k])),x-28,y+7,56,20,F,"mono")
		if active: circle(x,y,36.,T,2.)
		center("目标深度 "+str(int(b.target[k])),x-98,646,196,18,F,"bold")
		spin(k,-1,x-110,677,51,43,"提")
		spin(k,1,x+59,677,51,43,"压")
		center(rules.MOVES[3][k],x-60,706,120,18,T if good else C,"bold")
	if live: center("可以起模",491,307,150,18,T,"bold")

# The heights of all four bearings are linked. The physical exit of one
# track must match the mouth of the next. The ball follows the drawn tracks.
func rail_origin(b,k):
	var y=457.
	for j in range(k): y+=36.+b.target[j]*20.
	return Vector2(215.+245.*k,y)

func rail_end(b,k):
	return rail_origin(b,k)+Vector2(194.,22.+20.*value(b,k))

func rail_socket(b,k):
	return rail_origin(b,k)+Vector2(208.,22.+20.*b.target[k])

func travel(b,count):
	if b.checked: return rail_origin(b,3)+Vector2(8.,-17.)
	if playback<0.:
		if failed and count<3: return Vector2(rail_end(b,count).x,641.)
		return rail_origin(b,0)+Vector2(0.,-18.)
	var ut=clampf(playback/.59,0.,4.)
	var segment=mini(3,int(ut))
	var f1=fposmod(ut,1.)
	if not g.cfg.motion: f1=0.
	if segment==3:
		return rail_origin(b,3)+Vector2(8.,-17.-7.*absf(sin(PI*2.2*f1))*(1.-f1))
	var start1=rail_origin(b,segment)
	var stop=rail_end(b,segment)
	var lean=(stop-start1).angle()
	var tip=start1.lerp(stop,minf(1.,(.6*f1+.41*f1*f1)*1.178))+Vector2(0,-19.).rotated(lean)
	if f1<.89 or segment==count:
		if segment==count and f1>.74:
			var miss=clampf((f1-.74)/.26,.0,1.)
			tip=Vector2(lerpf(tip.x,stop.x,miss),lerpf(tip.y,641.,miss*miss))
		return tip
	var u=(f1-.89)/.11
	var next=rail_origin(b,segment+1)
	return Vector2(lerpf(tip.x,next.x,u),lerpf(tip.y,next.y-18.,u*u))

func pearl(here,theta):
	disc(here.x+.5,here.y+1.,13.6,C)
	disc(here.x,here.y,12.2,Color("afa6ad"))
	disc(here.x-.6,here.y-2.,10.4,Color("fff8e2"))
	disc(here.x-3.7,here.y-7.2,3.,Color.WHITE)
	var p=here+Vector2.from_angle(theta)*6.
	disc(p.x,p.y,1.7,Color("aa765b"))

func marble(b):
	var lane=g.street.lane
	var sky=Color("9eeedf")
	var bronze=Color("bc5f29")
	var deep=Color("25223f")
	for i in range(2):
		var p=Vector2(362.+416.*i,309.)
		var x0=p.x
		var j=b.slots[i]
		var over1=hit("socket:"+str(i),x0-142,226,284,174,playback<0.)
		var w=101.
		for a in [[C,12.],[bronze,8.],[INLAY,4.]]:
			g.draw_arc(p,w,PI*.226,PI*.78,52,a[0],a[1],true)
			g.draw_arc(p,w+10.,PI*.77,PI*.975,18,a[0],a[1],true)
			g.draw_arc(p,w+10.,PI*.024,PI*.23,18,a[0],a[1],true)
		for sign2 in [-1,1]:
			disc(x0+sign2*110,p.y+4,12,C)
			disc(x0+sign2*110,p.y+4,9,T if over1 else SUN)
		var role=g.street.current().people[j]
		lane.token(j,x0+2,p.y+8,177,142,Color("95532d"))
		lane.token(j,x0,p.y+3,177,142)
		center(role.name+"  ·  "+role.icon,x0-148,440,296,17,C,"bold")
	# A shallow catch below the three gates keeps a misdirected pearl in play.
	for q in [[C,16.],[bronze,11.],[INLAY,5.]]:
		ln(232,658.,906,658.,q[0],q[1])
	for x in [230,907]:
		disc(x,655,10.,C)
		disc(x,654,7.,INLAY)
	var correct=0
	while correct<3 and b.state[correct]==b.target[correct]: correct+=1
	for k in range(3):
		var init=rail_origin(b,k)
		var goal=rail_socket(b,k)
		var stop=rail_end(b,k)
		var next=rail_origin(b,k+1)
		var x=init.x+97.
		var id="rocker:"+str(k)
		var active=hit(id,init.x+11.,init.y-27,198.,104.,playback<0.) or rocker==k
		var good=b.state[k]==b.target[k]
		var d=(stop-init).normalized()
		var n=Vector2(-d.y,d.x)
		var col=T if good else (R if failed and k==correct else C)
		for q in [[deep,25.],[bronze,20.],[INLAY,12.],[SHADE,6.]]:
			g.draw_line(goal+Vector2(7.,.0),next,q[0],q[1],true)
		for ix in range(3):
			var yy=init.y+22.+20.*ix
			if ix==int(b.target[k]):continue
			disc(goal.x,yy,5.,fade(C,.41))
			circle(goal.x,yy,4.,F,1.4)
		disc(goal.x,goal.y,15.,deep)
		disc(goal.x,goal.y,12.6,T)
		circle(goal.x,goal.y,9.,sky,2.6)
		if failed and k==correct: circle(goal.x,goal.y,21.,R,2.)
		if good: dia(goal.x,goal.y,5.,sky)
		for q in [[6.,C,24.],[4.,bronze,22.],[.0,INLAY,17.],[-1.,SHADE,9.],[-4.,Color("fcd491"),2.]]:
			g.draw_line(init+n*q[0],stop+n*q[0],q[1],q[2],true)
		for offset in [0.,6.,12.]:
			var seam=stop-d*(35.+offset)
			g.draw_line(seam-n*7.,seam+n*13.,C,2.4,true)
		disc(init.x,init.y+3,16.,C)
		disc(init.x,init.y+2,13.,INLAY)
		disc(init.x,init.y+2,9.,col)
		dia(init.x,init.y+2,4.8,F)
		poly([stop+Vector2(.0,-11.),stop+Vector2(12.,0.),stop+Vector2(.0,11.)],deep)
		poly([stop+Vector2(1.,-7.),stop+Vector2(9.,0.),stop+Vector2(1.,7.)],F)
		if active:
			for v in [-1.,1.]:
				var t=stop+Vector2(-32.,v*34.)
				poly([t+Vector2(-9.,.0),t+Vector2(9.,.0),t+Vector2(.0,v*11.)],T)
		spin(k,-1,x-102,684,47,44,"升")
		spin(k,1,x+55,684,47,44,"降")
		center(rules.MOVES[4][k],x-52,715,104,18,T if good else C,"bold")
	var soft=rail_origin(b,3)
	for layer in [[24.,C],[19.,R],[10.,Color("f3876c")]]:
		g.draw_arc(soft-Vector2(0,17),25.,.03,PI*.76,28,layer[1],layer[0],true)
	pearl(travel(b,correct),playback*13.)
	center("已接住" if b.checked else "试投" if playback<0. else "听落点",493,324,149,21,T if b.checked else C,"bold")

func snowy(k):
	return Vector2(279.+284.*k,498.)

func frozen_slurry(x,y,z):
	for pair in [[Color("10405e"),z*1.02],[Color("74cee7"),z],[Color("e6fffa"),z*.75]]:
		g.draw_set_transform(Vector2(x,y),.0,Vector2(1.,.22))
		disc(0,0,pair[1],pair[0])
		g.draw_set_transform(Vector2.ZERO)
	for n in range(9):
		var p=x+(fmod(221.*n,181.)/181.-.5)*1.61*z
		var q=y+(sin(n*19.)-.36)*z*.12
		dia(p,q,clampf(z*.043,1.7,4.5),PAPER if n%3 else Color("6db8d0"))

func snow(b):
	var sea=Color("123758")
	var shade=Color("235784")
	var white=Color("ecffff")
	var cerulean=Color("55c7d6")
	var ice=Color("a6dbeb")
	var shell=Color("438598")
	var cold=Color("206f70")
	var steady=Color("c5df4c")
	var lane=g.street.lane
	# Heat transport channels join the reserve to both cold trays.
	for k in [0,2]:
		var edge=1 if k==0 else -1
		var first=snowy(k)+Vector2(edge*89.,-22.)
		var last=snowy(1)-Vector2(edge*74.,12.)
		for m in [0,1]:
			var tube=PackedVector2Array()
			for n in range(19):
				var f1=n/18.
				var q=first.lerp(last,f1)+Vector2(0.,(27. if m==0 else -35.)*sin(PI*f1))
				tube.append(q)
			for stage in [[sea,19.],[ice,13.],[shell,9.],[Color("80ebef"),4.]]:
				g.draw_polyline(tube,stage[0],stage[1],true)
			if echo>.0 and affected%2==k/2 and affected>=0 and g.cfg.motion:
				var time1=echo*4. if affected<2 else 1.-echo*4.
				var q=tube[clampi(roundi(18.*time1),0,18)]
				disc(q.x,q.y,6,white)
	for k in range(3):
		var src=snowy(k)
		var x=src.x
		var mid=k==1
		var y=383. if mid else 411.
		var bottom=621.
		var amount=value(b,k)
		var here=bottom-amount*15.2
		var goal=bottom-b.target[k]*15.2
		var correct=b.state[k]==b.target[k]
		var width=84. if mid else 98.
		if not mid:
			var slot=0 if k==0 else 1
			var token=b.slots[slot]
			var name1=g.street.current().people[token]
			var pressed=hit("socket:"+str(slot),x-120,213,240,163)
			lane.token(token,x+2,304,197,133,shade)
			lane.token(token,x,298,197,133)
			center(name1.name+"  ·  "+name1.icon,x-136,394,272,18,T if pressed else sea,"bold")
		else:
			for index1 in [0,1,2]:
				var edge=Vector2.from_angle(index1*PI/3.)*31.
				var q=Vector2(x,271)
				g.draw_line(q-edge,q+edge,T,4.,true)
				for side in [-1.,1.]:
					var tip=q+edge*side*.74
					g.draw_line(tip,tip-edge.rotated(.95)*side*.34,T,3.,true)
					g.draw_line(tip,tip-edge.rotated(-.95)*side*.34,T,3.,true)
			center("中舱  ·  余砂",x-121,354,242,18,sea,"bold")
		var hovered=hit("scoop:"+str(k),x-width-12,y-5,2*width+24,bottom-y+26)
		var focus=hovered or scoop==k
		# Double insulation with a curved transparent cover and a side level bubble.
		for row in [[sea,0],[ice,4],[shade,11],[sea,15]]:
			var inset=row[1]
			var a=x-width+inset
			var r1=x+width-inset
			var top=y+inset*.62
			var base=bottom+14-inset*.62
			var path=[Vector2(a,top+22),Vector2(a+19,top),Vector2(r1-19,top),Vector2(r1,top+22),Vector2(r1,base-21),Vector2(r1-15,base),Vector2(a+15,base),Vector2(a,base-21)]
			poly(path,row[0])
		if amount>.01:
			var q=width-17
			poly([Vector2(x-q,here),Vector2(x+q,here),Vector2(x+q,maxf(here,bottom-9)),Vector2(x+q-15,bottom+2),Vector2(x-q+15,bottom+2),Vector2(x-q,maxf(here,bottom-9))],cerulean)
			for j in range(33):
				var f1=fmod(j*4.04,.97)
				var h1=fmod(j*.33,.98)
				var xx=x+(f1-.5)*1.65*q
				var yy=lerpf(here,bottom-5.,h1)
				if yy>here and yy<bottom-5.: dia(xx,yy,2.5+j%3,fade(white,.62))
			frozen_slurry(x,here,q)
		for sign2 in [-1,1]:
			var xx=x+(width-8)*sign2
			ln(xx,y+24,xx,bottom-19,white,2.6)
		for j in range(1,13):
			var yy=bottom-j*15.2
			ln(x-width+12.,yy,x-width+(30 if j%2==0 else 21),yy,white,1.6)
		if not mid:
			ln(x-width-6,goal,x+width+6,goal,sea,6.)
			ln(x-width-6,goal,x+width+6,goal,steady if correct else SUN,3.)
			for sign2 in [-1.,1.]:
				dia(x+sign2*(width+7.),goal,8.,sea)
				dia(x+sign2*(width+7.),goal,5.,steady if correct else SUN)
		if focus: corner(x-width-8,y-7,2.*width+16,bottom+27.-y,cold,21.,2.7)
		var amount1=str(int(b.state[k]))+" 勺" if mid else str(int(b.state[k]))+"  /  "+str(int(b.target[k]))+" 勺"
		center(amount1,x-90,666,180,21,cold if mid or correct else sea,"bold")
	for k in range(4):
		spin(k,1,164+k*206,686,184,43,rules.MOVES[5][k],sea)
	if moving and scoop>=0:
		var xy=cursor
		ln(xy.x-3,xy.y,xy.x+59,xy.y-49,sea,16.)
		ln(xy.x-3,xy.y,xy.x+59,xy.y-49,steady,10.)
		if b.state[scoop]>0: frozen_slurry(xy.x,xy.y,37.)
		else: circle(xy.x,xy.y,26.,sea,5.)

# From the last few recorded swaps, reconstruct crossing order each frame.
# There are three carrier cords and a vacant eye, independent of the two ornaments.
const ROPE=[Color("df9434"),Color("158c8b"),Color("bf4056"),Color("b29979")]
const ROPE_NAME=["日","潮","叶","空"]
const RAIL=Color("263752")
const RAIL_L=Color("6688a1")
var shuttle=-1
func strand_point(i):
	return Vector2(262.+202.*float(i),544.)
func loom_latch(i):
	return strand_point(i)+Vector2(0,125.)
func icon_thread(p,k,size,ink):
	var x=p.x;var y=p.y
	if k==0:
		circle(x,y,size*.65,ink,2.6)
		disc(x,y,size*.19,ink)
	elif k==1:
		for off in [-.31,.31]:
			var sub=PackedVector2Array()
			for i in range(16):
				sub.append(Vector2(x+size*(i/7.5-1.),y+size*(off+.21*sin(i*.42))))
			g.draw_polyline(sub,ink,2.8,true)
	elif k==2:
		var pts=PackedVector2Array([p+Vector2(0,-size),p+Vector2(size*.63,0.),p+Vector2(0,size),p-Vector2(size*.63,0.),p-Vector2(0,size)])
		g.draw_polyline(pts,ink,2.5,true)
	else: ln(x-size*.64,y,x+size*.64,y,ink,2.9)

func strand(a,z,k,underpass=false):
	if k==3:return
	var pts=PackedVector2Array()
	var base=ROPE[k]
	var glint=base.lerp(F,.58)
	var h=z.y-a.y
	if h<1.:return
	var count=clampi(ceili(a.distance_to(z)*.255),6,55)
	for i in range(count+1):
		var t=i/float(count)
		pts.append(Vector2(lerpf(a.x,z.x,smoothstep(0.,1.,t)),lerpf(a.y,z.y,t)))
	g.draw_polyline(pts,RAIL,23.,true)
	g.draw_polyline(pts,base.lerp(RAIL,.36 if underpass else .17),18.7,true)
	g.draw_polyline(pts,base,14.,true)
	for i in range(1,count-1,3):
		var m=pts[i]
		var dir1=(pts[i+1]-pts[i-1]).normalized()
		var ort=Vector2(dir1.y,-dir1.x)
		g.draw_line(m-ort*8.2-dir1*3.3,m+ort*7.4+dir1*3.3,base.lerp(RAIL,.53),1.81,true)
		g.draw_line(m-ort*6.1-dir1*1.9,m+ort*3.5+dir1*2.3,glint,2.15,true)

func string_lug(p,k,engaged,hot,anchored=false):
	var x=p.x;var y=p.y
	var body=ROPE[k]
	var outer=Color("f7cb83") if hot else Color("b2c0c9")
	if anchored:
		disc(x+1,y+6,40.,SHADE)
		disc(x,y,40.,RAIL)
		disc(x,y,36.,outer)
		disc(x,y,30.,RAIL)
		disc(x,y,26.,body if k!=3 else RAIL)
		icon_thread(p,k,16,F)
		if engaged:
			g.draw_arc(p,33.,.24,PI-.24,28,MINT,4.7,true)
			ln(x-8.,y+32.,x-1.,y+39.,RAIL,7.)
			ln(x-1.,y+39.,x+10.,y+26.,RAIL,7.)
			ln(x-8.,y+32.,x-1.,y+39.,MINT,3.8)
			ln(x-1.,y+39.,x+10.,y+26.,MINT,3.8)
		return
	if k==3:
		for i in range(10):
			var t=TAU*i*.1
			g.draw_arc(p,29.,t,t+.29,6,fade(C,.59),2.,true)
		icon_thread(p,k,17.,SHADE)
		return
	var arr=PackedVector2Array([p+Vector2(-27,-21),p+Vector2(-15,-35),p+Vector2(15,-35),p+Vector2(27,-21),p+Vector2(27,18),p+Vector2(0,39),p+Vector2(-27,18),p+Vector2(-27,-21)])
	g.draw_colored_polygon(arr.slice(0,7),body)
	g.draw_polyline(arr,RAIL,3.5,true)
	rect(x-15,y-31,30,6,outer)
	icon_thread(p,k,16.,F)
	if hot:
		ln(x-21,y-18,x-21,y+13.,LIT,3.)
		circle(x,y,44.,T,2.6)
	
func fitted_peg(p,hue):
	disc(p.x,p.y+6.,14.,RAIL)
	disc(p.x,p.y,12.,RAIL_L)
	disc(p.x,p.y,9.,hue)
	ln(p.x-6.,p.y-4,p.x+5,p.y-4,PAPER,1.9)

func loom_ports(b,top_y=284.,base_x=325.,gap=477.):
	for i in range(2):
		var p=Vector2(base_x+i*gap,top_y)
		var k=b.slots[i]
		var id="socket:"+str(i)
		var hover=hit(id,p.x-173.,p.y-53.,346.,107.)
		var tone=T if hover or b.pick>=0 else SHADE
		for off in [-1,1]:
			var a=p+Vector2(146.*off,0.)
			var end=p+Vector2(50.*off,0.)
			ln(a.x,a.y,end.x,end.y,RAIL,11.)
			ln(a.x,a.y-2.,end.x,end.y-2.,INLAY,5.)
			fitted_peg(a,INLAY)
		if k<0:
			circle(p.x,p.y,45.,tone,2.)
			center("左" if i==0 else "右",p.x-32,p.y+9,64,27,tone,"bold")
		else:
			g.street.lane.token(k,p.x+1,p.y+4,120.,94.,fade(RAIL,.51))
			g.street.lane.token(k,p.x,p.y,120.,94.)
		if hover:
			corner(p.x-170.,p.y-49.,340.,98.,T,12.,2.)

func plait(b):
	loom_ports(b,291.)
	var ready=rules.filled(b)
	if not ready:
		center("先把两件礼结挂上编台",177.,407.,776.,24,C,"bold")
		center("第三件留在原主人手上。下方三根是承重绳。",146.,452.,842.,19,T)
		for i in range(4):
			var pt=strand_point(i)
			if i!=3:
				strand(pt-Vector2(0,41),pt+Vector2(0,99.),i)
				fitted_peg(pt-Vector2(0,41.),ROPE[i])
			string_lug(pt+Vector2(0.,99.),i,false,false)
		return
	var order=b.state
	var steps=mini(b.history.size(),4)
	var rows=[]
	for k in range(steps):
		rows.append(b.history[b.history.size()-steps+k].at)
	rows.append(order)
	var top=354.
	var h=(544.-top)/float(maxi(1,steps))
	var where=-1
	if moving and shuttle>=0:where=clampi(int(round((cursor.x-262.)/202.)),0,3)
	for i in range(4):
		var head=Vector2(strand_point(i).x,top)
		ln(head.x,head.y,head.x,691.,fade(SHADE,.24),2.)
		for j in range(6): ln(head.x-3.,top+j*46.,head.x+3.,top+j*46.,fade(R,.21),1.4)
		if rows[0][i]!=3:fitted_peg(head,ROPE[rows[0][i]])
	for row in range(maxi(1,steps)):
		var before=rows[row]
		var after=rows[mini(row+1,steps)]
		var over=-1
		for cord in range(3):
			if after.find(cord)>before.find(cord):over=cord
		for thread in [0,1,2,over]:
			if thread<0:continue
			var start_col=before.find(thread)
			var end_col=after.find(thread)
			var a=Vector2(strand_point(start_col).x,top+h*row)
			var z=Vector2(strand_point(end_col).x,top+h*(row+1))
			if row==steps-1 and echo>0. and g.cfg.motion:
				z.x=lerpf(z.x,a.x,pow(echo/.25,2.))
			if row==maxi(steps-1,0) and shuttle==end_col and moving:
				z.x=clampf(cursor.x,157.,975.)
				z.y=clampf(cursor.y,499.,620.)
			strand(a,z,thread,start_col>end_col)
	for i in range(4):
		var pt=strand_point(i)
		var k=order[i]
		var accepted=k==b.target[i]
		var bottom=loom_latch(i)
		var hot=hit("strand:"+str(i),pt.x-57,pt.y-54,114,108)
		if accepted and k!=3 and shuttle!=i:
			strand(pt,bottom,k)
		string_lug(bottom,b.target[i],accepted,where==i,true)
		if moving and shuttle==i:
			pt=Vector2(clampf(cursor.x,157.,975.),clampf(cursor.y,499.,620.))
		elif echo>0. and steps>0 and g.cfg.motion:
			pt.x=lerpf(pt.x,strand_point(rows[steps-1].find(k)).x,pow(echo/.25,2.))
		string_lug(pt,k,accepted,hot or shuttle==i)
	for k in range(3):
		var mid=strand_point(k)+Vector2(101,0.)
		var bright=hit("spin:"+str(k)+":1",mid.x-40.,mid.y-39.,80.,78.) or (moving and absi(where-shuttle)==1 and mini(shuttle,where)==k)
		disc(mid.x,mid.y+4.,28.,SHADE)
		disc(mid.x,mid.y,28.,RAIL)
		disc(mid.x,mid.y,24.,T if bright else RAIL_L)
		for sign1 in [-1.,1.]:
			var v=mid+Vector2(0.,sign1*4.)
			ln(v.x-14,v.y,v.x+14,v.y,F,2.5)
			ln(v.x+14*sign1,v.y,v.x+8*sign1,v.y-7*sign1,F,2.5)
		center(rules.MOVES[6][k],mid.x-62.,mid.y+57.,124.,18,T if bright else SHADE,"bold")
	center("底扣已扣紧，可以挂上礼架" if rules.solved(b) else "图纹相同才扣拢  ·  虚线处没有绳",192.,749.,740.,20,T if rules.solved(b) else C,"bold")

const BRICK=Color("a14734")
const SLIP=Color("f3aa71")
const WHEEL=Color("733b31")
var lever=false
var descent=.0

func test_rim(pt,r,live):
	var wax=Color("b55e42") if live else Color("78414a")
	var rim=Color("673646")
	var surface=Color("d47a51") if live else Color("8f4b38")
	for row in [[.0,15.,1.04,rim],[.0,10.,1.03,BRICK],[0.,5.,1.02,F],[.0,2.,1.,wax],[.0,.0,.98,surface]]:
		disc(pt.x+row[0],pt.y+row[1],r*row[2],row[3])
	for k in range(18):
		var t=TAU*(k/18.)
		g.draw_arc(pt,r*.918,t,t+.19,11,SLIP if k%2==0 else WHEEL,2.1,true)
	for j in range(3):
		g.draw_arc(pt-Vector2(1.,.0),r*(.97-j*.023),3.33+j*.43,4.18+j*.15,19,fade(INLAY,.47-.08*j),1.49,true)

func node7(i,left=false):
	var centre=Vector2(322.,524.) if left else Vector2(739.,524.)
	var ray=Vector2(float(i%3-1),float(floori(i/3.))-1.)
	var ratio=.872 if ray.length_squared()>1.2 else 1.
	return centre+ray*ratio*(67. if left else 94.)

func toolprint(p,kind,size,color):
	var spin1=Vector2(size,size)
	g.draw_set_transform(p,.0,spin1)
	match kind:
		0:
			var fan=PackedVector2Array([Vector2(-.06,.47),Vector2(-.31,.02),Vector2(-.94,-.46),Vector2(-.78,.11),Vector2(-.17,.65),Vector2(.13,.65),Vector2(.73,.16),Vector2(.92,-.46),Vector2(.34,-.11),Vector2(-.06,.47)])
			g.draw_polyline(fan,color,.157,true)
			ln(.0,.47,.0,.91,color,.24)
		1:
			for side in [-1.,1.]: 
				for j in range(2):
					ln(0.,-.72+j*.56,.58*side,-.22+j*.56,color,.186)
			disc(0.,.69,.161,color)
		2:
			for side in [-1.,1.]:
				ln(-.75*side,.4,.02*side,-.67,color,.16)
				ln(-.23*side,.75,.69*side,-.49,color,.16)
	g.draw_set_transform(Vector2.ZERO)

func sculpt_mark(p,kind,sz,fill,live,over,pressed,affected_neighbour):
	var deep=Color("572b30")
	var edge=Color("f7bd7e") if live else INLAY
	var ink=Color("98432f") if live else WHEEL
	var down1=pressed*6.
	var mark=p+Vector2(0.,down1)
	if live:
		# Each soft lobed cap settles back into the common clay bed.
		disc(p.x,p.y+6.,sz+2.,deep)
		disc(p.x,p.y+10.,sz-1.,edge)
		disc(p.x,p.y+2.,sz,ink)
		var high=Color("e9a66e") if fill else Color("c66c4a")
		disc(mark.x,mark.y,sz-1.,high)
		g.draw_arc(mark,sz-3.,3.22,5.04,15,fade(F,.74 if fill else .34),2.,true)
		g.draw_arc(mark,sz-4.,.12,2.45,16,fade(WHEEL,.45),2.,true)
		if affected_neighbour:
			circle(p.x,p.y,sz+6.,fade(INLAY,.93),2.8)
		if over:
			circle(p.x,p.y,sz+4.,F,3.8)
	else:
		circle(p.x,p.y,sz-1.,fade(F,.53),1.9)
	if fill:
		toolprint(mark+Vector2(1.4,2.7),kind,sz*.692,F if live else deep)
		toolprint(mark,kind,sz*.692,deep if live else Color("ffe498"))
	else:
		disc(mark.x,mark.y+1.,3.6,fade(F,.72))
		disc(mark.x,mark.y-1.,3.4,fade(ink,.92))

func wood_arm(point,held,ready):
	var ink=Color("4e2731")
	var grain=Color("a45e34")
	var piv=Vector2(956,386)
	var tip=point+Vector2(-22.,68.*float(descent))
	var pts=PackedVector2Array()
	for k in range(25):
		var s=k/24.
		var q=piv.lerp(tip,s)+Vector2(21.*sin(PI*s),.0)
		pts.append(q)
	g.draw_polyline(pts,ink,26.,true)
	g.draw_polyline(pts,grain,19.,true)
	g.draw_polyline(pts,F if held else INLAY,7.,true)
	fitted_peg(piv,Color("dc825b"))
	var c=T if ready else BRICK
	ln(tip.x,tip.y-33.,tip.x,tip.y+33.,ink,42.)
	ln(tip.x,tip.y-32.,tip.x,tip.y+32.,c,36.)
	for k in range(7):
		var yy=tip.y+k*8.-23.
		ln(tip.x-14,yy+6.,tip.x+13,yy-5.,fade(F,.7),2.5)
	if ready:
		for j in range(2):
			ln(tip.x-9.,tip.y+51.+10*j,tip.x,tip.y+60.+10*j,T,3.)
			ln(tip.x,tip.y+60.+10*j,tip.x+9,tip.y+51.+10*j,T,3.)

func impression(b):
	var ready=rules.matches(b)
	loom_ports(b,265.,314.,415.)
	if not rules.filled(b):
		for i in range(2):
			var p=Vector2(314.+415*i,504.)
			test_rim(p,136.,true)
			center("第一坯" if i==0 else "第二坯",p.x-101.,p.y+8.,202.,23,F,"bold")
		center("定下以前，只碰试泥",133.,728.,801.,25,C,"bold")
		return
	var tint1=T if ready else C
	test_rim(Vector2(322.,524.),144.,false)
	test_rim(Vector2(739.,524.),172.,true)
	var held=-1
	for k in range(9):
		var centre=node7(k)
		var id="spin:"+str(k)+":1"
		var hot=hit(id,centre.x-40.,centre.y-40.,80.,80.)
		if hot:held=k
	for k in range(9):
		var centre=node7(k)
		var chosen=(k==held or g.down=="spin:"+str(k)+":1")
		var hover_cross=held>=0 and absi(held%3-k%3)+absi(floori(held/3.)-floori(k/3.))==1
		var prog=echo/.25
		var recent=affected>=0 and echo>0. and absi(affected%3-k%3)+absi(floori(affected/3.)-floori(k/3.))<=1
		var force=1. if g.down=="spin:"+str(k)+":1" else maxf(0.,sin(prog*PI)) if recent and g.cfg.motion else 0.
		var icon=b.slots[1] if k%3==2 or (k%3==1 and k/3>=1) else b.slots[0]
		sculpt_mark(node7(k,true),icon,26.,b.target[k]==1,false,false,0.,false)
		sculpt_mark(centre,icon,36.,b.state[k]==1,true,chosen,force,hover_cross or recent)
	center("样纹  /  不可按",178,730,285,20,C,"bold")
	center("纹路相符" if ready else "按试泥，调整凹纹",555,747,363,21,tint1,"bold")
	var point=Vector2(961.,534.)
	var hand=hit("kiln",894.,453.,113.,224.)
	wood_arm(point,hand or lever,ready)
	if ready:
		for i in range(2):
			var mark=Vector2(314.+i*415,337.)
			var press=descent if g.cfg.motion else .4
			disc(mark.x,mark.y,22.+6.*press,BRICK)
			toolprint(mark,b.slots[i],14.+5.*press,INLAY)
		if lever:center("松手压坯" if descent>.72 else "拉到底",844.,709.,132.,19,T,"bold")

func fire_clay(b):
	if not rules.matches(b):
		g.notify("试泥还没合纹。先对照左盘，拓出两块泥坯的纹路。")
		g.sound.fx("fault",.59)
		return
	lever=false
	descent=.0
	g.sound.fx("tile",.91,.81)
	g.street.pair()

# Eight-note manual reed organ. Tactile keys fit the silhouette of the world prop.
var winding=false
var winding_motion=.0
var bearing=.0
var demonstration=-1
var manually_played=false
var note_afterglow=.0
var last_pitch=-1
func pivot8():
	return Vector2(925.,490.)
func note_at(n):
	return Vector2(302.+n*152.,561.)
func replay_note(k,b):
	if not rules.filled(b) or k not in range(8):return
	demonstration=k
	last_pitch=b.target[k]
	note_afterglow=.56
	note(last_pitch)
func manual_note(b,d):
	if not rules.filled(b):return
	if playback>=0.:playback=-1.
	index=-1
	manually_played=true
	var slot=0 if demonstration<0 else posmod(demonstration+d,8)
	replay_note(slot,b)
func turn_crank(b,pt):
	if not winding:return
	var dir=pt-pivot8()
	if dir.length()<21.:return
	var step1=angle_difference(bearing,dir.angle())
	bearing=dir.angle()
	if absf(step1)>1.52:return
	winding_motion+=step1
	if absf(winding_motion)>.13:moving=true
	if absf(winding_motion)>=PI*.22:
		var spin1=1 if winding_motion>0 else -1
		winding_motion-=spin1*PI*.25
		manual_note(b,spin1)

func notebridge(p,lit,choice):
	var ink=Color("442841")
	var gleam=Color("ffce81")
	var left1=Color("fbf4cc")
	var x=p.x;var y=p.y
	rect(x-114.,y-35.,228.,70.,ink)
	rect(x-114.,y-34.,228.,4.,gleam)
	rect(x-114.,y+31.,228.,4.,SHADE)
	for side in [-1.,1.]:
		disc(x+side*111.,y,35.,ink)
		circle(x+side*111.,y,33.,gleam,3.)
		disc(x+side*111.,y,28.,RAIL)
		fitted_peg(p+Vector2(side*111.,.0),gleam)
	if lit:corner(x-145.,y-44.,290.,88.,MINT,9.,2.)
	if choice<0:
		ln(x-76.,y-6,x+76.,y-6,Color("140e28"),14.)
		ln(x-76.,y,x+76.,y,gleam,2.)
	else:
		g.street.lane.token(choice,x,y,155.,94.)
		if lit:ln(x-73.,y+28.,x+73.,y+28.,left1,2.)

func organ8_key(i,down1,bright,enabled):
	var id="spin:"+str(i)+":1"
	var xy=note_at(i)
	var hot=hit(id,xy.x-71.,xy.y-57.,142.,132.,enabled)
	var ink=Color("281d3c")
	var face=Color("ffe9c4") if i!=3 else Color("594166")
	var rim=Color("bc7854") if i!=3 else Color("302641")
	if down1 and bright:face=MINT;rim=T
	if failed and affected==i and echo>.0:face=RED;rim=R
	if hot:face=face.lerp(SUN,.32)
	var extra=17 if down1 else 3 if hot else 0
	var p=xy+Vector2(-12,extra)
	var t1=1.-float(extra)/17.
	disc(xy.x,xy.y-58.,28.,ink)
	disc(xy.x,xy.y-58.,21.,SHADE)
	ln(xy.x,xy.y-58.,p.x,p.y-10.,ink,33.)
	ln(xy.x,xy.y-56.,p.x,p.y-10.,INLAY,26.)
	var pts=PackedVector2Array()
	for v in [Vector2(-46,-50),Vector2(52,-50),Vector2(61,-42),Vector2(47,49),Vector2(38,57),Vector2(-55,57),Vector2(-64,50),Vector2(-55,-41)]:
		pts.append(v+p)
	var base=pts.duplicate()
	for j in range(base.size()):base[j]+=Vector2(0.,5.+t1*14.)
	g.draw_colored_polygon(base,ink)
	g.draw_colored_polygon(pts,rim)
	var top=pts.duplicate()
	for j in range(pts.size()):top[j]+=Vector2(0.,-6.-t1*5.)
	g.draw_colored_polygon(top,face)
	top.append(top[0])
	g.draw_polyline(top,ink,3.,true)
	var tone1=ink if i!=3 or bright else F
	var icon=p-Vector2(1,22)
	if i<3:
		for k in range(i+1):
			var tx=icon.x+(k-i*.50)*13.
			ln(tx,icon.y+7.,tx,icon.y-5.-k*6.,tone1,5.)
	else:
		for s in [-1.,1.]:ln(icon.x+6*s,icon.y+7.,icon.x+6*s,icon.y-9.,tone1,5.)
	center(rules.MOVES[8][i],p.x-54.,p.y+25.,99.,19,tone1,"bold")
	center(["D","F","J","K"][i],xy.x-45,654.,59.,20,MINT if hot or bright else F,"mono")

func wheel8(b,ready):
	var p=pivot8()
	var lit=hit("crank",p.x-108.,p.y-111.,214.,224.,ready)
	var t=0.
	if index>=0:t=TAU*(index+fposmod(playback,.66)/.66)/8.
	elif demonstration>=0:t=TAU*(float(demonstration)+1.)/8.
	if winding:t+=winding_motion
	var tip=p+Vector2(69.,0.).rotated(t-PI*.5)
	var gold=Color("ffba66")
	var dark=Color("381d30")
	disc(p.x,p.y+7,92.,dark)
	disc(p.x,p.y,91.,RAIL)
	circle(p.x,p.y,89.,gold,5.)
	for j in range(8):
		var v=Vector2.RIGHT.rotated(TAU*j/8.-PI*.5)
		var q=p+v*76.
		disc(q.x,q.y,4.1 if j%4==0 else 2.7,F)
		g.draw_line(p+v*18.,p+v*63.,RAIL_L,2.7,true)
	disc(p.x,p.y,32.,gold)
	disc(p.x,p.y,28.,SHADE)
	g.draw_line(p+Vector2(0.,5.),tip+Vector2(0.,6.),dark,21.,true)
	g.draw_line(p,tip,gold,16.,true)
	g.draw_line(p-Vector2(1.,3.),tip-Vector2(1.,3.),INLAY,5.,true)
	fitted_peg(p,INLAY)
	disc(tip.x,tip.y+5.,23.,dark)
	disc(tip.x,tip.y,21.,dark)
	disc(tip.x,tip.y,19.,BRICK)
	disc(tip.x-3,tip.y-3,13.,Color("dc804a"))
	disc(tip.x-6,tip.y-7,5.,F)
	if lit or winding:circle(tip.x,tip.y,26.,MINT,2.6)
	center("转动逐拍听" if ready else "待装簧",828.,624.,194.,18,MINT if lit else F,"bold")

func pin8(i,selected,visible1,correct,k,hot):
	var pt=Vector2(257.+i*70.+(22. if i>=4 else .0),463.)
	var hue=MINT if correct else SUN if selected else F
	var ink=Color("291b3f")
	disc(pt.x,pt.y+4,27.,ink)
	disc(pt.x,pt.y,25.,hue if visible1 or hot else RAIL_L)
	disc(pt.x,pt.y,22.,T if correct else Color("9a512d") if selected else ink)
	center(["低","中","高","顿"][k] if visible1 else str(i+1),pt.x-21.,pt.y+7,42.,19,hue if visible1 else PALE,"bold")
	if selected or hot:
		circle(pt.x,pt.y,28.5,MINT if hot else SUN,2.3)

func music_box(b):
	var filled=rules.filled(b)
	var current=index if playback>=0 else demonstration if note_afterglow>.0 else -1
	for i in range(2):
		var p=slot_pos(i)
		var hot=hit("socket:"+str(i),p.x-148.,p.y-55.,296.,110.)
		notebridge(p,hot or b.pick!=-1,b.slots[i])
		if b.slots[i]<0:
			center("左簧" if i==0 else "右簧",p.x-80,p.y+22.,160.,18,F,"bold")
	var read=0 if not filled else b.state[0]
	ln(254.,463.,764.,463.,Color("6f4c49"),14.)
	ln(254.,461.,764.,461.,Color("ffcb72"),3.)
	for k in range(8):
		var x=257.+k*70.+(22. if k>=4 else .0)
		var hot=hit("pitch:"+str(k),x-31.,431.,62.,63.,filled and playback<0.)
		var active1=current==k
		var visible1=active1 or k<read
		pin8(k,active1,visible1,k<read,b.target[k] if filled else 3,hot)
		if k==read and k<8 and filled and current<0:dia(x,500.,4.8,MINT)
	var heard=last_pitch if note_afterglow>0. else -1
	for i in range(4):
		var s=heard==i
		var force=s and (note_afterglow>.29 or affected==i and echo>.0)
		var down=force or g.down=="spin:"+str(i)+":1"
		organ8_key(i,down,s,filled and playback<0.)
	wheel8(b,filled)
	var help="用两种旧样选曲，左右各试一段。"
	if filled:
		help="试听中  ·  "+str(maxi(1,index+1))+" / 8" if playback>=0 else "复奏  ·  "+str(read)+" / 8        直接按琴键      或      D    F    J    K"
		if rules.solved(b):help="八拍接上了。定下前仍可换曲。"
		if current>=0 and playback<0 and manually_played: help="第 "+str(current+1)+" 拍    /    "+rules.MOVES[8][b.target[current]]+"      ·      摇柄可逐拍重听"
	rect(186.,719.,799.,46.,fade(DEEP,.91))
	center(help,190.,750.,793.,20,F,"bold")

