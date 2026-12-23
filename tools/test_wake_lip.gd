extends SceneTree
# Reproduces the last millimetre of exposed stock at 30 Hz, including when
# viewed on a moving rail. A crossing edge sometimes escaped 15/20 Hz tests.
const Reader=preload("res://world/tide_reader.gd")
func _init():
	var total=0
	var old_cross=0
	for x in [253.,489.,903.18,1108.623,1384.]:
		for k in range(4001):
			var reach=(1.-smoothstep(.0,1.,k/4000.))*138.
			if reach<=2.:continue
			var w=minf(reach,136.)
			if w*.238<=1.:old_cross+=1
			var face=Reader.lip(x,431.,w)
			if not (face[0].x>face[1].x and face[3].x>face[2].x and Geometry2D.triangulate_polygon(face).size()==6):
				printerr("Colliding hinge at ",x," ",w)
				quit(1)
				return
			total+=1
	print("WAKE LIP PASS ",total,"  former crossings or collapsed ",old_cross)
	quit()
