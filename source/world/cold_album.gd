extends "res://world/binder.gd"
# Contact sheets are read-only, owning no gameplay state, even when opened
# above a live instrument. Old inspections have no stored angle or trace.
const R=preload("res://world/cold_record.gd")
const IRIS=Vector2(1292.,369.)
const PHOTO=Rect2(37.,141.,961.,541.)
const IVORY=Color("fff1d4")
const FILM=Color("344673")
const DARKROOM=Color("080f24")
var key=""
var order=[]
var settings={}
var pos=0
var overlay=true
var current=0
var examine=-1
var zoom=false

static func can_review(ch,e):
	return ch=="001" and e.get("id","") in R.PLATES and R.check_item(e.id,e)

func prepare(ch,e):
	if not can_review(ch,e):return false
	key=e.id
	pos=0
	current=0
	examine=-1
	overlay=true
	zoom=false
	settings={}
	order=[]
	var info=e.get("contact_file",{})
	for frame_ in info.get("frames",[]):
		order.append(frame_[0])
		settings[frame_[0]]=frame_.duplicate()
	for i in 3:
		if i not in order:order.append(i)
	return true

func choose(i):
	pos=posmod(i,order.size())
	examine=-1
	current=0
	g.sound.fx("slip22",.45)
func page(n):
	choose(pos+n)
func click(id):
	match id.get_slice(":",1):
		"site":choose(order.find(int(id.get_slice(":",2))))
		"next":page(1)
		"prev":page(-1)
		"over":
			overlay=not overlay
			g.sound.fx("latch",.4)
		"zoom":
			zoom=not zoom
			g.sound.fx("focus",.47)
		"pair":
			current=1-current
			g.sound.fx("tick",.51)

func image_at(pt):
	return PHOTO.position+pt/R.SIZE*PHOTO.size
func header():
	photo("silkbed",Rect2(.0,.0,W,H))
	gradient(809.,.0,326.,H,fade(DARKROOM,.0),fade(DARKROOM,.96),true)
	rect(1135.,.0,W-1135.,H,fade(DARKROOM,.96))
	gradient(.0,.0,W,143.,fade(DARKROOM,.94),fade(DARKROOM,.0))
	gradient(.0,671.,W,190.,fade(DARKROOM,.0),fade(DARKROOM,.94))
	emblem(76.,63.,20.,MINT)
	txt("证物手册    /    "+("夹持器留影" if key=="chair" else "B - 114 封存图"),121.,74.,31,PAPER,"heading")
	txt("%02d    /    03"%(pos+1),749.,72.,19,LIT,"mono")
	pill("back","返回手册   ESC",1287.,34.,255.,57.,false,true,20)
func marker(i,at,r,index_):
	var selected=order[pos]==i
	var hot=hit("cf:site:"+str(i),at.x-r,at.y-r,r*2.,r*2.)
	if not overlay and not hot:return
	var c=MINT if selected else SUN if hot else IVORY
	if selected or hot:
		g.bench.slides.locator(at,r*.74,false,c)
	else:circle(at.x,at.y,r*.71,fade(c,.65),1.6)
	if index_==3 and i==2:return
	var n=order.find(i)
	var v=at+[Vector2(61.,-60.),Vector2(-66.,-60.),Vector2(-72.,-44.)][i]
	g.draw_line(at.lerp(v,.54),v,c,1.7,true)
	disc(v.x,v.y,17.,DARKROOM)
	circle(v.x,v.y,16.,c,1.6)
	center(str(n+1) if settings.has(i) else "·",v.x-18.,v.y+6.,36.,17,c,"mono")
func static_lens(art,at,width):
	var p=IRIS
	disc(p.x,p.y,225.,DARKROOM)
	circle(p.x,p.y,218.,GLAZE,1.8)
	circle(p.x,p.y,209.,FILM,8.)
	circle(p.x,p.y,201.,BRONZE,2.)
	g.bench.cradle.crop(p,198.,at,width,art)
const GLAZE=Color("b6dfe6")
func chair(i):
	image_part("cradle22",Rect2(Vector2.ZERO,R.SIZE),PHOTO)
	for n in 3:marker(n,image_at(R.LOCUS[n]),51.,n)
	if settings.has(i) and overlay and not zoom:
		var f=settings[i]
		g.bench.cradle.rotation_finder(IRIS,177.,f[1],f[2],false,true)
	else:
		var center_=R.FLAKE[i].lerp(R.LOCUS[i],.26) if zoom else R.LOCUS[i]
		static_lens("cradle22",center_,59. if zoom else 116.)
		if overlay and settings.has(i):
			var q=IRIS+(R.FLAKE[i]-center_)*(198./59.)
			circle(q.x,q.y,37.,MINT,1.6)
	fit(R.PARTS[i]+"    /    "+("细屑近照" if zoom else "取景方向"),1085.,645.,435.,28,IVORY,"heading")
	var what=["细屑在弧线的右上端。","细屑在弧线下端。","细屑紧挨弧线的右端。"][i]
	para(what+"照片记下的是检查时的垫面，无法给弧痕定年。",1088.,691.,420.,20,31,PALE,"ui",3)
func clinical(i):
	image_part("bodycg",Rect2(Vector2.ZERO,R.SIZE),PHOTO)
	var label=image_at(Vector2(530.,762.))
	center("B - 114",label.x-72.,label.y+7.,144.,21,INK2,"mono")
	if i==2 and overlay:g.bench.slides.pair_path(image_at(R.ANCHORS[2]),image_at(R.ANCHORS[3]),true)
	for n in 4:marker(mini(n,2),image_at(R.ANCHORS[n]),57. if n==0 else 46.,n)
	var n=i
	if i==2:
		n=2+(settings[2][current+1] if settings.has(2) else current)
		pill("cf:pair","看另一处    ›",752.,686.,225.,49.,false,true,19)
	if zoom and n==0:static_lens("crown",Vector2(838.,393.),275.)
	else:static_lens("bodycg",R.ANCHORS[n],[163.,107.,116.,114.][n]*(.56 if zoom else 1.))
	var title_=R.B114[i] if i!=2 else ["左肘","右膝"][n-2]
	fit(title_+"    /    "+["27","中节","接触痕"][i],1085.,645.,445.,26,IVORY,"heading")
	var body=["偏浅的磨痕只能粗估时间。需对照修复材料与法医签收。","亮带位于关节之间。核对旧伤还要查受伤前后的影像。","原图标出两处低温接触。不能从两点的位置推定死因或发生时间。"]
	para(body[i],1088.,691.,421.,20,31,PALE,"ui",3)
func draw():
	header()
	var i=order[pos]
	if key=="chair":chair(i)
	else:clinical(i)
	if settings.has(i):
		txt("留档    /    "+("第 %d 张    ·    依本次留影顺序"%(pos+1) if key=="chair" else "第 %d 项    ·    依本次查验顺序"%(pos+1)),78.,730.,19,MINT,"bold")
	else:txt("沿用旧记录    /    无本次取景数据",78.,730.,19,SUN,"bold")
	pill("cf:prev","‹   前一处",70.,782.,185.,58.,false,true,20)
	pill("cf:next","后一处   ›",268.,782.,185.,58.,false,true,20)
	pill("cf:over","隐去标记" if overlay else "显示标记",513.,782.,206.,58.,false,true,19)
	pill("cf:zoom","还原倍率" if zoom else "放大局部",735.,782.,206.,58.,false,true,19)
	fit("只读副本    /    点部位或用滚轮翻看",1088.,824.,413.,17,DIM,"bold")
