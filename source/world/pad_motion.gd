extends RefCounted
# Object handling in the world. The measured work point stays in scene coordinates.
# The reach solver uses the highlighted finger pad, never the corner of its cel.
const Reach=preload("res://world/reach.gd")
const FINGERS=[
	[Vector2(274,55),Vector2(264,466)], # index
	[Vector2(785,74),Vector2(779,434)], # pinch
	[Vector2(1295,55),Vector2(1291,469)], # open
	[Vector2(274,604),Vector2(251,950)], # knuckles
	[Vector2(780,571),Vector2(748,980)] # pair
]
# finger, centre of balance (mm), hinge (rad), forearm lead, hand attack,
# secondary arm, shoulder lift (mm), eye line, extra beat (s), terminal zoom.
const TOUCH={
	"tap":[0,Vector2(14,2),-.044,28.,-.045,Vector3(.29,-.61,.14),1.,-.019,.02,.249],
	"page":[1,Vector2(-34,49),.163,73.,.23,Vector3(-.20,-1.335,.24),9.,.105,.162,.324],
	"hold":[4,Vector2(-22,20),.082,41.,.116,Vector3(.151,-1.018,.108),-6.,.043,.072,.26],
	"lift":[1,Vector2(-21,71),.102,17.,-.31,Vector3(.03,-1.18,.39),12.,.015,.135,.285],
	"grip":[3,Vector2(-42,83),.119,21.,-.12,Vector3(.256,-1.37,.082),27.,.09,.18,.306],
	"light":[2,Vector2(13,45),.137,105.,.02,Vector3(.52,-.31,.06),-26.,.141,.105,.32],
	"guide":[4,Vector2(-37,62),.097,57.,-.17,Vector3(-.034,-.99,.247),-7.,.117,.128,.29],
	"face":[0,Vector2(-19,13),.047,12.,-.115,Vector3(.51,-.541,.087),-7.,.06,.118,.274],
	"look":[-1,Vector2.ZERO,.0,.0,.0,Vector3.ZERO,.0,.0,.0,.183]
}
const SPECIAL={
	"001":{"heater":"light","homebook":"tap","leak":"guide","seal":"light","boots":"hold","chair":"face","body":"face","bag":"lift","palm":"tap","ledger_lu":"page","ledger_ship":"page","read_dental":"guide"},
	"006":{"original":"face","surrogate":"grip","model":"hold"},
	"008":{"cut":"light","clock":"page","med":"hold"},
	"012":{"signed":"page","init":"lift","actual":"hold"}
}
const WAY={"fold":"page","shadow":"light","record":"tap","strip":"lift","echo":"tap","split":"hold","frame":"face","foil":"light","polar":"guide","stamp":"hold","flip":"lift"}
var kind="tap"
var pose=TOUCH.tap
var attack=0.
var angle_safe=false
var physical_tip=Vector2.INF
var hand_frame=-1

static func contains_any(title,terms):
	for what in terms:
		if what in title:return true
	return false

static func purpose(chapter,short_id,title,way):
	if SPECIAL.get(chapter,{}).has(short_id):return SPECIAL[chapter][short_id]
	if short_id in ["rkwheel","jam","v2a1turn","v2a0reel","e_wheel"] or contains_any(title,["辊筒","车轮","轮轴","轮架","摇柄","把手","转轮","脚轮","旋钮","开合器","提柄"]):return "grip"
	if short_id in ["intercom","rllamp","v2a11lamp"] or contains_any(title,["通话器","播音","呼叫","应答","麦克风","扬声器","录音","转接器","灯开关","复读器","听筒"]):return "tap"
	if short_id in ["rlpen","rlthread","rklens","strip"] or contains_any(title,["别针","夹片","工牌","线头","存根","耳扣","松线","钥匙","压条","线轴","扣环","纸签","笔尖","提环","夹子","布条","丝线","卡扣","票根","纸条"]):return "lift"
	if contains_any(title,["原帧","留影","照片","影像","近照","目击","截帧","截面","观测片","底片","影印","全息","检材照","复原照","监控","录影"]):return "face"
	if contains_any(title,["足迹","擦痕","压痕","折痕","泥点","反光","擦印","指印","蜡印","压印","磨痕","变色","余温","焦痕","划痕","隐字","荧光","裂痕","锈迹","修痕"]):return "light"
	if contains_any(title,["布面","裂口","坡面","划线","管道","缝线","边缘","缺口","轨迹","轨道","焊缝","接缝","线槽","胶带","槽口","风口","织物","管路"]):return "guide"
	# A device's puzzle control is not necessarily how the detective
	# picks it up. Choose from the physical object before the interface.
	if contains_any(title,["参考照","实景","原照","镜像","人像","截图","立体像","剪报","片段","示意","拍摄","布置图","明细图","位置图","图层","旧照片","样页","相册","图稿","底样","留样","并排图","界面","投影","波程","字段","屏显","终端","星图","模版","测绘"]):return "face"
	if contains_any(title,["斜纹","原签","印痕","损伤","反印","褪色","外露","薄边","补线","压槽","磨面","指痕","光带","脚印","凹面","私物封","外封","原封","手印","破口","原标签","见证印","温签","笔迹"]):return "light"
	if contains_any(title,["架脚","针缝","隔缝","管口","折线","轮缘","压线","槽孔","接合","接边","轨槽","纸边","划线","盖沿","封边","底边","衔接","切边","握位","框边","叠合","桌脚","线路","踏位","凸线","线标"]):return "guide"
	if contains_any(title,["吊签","便签","徽记","借用牌","考勤牌","工牌","执照牌","票券","徽章","奖章","卡片","钥牌","夹条","笔套","衣物","线圈","箱签","外签","铭片","特征片","夹扣","明信片","原袋","纸带","封蜡","束带","留条","手填条","转抄条","退还条","取件条","登记条","小票","试配票","抽签"]):return "lift"
	if contains_any(title,["时间表","账册","来信","签字页","内页","书稿","正本","目录","讲义","手册","旧例","规则","正文","校样","留存页","簿","查验页","原录","页","小本","誓书","文书","原稿","租约","账","报表","清册","名册","首刊","刊本","细则","手绘","合同","摘要","备忘","台历","日程","草案","编组档","预约册","笔录","附件册","登记表","登记簿","手记","明细","对勘","实纸","校时表","比较表","附表","轮班表"]):return "page"
	if contains_any(title,["证明","凭证","回证","公告","声明","委任","承诺","受理","纸本确认","交付","通知","联合签","签核","授权","单据","入库单","报告单","凭据","凭单","签注","许可","意见书","裁定","备案","联","保单","奖状","讣告","首张","双签","移交","生效令","修订令","报关","时点证","公示","查验单","运输单","票据"]):return "hold"
	if way!="" and WAY.has(way) and WAY[way]!="tap":return WAY[way]
	if contains_any(title,["台账","索引","对照册","原册","账本","簿","账页","病历","首条","遗嘱","公示页","样本册","信封","合同","登记册","档案","夹页","册页","副本","底稿","页码","散页","门册","目录","抄本","日志","手记","原页","章程"]):return "page"
	if contains_any(title,["签收","签名","手签","单据","回执","收条","原联","许可","票据","批次","清单","票联","移交","签发","记录纸","交接","附件","申请","落款","吊牌","收据","保全","封条","封套","回条","承诺","凭据","签署","公函","印章","授权","盖章","凭条","补联","印泥","存联","印戳","通告","折件","联单","书信","签条"]):return "hold"
	if contains_any(title,["抽屉","登记夹","封袋","提箱","机匣","袋口","旧袋","票夹","药盒","托盘","标签","纸本","副联","借条","刻片"]):return "lift"
	if contains_any(title,["示意","剖面","星图","样片","地图","图纸","投影","星表","屏幕","图册","病灶","模型","原件","铭文","剪影"]):return "face"
	if title.ends_with("单") or title.ends_with("表") or title.ends_with("档") or title.ends_with("票"):return "hold"
	if title.ends_with("格") or title.ends_with("栏") or title.ends_with("层"):return "guide"
	return "tap"

func start(chapter,id,title,way,only):
	kind="look" if only else purpose(chapter,id.trim_prefix("inspect_"),title,way)
	pose=TOUCH[kind]
	attack=.0
	physical_tip=Vector2.INF
	hand_frame=-1

# Offer better leverage without moving the object's stand mark. When a table
# is very low the original deep squat already spends the available leg length.
func station(posture,which,dst,id):
	var factor=(1.-.81*posture[3])*(1.-.77*posture[5])
	if which=="sleeprig":factor*=.45
	var hinge=pose[2]
	var shoulder=Vector2(24.*posture[5],-33.*posture[5])
	for i in range(6):
		var hip=posture[0]+pose[1]*factor
		var theta=posture[1]+hinge*factor
		var socket=Reach.style(which).rotated(theta)+shoulder+Vector2(.0,pose[6]*factor)
		var target_distance=(dst-hip-socket).length()-Reach.spacing(id)-palm(which)
		if target_distance>=250. and target_distance<=503.:
			return [hip,theta,socket,posture[3],posture[4],posture[5]]
		factor*=.57
	return posture

func palm(which):
	return Reach.OPEN_PALM if which=="sleeprig" else Reach.PALM

func back_hand(rig,low):
	var p=pose[5]
	if rig=="jrig":p=p.lerp(Vector3(.79,-.693,.015),.59)
	elif rig=="trig":p=p.lerp(Vector3(.348,-.725,-.02),.52)
	elif rig=="sleeprig":p=p.lerp(Vector3(.178,-.48,.01),.54)
	return p.lerp(Vector3(.85,-.64,.116),low*.81)

# A bend in the path keeps the palm clear of an edge. The arc vanishes
# before the tested contact, leaving the original approach clearance intact.
func guide(dst,shoulder,which,id,u):
	var lift=sin(PI*smoothstep(.058,.633,u))
	var aim=dst+Vector2(-39.*lift,-float(pose[3])*lift)
	if which=="sleeprig":
		var solution=Reach.open_hand(aim,shoulder,id)
		attack=solution.z
		angle_safe=true
		return solution
	var direct=(aim-shoulder).normalized()
	var point=aim-direct*Reach.spacing(id)
	var bias=pose[4]
	if kind=="grip":bias+=.29*(1.-smoothstep(.501,.733,u))
	if kind=="page":bias-=.19*(1.-smoothstep(.557,.725,u))
	if kind=="lift":bias+=.136*(1.-smoothstep(.46,.69,u))
	bias+=lift*.128
	angle_safe=false
	for k in range(7):
		var vector=direct.rotated(bias)
		var lower=point-vector*palm(which)-shoulder
		var length=lower.length()
		if length<=Reach.UPPER+Reach.LOWER-1.8 and length>172.:
			var flex=acos(clampf((length*length-Reach.UPPER*Reach.UPPER-Reach.LOWER*Reach.LOWER)/(2.*Reach.UPPER*Reach.LOWER),-1.,1.))
			var offset=atan2(Reach.LOWER*sin(flex),Reach.UPPER+Reach.LOWER*cos(flex))
			var upper=wrapf(lower.angle()-PI*.5+offset,-PI,PI)
			var wrist=wrapf(vector.angle()-PI*.5-(upper-flex),-PI,PI)
			if wrist>=-.41 and wrist<=.925:
				attack=bias
				angle_safe=true
				return Vector3(upper,-flex,wrist)
		bias*=.5
	return Reach.solve(aim,shoulder,which,id)

func draw(glove,canvas,transform,hand,a,color,u):
	if not glove or u<.262 or kind=="look":return false
	var index=pose[0]
	if kind=="grip" and u<.499:index=2
	elif kind in ["lift","page"] and u<.449:index=4
	if index<0 or index>=FINGERS.size():return false
	hand_frame=index
	var box=Rect2(512*(index%3),512*floori(index/3.),512,512)
	var anchor=FINGERS[index][0]
	var pad=FINGERS[index][1]
	var axis=pad-anchor
	var mat=Transform2D(a+PI*.5-axis.angle(),Vector2.ONE*(Reach.PALM/axis.length()),0.,hand)
	canvas.draw_set_transform_matrix(transform*mat)
	canvas.draw_texture_rect_region(glove,Rect2(box.position-anchor,box.size),box,color,false,true)
	physical_tip=transform*(mat*axis)
	return true
