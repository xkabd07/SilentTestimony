extends "res://world/binder.gd"
# Continuous forearm geometry at the open edge of the hand cel. Continue
# the sleeve's seam and the five folds in pen-local coordinates. Neither
# wrist nor finger placement is stretched by the distance from the paper.
const WARM=[675.,678.,734.,744.,874.,976.,1188.,1229.,1232.]
const DARKS=[134.,139.,182.,224.,318.,448.,492.,759.,762.]
const COLOURS=[
	["30294a","817d9f","aca3bc","6b6990","ada4bb","6c688e","aca2ba","342744"],
	["0b0e29","313365","16193c","2d305c","181b3e","2a2b55","171a3c","0b0e29"]]
const FAR=[
	[797.,802.,879.,1096.,1166.,1253.,1441.,1520.,1526.],
	[64.,70.,141.,252.,388.,441.,531.,808.,814.]]
func extend(actor,apex,opacity=-1.):
	var r=DARKS if actor else WARM
	var pts=[]
	var long=[]
	var far=[]
	var angle=Vector2(2610.,-72.) if actor else Vector2(891.,2570.)
	for j in r.size():
		var point=Vector2(1929.8,r[j]) if actor else Vector2(r[j],1252.)
		pts.append(point-apex)
		long.append((Vector2(2570.,FAR[actor][j]) if actor else Vector2(FAR[actor][j],1860.))-apex)
		far.append(long[-1]+angle)
	for i in r.size()-1:
		var col=Color(COLOURS[actor][i])
		if opacity>=.0:col=Color(.014,.026,.09,opacity)
		poly([pts[i],pts[i+1],long[i+1],long[i]],col)
		poly([long[i],long[i+1],far[i+1],far[i]],col)
		if opacity<.0 and i>0:
			path([pts[i],long[i],far[i]],col,1.04)
			ln(long[i].x,long[i].y,long[i+1].x,long[i+1].y,col,1.34)
