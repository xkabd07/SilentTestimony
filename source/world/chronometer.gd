extends "res://world/binder.gd"
# An independent spring movement. Three indexed discs pass one fixed
# fiducial. The outer one advances on a six-beat escapement.
const BASE=Vector2(1671.,941.)
const HUB=Vector2(791.5,391.5)
const FIXED=Vector2(1084.,823.)
const LEAD=Color("212a50")
const RUST=Color("9a4b39")
const GOLDEN=Color("dea658")
const BRASS=Color("87613b")
const TEAL=Color("217071")
const TORQUE=Color("4b6177")
const WHITE=Color("fff6e1")
const SHINE=Color("ffe9af")
const CLOCK=10*3600+26*60+22
func spoke(t): return Vector2(sin(t),-cos(t))
func radial(r,a,w,h,c):
	var ray=spoke(a)
	var d=ray.orthogonal()*w*.5
	poly([ray*r+d,ray*(r+h)+d,ray*(r+h)-d,ray*r-d],c)
func band(r,a,b,w,c):
	g.draw_arc(Vector2.ZERO,r,a-PI*.5,b-PI*.5,maxi(5,ceili((b-a)*r*.21)),c,w,true)
func train(t):
	var u=floorf(t*6.)/6.
	var sec=fposmod(u,60.)
	var minute=fposmod(u/60.,60.)
	var hour=fposmod(u/3600.,12.)
	circle(0,0,191.,BRASS,2.4)
	circle(0,0,188.,SHINE,2.)
	disc(0,0,183.,Color("f2e5d6"))
	circle(0,0,157.,BRASS,1.4)
	circle(0,0,152.,WHITE,3.)
	disc(0,0,150.,Color("fef2dd"))
	disc(0,0,104.,LEAD)
	circle(0,0,105.,BRASS,4.2)
	circle(0,0,102.,GOLDEN,1.9)
	circle(0,0,96.,TORQUE,1.5)
	var h0=-hour*TAU/12.
	var m0=-minute*TAU/60.
	var s0=-sec*TAU/60.
	# Numerals rotate with the toothed ring and stand upright at the index.
	for k in 60:
		var a=TAU*k/60.
		var major=(k%5==0)
		radial(175. if major else 180.,s0+a,2.7 if major else 1.3,10. if major else 5.,RUST)
		radial(140. if major else 144.,m0+a,2.7 if major else 1.7,7. if major else 4.,TEAL)
		radial(88. if major else 91.,h0+a,2.3 if major else 1.1,7. if major else 3.,GOLDEN if major else PALE)
		if major:
			var q=spoke(s0+a)*166.
			center("%02d"%k,q.x-16,q.y+5,32,13,RUST,"mono")
			q=spoke(m0+a)*123.
			center("%02d"%k,q.x-21,q.y+7,42,19,TEAL,"mono")
			q=spoke(h0+a)*75.
			center("%02d"%(int(k/5.) if k>0 else 12),q.x-21,q.y+8,42,20,WHITE,"mono")
	# The fixed crown of the arch is the common reading axis.
	var d=[Vector2(-16,-192),Vector2(0,-180),Vector2(16,-192)]
	poly(d,LEAD)
	outline(d,SHINE,1.)
	ln(0.,-193.,0.,-174.,RUST,2.1)
	ln(0.,-154.,0.,-138.,RUST,2.1)
	ln(0.,-108.,0.,-87.,RUST,2.1)
	disc(0,0,53.,Color("101f39"))
	circle(0,0,53.,BRASS,1.4)
	band(48.,-.92,.92,2.8,GOLDEN)
	band(48.,PI-.92,PI+.92,2.8,GOLDEN)
	for j in 3:
		var a=j*TAU/3.+u*TAU/540.
		band(39.,a+.17,a+1.81,4.,Color("40516c"))
		band(36.,a+.64,a+1.91,1.6,Color("8394ae"))
		var pos=spoke(a)*39.
		disc(pos.x,pos.y,3.3,BRASS)
		disc(pos.x-.7,pos.y-1.,1.6,SHINE)
	var v=spoke(u*TAU/30.)*16.
	ln(-v.x,-v.y,v.x,v.y,GOLDEN,4.)
	disc(0,0,12.,BRASS)
	disc(0,0,9.,GOLDEN)
	disc(0,0,6.,LEAD)
	disc(-2,-2,3.,SHINE)
func spring(t):
	# Two impulses per oscillation. Only the hairspring breathes between ticks.
	var angle=.29*sin(TAU*3.*t-PI*.5)
	var p=Vector2(567.,490.)
	disc(p.x,p.y,23.,Color("392835"))
	var pts=PackedVector2Array()
	for i in 86:
		var f=i/85.
		pts.append(p+spoke(5.*TAU*f+angle*(1.-f))*(3.+17.*f))
	path(pts,GOLDEN,1.08)
	var axis=spoke(angle)*21.
	path([p-axis,p+axis],SHINE,2.)
	disc(p.x,p.y,3.,TINT)
# Right forearm in the overhead writing angle. The old dial never survives
# beneath the cut: even the smallest view has the three physical scales.
func pen_pose(at,nod,k,apex,elapsed):
	var hub=Vector2(1296.,449.)
	var origin=at+(hub-apex).rotated(nod)*k
	place(origin,nod-.049,k*.532)
	disc(.0,.0,192.,WHITE)
	train(CLOCK-7.+(elapsed if g.cfg.motion else .0))
	restore()
func in_area(area:Rect2,elapsed:float,seconds:float=CLOCK,caption="收  讫"):
	var t=maxf(elapsed,.0) if g.cfg.motion else .0
	var f=1.+.037*(1.-exp(-t*.29))
	var anchor=Vector2(.475,.417)
	var mul=maxf(area.size.x/BASE.x,area.size.y/BASE.y)*f
	var corner_at=area.position+(area.size-BASE*mul)*anchor
	photo("watchcg",area,Color.WHITE,f,anchor)
	place(corner_at,.0,mul)
	spring(t)
	place(corner_at+HUB*mul,.0,mul)
	train(seconds+t)
	restore()
	var p=corner_at+FIXED*mul
	if area.has_point(p):
		place(p,.154,mul)
		center(caption,-84,12,168,36,Color("ae4136"),"heading")
		restore()
