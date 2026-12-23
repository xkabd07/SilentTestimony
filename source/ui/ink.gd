extends RefCounted
# Single design scale for the book, diegetic instruments and accessibility overlays.
const W := 1600.
const H := 900.
const PAPER := Color("f5f2e8")
const LIT := Color("bcf6f0")
const MINT := Color("8cdfda")
const DIM := Color("a6b9c4")
const SUN := Color("f8cb8a")
const RED := Color("ff8e7d")
const DEEP := Color("07131d")
const DARK := Color("0e202a")
const INK := Color("12202a")
const LINE := Color("445965")
const PALE := Color("d9e4e5")
var g
func _init(owner_game):
	g = owner_game

func fade(c:Color, a:float) -> Color:
	return Color(c, clampf(a,0,1))

func rect(x:float,y:float,w:float,h:float,c:Color):
	if w>0 and h>0: g.draw_rect(Rect2(x,y,w,h),c)

func frame(x,y,w,h,c=LINE,d=1.0):
	g.draw_rect(Rect2(x,y,w,h),c,false,d)

func ln(x1,y1,x2,y2,c=LINE,d=1.0):
	g.draw_line(Vector2(x1,y1),Vector2(x2,y2),c,d,true)

func poly(pts,c):
	g.draw_colored_polygon(PackedVector2Array(pts),c)

func disc(x,y,r,c):
	if r>0.0: g.draw_circle(Vector2(x,y),r,c,true,-1.0,true)

func circle(x,y,r,c=MINT,d=1.0):
	g.draw_arc(Vector2(x,y),r,0,TAU,64,c,d,true)

func dia(x,y,r,c,fill=true):
	var pp = PackedVector2Array([Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r),Vector2(x-r,y)])
	if fill: g.draw_colored_polygon(pp,c)
	else:
		pp.append(pp[0])
		g.draw_polyline(pp,c,1.55,true)

func corner(x,y,w,h,c=MINT,s=10.0,d=1.5):
	for i in [-1,1]:
		for j in [-1,1]:
			var a=x+(w if i<0 else 0.0)
			var b=y+(h if j<0 else 0.0)
			ln(a,b,a+s*i,b,c,d)
			ln(a,b,a,b+s*j,c,d)

func gradient(x,y,w,h,a,b,horiz=false):
	var verts=PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x,y+h)])
	var cols=PackedColorArray([a,b,b,a] if horiz else [a,a,b,b])
	g.draw_polygon(verts,cols)

func tint(c:Color,amount:float):
	return Color(c.r*amount,c.g*amount,c.b*amount,c.a)

func txt(t,x,y,size=21,c=PAPER,f="ui",width=-1,align=-1):
	if str(t).is_empty(): return
	var ff:Font=g.fonts[f]
	var a=HORIZONTAL_ALIGNMENT_LEFT if align<0 else (HORIZONTAL_ALIGNMENT_CENTER if align==0 else HORIZONTAL_ALIGNMENT_RIGHT)
	g.draw_string(ff,Vector2(roundf(x),roundf(y)),str(t),a,float(width),int(size),c)

func center(t,x,y,w,size=20,c=PAPER,f="ui"):
	txt(t,x,y,size,c,f,w,0)

func right(t,x,y,w,size=20,c=PAPER,f="ui"):
	txt(t,x,y,size,c,f,w,1)

func measure(t,size=21,f="ui"):
	return g.fonts[f].get_string_size(str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,int(size)).x

func fit(t,x,y,w,size=21,c=PAPER,f="ui",align=-1):
	var mw=measure(t,size,f)
	if mw>w: size=maxi(11,floori(size*w/mw))
	txt(t,x,y,size,c,f,w,align)

func text_lines(t,w,size,f="ui"):
	var key=str(t)+"#"+str(w)+"#"+str(size)+f
	if g.wrap_cache.has(key): return g.wrap_cache[key]
	var lines=[]
	var run=""
	var total=0.0
	for ch in str(t):
		if ch=="\n":
			lines.append(run)
			run=""
			total=0
			continue
		var cw=g.fonts[f].get_char_size(ch.unicode_at(0),int(size)).x
		if total+cw>w and not run.is_empty() and not "，。、？！…：；）』」》”’".contains(ch):
			if "（「『《“‘".contains(run.right(1)):
				var tail=run.right(1)
				lines.append(run.left(-1))
				run=tail
				total=size
			else:
				lines.append(run)
				run=""
				total=0
		run+=ch
		total+=cw
	if run!="": lines.append(run)
	if g.wrap_cache.size()>1800: g.wrap_cache.clear()
	g.wrap_cache[key]=lines
	return lines

func para(t,x,y,w,size=21,leading=34,c=PAPER,f="ui",max_lines=0,revealed=-1):
	var lines=text_lines(t,w,size,f)
	var i=0
	var count=0
	for a in lines:
		if max_lines>0 and i>=max_lines: break
		if revealed>=0 and count>=revealed: break
		var v=a if revealed<0 else a.left(maxi(revealed-count,0))
		if max_lines>0 and i==max_lines-1 and lines.size()>max_lines: v=v.left(-1)+"…"
		txt(v,x,y+i*leading,size,c,f)
		i+=1
		count+=a.length()
	return i

func draw_tex(id,x,y,w,h,mod=Color.WHITE):
	var tx=g.tex(id)
	if tx: g.draw_texture_rect(tx,Rect2(x,y,w,h),false,mod)

func image_part(id,src:Rect2,dst:Rect2,mod=Color.WHITE,flip=false):
	var tx=g.tex(id)
	if not tx: return
	if flip:
		g.draw_set_transform(Vector2(2*dst.position.x+dst.size.x,0),0,Vector2(-1,1))
	g.draw_texture_rect_region(tx,dst,src,mod,false,true)
	if flip: g.draw_set_transform(Vector2.ZERO)

func photo(id,area:Rect2,mod=Color.WHITE,zoom=1.,bias=Vector2(0.5,0.5)):
	var t=g.tex(id)
	if not t: return
	var sz=t.get_size()
	var mul=maxf(area.size.x/sz.x,area.size.y/sz.y)*zoom
	var cut=area.size/mul
	g.draw_texture_rect_region(t,area,Rect2((sz-cut)*bias,cut),mod,false,true)

func exhibit25(plate,slot,area,scale=1.,focus=Vector2(.5,.5)):
	var t=g.tex(plate)
	if not t:return
	# Leave eight source pixels either side of the central ink rule.
	var half=t.get_size()*.5
	var origin=half*Vector2(int(slot)%2,floori(int(slot)*.5))+Vector2(8,8)
	var size=half-Vector2(16,16)
	var crop=area.size/(maxf(area.size.x/size.x,area.size.y/size.y)*maxf(1.,scale))
	var offset=(size*focus-crop*.5).clamp(Vector2.ZERO,(size-crop).max(Vector2.ZERO))
	image_part(plate,Rect2(origin+offset,crop),area)

func over(id):
	return id==g.hover or (g.keyboard and id==g.focus_id)

func hit(id,x,y,w,h,enabled=true):
	if enabled: g.hots.push_back([id,Rect2(x,y,w,h)])
	return enabled and over(id)

func arrow(x,y,c=PAPER,scale=1.,left=false):
	var dx=scale*(-1. if left else 1.)
	ln(x-11*dx,y,x+10*dx,y,c,1.7)
	ln(x+4*dx,y-6*scale,x+10*dx,y,c,1.7)
	ln(x+4*dx,y+6*scale,x+10*dx,y,c,1.7)

func pill(id,label,x,y,w,h=48,primary=false,enabled=true,sz=19):
	var hot=hit(id,x,y,w,h,enabled)
	var bg=fade(DARK,.89)
	var fg=PAPER
	if not enabled:
		bg=fade(DARK,.65)
		fg=fade(DIM,.52)
	elif primary or hot:
		bg=SUN if hot and primary else (LIT if hot else MINT)
		fg=INK
	var d=clampf(h*.16,4,11)
	poly([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h-d),Vector2(x+w-d,y+h),Vector2(x,y+h)],bg)
	if enabled and not (primary or hot):
		ln(x,y+h-1,x+w-d,y+h-1,LINE)
		rect(x,y+6,2,h-12,fade(MINT,.68))
	if hot: rect(x+5,y+7,2,h-14,INK)
	fit(label,x+10,y+h*.5+sz*.36,w-20,sz,fg,"bold",0)
	return hot

func tag(id,label,x,y,w,h=39,active=false,size=17):
	var hot=hit(id,x,y,w,h)
	if active or hot:
		rect(x,y,w,h,fade(MINT,.13 if active else .23))
		ln(x+2,y+h-1,x+w-2,y+h-1,MINT,1.7)
	else: rect(x,y,w,h,fade(DEEP,.58))
	fit(label,x+6,y+h*.5+size*.38,w-12,size,MINT if (hot or active) else PALE,"ui",0)

func tab(id,shortcut,label,x,y,w):
	var hot=hit(id,x,y,w,42)
	rect(x,y,w,42,fade(DEEP,.88))
	if hot: frame(x,y,w,42,MINT)
	if shortcut!="":
		frame(x+9,y+10,26,22,fade(MINT,.6))
		center(shortcut,x+9,y+26,26,13,MINT,"mono")
		fit(label,x+42,y+27,w-49,16,MINT if hot else PAPER)
	else: center(label,x,y+27,w,16,MINT if hot else PAPER)

func emblem(x,y,s,c):
	var a=Vector2(x,y)
	var top=a+Vector2(0,-s)
	var bt=a+Vector2(0,s)
	var l=a+Vector2(-s*.68,0)
	var r=a+Vector2(s*.68,0)
	g.draw_polyline(PackedVector2Array([a+Vector2(-.19,-.52)*s,top,r,a+Vector2(.1,.87)*s]),c,maxf(1.4,s*.09),true)
	g.draw_polyline(PackedVector2Array([a+Vector2(.16,.5)*s,bt,l,a+Vector2(-.1,-.88)*s]),c,maxf(1.4,s*.09),true)
	ln(x-s*.96,y+s*.17,x+s*.96,y-s*.17,c,maxf(1.3,s*.065))
	disc(x,y,s*.14,c)

