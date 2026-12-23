extends "res://world/binder.gd"
# Two non-case samples. The gold transfer never visits a file and the
# chart can be examined on either side, independent of the case side.
const Cold=preload("res://world/cold_record.gd")
const Arch=preload("res://world/dentition.gd")
const TARGET=315.
const ARC=180.
const CIRCLE=Vector2(524.,411.)
const STEM=Vector2(526.,201.)
const STRIDE=.843
const SHINE=Color("fff2c7")
const DUST=Color("eda455")
const SHADE=Color("4b3651")
const OIL=Color("131433")
var side=-1

func aligned(deg):
	return absf(wrapf(deg-TARGET,-180.,180.))<=Cold.TOL
func turn(p):
	var a=rad_to_deg((p-CIRCLE).angle())
	return clampf((wrapf(a,45.,405.)-135.)/ARC,.0,1.)
func jaw_point(i,sign_):
	return STEM+Arch.SHAPE[i]*Vector2(sign_,1.)*STRIDE
func trace(p):
	var best=-1
	var gap=120.*120.
	for sign_ in [-1,1]:
		for i in 8:
			var delta=p.distance_squared_to(jaw_point(i,sign_))
			if delta<gap:
				side=sign_
				gap=delta
				best=i
	return best
func sample(at,radius):
	# A chip on an enamel test coupon is the working end. The clean
	# opposing end falls on the very same line through the centre.
	var z=radius/179.
	place(at,deg_to_rad(TARGET),z)
	disc(0,0,178.,Color("253364"))
	g.draw_arc(Vector2(-55.,19.),110.,1.4,5.36,64,Color("29396e"),33.,true)
	for i in 5:
		var y=64.+i*10.
		var a=sqrt(170.*170.-y*y)
		ln(-a,y,a,y,fade(Color("749bad"),.25),2.)
	var upper=[]
	var lip=[]
	var shine=[]
	for i in 33:
		var t=i/32.
		var x=-124.+t*218.
		var y=(x*x/608.)-3.+sin(x/17.)*2.
		var w=sin(t*PI)
		upper.append(Vector2(x,y-5.*w))
		lip.append(Vector2(x,y+12.*w))
		shine.append(Vector2(x,y+14.*w))
	path(shine,Color("6272a1"),3.2)
	path(lip,Color("161839"),4.)
	lip.reverse()
	poly(upper+lip,Color("0e1436"))
	path(upper,Color("b79272"),2.1)
	for d in [[82,3,6,2],[96,12,8,-2],[106,4,7,1],[112,14,2,-1],[96,-7,2,1],[120,1,3,1],[110,-3,2,-2],[129,8,2,1]]:
		var p=Vector2(d[0],d[1])
		var a=Vector2(d[2],d[3])
		var b=Vector2(-a.y,a.x)*.72
		poly([p-a,p+b,p+a*1.25,p-b],SHADE)
		poly([p-a,p-b,p+a*.87,p+b*.46],DUST)
		g.draw_line(p-a,p-b,SHINE,1.67,true)
	restore()

func collar(lab):
	var val=135.+ARC*lab.value
	var a=deg_to_rad(val)
	var p=CIRCLE
	var f=Vector2.from_angle(a)
	var r=183.
	var source=p+f*242.
	var hot=over("lab:surface")
	for j in [-1.,1.]:
		var x=p.x+j*261.
		var rod=[Vector2(x,388.),Vector2(x+113.*j,388.),Vector2(x+143.*j,414.),Vector2(x+115.*j,439.),Vector2(x,439.)]
		poly(rod,OIL)
		outline(rod,BRONZE,2.)
		for i in 4:ln(x+j*(86.+8.*i),403.,x+j*(86.+8.*i),426.,EDGE,3.2)
		peg(x+j*63.,413.,8.)
		var pt=p+Vector2(j*238.,.0)
		circle(pt.x,pt.y,17.,TINT,5.)
		g.draw_line(pt,pt+Vector2(0.,35.),INK2,10.,true)
	lab.warm=g.bench.cradle.rotation_finder(p,r,-1,val,hot,false,self)
	var light=MINT if lab.warm else SUN
	g.draw_arc(p,249.,deg_to_rad(135.),deg_to_rad(TARGET),80,fade(BRONZE,.55),1.4,true)
	for i in range(13):
		var dir=Vector2.from_angle(deg_to_rad(135.+i*Cold.PITCH))
		g.draw_line(p+dir*243.,p+dir*(261. if i%3==0 else 251.),BRONZE if i%3==0 else DIM,2.,true)
	g.draw_line(p+f*228.,source,light,1.9,true)
	dia(source.x,source.y,5.,light)
	txt("练习釉片",114.,203.,24,PULP,"heading")
	txt("斜光下放大",115.,238.,18,DIM)
	lab.origin_readout="已框住金屑" if lab.warm else "方向反了" if lab.value<.029 else "沿着缺口找"
	lab.caption="金屑和弧痕的一端同时入镜。记下这个方向，别人可以照着原位复看。" if lab.warm else "两头都在同一条线上。干净的一头也能对着弧痕，缺的是碎屑。开口要朝有金屑的那端。" if lab.value<.029 else "细屑没有跟镜圈转动。把它们放进两条细线之间，再看铜扣朝哪边。"
	lab.hint="转动铜扣，或点镜里的金屑。这里练的是方向，不用记住角度。"

func teeth(lab):
	var v=clampf(lab.value*7.,.0,7.)
	var index=roundi(v)
	var stopped=absf(v-index)<.09
	var deck=Arch.DECK
	var corner1=STEM+(deck.position-Vector2(467.,208.))*STRIDE
	draw_tex("jawdeck",corner1.x,corner1.y,deck.size.x*STRIDE,deck.size.y*STRIDE)
	var arch=g.bench.dentistry
	var numbers=[]
	for key in [-1,1]:
		for i in 8:
			var p=jaw_point(i,key)
			var picked=key==side and i==index
			var spot=p-Vector2(.0,7. if picked else .0)
			var delta=Arch.ANGLE[i]*key
			place(spot,delta,STRIDE*(1.057 if picked else 1.))
			arch.crown(i+1,key,picked,false)
			restore()
			var tagp=p+Vector2(sin(delta),-cos(delta))*(Arch.SIZE[i].y+26.)*STRIDE
			numbers.append([tagp,(10 if key<0 else 20)+i+1,key==side and i<=index,picked])
	# A moving collar seats on each tooth, keeping right and left clear.
	var j=mini(6,floori(v))
	var needle=jaw_point(j,side).lerp(jaw_point(j+1,side),v-j)
	var outer=[]
	for i in index+1:outer.append(numbers[i+(8 if side>0 else 0)][0])
	if outer.size()>1:path(outer,BRONZE,2.7)
	for tick in numbers:
		var point=tick[0]
		var col=BRONZE if tick[2] else DIM
		disc(point.x,point.y,17.,OIL)
		if tick[2]:circle(point.x,point.y,16.,col,1.35)
		center(str(tick[1]),point.x-24.,point.y+6.,48.,17,col,"mono")
	var radius=Arch.SIZE[index].length()*.65+10.
	for m in 4:
		g.draw_arc(needle,radius,PI*.5*m-.31,PI*.5*m+.31,10,SUN,3.1,true)
	var loc="右上" if side<0 else "左上"
	var region=1 if side<0 else 2
	var number=region*10+index+1
	ln(526.,256.,526.,313.,fade(Arch.GLAZE,.64),1.9)
	dia(526.,320.,6.,BRONZE)
	center("面对受检者",344.,367.,364.,24,PULP,"heading")
	center("本人右侧         本人左侧",315.,411.,422.,21,MINT,"bold")
	center("上颌   /   从中线起数",329.,452.,394.,20,DIM)
	center(str(number),354.,530.,344.,59,SUN,"en")
	center(loc+"   "+Arch.NAMES[index],337.,577.,378.,24,PULP,"bold")
	lab.warm=index>=5 and stopped
	lab.origin_readout="%s    第 %d 颗"%[loc,index+1] if stopped else "沿牙弓移动"
	lab.caption="首位 %d 指受检者%s，末位 %d 指从这一边的中切牙数到第 %d 颗。换到对侧试试，末位会不会变？"%[region,loc,index+1,index+1]
	lab.hint="点任意一颗或沿一侧牙弓拖动。缺牙仍留空位，后面的编号不往前挪。"
