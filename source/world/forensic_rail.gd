extends "res://world/binder.gd"
# Coordinates measured in the two receiving bay cels. Contact prints
# pivot about the edge that remains in the custody rail.
const SPAN=Vector2(1860.,846.)
const CERAMIC=Color("bacce7")
const ENAMEL=Color("334c83")
const LAPIS=Color("152852")
const GLAZE=Color("a1dcfc")
const BRASS=Color("f0b563")
const HANDS=[Rect2(4,1,825,938),Rect2(843,1,824,938)]

func fix(p,r):
	return r.position+p/SPAN*r.size

func contact_print(art,src,quad,c):
	var tex=g.tex(art)
	if not tex:return
	var uv=PackedVector2Array()
	var low=src.position
	var high=src.end
	for a in [low,Vector2(high.x,low.y),high,Vector2(low.x,high.y)]:uv.append(a/tex.get_size())
	g.draw_polygon(PackedVector2Array(quad),PackedColorArray([c]),uv,tex)

func chairside(r,awake,c):
	g.draw_set_transform(r.position,0.,r.size/SPAN)
	for j in range(2):
		var height=105.-13.*j
		var width=78.-10.*j
		var x=1091.+103.*j
		var y=466.
		var u=Vector2(width,0.)
		var v=Vector2(-13.-awake*6.,-height-awake*3.)
		var a=Vector2(x,y)
		var quad=[a+v,a+v+u,a+u,a]
		var q=PackedVector2Array()
		for pt in quad:q.append(pt+Vector2(2.5,-.6))
		poly(q,ENAMEL*c)
		contact_print("fingerprint22",HANDS[j],quad,c*Color("becfef").lerp(Color.WHITE,.86*awake))
		outline(quad,GLAZE*c,2.5)
		path([quad[0]+u*.48,quad[0],quad[0]-v*.43],PULP*c,1.2)
		# A polarising leaf suppresses the flare as the hand nears it.
		var h=a+v*.12
		poly([h+u*.09,h+u*.22,a+v+u*.93,a+v+u*.81],fade(GLAZE*c,.32-.29*awake))
		poly([h,h+u*.06,a+v+u*.77,a+v+u*.70],fade(SNOW*c,.21-.2*awake))
		path([a+Vector2(2.,-8.),a+Vector2(3.,0.),a+u+Vector2(-3.,0.),a+u+Vector2(-2.,-8.)],ENAMEL*c,4.3)
		ln(x+6,y-1,x+width-5,y-1,BRASS*c,2.)
		var dot=a+u*.5+Vector2(0,-6.)
		for k in range(1+j):
			disc(dot.x+(k-j*.5)*7.,dot.y,2.45,BRASS*c)
	restore()

func foldout(r,awake,c):
	# A fold-out held by its spine identifies the earlier photograph.
	# The narrow strip still visible below it is the custody stub.
	var hinge=Vector2(950.,525.)
	var right=fix(hinge,r)
	var sc=r.size/SPAN
	g.draw_set_transform(right,0.,sc)
	edge(-24.,-42.,31.,91.,6.,ENAMEL*c,LAPIS*c)
	edge(-20.,-37.,25.,80.,4.,CERAMIC*c)
	for i in 3: ln(-18,28.+i*4.,1,28.+i*4.,ENAMEL*c,1.3)
	edge(-13.,-49.,14.,86.,5.,BRASS*c,LAPIS*c)
	edge(-14.,-39.,17.,70.,6.,LAPIS*c,GLAZE*c)
	var ext=113.+awake*19.
	var left=Vector2(-ext,-35.-awake*3.)
	var width=Vector2(ext-8.,-5.+awake*4.)
	var high=Vector2(0.,61.+awake*6.)
	var corners=[left,left+width,left+width+high,left+high]
	var shadow=PackedVector2Array()
	for p in corners:shadow.append(p+Vector2(4.+awake*3.,7.+awake*4.))
	poly(shadow,fade(BACK,.62))
	poly(corners,CERAMIC*c)
	outline(corners,LAPIS*c,2.3)
	var a=left+Vector2(4.,4.)
	var u=width-Vector2(8.,0.)
	var v=high-Vector2(0.,8.)
	contact_print("witness22",Rect2(112,197,1445,573),[a,a+u,a+u+v,a+v],c)
	ln(-ext+3.,-34.-awake*3.,-13.,-39.-awake*2.,PULP*c,1.6)
	ln(-ext+5.,22.,-ext+5.,6.,BRASS*c,2.1)
	edge(-10.,-19.,13.,38.,4.,BRASS*c,LAPIS*c)
	var latch=Vector2(-3.,1.)
	disc(latch.x,latch.y,4.5,ENAMEL*c)
	disc(latch.x,latch.y,2.,GLAZE*c)
	restore()

func shoe(r,awake,c):
	g.draw_set_transform(r.position,0.,r.size/SPAN)
	# A transparent cover constrains a cradle by its two flanks.
	# The right heel is closest to the thumb lever.
	var a=Vector2(171.,539.)
	var points=[a,Vector2(201,472),Vector2(316,472),Vector2(348,539)]
	poly(points,LAPIS*c)
	var q=Vector2(256.,537.)
	var span=Vector2(57.,.0)
	var rise=Vector2(-1.,-57.-awake*9.)
	var pt=q-span
	var screen=[pt+rise,pt+2.*span+rise,pt+2.*span,pt]
	poly(screen,BACK*c)
	contact_print("tidestep22",Rect2(7,71,1659,803),screen,c*Color("c9dcff").lerp(Color.WHITE,awake*.92))
	outline(screen,GLAZE*c,1.2)
	var crown=[Vector2(158.,542),Vector2(194.,464),Vector2(321.,464),Vector2(357.,542)]
	for i in [0,2]:
		var w=Vector2(8. if i==0 else -8.,.0)
		poly([crown[i],crown[i+1],crown[i+1]+w,crown[i]+w],ENAMEL*c)
	poly([crown[0],crown[1],Vector2(222,464),Vector2(184,542)],fade(GLAZE*c,.38))
	poly([Vector2(186,541),Vector2(224,465),Vector2(234,465),Vector2(196,541)],fade(GLAZE*c,.16))
	poly([Vector2(198,541),Vector2(235,465),Vector2(240,465),Vector2(203,541)],fade(GLAZE*c,.29))
	outline(crown,ENAMEL*c,3.4)
	path(crown,PULP*c,1.4)
	ln(160,540,354,540,GLAZE*c,2.1)
	var p=Vector2(318.,506.)
	disc(p.x,p.y,11.,LAPIS*c)
	circle(p.x,p.y,10.,GLAZE*c,1.1)
	disc(p.x,p.y,7.5,BRASS*c)
	disc(p.x-3.9+awake*2.2,p.y-1.,6.3,LAPIS*c)
	ln(205.,465.,289.,465.,GLAZE*c,1.4)
	restore()

func cabinet(r,awake,c):
	# Drawer stays sealed. Only its contact-copy viewer pivots, clear
	# of the identification plate and the amber status light.
	g.draw_set_transform(r.position,0.,r.size/SPAN)
	edge(417.,534.,111.,39.,11.,LAPIS*c,ENAMEL*c)
	center("B-114",418.,561.,108.,23,LIT*c,"mono")
	ln(436.,572.,509.,572.,GLAZE*c,1.34)
	var x=538.
	var height=44.+awake*33.
	var u=Vector2(136.,0.)
	var a=Vector2(x,565.)
	var q=Vector2(-2.-awake*7.,-height)
	var at=[a+q,a+q+u,a+u,a]
	var edge_pts=PackedVector2Array()
	for p in at:edge_pts.append(p+Vector2(-5.,6.+awake*5.))
	poly(edge_pts,fade(BACK,.67))
	poly([at[1],at[1]+Vector2(4.,6.),at[2]+Vector2(4.,5.),at[2]],LAPIS*c)
	contact_print("lightdock22",Rect2(.0,.0,1672.,941.),at,c*Color("9ab2ed").lerp(Color.WHITE,awake))
	outline(at,CERAMIC*c,1.5)
	path([at[0]+u*.27,at[0],at[0]-q*.68],GLAZE*c,2.1)
	# The copy never protrudes from the rim. It becomes legible when
	# light can pass the louvres in the raised position.
	if awake>.03:
		var top=a+u*.076+q*.731
		var right0=u*.57
		var low=-q*.47
		var pts=[top,top+right0,top+right0+low,top+low]
		contact_print("bodycg",Rect2(0.,0.,1672.,941.),pts,fade(c,smoothstep(.13,.93,awake)))
		outline(pts,GLAZE*c,1.15)
	for n in 2:
		var p=a+u*(.087+n*.82)
		edge(p.x-9.,564.,18.,7.,2.,ENAMEL*c,LAPIS*c)
		ln(p.x-6.,564.,p.x+6.,564.,BRASS*c,1.5)
	edge(606.,550.,26.,21.,6.,BRASS*c,LAPIS*c)
	for j in 3:ln(613.+j*5.,554.,613.+j*5.,566.,UMBER*c,1.7)
	for j in 3:
		var y=544.+j*9.
		ln(700.,y,803.,y,ENAMEL*c,2.)
		var start=713.+j*15.
		ln(start,y,start+33.,y,GLAZE*c,1.6)
	restore()

const OUTER=[Vector2(375,456),Vector2(369,467),Vector2(366,488),Vector2(370,510),Vector2(383,530),Vector2(399,541),Vector2(424,548),Vector2(452,551),Vector2(480,548),Vector2(505,540),Vector2(523,526),Vector2(536,506),Vector2(540,484),Vector2(535,464),Vector2(529,456)]
const INNER=[Vector2(383,457),Vector2(385,468),Vector2(389,482),Vector2(396,496),Vector2(404,505),Vector2(415,513),Vector2(431,519),Vector2(452,522),Vector2(473,519),Vector2(490,513),Vector2(502,505),Vector2(512,494),Vector2(519,480),Vector2(522,466),Vector2(522,457)]
const OUT_UV=[Vector2(440,178),Vector2(381,269),Vector2(333,393),Vector2(353,527),Vector2(419,648),Vector2(488,726),Vector2(654,795),Vector2(837,825),Vector2(1012,795),Vector2(1174,731),Vector2(1272,628),Vector2(1328,525),Vector2(1334,410),Vector2(1285,263),Vector2(1229,171)]
const IN_UV=[Vector2(564,180),Vector2(544,272),Vector2(533,389),Vector2(564,478),Vector2(613,544),Vector2(664,590),Vector2(746,623),Vector2(837,637),Vector2(937,619),Vector2(1014,584),Vector2(1080,520),Vector2(1117,473),Vector2(1131,401),Vector2(1118,270),Vector2(1097,173)]

func cradle(r,awake,c):
	g.draw_set_transform(r.position,0.,r.size/SPAN)
	# The seams and all three chips belong to the pad texture. This
	# end-on view is narrower than the overhead case photograph.
	var tex=g.tex("cradle22")
	var sz=tex.get_size()
	var pigment=c*Color("c3d5ff").lerp(Color.WHITE,awake)
	for i in range(OUTER.size()-1):
		var face=PackedVector2Array([OUTER[i],INNER[i],INNER[i+1],OUTER[i+1]])
		var uv=PackedVector2Array([OUT_UV[i]/sz,IN_UV[i]/sz,IN_UV[i+1]/sz,OUT_UV[i+1]/sz])
		g.draw_polygon(face,PackedColorArray([pigment]),uv,tex)
	path(OUTER,Color("0c1333")*c,1.9)
	path(INNER,Color("100c25")*c,1.8)
	path([Vector2(387,479),Vector2(394,494),Vector2(404,505),Vector2(415,513)],Color("b58c78")*c,1.)
	# Draw the scan rail and its stop on the rigid shell. An operator
	# can only touch the brass tab below the lining.
	var deck=PackedVector2Array()
	for i in range(OUTER.size()):
		var n=(OUTER[i]-INNER[i]).normalized()
		deck.append(OUTER[i]+n*7.)
	path(deck,LAPIS*c,5.1)
	path(deck,GLAZE*c,1.6)
	edge(431.,557.,47.,12.,5.,LAPIS*c,CERAMIC*c)
	edge(439.,558.,31.,9.,3.,BRASS*c)
	for i in 3:ln(449.+5*i,559.,449.+5*i,566.,UMBER*c,1.3)
	var centre=Vector2(354.,497.).lerp(Vector2(385.,441.),awake)
	var eye=centre+Vector2(21.,12.)
	g.draw_line(centre,eye,LAPIS*c,8.,true)
	g.draw_line(centre,eye,BRASS*c,4.6,true)
	disc(eye.x,eye.y,10.,LAPIS*c)
	circle(eye.x,eye.y,9.,BRASS*c,2.3)
	disc(eye.x,eye.y,6.,ENAMEL*c)
	disc(eye.x-1.,eye.y-1.,2.,GLAZE*c)
	edge(centre.x-7.,centre.y-7.,14.,14.,3.,ENAMEL*c,CERAMIC*c)
	disc(centre.x,centre.y,3.6,BRASS*c)
	restore()

func show(area,index,shade=Color.WHITE):
	var rig=g.stage.puppet
	var name=""
	var amount=.0
	if g.cfg.motion and rig and rig.inspection:
		name=rig.intent
		amount=smoothstep(.38,.79,rig.action)
	if index==0:
		chairside(area,amount if name=="inspect_palm" else .0,shade)
		cabinet(area,smoothstep(.61,1.02,rig.action) if name=="inspect_body" else .0,shade)
	if index==1:cradle(area,smoothstep(.51,.92,rig.action) if name=="inspect_chair" else .0,shade)
	if index==2:
		shoe(area,amount if name=="inspect_boots" else .0,shade)
		foldout(area,amount if name=="inspect_seal" else .0,shade)
