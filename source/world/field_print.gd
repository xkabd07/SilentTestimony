extends "res://world/binder.gd"
# Narrowly scoped provenance inside each evidence record. No state from
# the user's profile is consulted. Legacy evidence contains no itinerary.
const PALM=preload("res://world/palm_trace.gd")
const CORNERS={"homebook":"09-03","seal":"20mm","boots":"right","palm":"left"}
const MARKS={"homebook":"九月三号接头足距","seal":"两颗白菱中心距 20 mm","boots":"右靴，钉旁的粗沙","palm":"左手，虎口外缘"}
const CRITERIA={
	"homebook":"旧数只记到十分之一毫米。下月也要按相同足距，回到这个窄凹。",
	"seal":"贴封时间要另找记录。纸缝连着，无法推断此前有没有人开过门。",
	"boots":"偏磨需要时间。粗沙也许刚刚夹入，来源和时间待检。",
	"palm":"粉末成分须送检。旧茧和长期握持相容，凭它认不出工位。"}
const SIGN=Color("247470")
const INKED=Color("533e51")
const GRAPHITE=Color("624432")
const LEFT_PAGE=Vector2(1031.,379.)
const INSET=Rect2(1172.,259.,439.,274.)
const POINTS=[Vector2(1306.,402.),Vector2(1491.,413.)]

static func attach(s,e):
	var b=s.bag
	if not b.get("impression",false) or e.id!=s.temp.get("pending","") or not CORNERS.has(e.id):return
	var trail=b.track.duplicate() if e.id=="palm" else []
	e["field_print"]={"datum":CORNERS[e.id],"order":b.tapped.duplicate(),"ridge":trail,"zoom":b.q}

static func valid_entry(k,e):
	if not e is Dictionary:return false
	if not e.has("field_print"):return true
	if e.get("chapter","")!="001" or e.get("id","")!=k or not CORNERS.has(k):return false
	var n=e.field_print
	if not n is Dictionary or n.size()!=4:return false
	if not n.get("datum") is String or n.datum!=CORNERS[k] or not n.get("zoom") is int or n.zoom not in [0,1]:return false
	if not n.get("order") is Array or n.order.size()!=2:return false
	for x in n.order:
		if not x is int or x not in [0,1]:return false
	if n.order[0]==n.order[1]:return false
	if not n.get("ridge") is Array:return false
	if k=="palm":return n.ridge.size()==3 and PALM.tracked(n.ridge)
	return n.ridge.is_empty()

static func register_for(s):
	if s.get("chapter","")=="001":return s.get("ev",{})
	var ledger=s.get("ledger",{})
	return ledger.get("001",{}) if ledger is Dictionary else null

static func valid_records(s):
	var notes=register_for(s)
	if not notes is Dictionary:return false
	for k in notes:
		if notes[k] is Dictionary and notes[k].has("field_print") and not valid_entry(k,notes[k]):return false
	return true

static func has_leaf(s):
	var notes=register_for(s)
	if not notes is Dictionary:return false
	var e=notes.get("homebook",{})
	return valid_entry("homebook",e) and e.has("field_print")

func prior(include_trace):
	place(Vector2(1280.,507.),.028)
	txt("上月     约 1.5 mm",.0,.0,21,GRAPHITE,"heading")
	restore()
	if include_trace:leaf(LEFT_PAGE,.155,.718,false,true,true)

# The hand sketch gives a pair of marks, not an absolute dimension. Diagram
# below it compares the current station to the spacing in units of one span.
# The engraved rings ride with the feet. Ink remains fixed to the sketch.
func compare(at,span,station,rot=.0):
	var a=g.gauge.saddle
	var top=span/354.
	place(at,rot,top)
	var pts=cut(.0,.0,354.,70.,8.)
	poly(pts,Color("f9e6c8"))
	outline(pts,SIGN,1.8)
	var left=219.
	var distance=100.
	var offset=(a.arc_coord(station)-a.HALF*a.EXTENT)/(2.*a.OFFSET)*distance
	var middle=left+.5*distance
	var actual_left=left+offset
	var matched=g.gauge.sidelight.overlaps(station)
	ln(50.,30.,334.,30.,fade(INKED,.39),1.3)
	var notch=Vector2(middle,31.)
	path([notch+Vector2(-10.,-4.),notch+Vector2(-4.,4.),notch+Vector2(4.,4.),notch+Vector2(10.,-4.)],GRAPHITE,1.8)
	for p in [left,left+distance]:
		disc(p,30.,5.,GRAPHITE)
		ln(p,12.,p,18.,GRAPHITE,1.4)
	var tint_=SIGN if matched==2 else Color("964935")
	var v=actual_left+distance
	ln(actual_left,17.,v,17.,tint_,2.)
	for p in [actual_left,v]:
		ln(p,17.,p,20.,tint_,2.)
		circle(p,30.,9.,tint_,2.3)
	var diamond=actual_left+distance*.5
	dia(diamond,17.,4.2,tint_)
	poly([Vector2(0.,23.),Vector2(6.,14.),Vector2(35.,14.),Vector2(44.,23.),Vector2(40.,40.),Vector2(5.,40.)],SIGN)
	ln(13.,26.,31.,26.,PULP,2.)
	ln(13.,31.,31.,31.,PULP,2.)
	txt("描片  /  足距示意",16.,60.,20,SIGN,"bold")
	right(["印在右侧","仅一足合印","两足合印"][matched],180.,60.,158.,20,tint_,"bold")
	restore()

func inset(at,span,station,rot=.0):
	var marked=has_leaf(g.s)
	var z=span/354.
	place(at,rot,z)
	var dst=Rect2(.0,.0,354.,221.)
	image_part("nest",INSET,Rect2(5.,6.,354.,221.),fade(BACK,.78))
	image_part("nest",INSET,dst)
	ln(16.,6.,62.,6.,BRONZE,8.)
	ln(17.,5.,60.,5.,SNOW,2.6)
	txt("上月    约 1.5 mm",50.,39.,23,NIB,"bold")
	if marked:
		for uv in POINTS:
			var p=(uv-INSET.position)/INSET.size*dst.size
			circle(p.x,p.y,10.5,SIGN,2.3)
		ln(9.,187.,344.,187.,fade(GRAPHITE,.28),1.4)
	restore()
	if marked:compare(at+Vector2(.0,188.*z).rotated(rot),span,station,rot)

# The same transparent tab appears under the hand, on the journal page,
# in the photographed record and on the two-month comparison.
func leaf(centre,angle,scale2,hot=false,settled=true,number=false):
	place(centre,angle,scale2)
	var rim=SIGN if hot or settled else INKED
	var thin=[Vector2(-136,-65),Vector2(117,-65),Vector2(137,-45),Vector2(137,70),Vector2(-136,70)]
	var shadow=PackedVector2Array()
	for d in thin:shadow.append(d+Vector2(4,8))
	poly(shadow,fade(BACK,.11 if settled else .25))
	poly(thin,fade(Color("fff2cd"),.88 if settled else .61))
	outline(thin,fade(rim,.93),1.6)
	ln(-135.,-63.,112.,-63.,SNOW,2.)
	var pts=[Vector2(-95.,-1.),Vector2(95.,-.0)]
	path([Vector2(-125.,16.),Vector2(-95,-1),Vector2(-75,-11),Vector2(-18,-13),Vector2(-13,-1),Vector2(.0,3.),Vector2(10,-1.),Vector2(18,-12.),Vector2(44,-11.),Vector2(95,.0),Vector2(126.,12.)],fade(INKED,.86),2.6)
	ln(-95.,-26.,95.,-26.,rim,1.5)
	for a in pts:
		g.draw_line(a,a-Vector2(0.,35.),rim,1.4,true)
		disc(a.x,a.y,6.,rim)
		circle(a.x,a.y,8.,SNOW,1.2)
	center("三号接头    /    旧足距",-133.,47.,266.,19,SIGN,"bold")
	poly([Vector2(117,-65),Vector2(137,-45),Vector2(117,-45)],BRONZE)
	var pull=[Vector2(-33,-65),Vector2(-28,-88),Vector2(32,-88),Vector2(36,-65)]
	poly(pull,rim)
	ln(-15,-76,18,-76,PALE,1.8)
	if number:center("09  /  1.5 mm",-137.,-110.,274.,20,GRAPHITE,"mono")
	restore()
