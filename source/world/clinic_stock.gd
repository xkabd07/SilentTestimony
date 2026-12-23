extends RefCounted
# Qiao clinic. A single registered sheet. Reverse from the bottom corner:
# twelve characters and two punctuation marks traced for this object only.
const IMAGE="clinicstock22"
const RAIL=[5.,509.,1075.,1604.]
const NOTE="按旧病历做，边缘角度照原样。"
const START=Vector2(339.,434.)
const PITCH=40.
const CENTRES=[Vector2(440.,447.),Vector2(712.,431.)]
const BOX=[Rect2(327.,398.,218.,125.),Rect2(547.,389.,323.,122.)]
# Pen paths on a 32-unit grid, from pen down to pen lift.
const STROKES=[
# 按
["2 12 6 11 12 9","8 3 7 13 7 26 6 29 2 26","2 21 11 15","19 1 21 5","14 8 12 12","14 8 23 6 30 6 27 11","11 17 21 15 31 14","20 11 15 21 22 23 29 29","26 14 24 19 20 24 14 28 10 29"],
# 旧
["6 5 5 20 5 29","13 6 12 26 12 28","14 6 23 4 28 5 26 25 24 28 22 26","14 15 23 13","13 25 24 24"],
# 病
["17 1 19 5","9 8 20 6 30 5","9 8 8 17 6 24 2 29","3 12 5 16","1 22 7 18","11 12 21 10 30 10","12 17 11 29","12 17 25 15 29 16 28 27 27 30 23 28","21 11 20 18 18 22 14 26","20 19 25 23"],
# 历
["8 7 20 5 29 4","8 7 7 17 5 24 1 29","10 15 21 13 28 13 27 21 24 28 21 29 17 25","19 8 18 16 15 23 9 28"],
# 做
["10 2 7 9 2 16","7 11 6 26 7 30","10 11 18 8","14 4 13 17","10 19 10 26","10 18 17 16 17 23 11 25","23 2 20 9 17 14","22 9 30 7","27 9 25 17 21 25 16 30","20 14 22 20 26 25 31 28"],
# ，
["8 23 9 26 6 30 3 31"],
# 边
["6 4 10 8","3 15 10 13 7 18 9 22 6 25","1 27 6 25 12 26 20 28 31 27","13 11 23 9 28 10 27 18 25 23 21 20","20 3 19 12 16 19 12 23"],
# 缘
["8 2 3 12 9 11","11 7 4 21 10 18","3 28 10 24","16 3 26 2 23 12","15 8 24 7","12 13 21 12 30 11","20 13 15 16 11 17","18 16 22 20 23 26 21 30 17 28","19 17 16 20 12 22","21 20 16 25 10 28","29 14 25 17 22 18","23 17 26 22 31 25"],
# 角
["15 1 11 6 4 12","12 6 21 4 23 4 18 10","9 11 8 19 6 25 2 29","9 11 21 10 27 10 26 25 25 30 21 28","10 16 24 15","9 22 25 21","17 12 16 27"],
# 度
["17 1 19 5","8 8 20 6 30 5","8 8 7 18 5 25 2 29","10 12 22 10 30 10","14 8 14 16 23 15","24 7 22 16","10 20 21 18 26 18 20 24 15 27 7 30","13 21 19 25 25 28 31 29"],
# 照
["5 5 4 20","5 5 12 4 12 17 10 19","5 11 11 10","4 18 11 17","15 5 28 2 27 9 24 11 22 9","20 4 18 9 14 12","16 14 16 21","16 14 27 12 26 19 17 20","7 23 4 29","12 24 13 29","19 23 21 28","25 23 30 27"],
# 原
["8 6 23 4 30 4","8 6 7 17 5 24 2 29","19 6 16 10","12 11 12 19","12 11 24 9 27 9 25 18","13 15 24 13","12 19 25 17","19 19 18 28 17 30 13 27","13 22 8 27","23 22 29 26"],
# 样
["2 12 12 9","8 4 7 29","8 12 5 17 1 22","8 14 12 18","16 4 18 8","27 1 22 8","14 10 23 8 29 8","14 16 27 14","12 22 22 20 31 20","21 9 20 20 20 30"],
# 。
["6 22 3 23 2 26 4 28 7 28 9 25 8 23 6 22"]]
# The cramped final characters have smaller advances. The two marks straddle
# the fold, so keeping registration by panel is important.
const ADV=[0,40,77,119,158,197,217,258,301,343,384,425,466,507]
const JIT=[1,0,-2,1,-1,0,2,-1,0,2,-1,1,0,-2]
const SLOPE=[.12,.08,.10,.14,.06,.12,.09,.10,.13,.09,.14,.10,.08,.09]
static var rails=[]
static func build():
	if not rails.is_empty():return
	for i in STROKES.size():
		for k in STROKES[i].size():
			var stroke=STROKES[i][k].split_floats(" ")
			var pp=PackedVector2Array()
			for j in range(0,stroke.size(),2):
				var y=stroke[j+1]
				var x=(stroke[j]+(15.-y)*SLOPE[i])*1.035+ADV[i]
				pp.append(Vector2(x,y*1.164+JIT[i]-x*.052))
			var a=PackedVector2Array([pp[0]])
			for j in range(1,pp.size()-1):
				var b=pp[j]
				var u=b.lerp(pp[j-1],.22)
				var v=b.lerp(pp[j+1],.22)
				a.append(u)
				a.append((u+2.*b+v)*.25)
				a.append(v)
			a.append(pp[-1])
			rails.append([a,1.84+.16*((i+2*k)%4)])

static func write(ink,p,f=1.,strength=1.,left_edge=-INF):
	build()
	var pigment=Color("182751")
	pigment.a=strength
	for stroke in rails:
		var pts=PackedVector2Array()
		var width=maxf(.91,stroke[1]*f)
		var prev=p+stroke[0][0]*f
		if prev.x>=left_edge:
			pts.append(prev)
			ink.g.draw_circle(prev,width*.52,pigment,true,-1.,true)
		for j in range(1,stroke[0].size()):
			var v=p+f*stroke[0][j]
			if (prev.x>=left_edge)!=(v.x>=left_edge):
				pts.append(prev.lerp(v,(left_edge-prev.x)/(v.x-prev.x)))
				if v.x<left_edge:
					if pts.size()>=2:ink.g.draw_polyline(pts,pigment,width,true)
					pts.clear()
			if v.x>=left_edge:pts.append(v)
			prev=v
		if pts.size()>=2:ink.g.draw_polyline(pts,pigment,width,true)

static func strip(index):
	return Rect2(RAIL[index],21.,RAIL[index+1]-RAIL[index],935.)

static func sheet(ink,area,verso=false,shade=Color.WHITE):
	var tx=ink.g.tex(IMAGE)
	var width=area.size.x/3.
	for j in 3:
		var dest=Rect2(area.position+Vector2(j*width,0),Vector2(width+.12,area.size.y))
		if verso:dest.size.x=-dest.size.x
		ink.g.draw_texture_rect_region(tx,dest,strip(2-j if verso else j),shade,false,true)

static func under(ink,origin,idx,colour,progress=1.):
	var x=3. if idx==0 else 214.
	var n=193. if idx==0 else 296.
	var p=origin+START+Vector2(x,43.-x*.052)
	ink.ln(p.x,p.y,p.x+n*progress,p.y-n*.052*progress,colour,2.3)

static func dock(ink,q,n):
	var c=Color("223346")
	var g=Color("b08352")
	var e=Color("ffdd94")
	var w=Color("eff5ee")
	var p=q+Vector2(8. if n<0 else 758.,92.)
	var rail=p+Vector2(53.*n,3.)
	# Gold intersections on the two feed rails are pressure pads, not charge ports.
	ink.edge(rail.x-10.,rail.y-70.,20.,140.,8.,ink.fade(c,.31))
	ink.edge(rail.x-9.,rail.y-73.,18.,140.,8.,c)
	ink.edge(rail.x-4.,rail.y-69.,8.,131.,3.,g)
	ink.ln(rail.x-1,rail.y-68,rail.x-1,rail.y+58,e,1.7)
	for s in [-1.,1.]:
		var tip=rail+Vector2(-1.*n,57.*s)
		var pts=[p+Vector2(-1.*n,s*4.),p+Vector2(18.*n,s*16.),tip]
		ink.path(pts,c,19.)
		ink.path(pts,g,13.)
		ink.path(pts,w,7.)
		ink.peg(tip.x,tip.y,9.,e)
	ink.disc(p.x,p.y,24.,c)
	ink.circle(p.x,p.y,19.,g,3.)
	ink.disc(p.x,p.y,15.,Color("3c6878"))
	ink.dia(p.x,p.y,10.,Color("bcece0"))
	ink.dia(p.x,p.y,5.5,Color("2e3d4e"))
	ink.ln(p.x-12.,p.y-13.,p.x-4.,p.y-17.,e,1.8)

# A passive enlarging rail held above the *copy*. The physical source remains
# at 1:1 on the sheet. Both regions point to the same registered strokes.
static func detail(ink,o,at,hot,chosen,live=true):
	var q=o+Vector2(75.,74.)
	var back=Color("183048")
	var gild=Color("bd8a50")
	var tint=Color("0c6b74")
	var select=Color("aa4934")
	var selected=chosen if chosen>=0 else hot
	var col=select if chosen>=0 else tint
	var where=clampf((at-START.x)/522.,0.,1.)
	if not live:where=.533
	var left=q.x+31.
	var y=q.y+66.
	ink.ln(q.x+40,q.y+193,o.x+332,o.y+394,ink.fade(tint,.43),1.6)
	ink.ln(q.x+722,q.y+193,o.x+869,o.y+372,ink.fade(tint,.43),1.6)
	ink.edge(q.x-8,q.y+12,779,201,30,ink.fade(back,.13))
	ink.edge(q.x,q.y,766,193,23,back,gild)
	ink.edge(q.x+15,q.y+13,736,127,13,Color("fff3d8"))
	for n in [-1,1]:dock(ink,q,n)
	var p=Vector2(left,y)
	var sc=1.34
	for t in [0,1]:
		var a=p.x+[0.,217.][t]*sc
		var n=[196.,296.][t]*sc
		if t==selected or t==hot:
			var c=col if t==selected else tint
			ink.ln(a,y+sc*43.-.052*(a-left),a+n,y+sc*43.-.052*(a+n-left),c,2.5)
	# The trace crosses the worn second crease near the word 缘.
	var track=p.x+(616.-START.x)*sc
	ink.gradient(track-9,q.y+15,11,123,ink.fade(gild,0.),ink.fade(gild,.34),true)
	ink.ln(track,q.y+15,track,q.y+138,Color("fffcf3"),3.1)
	for a in range(7):
		var b=q.y+25.+a*17.
		ink.ln(track-4,b,track+5,b+3.*sin(a*4.),ink.fade(gild,.39),1.2)
	write(ink,p,sc)
	if live:
		var pos=left+where*522.*sc
		ink.ln(pos,q.y+14.,pos,q.y+138.,ink.fade(tint,.44),1.45)
		ink.dia(pos,q.y+15.,6.,gild)
		ink.dia(o.x+START.x+where*522.,o.y+START.y+57.-where*27.,5.,tint)
	ink.txt("随件释读",q.x+33,q.y+175,19,Color("fad19d"),"bold")
	ink.txt(NOTE,q.x+189,q.y+176,25,Color("fbfbf6"),"bold")
	ink.txt("右下角   /   背面",q.x+568,q.y+174,18,Color("b3e0dd"),"bold")

static func crop(ink,rect,marked):
	# A crop of the very same lower-right corner, at true scale in the file.
	var f=rect.size.x/617.
	var point=rect.position
	var tx=ink.g.tex(IMAGE)
	var bottom=rect.end.y
	var h=rect.size.y
	var sy=strip(0).end.y-h/f*935./561.
	for i in 2:
		var r=strip(1-i)
		var src=Rect2(r.position.x,sy,r.size.x,r.end.y-sy)
		var dest=Rect2(point.x+rect.size.x*.5*i,point.y,-rect.size.x*.5-.2,rect.size.y)
		ink.g.draw_texture_rect_region(tx,dest,src,Color.WHITE,false,true)
	var p=Vector2(point.x+(START.x-308.)*f,bottom+(START.y-561.)*f)
	write(ink,p,f)
	if marked:
		ink.ln(p.x+212.*f,p.y+33.*f,p.x+511.*f,p.y+17.*f,Color("ad4028"),2.)
	ink.ln(point.x+9.,point.y+5.,point.x+9.,bottom-13.,Color("508b89"),1.55)
	ink.ln(point.x+9.,point.y+6.,rect.end.x-16.,point.y+6.,Color("508b89"),1.55)
	ink.txt("右 下    /    释 读",point.x+25.,point.y+36.,17,Color("386066"),"bold")
	ink.fit(NOTE,point.x+29.,point.y+70.,rect.size.x-48.,22,Color("203950"),"bold")
