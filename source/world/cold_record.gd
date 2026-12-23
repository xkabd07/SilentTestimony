extends RefCounted
# Immutable positions measured from the two plates, in their native 1672 x 941
# coordinates. Source rows, notebook and inspector use the very same geometry.
const SIZE=Vector2(1672.,941.)
const LOCUS=[Vector2(404.,388.),Vector2(1260.,423.),Vector2(837.,744.)]
const FLAKE=[Vector2(444.,315.),Vector2(1252.,485.),Vector2(932.,736.)]
const SEAT=[195,804,500]
const ORDER=[0,2,1]
const PARTS=["左弧","右弧","下弧"]
const B114=["左上第二磨牙","左无名指中节","左肘与右膝"]
const SURVEY=["齿列","指骨","冷痕"]
const ANCHORS=[Vector2(589.,312.),Vector2(1233.,272.),Vector2(1121.,715.),Vector2(1341.,611.)]
const AXES=[
	[Vector2(365.,383.),Vector2(589.,312.),Vector2(764.,263.)],
	[Vector2(1233.,395.),Vector2(1233.,272.),Vector2(1233.,166.)]]
const PITCH=15
const TOL=12.
const PLATES=["chair","body"]
static func desired(index):
	return posmod(roundi(rad_to_deg((FLAKE[index]-LOCUS[index]).angle())),360)
static func inside(index,degree):
	return absf(wrapf(degree-desired(index),-180.,180.))<=TOL
static func num(x,lo,hi):
	return x is int and x>=lo and x<=hi
static func touched(t):
	if not t is Array or t.size()>3:return false
	for i in t:
		if not num(i,0,2) or t.count(i)!=1:return false
	return true
static func contact(c):
	return c is Array and (c.is_empty() or c==[0] or c==[1] or c==[1,0] or c==[0,1]) and c.all(func(a):return a is int)
static func valid_row(key,item):
	if not item is Array or item.size()!=3 or not num(item[0],0,2):return false
	var i=item[0]
	if key=="chair":
		return num(item[1],0,1000) and item[1]==SEAT[i] and num(item[2],0,359) and inside(i,item[2])
	if not num(item[1],0,1) or not num(item[2],0,1):return false
	if i==2:return item[1]!=item[2]
	return item[1]==1 and item[2]==i
static func valid_log(key,record,taps):
	if not record is Dictionary or record.size()!=3 or record.get("kind")!=key or not touched(record.get("prior")):return false
	var seq=record.prior.duplicate()
	var frames=record.get("frames")
	if not frames is Array or frames.size()>3:return false
	for row in frames:
		if not valid_row(key,row):return false
		seq.append(row[0])
	return touched(seq) and seq==taps
static func check_item(key,e):
	if not e is Dictionary or not e.has("contact_file"):return true
	if key not in PLATES or e.get("chapter")!="001" or e.get("id")!=key:return false
	var f=e.contact_file
	if not f is Dictionary or not f.get("frames") is Array or f.frames.is_empty() or f.frames.size()>3:return false
	if not touched(f.get("prior")):return false
	var order=f.prior.duplicate()
	for frame in f.frames:
		if not valid_row(key,frame):return false
		order.append(frame[0])
	return order.size()==3 and valid_log(key,f,order)
static func documents(s):
	var ledger=s.get("ledger",{})
	if not ledger is Dictionary:return false
	var ev=s.get("ev",{}) if s.get("chapter")=="001" else ledger.get("001",{})
	if not ev is Dictionary:return false
	for key in ev:
		if not check_item(key,ev[key]):return false
	return true
static func valid(s):
	if not s.get("bag") is Dictionary:return true
	var b=s.bag
	var key=b.get("tool","")
	if key not in PLATES:return not b.has("cold") and not b.has("imprints")
	if s.get("chapter")!="001" or not s.get("temp") is Dictionary or s.temp.get("pending")!=key:return false
	if s.get("mode") not in ["bench","talk"]:return false
	if not touched(b.get("tapped")) or not num(b.get("step"),0,0):return false
	if s.mode=="talk" and (s.get("after")!="field" or b.tapped.size()!=3):return false
	if s.get("annex",{})!={}:
		var a=s.annex
		if not a is Dictionary or a.get("id")!=2 or a.get("inside")!=false or a.get("stage")!="field":return false
	if not b.get("note") is String or b.note.length()>512:return false
	if not (b.get("wrong") is int or b.get("wrong") is float) or not is_finite(b.wrong) or b.wrong<.0 or b.wrong>1.46:return false
	if not b.has("cold"):return not b.has("imprints") # Original read-only positions, no synthetic camera settings.
	if not valid_log(key,b.get("imprints"),b.tapped):return false
	var c=b.cold
	if not c is Dictionary:return false
	if key=="chair":return c.size()==2 and num(c.get("u"),0,1000) and num(c.get("turn"),0,359)
	if c.size()!=3 or not num(c.get("zone"),-1,2) or not num(c.get("slot"),0,2) or not contact(c.get("pair")):return false
	if c.zone not in [0,1] and c.slot!=0:return false
	if c.zone>=0 and c.zone in b.tapped:return false
	if c.zone!=2 and not c.pair.is_empty():return false
	return true
static func prepare(b):
	if b.has("cold"):return
	b.imprints={"kind":b.tool,"prior":b.tapped.duplicate(),"frames":[]}
	b.cold={"u":5,"turn":180} if b.tool=="chair" else {"zone":-1,"slot":0,"pair":[]}
	b.note=""
static func record(b,row):
	if row[0] in b.tapped or not valid_row(b.tool,row):return false
	b.tapped.append(row[0])
	b.imprints.frames.append(row.duplicate())
	b.note=""
	b.wrong=.0
	return true
static func attach(s,e):
	var b=s.bag
	if s.mode!="bench" or e.id not in PLATES or e.id!=b.get("tool","") or s.temp.get("pending","")!=e.id:return
	if b.tapped.size()==3 and b.has("imprints") and not b.imprints.frames.is_empty() and valid_log(e.id,b.imprints,b.tapped):
		e.contact_file=b.imprints.duplicate(true)
static func itinerary(e):
	if not check_item(e.id,e) or not e.has("contact_file"):return ""
	var out=PackedStringArray()
	for row in e.contact_file.frames:
		out.append((PARTS if e.id=="chair" else SURVEY)[row[0]])
	return ("续验    /    " if not e.contact_file.prior.is_empty() else "查验顺序    /    ")+"    ›    ".join(out)
