extends RefCounted
# A single stencil. At no setting does the player see a replacement glyph.
# The teaching reader thresholds local density on a box-filtered projection.
# A gap in the bowl can close before the strokes in its head are separable.
const W=160
const H=184
const INK=Color("1a385f")
const CUT=.24
const RADII=[0,2,4,6,8]
const MID=Vector2i(82,111)
const FRACTIONS=[Rect2i(35,12,91,43),Rect2i(24,73,64,54),Rect2i(47,129,92,45)]
static var rows=[]
static var textures={}
static var proofs=[]

static func stroke(to,a,b,r):
	var q=b-a
	var sq=q.length_squared()
	var lo=(a.min(b)-Vector2.ONE*(r+1.)).floor()
	var hi=(a.max(b)+Vector2.ONE*(r+1.)).ceil()
	for y in range(int(lo.y),int(hi.y)):
		for x in range(int(lo.x),int(hi.x)):
			var u=Vector2(x+.5,y+.5)-a
			var d=(u-q*clampf(u.dot(q)/sq,.0,1.)).length()
			var i=y*W+x
			to[i]=maxf(to[i],clampf(r+.5-d,.0,1.))

static func master():
	var data=PackedFloat32Array()
	data.resize(W*H)
	# Three ink islands at the head, then a bent vertical and an open bowl.
	for a in [[50.,59.],[79.,85.],[105.,111.]]:
		stroke(data,Vector2(a[0],30.),Vector2(a[1],30.),7.5)
	stroke(data,Vector2(50.,30.),Vector2(42.,89.),7.5)
	var p=Vector2(42.,89.)
	for k in [
		[Vector2(67.,64.),Vector2(117.,73.),Vector2(117.,112.)],
		[Vector2(117.,154.),Vector2(56.,162.),Vector2(43.,112.)]]:
		var start=p
		for n in range(1,20):
			var t=n/19.
			var point=start.bezier_interpolate(k[0],k[1],k[2],t)
			stroke(data,p,point,7.5)
			p=point
	return data

static func average(a,r,vertical):
	var out=PackedFloat32Array()
	out.resize(W*H)
	var runs=W if vertical else H
	var size=H if vertical else W
	var stride=W if vertical else 1
	var count=1.+2.*r
	for j in runs:
		var base=j if vertical else j*W
		var total=.0
		for k in r:total+=a[base+k*stride]
		for x in size:
			if x+r<size:total+=a[base+(x+r)*stride]
			if x>r:total-=a[base+(x-1-r)*stride]
			out[base+x*stride]=total/count
	return out

static func opening(mask):
	# Trace the background out from the white centre. Reaching an image
	# boundary means there is no enclosed counter to the numeral.
	var origin=MID.x+W*MID.y
	var todo=PackedInt32Array([origin])
	var seen=PackedByteArray()
	seen.resize(W*H)
	seen[origin]=1
	var first=0
	while first<todo.size():
		var px=todo[first]
		first+=1
		if px<W or px>=(H-1)*W or px%W in [0,W-1]:return true
		for dir in [-1,1,-W,W]:
			var n=px+dir
			if seen[n] or mask[n]>=CUT:continue
			seen[n]=1
			todo.append(n)
	return false

static func audit(mask):
	var strokes=0
	var high=false
	for i in range(18,143):
		var solid=mask[W*30+i]>=CUT
		if solid and not high:strokes+=1
		high=solid
	var gap=opening(mask)
	return {"count":strokes,"gap":gap,"digit":5 if gap and strokes==3 else 0 if gap else 6}

static func compute():
	if not rows.is_empty():return
	var stencil=master()
	for width in RADII:
		var layer=stencil
		if width!=0:
			for pass_no in 2:layer=average(average(layer,width,false),width,true)
		rows.append(layer)
		proofs.append(audit(layer))
static func proof(setting):
	compute()
	return proofs[absi(setting)]

static func glass(setting,threshold=false):
	compute()
	var index=absi(setting)
	var key=2*index+int(threshold)
	if textures.has(key):return textures[key]
	var data=PackedByteArray()
	data.resize(W*H*4)
	for i in W*H:
		var a=rows[index][i]
		data[4*i]=INK.r8
		data[4*i+1]=INK.g8
		data[4*i+2]=INK.b8
		data[4*i+3]=roundi(255.*(float(a>=CUT) if threshold else a))
	var img=Image.create_from_data(W,H,false,Image.FORMAT_RGBA8,data)
	var texture=ImageTexture.create_from_image(img)
	textures[key]=texture
	return texture
