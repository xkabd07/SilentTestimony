extends Node2D
# A single registered exposure supplies the field loupe, evidence prints
# and gallery. The moving shot uses the exact same local coordinates.
const CENTRE=Vector2(396.,326.5)
const ROT=.046
const REST=Vector2(440.,153.)
const LIFTED=Vector2(362.,126.)
const IMAGE=Rect2(79.,261.,535.,187.)
const PLATE=Vector2i(1672,941)
const VIEW=Vector2i(1600,900)
const PINCH=253./660.
var liner
var tool

func mount(host):
	var plate=SubViewport.new()
	plate.name="KitchenContactPrint"
	plate.size=PLATE
	plate.size_2d_override=VIEW
	plate.size_2d_override_stretch=true
	plate.world_2d=World2D.new()
	plate.disable_3d=true
	plate.gui_disable_input=true
	plate.render_target_update_mode=SubViewport.UPDATE_ONCE
	host.add_child(plate)
	liner=host.tex("keel22")
	tool=host.tex("gauge")
	plate.add_child(self)
	return plate.get_texture()

static func angle(u):
	return ROT*(1.-u)

static func chord(u):
	# The hand shifts towards the projecting pivots as the wings release.
	return lerpf(REST.x*PINCH,157.,u)

static func pad(side,u=.0):
	return Vector2(chord(u)*side,0.).rotated(angle(u))

static func well(node,u):
	# Soft contact shadow on the concave bed. The brass stops belong
	# to the cradle, so their highlights stay behind after the lift.
	var falloff=1.-smoothstep(.04,.6,u)
	if falloff<=0.:return
	for i in 3:
		var d=float(i)
		var p=CENTRE+Vector2(3.+d*2.+u*8.,5.+d*3.+u*15.)
		node.draw_set_transform(p,ROT,Vector2(1.,.327))
		node.draw_circle(Vector2.ZERO,205.+4.*d,Color(.036,.025,.116,falloff*(.27-d*.055)),true,-1.,true)
	node.draw_set_transform(Vector2.ZERO)

static func grooves(node,side,x,scale2,bright):
	for j in [-1.,0.,1.]:
		var a=Vector2(x+(j*5.5+5.*side)*scale2,-12.*scale2)
		var b=Vector2(x+(j*5.5-5.*side)*scale2,13.*scale2)
		node.draw_line(a,b,Color("49304a"),maxf(1.45,2.8*scale2),true)
		var off=Vector2(1.5*scale2,0.)
		node.draw_line(a-off,b-off,bright,maxf(1.,1.35*scale2),true)

static func shut(node,atlas,at,u):
	var extent=REST.lerp(LIFTED,u)
	node.draw_set_transform(at,angle(u))
	node.draw_texture_rect_region(atlas,Rect2(-extent*.5,extent),IMAGE,Color.WHITE,false,true)
	for side in [-1.,1.]:
		grooves(node,side,side*chord(u),extent.x/660.,Color("ffde9c"))
	node.draw_set_transform(Vector2.ZERO)

func _draw():
	draw_texture_rect(liner,Rect2(Vector2.ZERO,Vector2(VIEW)),false)
	well(self,.0)
	shut(self,tool,CENTRE,.0)
