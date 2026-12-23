extends "res://ui/ink.gd"
# Anonymous reference intervals. Units are ten-thousandths of the
# 87Sr/86Sr ratio. The four ranges are game data, not measurements of a
# real locality. One shared scale drives the instrument and the report.
const LOW=7060
const HIGH=7180
const SAMPLE=7120
const SOURCES=[[7066,7102],[7095,7128],[7134,7172],[7115,7156]]
const NAMES=["甲","乙","丙","丁"]
const SCREEN=Color("0e203a")

func solution():
	var result=0
	for k in SOURCES.size():
		if SOURCES[k][0]<=SAMPLE and SOURCES[k][1]>=SAMPLE:result|=1<<k
	return result

func check(t):
	var choice=int(t.get("water25",0))
	if choice==0:return "点右侧水样条，选出所有包含牙样读数的区间。"
	for k in 4:
		if choice & (1<<k) and not (solution() & (1<<k)):
			var edge="右端还没到" if SOURCES[k][1]<SAMPLE else "左端已经超过"
			return "%s 组的%s牙样刻线。再点这组就能取消。"%[NAMES[k],edge]
	if choice!=solution():return "还有其他水样也包含这个读数。沿着竖线从头找一遍。"
	return ""

func unit(n):
	return "%.4f"%(float(n)/10000.)

func table(x,y,w,h,marked=-1,shade=Color.WHITE):
	var full=marked>=0
	var width=w-(285 if full else 89)
	var offset=x+(71. if full else 62.)
	var line_x=offset+width*(SAMPLE-LOW)/(HIGH-LOW)
	var first=y+(.256 if full else .33)*h
	var pitch=(y+h-first)/4.
	var font=22 if full else 17
	txt("锶同位素比值" if full else "水样对照",x,y+font, font,PAPER*shade,"bold")
	right("旧牙样    "+unit(SAMPLE),x+195,y+font,w-195,font,SUN*shade,"bold")
	for tick in 7:
		var px=offset+tick*width/6.
		ln(px,first-5.,px,first+4*pitch-3,fade(AZURE25*shade,.16),1.)
		if tick%3==0:
			center("%.3f"%((LOW+tick*20)/10000.),px-46,first-8.,92.,18 if full else 14,(SUN if tick==3 else PALE)*shade,"mono")
	for j in 4:
		var row=first+j*pitch
		var mid=row+.5*pitch
		var over_=false
		var has_=full and (marked & (1<<j))!=0
		if full:
			over_=hit("writ:sr"+str(j),x-16.,row,w+32,pitch-1.)
			if has_ or over_:rect(x-11,row+2,w+22,pitch-4,fade(AZURE25,.16 if has_ else .065))
		var a=offset+width*(SOURCES[j][0]-LOW)/(HIGH-LOW)
		var z=offset+width*(SOURCES[j][1]-LOW)/(HIGH-LOW)
		var color=(SUN if has_ else LIT if over_ else MINT)*shade
		if full:
			circle(x+6.,mid,9.,color,1.6)
			if has_:disc(x+6.,mid,5.,color)
			right(unit(SOURCES[j][0])+" – "+unit(SOURCES[j][1]),x+w-205,mid+7.,205,20,color,"mono")
		txt(NAMES[j],x+27 if full else x+5.,mid+.34*font,font,color,"bold")
		ln(a,mid,z,mid,color,7.5 if full else 4.)
		for px in [a,z]:ln(px,mid-9.,px,mid+9.,color,2.5)
	ln(line_x,first-2,line_x,y+h+2,SUN*shade,2.1)
	dia(line_x,first+2,5.,SUN*shade)
	
const AZURE25=Color("92d6ff")
func desk(t):
	rect(785,211,789,399,SCREEN)
	corner(805,228,743,356,fade(MINT,.56),16,1.8)
	table(836.,254.,679.,255.,int(t.get("water25",0)))
	fit("选出所有与竖线相交的色带。",840.,563.,433.,23,LIT,"bold")
	pill("writ:glass","翻查旧件",1317.,523.,190.,52.)

func demo(age):
	var dt=fposmod(age,8.4) if g.cfg.motion else 7.6
	rect(0,75,W,730,fade(DEEP,.97))
	txt("试一试    /    读一张比值图",200,210,34,PAPER,"heading")
	pill("writ:close","回到临检台",1170.,166.,216.,57.,true)
	txt("练习样本　0.710",202.,282.,24,SUN,"bold")
	for j in 2:
		var cy=361.+j*91.
		var active_=j==0 and dt>2.
		var col=SUN if active_ else MINT
		var a=442.+313.*j
		var z=752.+368.*j
		circle(281.,cy,12.,col,1.9)
		if active_:disc(281.,cy,7.,col)
		ln(a,cy,z,cy,col,8.)
		right(["0.708 – 0.711","0.711 – 0.715"][j],1131.,cy+7.,245.,21,col,"mono")
	ln(648.,308.,648.,502.,SUN,2.)
	dia(648.,309.,7.,SUN)
	var point=Vector2(649.,362.).lerp(Vector2(281.,362.),smoothstep(.64,2.,dt))
	if dt>3.5:point=Vector2(361,614).lerp(Vector2(1090,614),smoothstep(3.96,5.88,dt))
	circle(point.x,point.y,22.,PAPER,2.6)
	txt("水样的测量范围",403,623,26,PAPER,"serif")
	circle(361,614,11.,MINT,2.)
	ln(649,614,1022,614,LINE,1.8)
	txt("由检查得出",1126,622,25,MINT,"bold")
	circle(1090.,614.,13.,MINT,2.)
	if dt>5.88:disc(1090,614,7.,MINT)
	center("先点所有横穿竖线的色带，再给左边每一句话归类。练习不计入报告。",119,731,1362,24,PAPER)

