extends SceneTree
# Render the same title and eclipse ornament in the in-game and Steam aspect ratios.
# Run with Godot --path source -s ../tools/press_layout.gd -- --proof=proof21a
const SIZES={
	"store_header":[920,430],"store_small":[462,174],"store_main":[1232,706],
	"store_vertical":[748,896],"library_capsule":[600,900],"library_hero":[3840,1240],
	"library_logo":[1280,516],"app_icon":[184,184],"shortcut_icon":[256,256],"page_background":[1438,810],
	"trailer_poster":[600,380],"trailer_thumb":[232,130],"store_header_en":[920,430],
	"store_small_en":[462,174],"store_main_en":[1232,706],"store_vertical_en":[748,896],
	"library_capsule_en":[600,900],"library_logo_en":[1280,516],
	"letterpress":[1920,1080],"wordmark":[1920,1080],"keyart":[1024,1536],
	"mini_check":[120,45],"small_check":[184,69]
}

class Sheet extends Node2D:
	var id=""
	var dims:=Vector2.ZERO
	var fonts={}
	var album={}
	var white=Color("fffaf1")
	var gold=Color("ffe3a4")
	var mint=Color("96f5ed")
	var dark=Color("0a1332")
	var red=Color("ec2838")
	var en=false
	var is_demo=false
	func face(which:String)->Font:
		return fonts[which]
	func plate(art:String,anchor=Vector2(.5,.5)):
		var tex=album[art]
		var w=tex.get_size()
		var factor=maxf(dims.x/w.x,dims.y/w.y)
		var sz=w*factor
		draw_texture_rect(tex,Rect2((dims-sz)*anchor,sz),false)
	func wash(a:Vector2,b:Vector2,c0:Color,c1:Color,vertical:bool):
		draw_polygon(PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]),PackedColorArray([c0,c0 if vertical else c1,c1,c1 if vertical else c0]))
	func line(a:Vector2,b:Vector2,c:Color,t:float):
		draw_line(a,b,c,t,true)
	func stone(center:Vector2,r:float,base:Color):
		var u=center-Vector2(0,r*1.48)
		var d=center+Vector2(0,r*1.48)
		var l=center-Vector2(r,0)
		var k=center+Vector2(r,0)
		draw_colored_polygon([u,l,d,k],gold)
		draw_colored_polygon([u.lerp(center,.2),l.lerp(center,.2),d.lerp(center,.2),k.lerp(center,.2)],base)
		draw_colored_polygon([u.lerp(center,.22),l.lerp(center,.22),center],white)
	func tracking(title:String,ft:Font,point:int,center_x:float,base:float,width:float,color:Color,shadow=0):
		var word_sizes=[]
		var w:float=0.
		for ch in title:
			var v=ft.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,point).x
			w+=v
			word_sizes.push_back(v)
		var gap=(width-w)/maxi(1,title.length()-1)
		var cursor=center_x-width*.5
		for i in title.length():
			var pos=Vector2(cursor,base)
			if shadow>0:draw_string_outline(ft,pos,title[i],HORIZONTAL_ALIGNMENT_LEFT,-1,point,shadow,Color(.017,.038,.109,.8))
			draw_string(ft,pos,title[i],HORIZONTAL_ALIGNMENT_LEFT,-1,point,color)
			cursor+=word_sizes[i]+gap
	func monogram(p:Vector2,w:float):
		var scl=w/184.
		draw_set_transform(p,0,Vector2.ONE*scl)
		draw_rect(Rect2(-94,-94,188,188),dark)
		for i in range(4):
			draw_arc(Vector2.ZERO,59.+i*1.8,PI*.85,PI*1.66,90,Color(.52,.9,1,.16),1.0,true)
			draw_arc(Vector2.ZERO,59.+i*1.8,PI*1.84,PI*2.67,90,Color(.52,.9,1,.16),1.0,true)
		draw_polyline([Vector2(-36,-22),Vector2(0,-69),Vector2(43,-13),Vector2(30,6)],white,4,true)
		draw_polyline([Vector2(36,22),Vector2(0,69),Vector2(-43,13),Vector2(-30,-6)],mint,4,true)
		var upper=PackedVector2Array()
		var lower=PackedVector2Array()
		for j in range(61):
			var t=j/60.
			var h=sin(t*PI)
			var top=Vector2(149.*(t-.5),-h*21.-(t-.5)*32)
			var low=top+Vector2(0,h*42)
			upper.push_back(top)
			lower.push_back(low)
		draw_polyline(upper,white,4,true)
		draw_polyline(lower,mint,4,true)
		line(Vector2(-83,18),Vector2(83,-18),gold,1.6)
		stone(Vector2.ZERO,10,red)
		draw_set_transform(Vector2.ZERO)
	func logo(where:Vector2,w:float,compact=false,only=false):
		var k=w/1000.
		var ft=face("song")
		var latin=face("cond")
		var micro=face("mono")
		if is_demo and (compact or en):
			where.y-=k*(57 if compact else 38)
		draw_set_transform(where,0,Vector2.ONE*k)
		if en:
			tracking("SILENT",latin,153,0,-21,639,white,0 if only else 7)
			tracking("TESTIMONY",latin,183,0,140,945,white,0 if only else 7)
			line(Vector2(-497,-72),Vector2(-358,-72),mint,5.)
			line(Vector2(358,-72),Vector2(497,-72),mint,5.)
			stone(Vector2(-352,-72),12.,red)
			stone(Vector2(352,-72),12.,red)
			if is_demo:
				tracking("D E M O" if compact else "CHAPTER ONE DEMO",latin,106 if compact else 56,0,262 if compact else 222,426 if compact else 677,gold,0 if only else 5)
		else:
			var title="静默证词"
			var cjk=248 if compact else 239
			for i in range(4):
				var base=Vector2((i-1.5)*248-cjk*.5,(98 if compact else 64)+[7,-4,-5,5][i])
				if not only:
					draw_string_outline(ft,base+Vector2(0,5),title[i],HORIZONTAL_ALIGNMENT_LEFT,-1,cjk,8,Color(.015,.035,.096,.85))
				if compact:draw_string_outline(ft,base,title[i],HORIZONTAL_ALIGNMENT_LEFT,-1,cjk,6,white)
				elif not only:draw_string_outline(ft,base,title[i],HORIZONTAL_ALIGNMENT_LEFT,-1,cjk,1,white)
				draw_string(ft,base,title[i],HORIZONTAL_ALIGNMENT_LEFT,-1,cjk,white)
			if not compact:
				var left=Vector2(-495,103)
				var right=Vector2(492,-190)
				var mid=left.lerp(right,.50)
				line(left,mid,mint,2.3)
				line(mid,right,gold,2.3)
				stone(mid,15,red)
				line(Vector2(-473,148),Vector2(-341,148),mint,3.2)
				line(Vector2(341,148),Vector2(473,148),mint,3.2)
				if is_demo:
					tracking("第一章体验版",face("hei"),64,0,171,548,gold,0 if only else 5)
				else:
					tracking("SILENT TESTIMONY",micro,38,0,160,609,white,0 if only else 3)
			elif is_demo:
				tracking("体验版",face("hei"),111,0,248,451,gold,4)
				line(Vector2(-472,205),Vector2(-266,205),mint,6.)
				line(Vector2(266,205),Vector2(472,205),mint,6.)
		draw_set_transform(Vector2.ZERO)
	func _draw():
		var w=dims.x
		var h=dims.y
		en=id.ends_with("_en")
		is_demo=id.begins_with("demo_")
		var shot=id.trim_prefix("demo_").trim_suffix("_en")
		draw_set_transform(Vector2.ZERO)
		match shot:
			"app_icon","shortcut_icon":
				monogram(dims/2,w)
			"library_logo":
				var baseline=.54 if not is_demo else (.486 if en else .511)
				logo(Vector2(w/2,h*baseline),w*.97,false,true)
			"library_hero":
				plate("quayline21")
			"page_background":
				plate("quayline21",Vector2(.48,.46))
				wash(Vector2.ZERO,dims,Color(.028,.05,.15,.34),Color(.016,.036,.085,.84),true)
			"store_vertical":
				plate("umbra21")
				wash(Vector2(0,h*.652),dims,Color(.037,.055,.16,0),Color(.022,.035,.12,.94),true)
				logo(Vector2(w*.512,h*.841),w*.763)
			"library_capsule","keyart":
				plate("azimuth21",Vector2(.5,.37))
				wash(Vector2(0,h*.806),dims,Color(.039,.059,.167,0),Color(.018,.03,.12,.92),true)
				logo(Vector2(w*.5,h*(.892 if is_demo else .9)),w*.722)
			"store_main","trailer_poster":
				plate("tidecover",Vector2(.59,.36))
				wash(Vector2.ZERO,Vector2(w*.288,h),Color(.034,.072,.178,.42),Color(.038,.053,.136,.55),false)
				wash(Vector2(w*.288,0),Vector2(w*.488,h),Color(.038,.053,.136,.55),Color(.038,.053,.136,0),false)
				logo(Vector2(w*.221,h*.403),w*.371)
			"store_header","letterpress","trailer_thumb":
				plate("alignment21",Vector2(.79,.51))
				wash(Vector2.ZERO,Vector2(w*.326,h),Color(.026,.058,.154,.42),Color(.025,.054,.128,.56),false)
				wash(Vector2(w*.326,0),Vector2(w*.486,h),Color(.025,.054,.128,.56),Color(.025,.054,.128,0),false)
				logo(Vector2(w*.218,h*.411),w*.366,shot=="trailer_thumb")
			"store_small","mini_check","small_check":
				draw_rect(Rect2(Vector2.ZERO,dims),dark)
				var texture=album.alignment21
				var s=w*.958
				var sz=texture.get_size()*s/texture.get_width()
				draw_texture_rect(texture,Rect2(Vector2(w-s,(h-sz.y)*.375),sz),false)
				wash(Vector2.ZERO,Vector2(w*.417,h),Color(.025,.045,.125),Color(.025,.045,.125,.96),false)
				wash(Vector2(w*.417,0),Vector2(w*.608,h),Color(.025,.045,.125,.96),Color(.025,.045,.125,0),false)
				logo(Vector2(w*.266,h*.519),w*.476,true)
			"wordmark":
				logo(Vector2(w*.5,h*.53),w*.555,false,true)
			_:
				push_error("No art direction for "+id)

func _initialize():
	call_deferred("prepare")
func prepare():
	var base=ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	var output=""
	for p in OS.get_cmdline_user_args():
		if p.begins_with("--proof="):
			var name=p.get_slice("=",1)
			if name.is_valid_identifier():output=base.path_join("qa/"+name)
	if output=="" or DirAccess.dir_exists_absolute(output):
		push_error("Select a previously unused proof folder.")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(output)
	var v=SubViewport.new()
	v.transparent_bg=true
	v.disable_3d=true
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	v.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(v)
	var sheet=Sheet.new()
	for pair in [["song","SourceSerif"],["cond","Barlow"],["mono","Mono"],["hei","SourceSans"]]:
		var f=FontFile.new()
		if f.load_dynamic_font(base.path_join("source/fonts/"+pair[1]+".ttf"))!=OK:
			push_error("Missing font");quit(3);return
		f.antialiasing=TextServer.FONT_ANTIALIASING_GRAY
		f.hinting=TextServer.HINTING_NONE
		f.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_ONE_QUARTER
		var font=FontVariation.new()
		font.base_font=f
		font.variation_opentype={0x77676874:740 if pair[0]=="song" else (665 if pair[0]=="hei" else 660)}
		font.variation_embolden=.015 if pair[0]=="song" else .025
		sheet.fonts[pair[0]]=font
	for art in ["tidecover","azimuth21","alignment21","quayline21","umbra21"]:
		var raw=Image.load_from_file(base.path_join("art/"+art+".png"))
		if raw==null:
			push_error("Missing plate: "+art);quit(4);return
		raw.generate_mipmaps()
		sheet.album[art]=ImageTexture.create_from_image(raw)
	v.add_child(sheet)
	var versions=SIZES.keys()
	for entry in SIZES:
		if entry.begins_with("store_") or entry.trim_suffix("_en") in ["library_capsule","library_logo","mini_check"]:
			versions.append("demo_"+entry)
	for key in versions:
		var size=SIZES[key.trim_prefix("demo_")]
		var vec=Vector2i(size[0],size[1])
		var samples=4 if vec.x<=640 else 2 if vec.x<1470 else 1
		v.size=vec*samples
		sheet.id=key
		sheet.dims=Vector2(vec)
		sheet.scale=Vector2.ONE*samples
		sheet.queue_redraw()
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var proof=v.get_texture().get_image()
		if samples>1:proof.resize(vec.x,vec.y,Image.INTERPOLATE_LANCZOS)
		var save=output.path_join(key)
		var code=proof.save_jpg(save+".jpg",.99) if key=="app_icon" else proof.save_png(save+".png")
		if code!=OK:push_error(key);quit(5);return
		print("Written ",key," ",vec)
	quit()
