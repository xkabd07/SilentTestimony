extends RefCounted
# Plate coordinates are in the optical enlargement. One centimetre of the
# original object occupies 16 units of the image. Only the printed reference
# strip changes in the submitted copy. Both views use the same image geometry.
const AXLE=608.
const TEN=160.
const COPY_TEN=TEN*38./42.
const LEFT=-304.
const RIGHT=304.
const AZURE=Color("174868")
const RUSSET=Color("b33449")
const PALE=Color("e4f6fb")

static func read_cm(width,sent):
	return width*10./(COPY_TEN if sent else TEN)

static func tooth(x,y,dir,fin):
	var span=9. if fin else 23.
	return [Vector2(x+dir*4,y+3),Vector2(x+dir*span,y-4),Vector2(x+dir*(span+4),y-1),Vector2(x+dir*(span+2),y+5),Vector2(x+dir*4,y+11)]

static func negative(b,body,offset,c,a):
	# Segmented tires have alternating blocks. One is chipped at the
	# trailing edge. The canted left track crosses the section at the axle.
	for i in 2:
		var cx=offset+(RIGHT if i else LEFT)
		var dx=.0 if i else -.106
		for j in range(-6,7):
			var y=j*21.-5.
			var x=cx+dx*y
			var cut=i==0 and j==-2
			for k in [-1.,1.]:
				var p=tooth(x,y,k,cut and k>0)
				for n in p.size():p[n].x+=(p[n].y-y)*dx
				if body:b.poly(p,b.fade(c,a*(.82+.04*posmod(23*j+i,5))))
				else:b.outline(p,b.fade(c,a),2.)
				if (j==3 and i and k<0) or (cut and k<0):continue
				b.ln(x+30.*k,y-1.,x+30.*k+dx*12.,y+10.,b.fade(c,a*.85),3.1)
			if cut:
				var corner=Vector2(x+31,y+2)
				b.path([corner+Vector2(2,-9),corner,corner+Vector2(-10,3)],b.fade(c,a*.95),2.7)
				b.disc(x+20,y-8,3.,b.fade(c,a*.8))
		for k in [-1.,1.]:
			b.ln(cx+dx*-138.+k*33.,-138.,cx+dx*136.+k*33.,136.,b.fade(c,.32*a),1.55)
	# Irregular crack near the right wheel remains fixed on both images.
	var q=Vector2(offset,0.)
	b.path([Vector2(248,89)+q,Vector2(250,70)+q,Vector2(208,51)+q,Vector2(218,44)+q,Vector2(173,34)+q],b.fade(c,.88*a),2.5)
	b.ln(offset+210.,51.,offset+181.,61.,b.fade(c,.55*a),1.4)
	for i in 12:
		b.disc(offset-255.+fposmod(i*201.327,509.),fposmod(51.83*i,41.)-122.,1.25+float(i%3),b.fade(c,.54*a))

static func scale_mark(b,x,y,sent,c,a):
	# Endpoint spacing, never the overall width of this strip, is the scale.
	var d=COPY_TEN if sent else TEN
	b.ln(x,y,x+d,y,b.fade(c,a),4.6)
	for i in 11:
		var u=x+d*i/10.
		var h=12. if i==0 or i==10 else 7. if i==5 else 3.
		b.ln(u,y-h,u,y+h,b.fade(c,a),2.6 if h>7. else 1.5)
	return d
