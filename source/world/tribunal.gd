extends "res://world/assay_shared.gd"
# A court reader projects two different custody sources onto a lacquered
# backing. It cannot change the original or infer a subject from colour.
const KEYS=["signed","init","actual"]
const CELLS=[Rect2(31,27,695,663),Rect2(788,22,592,670),Rect2(1466,59,686,594)]
const NAMES=["原簿阅窗","回执叶夹","双份原档"]
const TONES=[Color("ffae86"),Color("edefb8"),Color("90ede7")]
const SLIPS=["留存改动原簿","分别留存两页","分列实物来源"]
const REDGOLD=Color("e4a475")
const HUSH=Color("2a1628")
const COAL=Color("220e1e")
const LACQUER=Color("630f29")
const MOSS=Color("155857")
const CARMINE=Color("9f283a")
const COLONY=Color("13224c")
const ROUGE=Color("cc6c62")
const MIST=Color("fdeac9")
const BRAND=Color("ffdfa0")
const POLE=Vector2(451.,471.)
const WHEEL=160.
const AXIS=Vector2(415.,619.)
const BASE=Vector2(562.,437.)

func index(k):return KEYS.find(k)

func icon(i,p,span,angle=.0,tint_=Color.WHITE):
	var cell=CELLS[i]
	var size=cell.size*(span/maxf(cell.size.x,cell.size.y))
	var offset=Vector2(-.49,-.49)
	if i==0:offset=Vector2(-.486,-.503)
	if i==1:offset=Vector2(-.41,-.893)
	place(p,angle)
	image_part("votiveledger",cell,Rect2(offset*size,size),tint_)
	restore()

func room(r,sec):
	var f=r.size.x/1859.
	var night=Color("cbd0e5")
	var a=r.position+Vector2(335.,438.)*f
	var b=r.position+Vector2(901.,506.)*f
	var c=r.position+Vector2(1512.,442.)*f
	var data=g.s.ev
	for j in 3:
		var done=data.has(KEYS[j])
		var p=[a,b,c][j]
		var span=[152.,158.,184.][j]*f
		g.draw_set_transform(Vector2(p.x,a.y+68.*f),.0,Vector2(1.,.135))
		disc(.0,.0,span*.52,fade(BACK,.56))
		restore()
		var angle=0.
		if j==0 and done:angle=1.57
		if j==1:angle=.32 if done else -.16
		icon(j,p,span,angle,night if done else Color.WHITE)
		if done:
			var q=Vector2(p.x,b.y+16.*f)
			g.draw_arc(q,9.*f,.0,TAU,19,MINT,2.5*f,true)
			path([q+Vector2(-4,0)*f,q+Vector2(-1,3)*f,q+Vector2(6,-4)*f],MOSS,1.9*f)
	if g.cfg.motion:
		for i in 9:
			var x=908.+fposmod((i*103.+sec*13.7),861.)
			var y=185.+sin(sec*.61+i*11.62)*5.
			if absf(x-1075.)<27. or absf(x-1447.)<36. or absf(x-1293.)<33.:continue
			var q=r.position+Vector2(x,y)*f
			ln(q.x,q.y,q.x+21.*f,q.y-2.*f,fade(SNOW,.61+.29*sin(sec*1.4+i)),1.55*f)

func draw(d):
	var b=g.s.bag
	var k=d.key()
	var i=index(k)
	var tone=TONES[i]
	var e=g.stage.spot_from_id(k)
	var n=d.ORDER[k].size()
	var info=d.NOTE[k][b.step]
	env("charterdesk")
	gradient(0,0,1600,178,fade(BACK,.79),fade(BACK,.0))
	# Leave the judge's thermos and its three white dents legible against the
	# next reading field. It is never a control or an extra piece of evidence.
	gradient(1002.,111.,140.,663.,fade(COLONY,.0),fade(COLONY,.93),true)
	rect(1142.,111.,458.,663.,fade(COLONY,.93))
	gradient(1099.,68.,501.,43.,fade(BACK,.0),fade(COLONY,.76))
	gradient(1099.,774.,501.,52.,fade(COLONY,.87),fade(BACK,.0))
	var xx=1137.
	fit(e.source,xx,191.,338.,21,tone,"bold")
	right("%d/%d"%[mini(b.step+1,n),n],1461.,191.,66.,18,OPAL,"mono")
	for f in n:
		ln(xx+79.*f*5./n,218.,xx+79.*(f+1)*5./n-6.,218.,PAPER if f==b.step else tone if f<b.step else LINE,2.5)
	fit(info[0],xx,278.,393.,30,PAPER,"heading")
	para(info[1],xx,334.,396.,21,34,OPAL,"ui",4)
	ln(xx,467.,1523.,467.,fade(tone,.47),1.5)
	if b.assay.explain:para(d.LEARN[k],xx,509.,393.,19,30,LIT,"ui",6)
	else:para(info[2],xx,509.,390.,20,34,tone,"ui",5)
	if hit("aq:learn",xx,691.,395.,59.) or b.assay.explain:ln(xx,747.,1519.,747.,MINT,2.)
	dia(xx+9.,720.,6.,tone,b.assay.explain)
	txt("收起注释" if b.assay.explain else ["改动簿和快照的区别","发起与应答","同号与同一实体"][i],xx+27.,728.,20,LIT,"bold")
	match i:
		0:ring(d,b)
		1:leaves(d,b)
		2:readers(d,b)
	if b.note=="":fit("已分列保全。返回桌边可继续核对其他原件。" if d.ready() else "随器件的形状拖动，或点按操作部位。键盘与手柄可用方向键选择。",244.,844.,965.,19,PALE)

func id_arc(p,start_,end_,rad):
	var q=p+Vector2.from_angle(end_)*rad
	g.draw_arc(p,rad,start_,end_,36,BRAND,2.,true)
	var unit=Vector2.from_angle(end_)
	var tangent=unit.orthogonal()
	path([q+(unit+1.3*tangent)*9.,q,q+(-unit+1.3*tangent)*9.],BRAND,2.2)

func label_plate(x,y,w,word,c):
	edge(x,y,w,43.,10.,fade(c,.9),BRONZE)
	center(word,x,y+28.,w,18,MIST,"bold")

func ring(d,b):
	var u=d.blend("unseal")
	var join=d.blend("marshal")
	var step=b.step
	if step==0 or u<.987:
		var p=POLE
		g.draw_arc(p,219.,-.35,5.23,89,BRONZE,2.8,true)
		for i in range(13):
			var ray=Vector2.from_angle(i*PI/24.)
			var q=p+ray*233.
			var z=q+ray*(16. if i%3==0 else 8.)
			ln(q.x,q.y,z.x,z.y,MIST,1.86)
		icon(0,p,428.,PI*.5*u)
		var tab=p+Vector2.from_angle(PI*.5*u)*WHEEL
		if step==0:
			hit("aq:centre",337.,373.,198.,196.)
			inspection_mark("aq:unseal",tab,53.,MINT,false)
			if u<.85:id_arc(p,PI*.5*u+.055,PI*.5,253.)
		fit("托管中心",739.,371.,212.,26,MIST,"heading")
		fit("具名原簿",739.,413.,212.,22,MIST,"bold")
		ln(740.,447.,933.,447.,REDGOLD,1.8)
		fit("阅件窗",739.,494.,232.,21,OPAL)
		fit("原封保留",739.,535.,221.,20,OPAL)
		return
	if step==1 or join<.988:
		var p=Vector2(453.,460.)
		var q=p+Vector2(213.*(1.-join),.0)
		for i in 2:
			var base=p if i==0 else q
			place(base,.0)
			var start=PI*.5 if i==0 else -PI*.5
			var fill_=CARMINE if i==0 else COLONY
			var cap=[]
			for j in range(53):cap.append(Vector2.from_angle(start+PI*j/52.)*185.)
			poly(cap,fill_)
			g.draw_arc(Vector2.ZERO,181.,start,start+PI,64,BRONZE,7.,true)
			g.draw_arc(Vector2.ZERO,156.,start,start+PI,64,MIST,1.7,true)
			for j in range(24):
				var v=Vector2.from_angle(start+(j+.5)*PI/24.)
				var z=v*(168. if j%3==0 else 162.)
				ln(v.x*159.,v.y*159.,z.x,z.y,BRAND,2.)
			for j in range(5):
				var x=-8. if i==0 else .0
				var y=-139.+65.*j
				var offset=[14.,23.,8.,27.,15.][j]
				if i==0:edge(x-3.,y,11.+offset,24.,4.,MIST,BRONZE)
				else:edge(x-1.,y,offset+2.,24.,4.,HUSH,BRONZE)
			var dx=-93. if i==0 else 93.
			center("托管" if i==0 else "锚检",dx-56.,-7.,112.,25,MIST,"heading")
			center("出库" if i==0 else "入站",dx-56.,37.,112.,21,OPAL)
			restore()
		# The white gasket inserts into the dark cut after the lower layer.
		for j in range(5):
			var ext=[14.,23.,8.,27.,15.][j]
			edge(p.x-10.,p.y-139.+65.*j,10.+ext,24.,4.,MIST,BRONZE)
		var grip=q+Vector2(171.,0.)
		peg(grip.x,grip.y,19.)
		if step==1:
			hit("aq:single",p.x-165.,p.y-121.,146.,244.)
			inspection_mark("aq:marshal",grip,48.,SUN,false)
			sweep_arrow(grip+Vector2(-31.,-38.),grip+Vector2(-190.,-38.),MINT)
		center("两处分别出件     /     收发事务索引",146.,694.,815.,20,MIST,"bold")
		return
	var slide=d.blend("putative")
	# Field order remains identical during uncovering. One plate physically
	# obscures the executor until the user uncovers it.
	icon(0,Vector2(256.,418.),213.,PI*.5)
	edge(365.,261.,605.,418.,30,MIST,BRONZE)
	center("托管出库     ×     锚检入站",382.,306.,575.,22,INK2,"bold")
	center("11842.01.09   04:11",382.,349.,575.,23,CARMINE,"mono")
	ln(392.,369.,941.,369.,EMBOSS,2.)
	for i in 2:
		var x=411.+274.*i
		center("改前" if i==0 else "提交后",x,409.,223.,20,INK2,"bold")
		center("0.700" if i==0 else "0.020",x,464.,223.,39,MOSS if i==0 else CARMINE,"mono")
		if step==2:
			if hit("aq:oldvalue" if i==0 else "aq:value",x,382.,224.,105.):corner(x,382.,224.,105.,MOSS,16.)
		if step>2 and i==1:ln(x+37.,483.,x+187.,483.,CARMINE,3.)
	path([Vector2(630,441),Vector2(673,441),Vector2(660,427)],INK,2.2)
	ln(673.,441.,660.,455.,INK,2.2)
	fit("执行者",410.,609.,119.,21,INK2,"bold")
	fit("陆原-续存-03",579.,612.,298.,29,CARMINE,"bold")
	var y=532.-slide*33.
	var size=113.-slide*68.
	edge(394.,y,547.,size,13.,COLONY,BRONZE)
	txt("展示名",423.,y+size*.5+8.,21,MIST,"bold")
	txt("陆原",587.,y+size*.5+8.,23,PAPER,"bold")
	var catch_=Vector2(899.,y+size*.5)
	peg(catch_.x,catch_.y,16.)
	if step==3:
		hit("aq:alias",391.,y,398.,size)
		inspection_mark("aq:putative",catch_,40.,MINT,false)
		sweep_arrow(catch_-Vector2(30.,29.),catch_-Vector2(30.,127.))
	if step==4:
		hit("aq:other",395.,482.,550.,65.)
		if hit("aq:maker",406.,558.,520.,89.) or g.cfg.help:corner(406.,558.,520.,89.,MOSS,16.)
	if step==5:stamp_oval(Vector2(899.,608.),"验",CARMINE)
	center("原簿阅窗    /    修改留痕",136.,712.,828.,19,MIST,"bold")

func leaves(d,b):
	var u=d.blend("fanout")
	var t=d.blend("counter")
	var step=b.step
	if step==0 or u<.98:
		var p=AXIS
		icon(1,p,412.,-.38+.57*u)
		var edge_=p+Vector2(188.,-231.).rotated(-.38+.57*u)
		if step==0:
			hit("aq:axle",p.x-58.,p.y-49.,111.,105.)
			inspection_mark("aq:fanout",edge_,52.,BRAND,false)
			sweep_arrow(edge_+Vector2(25.,-47.),edge_+Vector2(190.,-24.),MINT)
		label_plate(690.,433.,220.,"十月六日",LACQUER)
		fit("托管归档  /  本地存根",692.,519.,307.,21,MIST,"bold")
		fit("同轴保管，各自成页",692.,565.,308.,19,OPAL)
		return
	var offset=(1.-t)*112.
	var seam=542.
	for i in 2:
		var x=seam+(-379. if i==0 else .0)
		var y=279.+(offset if i==1 else .0)
		var hue=COLONY if i==0 else MIST
		var ink_=PAPER if i==0 else INK
		var accent=BRAND if i==0 else CARMINE
		var shape=[Vector2(x+23.,y),Vector2(x+353.,y),Vector2(x+379.,y+24.),Vector2(x+379.,y+241.),Vector2(x+352.,y+278.),Vector2(x+190.,y+286.),Vector2(x+95.,y+273.),Vector2(x+5.,y+246.),Vector2(x,y+25.)]
		poly(shape,hue)
		outline(shape,BRONZE,2.1)
		center("托管归档" if i==0 else "本地存根",x+30.,y+46.,323.,20,accent,"bold")
		center("11842.10.06",x+32.,y+89.,318.,23,ink_,"mono")
		ln(x+37.,y+115.,x+338.,y+115.,BRONZE,1.6)
		center("发起预核验" if i==0 else "现场同意",x+26.,y+162.,326.,28,ink_,"heading")
		center("续存零三" if i==0 else "自然人",x+21.,y+205.,331.,24,accent,"bold")
		for j in 6:
			var v=y+26.+j*38.
			var l=[8.,15.,25.,14.,29.,12.][j]
			if i==1:edge(seam-3.,v,l+5.,15.,3.,HUSH,BRONZE)
			else:edge(seam-l-2.,v,l+5.,15.,3.,MIST,BRONZE)
		if i==1 and step==1:
			var peg_=Vector2(x+347.,y+105.)
			peg(peg_.x,peg_.y,17.)
			inspection_mark("aq:counter",peg_,47.,MINT,false)
			sweep_arrow(peg_+Vector2(52.,-6.),peg_+Vector2(52.,-111.),MIST)
			hit("aq:nearby",x+63.,y+51.,226.,54.)
		if step in [2,3]:
			var key=[["firstparty","onsite"],["double","reply"]][step-2][i]
			if hit("aq:"+key,x+50.,y+122.,279.,106.):
				corner(x+46.,y+117.,287.,111.,accent,14.,2.2)
		if step>2+i:stamp_oval(Vector2(x+299.,y+234.),"录",accent)
	for j in 6:
		var y=305.+j*38.
		var l=[8.,15.,25.,14.,29.,12.][j]
		edge(seam-7.,y,l+8.,15.,3.,REDGOLD,BRONZE)
	peg(seam,566.+offset*.5,17.)
	if step>1:
		ln(186.,632.,895.,632.,ROUGE,2.)
		disc(355.,632.,7.,BRAND)
		disc(728.,632.,7.,BRAND)
		center("发起方",226.,678.,259.,20,MIST,"bold")
		center("到场方",596.,678.,259.,20,MIST,"bold")
		path([Vector2(538.,623.),Vector2(557.,632.),Vector2(538.,641.)],BRAND,2.)

func readers(d,b):
	var u=d.blend("bridge")
	var v=d.blend("separate")
	var step=b.step
	# Project the two sealed court readers to separate seats. The index bracket
	# fits over the pair. The forked shapes also work with colour disabled.
	var mid=Vector2(554.,462.+33.*(1.-u))
	var scale_=.595-.105*u
	var right_span=206.*v
	var separation=95.+right_span*.91
	var carrier=CELLS[2]
	var origin=mid-carrier.size*.5*scale_
	for i in 2:
		var side=1. if i==1 else -1.
		var base=mid+Vector2(side*282.,125.)
		place(base,.0)
		g.draw_set_transform(base,.0,Vector2(1.,.235))
		disc(.0,.0,123.,COAL)
		circle(.0,.0,117.,BRONZE,5.)
		circle(.0,.0,103.,MIST,2.2)
		restore()
		var shift=side*right_span*.97
		var sub=Rect2(carrier.position+Vector2(carrier.size.x*.5*i,.0),Vector2(carrier.size.x*.5,carrier.size.y))
		image_part("votiveledger",sub,Rect2(origin+Vector2(shift+sub.size.x*i*scale_,.0),sub.size*scale_))
		var x=mid.x+side*separation
		if step==1:
			if i==0:hit("aq:merged",x-81.,mid.y-114.,164.,223.)
			else:
				var pin=Vector2(x,mid.y+96.)
				inspection_mark("aq:separate",pin,52.,MINT,false)
				sweep_arrow(pin+Vector2(42.,-27.),pin+Vector2(198.,-27.),BRAND)
		if step>1 and v>.91:
			var y=619.
			label_plate(x-142.,y-28.,284.,"事发台接触档" if i==0 else "边境监护原档",COLONY)
			center("陆衡   /   确认" if i==0 else "陆原   /   监护",x-146.,y+59.,292.,22,CHALK,"bold")
			if step in [2,3]:
				var key=[["docksite","second"],["same","clinic"]][step-2][i]
				if hit("aq:"+key,x-112.,mid.y-156.,224.,380.):corner(x-119.,mid.y-154.,238.,307.,MINT,22.,2.6)
			if step>=3+i:stamp_oval(Vector2(x+102.,mid.y-121.),"核",BRAND)
	var handle=Vector2(556.,485.-201.*u)
	var rail=441.+v*344.
	edge(handle.x-rail*.5,handle.y-35.,rail,70.,17.,HUSH,BRONZE)
	ln(handle.x-rail*.5+35.,handle.y,handle.x-146.,handle.y,REDGOLD,2.)
	ln(handle.x+146.,handle.y,handle.x+rail*.5-35.,handle.y,REDGOLD,2.)
	peg(handle.x-rail*.5+17.,handle.y,9.)
	peg(handle.x+rail*.5-17.,handle.y,9.)
	center("陆原     /     同一登记索引",handle.x-158.,handle.y+8.,316.,21,MIST,"bold")
	if step==0:
		hit("aq:prefix",handle.x-141.,handle.y-27.,221.,52.)
		var x=handle.x+rail*.5-17.
		inspection_mark("aq:bridge",Vector2(x,handle.y),41.,MINT,false)
		sweep_arrow(Vector2(x+28.,handle.y-29.),Vector2(x+28.,handle.y-179.),MINT)
	if step>1:
		center("实物分别核验",414.,451.,286.,22,LIT,"bold")
		for i in 2:
			var side=1. if i==1 else -1.
			var x=554.+133.*side
			path([Vector2(x,442.),Vector2(x+32.*side,442.),Vector2(x+18.*side,431.)],BRAND,2.)
			ln(x+32.*side,442.,x+18.*side,453.,BRAND,2.)

