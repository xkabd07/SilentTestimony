extends "res://world/binder.gd"
# The sleeve continues through the right edge of the frame. The nib rides on
# the actual ink stroke. Lines with no pressure are pen lifts and leave no ink.
const NIB_PT=Vector2(113.,545.)
const GRAPHITE=Color("3e3848")
const GLYPH={
	"0":[[6,0,3,1,1,5,1,13,3,16,7,16,10,12,10,4,8,1,6,0]],
	"1":[[1,5,6,0,6,16],[2,16,10,16]],
	"2":[[0,3,2,1,6,0,9,1,10,4,9,7,1,15,0,16,11,16]],
	"3":[[1,1,9,0,5,7,8,7,10,9,10,12,7,16,2,16,0,14]],
	"4":[[7,0,0,10,11,10],[8,4,8,16]],
	"5":[[10,0,2,0,1,7,6,6,9,7,10,10,9,14,6,16,2,16,0,14]],
	"6":[[9,0,6,1,2,5,0,10,1,14,4,16,8,15,10,11,8,8,5,7,1,10]],
	"7":[[0,1,10,0,4,16],[3,7,9,7]],
	"8":[[6,7,2,4,3,1,6,0,9,1,9,4,1,11,1,14,4,16,8,16,10,13,9,10,6,7]],
	"9":[[9,6,8,1,5,0,2,1,0,5,1,8,5,9,9,6,8,12,5,16,3,16]],
	"B":[[1,1,1,16],[0,1,6,0,9,1,10,4,7,7,2,8,7,7,11,9,11,13,7,16,1,16]],
	"C":[[10,3,8,0,3,1,0,5,0,13,3,16,7,16,10,13]],
	".":[[4,15,4,16,5,15,4,15]],":":[[3,4,4,5],[3,13,4,14]],"-":[[0,8,10,8]],
	"/":[[9,0,0,17]],"±":[[0,6,11,6],[5,1,5,12],[0,15,11,15]],
	"~":[[0,9,4,6,8,8,11,6]],"m":[[0,7,0,16,1,9,3,7,5,8,5,16,6,9,8,7,10,8,10,16]]}
var lines=[]
var base=Vector2.ZERO
var scale2=1.
var total=.0
var stages=[]
var ink_key=""
var held=Vector2.ZERO
var hover=.0
var archive=false

func segment(a,b,c,weight=.0):
	var d=a.distance_to(b)
	if d<.001:return
	# Lifting over the page is quicker than writing.
	var cost=clampf(d*.39,6.,77.) if weight==.0 else d
	lines.append([a,b,c,weight,total,cost])
	total+=cost

func stroke(seq,col=GRAPHITE,style=1.):
	if not lines.is_empty():segment(lines.back()[1],seq[0],col)
	for i in range(1,seq.size()):
		var d=seq[i]-seq[i-1]
		var w=(1.54+.39*d.normalized().y+.17*sin(i*.7+seq[0].x))*style
		segment(seq[i-1],seq[i],col,w)

func put(s,p,f=1.55):
	var x=p.x
	for i in s.length():
		var a=s[i]
		var sh=sin(x*.42)*.59
		for pts in GLYPH.get(a,[]):
			var v=[]
			for j in range(0,pts.size(),2):
				var y=float(pts[j+1])
				v.append(Vector2(x+f*(pts[j]+.095*(16.-y)),p.y+f*y+sh))
			stroke(v,GRAPHITE,clampf(f*.72,.83,1.29))
		x+=f*(7.6 if a in [".",":"] else 13.9)
	return x

func annotate(first,second):
	lines.clear()
	stages.clear()
	total=.0
	put("11842.10.13",Vector2(682.,207.),1.89)
	put("03",Vector2(1036.,207.),1.89)
	stroke([Vector2(1038,249),Vector2(1092,248),Vector2(1102,245)])
	stages.append(total)
	put("%.2f / %.2f"%[first,second],Vector2(687.,304.),1.72)
	put("~ %.1f ± 0.1 mm"%[.5*(first+second)],Vector2(689.,372.),2.04)
	put("%.2f"%absf(first-second),Vector2(1031.,304.),1.65)
	stages.append(total)
	# Marks designate a span of residential pipe, not a fictitious pressure
	# observed at the leaking joint. The neighbourhood reading is not supplied.
	stroke([Vector2(688,486),Vector2(688,459),Vector2(723,459),Vector2(723,485)])
	for j in 2:
		var p=Vector2(699.+j*13.,487.)
		stroke([p+Vector2(0,-3),p+Vector2(4,0),p+Vector2(0,4),p+Vector2(-4,0),p+Vector2(0,-3)])
	stroke([Vector2(746,474),Vector2(766,474),Vector2(790,471),Vector2(873,471)],GRAPHITE,1.14)
	stroke([Vector2(747,464),Vector2(747,485)])
	stroke([Vector2(875,462),Vector2(875,484)])
	stages.append(total)
	put("B-114",Vector2(690.,277.),2.38)
	put("04:40",Vector2(957.,277.),2.28)
	stages.append(total)

func hand(tip,angle2,up):
	var pos=base+tip*scale2
	var arm=Vector2.ONE*scale2*.66
	var size2=g.tex("leafwrite20").get_size()
	g.draw_set_transform(pos+Vector2(6.+up*11.,7.+up*10.)*scale2,angle2,arm)
	draw_tex("leafwrite20",-NIB_PT.x,-NIB_PT.y,size2.x,size2.y,Color(.26,.17,.26,.24-.08*up))
	g.draw_set_transform(pos-Vector2(.0,up*8.)*scale2,angle2,arm)
	draw_tex("leafwrite20",-NIB_PT.x,-NIB_PT.y,size2.x,size2.y)
	restore()

func original_margin(at,sc):
	if g.shell.panel!="picture" and g.optics.Print.has_leaf(g.s):
		g.optics.sheets.leaf(at+Vector2(395.,312.)*sc,.0,.938*sc,false,true,true)
		g.draw_set_transform(at,.0,Vector2.ONE*sc)
		return
	# Last month's two old pressure marks on a different, already used page.
	var arc1=[]
	for i in 59:
		var u=i/58.
		var y=273.+54.*pow(2.*u-1.,2.)+16.*exp(-pow((u-.55)*13.,2.))
		arc1.append(Vector2(285.+u*253.,y))
	path(arc1,fade(GRAPHITE,.71),1.5)
	for i in [16,47]:
		var dot=arc1[i]
		disc(dot.x,dot.y,3.7,GRAPHITE)
		ln(dot.x,dot.y,dot.x,235.,fade(GRAPHITE,.65),1.3)
	ln(arc1[16].x,244.,arc1[47].x,244.,GRAPHITE,1.4)
	txt("09  /  1.5 mm",325.,210.,17,fade(GRAPHITE,.78),"mono")

func draw_log(line,t,age,review):
	archive=review
	var a=[1.98,2.02] if archive or g.s.is_empty() else g.s.get("flags",{}).get("001.gauge",[1.98,2.02])
	if not a is Array or a.size()!=2:a=[1.98,2.02]
	var key=str(a)
	if key!=ink_key:
		annotate(a[0],a[1])
		ink_key=key
	var receipt=line>=7
	if receipt and g.cfg.motion and t>3.06:
		close_book(t-3.06)
		return
	var tracking=g.cfg.motion
	var end=stages[3] if receipt else stages[0] if line==0 else stages[2]
	var start=stages[2] if receipt else .0 if line==0 else stages[0]
	var duration=2.07 if receipt else 2.43 if line==0 else 3.22
	var warmup=.39 if line==1 else .11
	var f=clampf((t-warmup)/duration,.0,1.) if tracking else 1.
	var cursor=lerpf(start,end,f)
	var lift=smoothstep(duration+warmup,duration+warmup+.54,t) if tracking else 1.
	if line==0:lift=.0
	var turn=smoothstep(.0,4.71,age) if tracking else 1.
	# No wrist cutout. The shot opens only once the hand has left the page.
	var view_width=1035.+turn*39.+lift*(110. if line!=0 else .0)
	scale2=W/view_width
	var top=58. if receipt else lerpf(44.,74.,turn)
	var rightedge=1188.+turn*19.+lift*111.
	base=-Vector2(rightedge-view_width,top)*scale2
	g.draw_set_transform(base,.0,Vector2.ONE*scale2)
	draw_tex("waterleaf20",0,0,1672,941)
	if not receipt:
		original_margin(base,scale2)
		if line>0:
			txt("读差",1030.,291.,15,fade(GRAPHITE,.72),"serif")
			if cursor>=stages[1]:txt("住区管段",905.,482.,20,fade(GRAPHITE,.86),"serif")
	var lo=stages[2] if receipt else .0
	held=Vector2(688.,247.)
	hover=.0
	for row in lines:
		if row[4]<lo:continue
		if row[4]>=end:break
		var q=clampf((cursor-row[4])/row[5],0.,1.)
		held=row[0].lerp(row[1],q)
		if row[3]>.0:
			if q>.0:path([row[0],held],row[2],row[3])
		else:hover=sin(q*PI)
		if q<1.:break
	restore()
	if lift<1. and g.has_tex("leafwrite20"):
		var out=held+Vector2(612.*lift,-30.*lift+lift*lift*96.)
		if line==0:
			hover=smoothstep(2.54,2.79,t)
			out+=Vector2(4.,-8.)*hover
		elif line==1 and t<warmup:
			var q=smoothstep(.0,warmup,t)
			# Lift the wrist above the first line and find the next margin.
			out=Vector2(1106.,237.).lerp(out,q)-Vector2(.0,68.*sin(q*PI))
			hover=1.-q
		elif receipt and t<.11:out+=Vector2(87.,-22.)*(1.-smoothstep(.0,.11,t))
		var rad=.013*sin(17.*t)-.04*cos(2.38*t)+.026*hover
		hand(out,rad,clampf(hover+lift,.0,1.))
	if receipt and tracking and t>2.94:rect(0,0,W,H,fade(BACK,smoothstep(2.94,3.06,t)))

# The same nib and roller as the opened drawer. Use their outline in the
# original cel as a rigid piece. The red band crosses the pen, then settles.
const LEAF=[[851,731],[870,728],[898,710],[926,696],[946,691],[963,690],[986,694],[1007,702],[1040,722],[1069,737],[1095,742],[1145,728],[1186,722],[1213,722],[1240,727],[1266,736],[1296,753],[1312,764],[1334,773],[1352,788],[1371,817],[1367,827],[1349,838],[1325,844],[1305,843],[1282,838],[1264,830],[1237,817],[1206,807],[1179,803],[1130,800],[1072,802],[1015,804],[989,804],[970,800],[953,793],[935,781],[915,766],[890,750],[869,736]]
var shell=PackedVector2Array()
var uv=PackedVector2Array()
func cache_shell():
	if shell.is_empty():
		for q in LEAF:
			var p=Vector2(q[0],q[1])
			shell.append(p-Vector2(851.,731.))
			uv.append(p/Vector2(1672.,941.))
func close_book(t):
	cache_shell()
	var cam=1.+.05*smoothstep(.0,1.42,t)
	var shift=Vector2(836,467)*(1.-cam)
	var sc=W/1672.*cam
	var anchor=shift*(W/1672.)
	g.draw_set_transform(anchor,0.,Vector2.ONE*sc)
	draw_tex("lidleaf20",0,0,1672,941)
	var u=smoothstep(.04,.83,t)
	var rebound=sin(maxf(.0,t-.73)*28.)*exp(-12.*maxf(.0,t-.73))
	var tip=Vector2(1091.,423.).lerp(Vector2(607.,545.),u)+Vector2(7.,.0)*rebound
	var a=-.478+.04*u
	var sz=1.27
	var at=anchor+tip*sc
	var scale3=Vector2.ONE*sz*sc
	var portrait=g.tex("nest")
	g.draw_set_transform(at+Vector2(7,16)*sc,a,scale3)
	g.draw_polygon(shell,PackedColorArray([Color(.04,.03,.14,.65)]),uv,portrait)
	g.draw_set_transform(at,a,scale3)
	g.draw_polygon(shell,PackedColorArray([Color.WHITE]),uv,portrait)
	outline(shell,Color("140e26"),2.)
	g.draw_set_transform(anchor,0.,Vector2.ONE*sc)
	# Top and bottom of the strap stay fixed. The small offset is a change
	# in depth as the collector rides under the band.
	var rise=(sin(u*PI)*6.+3.*u+rebound*4.)
	var pts=PackedVector2Array()
	var tape_uv=PackedVector2Array()
	for xy in [[1048,188],[1131,188],[1146,354],[1154,473],[1168,614],[1083,614],[1072,473],[1062,354]]:
		var p=Vector2(xy[0],xy[1])
		pts.append(p-Vector2(.0,rise if p.y in [354.,473.] else .0))
		tape_uv.append(p/Vector2(1672.,941.))
	g.draw_polygon(pts,PackedColorArray([Color.WHITE]),tape_uv,g.tex("lidleaf20"))
	ln(1068,327.-rise,1078,480.-rise,fade(Color("ffcf8a"),.48*u),2.5)
	var retreat=smoothstep(.85,1.35,t)
	if retreat<1.:
		var pad=tip+(Vector2(484.,84.)*sz).rotated(a)+Vector2(581.*retreat,-9.-115.*sin(PI*retreat))
		var p0=anchor+pad*sc
		var sl=Vector2.ONE*.378*sc
		g.draw_set_transform(p0+Vector2(13.,17.)*sc,.07,sl)
		draw_tex("leafpush20",-107,-717,1774,887,Color(.085,.067,.15,.32))
		g.draw_set_transform(p0,.07-.16*retreat,sl)
		draw_tex("leafpush20",-107,-717,1774,887)
	restore()
	if t<.17:rect(0,0,W,H,fade(BACK,1.-smoothstep(.0,.17,t)))

# A small on-set version of the same closed book. Both shots from the lane
# and the room use these carrier corners; no second pen on the counter.
func cover_xy(x,y):
	var k=(y-99.)/594.
	var u=(x-472.)/865.
	return Vector2(lerpf(1118.,1126.,k)+u*lerpf(99.,126.,k),436.+k*50.)

func on_shelf(r,c):
	cache_shell()
	var sc=r.size/Vector2(1859.,846.)
	g.draw_set_transform(r.position,.0,sc)
	var points=PackedVector2Array()
	var mapped=PackedVector2Array()
	for xy in [[476,119],[1321,120],[1350,668],[447,671]]:
		points.append(cover_xy(xy[0],xy[1]))
		mapped.append(Vector2(xy[0]/1672.,xy[1]/941.))
	g.draw_polygon(points,PackedColorArray([c]),mapped,g.tex("lidleaf20"))
	var top=PackedVector2Array()
	for off in shell:
		var k=Vector2(607.,545.)+(off*1.27).rotated(-.438)
		top.append(cover_xy(k.x,k.y))
	g.draw_polygon(top,PackedColorArray([c]),uv,g.tex("nest"))
	var band=PackedVector2Array()
	var tex1=PackedVector2Array()
	for xy in [[1054,193],[1131,193],[1163,521],[1073,521]]:
		band.append(cover_xy(xy[0],xy[1]))
		tex1.append(Vector2(xy[0]/1672.,xy[1]/941.))
	g.draw_polygon(band,PackedColorArray([c]),tex1,g.tex("lidleaf20"))
	restore()
