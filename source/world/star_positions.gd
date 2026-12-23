extends RefCounted
# Scale-free plotting template for 068. No astronomical coordinates or new
# catalogue designations are asserted. The public relief is a sheared copy of
# the private chart. The near beacon and administrative address stay separate.
const FAR=[Vector2(.079,.34),Vector2(.193,.81),Vector2(.311,.14),Vector2(.462,.608),Vector2(.59,.383),Vector2(.682,.885),Vector2(.751,.19),Vector2(.937,.636)]
const BEACON=Vector2(.315,.694)
const FILE=Vector2(.794,.452)
static func lift(uv,x,y,w,h,lean=.0):
	return Vector2(x+w*uv.x-lean*uv.y,y+h*uv.y)
static func pin(i,x,y,w,h,lean=.0):return lift(FAR[i],x,y,w,h,lean)
