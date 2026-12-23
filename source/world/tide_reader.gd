extends "res://world/binder.gd"
# True-scale positions in the two registered window drawings. Both clamping
# shoes join the metal runner at y=616, behind the player's work.
const Y=[318.,431.]
const L=268.
const R=1332.
const WIDTH=1502.
const M=800.
const PITCH=209.
const FILE="W–7–0311–442"
const HONEY=Color("fff0ce")
const BLUE=Color("173456")
const NIGHT=Color("0d1c3e")
const CYAN=Color("86d7e8")
const JADE3=Color("075455")
const VIOLET=Color("302842")
const SUPPORT=["成立当月","七年复验","十四年复验","第三轮申请"]
const PROBE=[-35.,-21.,-7.,-77.,49.] # month spacing is fourteen units, January at -77.

# The bevel collapses with the tab. A constant inset would invert the
# narrow end of the quad during the last few frames at 30 Hz.
static func lip(j:float,y:float,w:float):
	var rim=j-minf(1.,w*.10)
	return PackedVector2Array([Vector2(rim,y-38.),Vector2(j-w*.238,y-38.),Vector2(j-w*.51,y+37.),Vector2(rim,y+37.)])

func carriage(archive=false):
	var now=clock()
	g.stage.layer.through_glass(now,Color("deedff") if not archive else Color("97acc7"))
	gradient(.0,.0,W,182.,fade(BACK,.77),fade(BACK,.0))
	gradient(.0,594.,W,84.,fade(NIGHT,.0),fade(BACK,.78))
	gradient(.0,678.,W,183.,fade(BACK,.78),fade(BACK,.97))
	rect(.0,861.,W,39.,fade(BACK,.97))
	if archive:
		fit("返程车窗    /    夹轨对读",78.,61.,935.,30,PAPER,"heading")
		pill("back","返回手册",1311.,30.,201.,54.)
	else:
		gradient(0.,72.,416.,76.,fade(BACK,.86),fade(BACK,.0),true)
		gradient(1184.,72.,416.,76.,fade(BACK,.0),fade(BACK,.91),true)
		fit("随行阅具    /    只读副本",100.,119.,313.,18,LIT,"bold")
		right(FILE,1063.,120.,419.,20,HONEY,"mono")

func foot(x,y,hue,distance):
	ln(x-62.,y,x+62.,y,fade(BACK,.61),5.8)
	for i in 3:
		var k=x-43.+43.*i
		ln(k,y-2.,k+6.,y-2.,fade(hue,.72+distance*.22),2.13)

func uniform_film(y,top,offset):
	var dy=49.
	var a=y-dy
	var b=y+dy
	var u=Color("174569") if top else Color("f7e4ba")
	var v=Color("0d2046") if top else Color("e4c38f")
	var edge=Color("e6fffe") if top else Color("fffae4")
	poly([Vector2(219.,a+16.),Vector2(307.,a),Vector2(1293.,a),Vector2(1382.,a+16.),Vector2(1382.,b-16.),Vector2(1293.,b),Vector2(307.,b),Vector2(219.,b-16.)],u)
	gradient(293.,a,1014.,dy*2.,u,v)
	gradient(294.,a,1012.,14.,fade(edge,.31),fade(edge,.0))
	gradient(294.,b-14.,1012.,14.,fade(NIGHT,.0),fade(NIGHT,.35))
	ln(293.,a+1.,1307.,a+1.,fade(edge,.86),2.)
	ln(293.,a+3.,1307.,a+3.,fade(NIGHT,.6),1.2)
	ln(292.,b-2.,1308.,b-2.,fade(edge,.74),1.2)
	ln(292.,b+1.,1308.,b+1.,NIGHT,2.15)
	for i in 57:
		var x=298.+fposmod(i*19.+offset,1064.)
		if x>1302.:continue
		var yy=a+7. if top else b-10.
		ln(x,yy,x+6.,yy,fade(NIGHT,.52),3.65)
		ln(x,yy+2.22,x+6.,yy+2.22,fade(edge,.75),1.2)

func pad(n,x,y,hot,top,tag,linked,app,light,flap):
	var shade=SUN if hot else LIT if light else PALE
	var ink=JADE3 if linked else VIOLET
	var line=shade if top else ink
	var pressable=not top and n==3
	if hot:
		var tint=Color("71c1be") if top else Color("fffcbe")
		gradient(x-96.,y-36.,192.,72.,fade(tint,.0),fade(tint,.32))
	var notch=x+PROBE[n]
	if top:
		var nam="写入 %02d"%(n+1)
		fit(nam,x-77.,y-11.,95.,17,shade,"bold")
		for t in 4:
			var xx=x+23.+t*14.
			dia(xx,y-17.,4.,shade,light)
		fit(g.bench.LOGS[n],x-92.,y+24.,184.,23 if not light else 25,HONEY if light or hot else PAPER,"mono",0)
	elif pressable:
		var opened=smoothstep(.0,1.,flap)
		var reach=(1.-opened)*138.
		if opened>.51:
			fit("第三轮   /   待办",x-92.,y-10.,184.,18,VERMILION,"bold",0)
			fit("尚无签收",x-90.,y+22.,180.,22,VERMILION,"heading",0)
			ln(x+65.,y+30.,x+79.,y+14.,VERMILION,2.5)
		else:
			fit("第三轮申请",x-93.,y-11.,180.,19,VIOLET,"bold",0)
			fit("11842",x-84.,y+22.,158.,22,VIOLET,"mono",0)
		if reach>2.:
			var j=x+90.
			var w=minf(136.,reach)
			poly([Vector2(j,y-38.),Vector2(j-w*.31,y-38.),Vector2(j-w*.67,y+37.),Vector2(j,y+37.)],fade(NIGHT,.26))
			poly(lip(j,y,w),Color("fbeacc"))
			ln(j-w*.238,y-38.,j-w*.51,y+37.,BRONZE,minf(w*.3,1.56))
			if w>6.:dia(j-w*.19,y,minf(w*.115,5.),VERMILION)
	else:
		fit(SUPPORT[n],x-85.,y-12.,160.,18,ink,"bold",0)
		fit(g.bench.LOGS[n],x-96.,y+23.,192.,23 if not light else 25,ink,"mono",0)
		var ink2=JADE3 if linked else Color("94302d")
		var p=Vector2(x+70.,y-18.)
		circle(p.x,p.y,15.5,ink2,1.81)
		circle(p.x,p.y,12.5,fade(ink2,.74),1.)
		center("收",p.x-17.,p.y+5.,34.,15,ink2,"bold")
	if not pressable:
		var yo=1. if top else -1.
		var h=y+yo*48.
		for k in 12:
			var dx=x-77.+14.*k
			ln(dx,h-yo*1.9,dx,h-yo*(6.6 if k%3==0 else 4.7),fade(line,.46),1.16)
		var wedge=[Vector2(notch-6.,h-yo*3.),Vector2(notch,h+yo*8.85),Vector2(notch+6.,h-yo*3.)]
		poly(wedge,MINT if top else JADE3)
		path(wedge,Color("fcf1c2") if not top else CYAN,1.28)
	if light or hot:
		ln(x-92.,y-34.,x-92.,y+31.,line,2.1)
		ln(x+92.,y-34.,x+92.,y+31.,line,2.1)
	if linked or app:
		var clip=Color("d87533") if app else Color("edbd72")
		var xx=x-90.
		var dy=1. if top else -1.
		var yy=y-41.*dy
		poly([Vector2(xx-6.,yy),Vector2(xx+6.,yy),Vector2(xx+6.,yy+32.*dy),Vector2(xx,yy+26.*dy),Vector2(xx-6.,yy+32.*dy)],clip)
		ln(xx-5.,yy,xx+5.,yy,HONEY,1.87)
		if linked:optic_mark(Vector2(xx,yy+12.*dy),7.1,JADE3,true)
		elif app:dia(xx,yy+13.*dy,4.2,HONEY,false)
	if app:fit("查",x-100.,y+26.,31.,16,SUN,"bold",0)

func tape(d,b,i,loc,dock,archive=false):
	var z=b.roll22
	var top=i==0
	var k=5-i
	var hump=sin(dock*PI)
	var y=Y[i]
	uniform_film(y,top,-loc*PITCH)
	var p=clampi(roundi(loc),0,k-1)
	for n in range(-3,k+3):
		var xx=M+PITCH*(float(n)-loc)
		if xx<L-119. or xx>R+119.:continue
		var end=xx+PITCH*.5
		if end>L+2. and end<R-2.:
			ln(end,y-24.,end,y+24.,fade(CYAN if top else UMBER,.36),1.23)
			for a in [-31.,31.]:dia(end,y+a,2.4,CYAN if top else UMBER)
		if xx<L+80. or xx>R-80.:continue
		if n<0 or n>=k:
			var ink=fade(CYAN,.49) if top else fade(UMBER,.61)
			for q in range(16):
				var x=xx-84.+q*10.
				ln(x,y+21.,x+16.,y-21.,fade(ink,.23),1.5)
			if n in [-1,k]:center(("卷首" if n<0 else "卷尾"),xx-88.,y+6.,176.,18,ink,"heading")
			continue
		var tag="wr:"+("top:" if top else "base:")+str(n)
		var hot=hit(tag,xx-98.,y-47.,196.,94.,not archive and dock>.965)
		var marked=str(n) in b.placed
		var app=top and n in b.track
		var opened=d.flap if not archive else 1.
		pad(n,xx,y,hot,top,tag,marked,app,n==p,opened)
	var width=116.
	gradient(248.,y-47.,width,94.,fade(NIGHT,.86),fade(NIGHT,.0),true)
	gradient(1352.-width,y-47.,width,94.,fade(NIGHT,.0),fade(NIGHT,.86),true)
	var a=sin(clock()*.69)*398.
	gradient(756.+a,y-46.,51.,91.,fade(PAPER,.0),fade(PAPER,.07),true)
	gradient(807.+a,y-46.,76.,91.,fade(PAPER,.07),fade(PAPER,.0),true)

func register_gate(u,l,top,lower,pulse,fail,pending):
	var gap=374.5
	var trigger=1.-minf(1.,absf(top-u)*2.+absf(lower-l)*2.)
	var offset=fail*sin(fail*PI*5.)*6.
	var color=SUN if u!=l or pending else LENS
	if fail>.0:color=RED
	for y in [258.,490.]:
		var e=1. if y<300. else -1.
		var rim=Vector2(M+offset,y)
		poly([rim+Vector2(-13.,-6.*e),rim+Vector2(.0,8.*e),rim+Vector2(13.,-6.*e)],NIGHT)
		poly([rim+Vector2(-10.,-7.*e),rim+Vector2(.0,4.*e),rim+Vector2(10.,-7.*e)],color)
	for j in [-1,1]:
		var q=M+j*105.+offset
		for y in [259.,490.]:
			var e=1. if y<300. else -1.
			path([Vector2(q-25.*j,y),Vector2(q,y),Vector2(q,y+28.*e)],NIGHT,5.3)
			path([Vector2(q-24.*j,y),Vector2(q,y),Vector2(q,y+27.*e)],color,2.17)
	if not pending and trigger>.6:
		var q1=M+PROBE[u]
		var q2=M+PROBE[l]
		if u==l:
			dia(q1,gap,4.+pulse*7.,PAPER,false)
		else:
			ln(q1,gap,q2,gap,fade(color,.74),1.8)
			for a in [q1,q2]:disc(a,gap,2.07,color)

func housing(d,b,archive=false):
	var z=b.roll22
	var dock=1. if archive else d.dock
	var gate=.0 if archive else d.gate
	var delta=1.-smoothstep(.0,.76,dock)
	var bounce=sin(maxf(.0,dock-.76)/.24*PI)*5.8 if dock>.76 else .0
	var y0=324.*delta+bounce
	var active=not archive and dock>.965
	var at=[float(z.at[0]),float(z.at[1])] if archive else d.wheels
	var hover1=hit("wr:filter",56.,240.,155.,328.,active)
	var hover2=hit("wr:lock",1387.,284.,153.,286.,active)
	for q in [538.,1062.]:foot(q,618.,BRONZE,dock)
	var panel=Rect2(49.,-105.,WIDTH,955.)
	place(Vector2(4.,4.+y0))
	draw_tex("wakeclip22",panel.position.x,panel.position.y,WIDTH,panel.size.y,Color(.018,.041,.134,.66-.33*delta))
	place(Vector2(.0,y0))
	var x0=271.
	var width=1058.
	gradient(x0,188.,width,326.,Color(.023,.058,.14,.88),Color(.043,.089,.181,.77))
	for i in 2:tape(d,b,i,at[i],dock,archive)
	draw_tex("wakeclip22",panel.position.x,panel.position.y,WIDTH,panel.size.y)
	var top=clampi(roundi(at[0]),0,4)
	var low=clampi(roundi(at[1]),0,3)
	register_gate(top,low,at[0],at[1],.0 if archive else d.pulse,.0 if archive else d.fail,low==3)
	var active_row=-1 if archive else d.axis
	for i in 2:
		var col=LIT if i==0 else HONEY
		var y=231. if i==0 else 506.
		var ty=y-(4. if not i else 2.)
		var active_col=col if i==active_row else PALE
		if i==active_row:dia(362.,ty-5.,5.5,col)
		fit("上卷  ·  写入摘要" if not i else "下卷  ·  签收副本",381.,ty,231.,19,active_col,"bold")
		right("每笔四字节     /     共五笔" if not i else "已核    %d    /    3"%b.placed.size(),990.,ty,232.,18,active_col,"bold")
		for j in 2:
			var x=316. if j==0 else 1282.
			var p=clampi(roundi(at[i]),0,4-i)
			var free=p>0 if j==0 else p<4-i
			var hot=hit("wr:next:"+str(i*2+j),x-34.,ty-27.,68.,48.,free and active)
			arrow(x,ty-6.,SUN if hot else col if free else fade(DIM,.36),1.24,j==0)
	var focus=z.lens>=0
	var filt=d.slide if d.hand=="wr:filter" and not archive else 1. if focus else .0
	var push=d.slide if d.hand=="wr:lock" and not archive else sin(gate*PI*.86)
	if push>.0:
		# The lever is carried on the inside of the bronze side track.
		var dy=push*21.
		var pos=Vector2(1454.,371.)
		poly([pos+Vector2(-22.,-58.),pos+Vector2(38.,-51.),pos+Vector2(15.,51.),pos+Vector2(-38.,47.)],NIGHT)
		image_part("wakeclip22",Rect2(1520.,412.,86.,106.),Rect2(1414.-dy*.34,313.+dy,77.,108.))
	if hover1 or filt>.0:
		var r=Vector2(132.,346.)
		path([r+Vector2(-31.,17.),r+Vector2(2.,18.),r+Vector2(21.,3.)],fade(NIGHT,.68),6.)
		path([r+Vector2(-31.,17.),r+Vector2(2.,18.),r+Vector2(21.,3.)],LIT,2.2)
		var x=275.+filt*1048.
		gradient(257.,263.,x-245.,104.,fade(LENS,.025),fade(LENS,.186),true)
		if filt>.008 and filt<.99:ln(x,271.,x,366.,LENS,2.12)
	if hover2:
		var x=1444.-6.*push
		path([Vector2(x-17.,471.),Vector2(x-4.,485.),Vector2(x+13.,471.)],SUN,3.14)
	gradient(39.,517.,226.,54.,fade(NIGHT,.85),fade(NIGHT,.71),true)
	gradient(1340.,517.,232.,54.,fade(NIGHT,.71),fade(NIGHT,.85),true)
	ln(100.,526.,206.,526.,CYAN,1.6)
	center("收回蓝片" if z.lens>=0 else "蓝片对照",60.,557.,195.,19,LIT if hover1 or focus else PAPER,"bold")
	ln(1397.,526.,1503.,526.,SUN,1.6)
	var title="试扣"
	if low==3:
		if not z.opened:title="揭开折层"
		elif top>=3 and b.placed.size()==3:title="撤下待查扣" if top in b.track else "扣作待查"
	if not archive:center(title,1354.,557.,188.,20,SUN if hover2 else HONEY,"bold")
	else:center("复查",1354.,557.,188.,20,SUN,"bold")
	restore()

func guidance(z,b):
	var u=z.at[0]
	var l=z.at[1]
	if z.lens!=-1:return "蓝片对照    /    "+g.bench.LOGS[u]
	if l==3 and not z.opened:return "第三轮复验    /    折层尚未打开"
	if b.track.size()==2:return "两条无签收写入    /    经手人待查"
	if b.placed.size()==3:return "核对余项    /    已留 %d 枚待查扣"%b.track.size()
	return "核对年月    /    立约与复验"

func scope_text(z,b):
	var u=z.at[0]
	var l=z.at[1]
	if z.lens!=-1:
		return [
			"成立当月有签章。摘要只给出年月，不能再往下填入某一天。",
			"距立约约七年。有正式复验签收。摘要没有经办人的名字。",
			"第二次复验已经签收。下一轮就算递交了申请，也得另找签章。",
			"乔氏齿科的收据也在一月九日。日期相同，尚不能证明写入发生在门诊。",
			"末笔在 13:07:12。三份报告也在这一秒出单，都取自 P–7。要分清先后，还得找原始记录。"][u]
	if l==3 and not z.opened:return "第三轮到了该复验的年份。压下右侧铜舌，看清折层里有没有收讫的章。"
	if b.track.size()==2:return "一月九日与十月六日没有相应签收。蓝片可对照已有物证。谁在场、谁发起，分开查。"
	if b.placed.size()==3:
		if not z.opened:return "下卷还有一处折层。拨到第三轮申请，看看底下有没有签收。"
		if l!=3:return "下卷移回卷尾空位，上卷拨到没有铜扣的写入，再用铜舌给它留个待查记号。"
		if u<3:return "这笔有签收。向左拨动上卷，检查没有铜扣的写入。"
		return "上卷还有两笔找不到相应签收。用右边的铜舌逐一标为待查。再压一次能取下标记。"
	if l==3:return "末端只见申请，空位留待下一次签收。先对清前面的三枚章。"
	if u==l and str(u) not in b.placed:return "月份齿合上了。再核对年份，按右侧铜舌给这一对加扣。"
	if u==l:return "这对已经扣好。拨另一组年月到中间。"
	return "把同年同月的两笔拨到中央。上卷有四个字节位，下卷看圆形签收章。按右边的铜舌试扣。"

func show(d,b):
	carriage()
	housing(d,b)
	draw_hand(d)
	var z=b.roll22
	var u=z.at[0]
	fit(guidance(z,b),105.,692.,880.,26,HONEY if z.lens<0 else LIT,"heading")
	fit("末次    13:07:12" if u==4 else "第 %02d 笔    /    "%(u+1)+g.bench.LOGS[u],1071.,691.,421.,21,PALE,"mono",1)
	para(scope_text(z,b),106.,743.,1326.,23,32,PAPER,"ui",2)
	var prompt="拨动或点按两卷        ↑ ↓  选卷      ← →  拨卷      F  铜舌      R  蓝片"
	if g.pad_active:prompt="↑ ↓  选卷      ← →  拨卷      X  铜舌      RB  蓝片      A  保留"
	bottom(prompt,104.,1120.)

func draw_hand(d):
	if not g.cfg.motion or d.elbow<=.002 or d.pose=="":return
	var held=d.pose=="hook"
	var id="wakepress22" if held else "wakehand22"
	var touch=Vector2(465.,194.) if held else Vector2(449.,37.)
	var k=smoothstep(.0,1.,d.elbow)
	var away=1.-k
	var anchor=d.contact_point
	var a=d.grip_angle-.097*away
	var r=.411 if held else .382
	var short=(1670.-touch.y)*cos(a)-absf(sin(a))*321.
	r=maxf(r,(910.-anchor.y)/short)+.025*away
	var center=anchor+Vector2(187.-160.*d.grip_angle,764.)*away
	var screen=Vector2(941.,1672.)*r
	place(center+Vector2(8.+17.*away,13.+21.*away),a,r)
	draw_tex(id,-touch.x,-touch.y,941.,1672.,Color(.015,.023,.086,.48-.22*away))
	place(center,a,r)
	draw_tex(id,-touch.x,-touch.y,941.,1672.)
	restore()
	gradient(.0,634.,W,48.,fade(BACK,.0),fade(BACK,.81*k))
	gradient(.0,682.,W,218.,fade(BACK,.81*k),fade(BACK,.97*k))

func icon(area):
	# This is an archive miniature. It has no collision, evidence writeback
	# or reference to the hand and spool positions in a live investigation.
	var k=minf(area.size.x/1672.,area.size.y/794.)
	var pivot=area.get_center()
	place(pivot,.0,k)
	rect(-573.,-162.,1146.,271.,NIGHT)
	for i in 2:
		var y=-49.+i*108.
		rect(-613.,y-48.,1226.,96.,BLUE if i==0 else HONEY)
		for j in 5:
			var x=-424.+212.*j
			var text=g.bench.LOGS[j] if i==0 else "已签收" if j<3 else "待查"
			var color=(PAPER if j<3 else SUN) if i==0 else (SEA if j<3 else VERMILION)
			center(text,x-98.,y+11.,196.,26 if i==0 else 32,color,"mono" if not i else "heading")
			if j<4:ln(x+106.,y-28.,x+106.,y+28.,fade(color,.6),2.)
	draw_tex("wakeclip22",-836.,-470.,1672.,941.)
	restore()

func read(d,n,v):
	carriage(true)
	var b={"roll22":{"at":[n,mini(n,3)],"opened":true,"lens":n},"placed":{"0":"0","1":"1","2":"2"},"track":[3,4]}
	housing(d,b,true)
	for k in 5:
		var x=168.+k*253.
		var hot=hit("wr:read:"+str(k),x-35.,629.,221.,61.)
		var col=SUN if hot else LIT if n==k else PALE
		fit(g.bench.LOGS[k],x,671.,177.,20,col,"mono",0)
		if n==k:ln(x,683.,x+176.,683.,col,1.73)
	para(scope_text(b.roll22,b),118.,747.,1362.,23,35,PAPER,"ui",2)
	var short="旧档未记录核对顺序。" if v.past else "签收核对顺序    %02d  ›  %02d  ›  %02d"%[v.links[0]+1,v.links[1]+1,v.links[2]+1]
	fit(short,118.,843.,698.,20,HONEY,"bold")
	var check="当时用过蓝片" if n in v.look else "蓝片复查    /    不改原始标记"
	right(check,794.,842.,670.,20,LIT,"bold")
