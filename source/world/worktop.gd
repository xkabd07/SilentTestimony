@abstract
extends "res://world/binder.gd"
@abstract func done(v)
@abstract func hint(v,deep)
# The movable parts are recorded as discrete, verifiable detents. During
# dragging their images follow the hand without changing the logged reading.
var elapsed=.0
var change=1.
var old={}
var pressed=""
var from=Vector2.ZERO
var dragged=Vector2.ZERO
const BOUNDS={"shelter30":[0,724,1450,2172],"beacons32":[0,738,1414,2172],"oblique18":[0,724,1448,2172],"bedleaves22":[0,710,1472,2172],"docket20":[0,730,1438,2172],"relief20":[0,732,1456,2172]}
func init_state(data):
	data["memo"]=""
	data["error"]=false
	data["sound"]="paper"
	data["last"]=""
	return data
func set_msg(v,s,msg,fx="paper"):
	v.error=fx=="fault"
	v.last=s
	v.memo=msg
	v.sound=fx
	return true
func stamp(v):return v.last
func progress():
	if not g.cfg.motion:return 1.
	return 1.-pow(1.-change,3.)
func delta(key):
	return dragged if pressed==key else Vector2.ZERO
func tween_to(k,value):
	var q=progress()
	return lerpf(float(old.get(k,value)),float(value),q)
func clicked(id):return over("study:"+id)
func piece(pic,i,pos,w,angle=.0,tone=Color.WHITE,squish=Vector2.ONE):
	var a=BOUNDS[pic]
	var src=Rect2(a[i]+2,0,a[i+1]-a[i]-4,724)
	var h=src.size.y*w/src.size.x
	g.draw_set_transform(pos,angle,squish)
	image_part(pic,src,Rect2(-w*.5,-h*.5,w,h),tone)
	restore()
func mark(id,pos,r=30.,lit=false,enabled=true):
	var h=hit("study:"+id,pos.x-r,pos.y-r,r*2,r*2,enabled)
	var w=13. if not h else 17.
	var c=LIT if h else MINT if lit else SUN if enabled else LINE
	var a=.11+.1*sin(elapsed*2.7) if g.cfg.motion and not h else .0
	disc(pos.x,pos.y,w+8.,fade(c,.22+a))
	optic_mark(pos,w,c,lit)
	return h
func sigil(id,label,pos,selected=false,r=29.,enabled=true):
	return ringtab("study:"+id,label,pos.x,pos.y,r,enabled,selected)
func area(id,p,w,h,enabled=true):
	return hit("study:"+id,p.x-.5*w,p.y-.5*h,w,h,enabled)
func move_of(id,travel):
	if id==pressed:return clampf(dragged.dot(travel)/maxf(1.,travel.length_squared()),.0,1.)
	return .0
func footer(v,count):
	gradient(0,732,W,125,fade(DEEP,.0),fade(DEEP,.94))
	rect(0,849,W,51,fade(DEEP,.96))
	var memo=v.memo if v.memo!="" else hint(v,false)
	var color=RED if v.error else LIT if v.memo!="" else SUN
	if v.error:rect(52,782,4,46,RED)
	para(memo,74,802,957,21,30,color,"bold",2)
	var can=done(v)
	pill("study:undo","退一步",1063,787,128,51,false,count>0)
	pill("study:restart","重看",1204,787,110,51,false,count>0)
	pill("study:record","收进案卷",1327,787,194,51,can,can)
	var foot=hint(v,false)
	if can:foot="本次核对已完成。可以收进案卷，或退一步重看。"
	elif foot==memo:foot="操作仅作用于检视副本。可随时退一步，或按「重看」从头开始。"
	fit("检视副本    /    "+foot,74,878,993,17,PALE)
	right("拖动或点按   ·   Tab  选择   ↵  确认",1101,879,418,16,DIM)
func filter_click(_v,id,_p):return id
func gesture(_v,id,to,_d,_p):return id if id==to else ""
func over_text(key,label,x,y,w,hot=false,enabled=true):
	var h=hit("study:"+key,x,y-32,w,52,enabled)
	var c=LIT if h else SUN if hot else PALE if enabled else LINE
	dia(x+15,y-6,6,c,h or hot)
	fit(label,x+34,y+2,w-38,22,c,"bold")
	ln(x+32,y+15,x+w,y+15,fade(c,.8 if h or hot else .24),1.7)
	if h:arrow(x+w-13,y-6,c,.77)
	return h
func route_tag(id,label,p,w,enabled=true,selected=false):
	var h=area(id,p,w,66,enabled)
	place(p,.0,1.)
	var color=PULP if not h else Color("d7fbfc")
	edge(-w*.5,-28,w,56,11,color if enabled else Color("c5c3ba"),BRONZE)
	peg(-w*.5+18,0,6)
	fit(label,-w*.5+35,8,w-44,21,SEA if h or selected else TINT,"bold",0)
	if h or selected:ln(-w*.5+29,20,w*.5-22,20,SEA,2.)
	restore()
	return h
func orbit(p,r,c,alpha=.5):
	g.draw_arc(p,r,-2.83,-.42,80,fade(c,alpha),1.4,true)
	g.draw_arc(p,r,.34,2.64,80,fade(c,alpha),1.4,true)
	for i in range(32):
		var a=TAU*i/32.
		var u=p+Vector2.from_angle(a)*r
		var b=p+Vector2.from_angle(a)*(r-(10. if i%4==0 else 3.))
		ln(u.x,u.y,b.x,b.y,fade(c,alpha),1.6)
func note_on(p,text,w,col=PAPER):
	var size=19
	rect(p.x-w*.5,p.y-18,w,36,fade(DEEP,.8))
	center(text,p.x-w*.5,p.y+7,w,size,col,"bold")
func key_action(v,id):return filter_click(v,id,Vector2.ZERO)
