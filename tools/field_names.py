"""A hotspot names the visible carrier. Evidence keeps the author's title.
Never publish the observation or a discovery hidden under the object as a hint.
"""
COVERS = {
'lease':'吊牌','mothercopy':'螺旋介质','permit':'墙角备案',
'photo':'蓝布相片夹','grant':'双环夹页','counter':'经办记录',
'books':'十一月护理册','short':'蓝条夹页','screen':'值班复盘片',
'sample':'住院原件','retake':'双联检验页','intake':'评估纸袋',
'ship':'报关摘件','split':'来历不明的薄片','route':'一对回执',
'roll':'票卷纸尾','mirror':'镜像存片','seal':'封箱压记','paper':'墓园名册',
'blank':'维护纸尾','trail':'替纸试验台','job':'取件原联',
'retired':'更正底稿','succession':'户籍册','statement':'托管季报','steward':'随货联','case':'条例附页',
'succ':'宪章修订本','hold':'灾后附则','remove':'委任审查册','care':'保障站副本',
'rack':'仓位签','meter':'拆装记录','press':'公报校样','body':'消防影像',
'casebox':'坡道称台','wet':'签收底单','pin':'货架留影',
'thermal':'验收原联','receipt':'地磅护封','raw':'随车工务袋','extension':'目录散页',
'sendfix':'本地发件','oldrole':'对站存件','juris':'中继公约',
'lesson':'《河谱》','wall':'迁移口述','map':'条约折图','cargo':'航班编组',
'dates':'工务照袋','words':'家书短札',
'dam':'水印双样','cal':'印模校修联','mass':'印纸库存簿',
'fourth':'蓝边母图','sixth':'错幅透片','eleven':'授权索引','mail':'邮路来件','pencil':'旧笔套',
'coord':'星位格纸','office':'地址表','rep':'印版保管簿',
'survey':'立项卷','set':'四项清单','change':'延期许可','proof':'两份目录',
'desk':'留样椅','attach':'拨款凭据','dock':'泊位图',
'native':'安置簿','signal':'星历原卡','therapy':'课程记录','return':'索引说明',
'worksub':'工账原件','familyfile':'家属许可','deliveryfile':'送达回执',
'fuel':'机组牌','catalog':'架位卡','temps':'测温双表','shelf':'架位图','fail':'回传叠页',
'grain':'目录台纸','search':'合并目录','stamp':'旧登记联','status':'回收签',
'film':'母片','reading':'校读表','draw':'旧街图','pair':'门板拓印',
'wheel':'轮距记录','transit':'验车轨','ttl':'换班封套','card':'皮工牌',
'summary':'预约封套','unlock':'开台原联','prop':'泊位表','right':'启封条款',
'rev':'接收联','wrap':'候选意见','role':'声明附页',
'outside':'井外收据','original':'原位照','extract':'送审件','second':'交接簿',
'rkready':'誓词薄页','rksign':'誓词旧联','rkwho':'压印见证',
'rkgrain':'印料封条','rkclock':'运输钟签','rkprint':'库存原联',
'rpbk':'银字旧书','rphas':'捐书实收册','rpsale':'移交单',
'rkplate':'测绘木版','rkmeas':'验险手图','rkglue':'整理旁注',
'rlthread':'蓝卷','rlcloth':'深灰帽样','rllamp':'纸柜目录',
'v4slip':'自留条','v4mix':'用途章','v4touch':'原盘外壳',
'v6hole':'闸口原片','v6time':'远站回放','v6cap':'湿箱外封',
'v6corner':'红纸照片','v6stitch':'门鼻包布','v6owner':'自持纸边',
}
EXCEPTIONS = {
('三合口 · 口述与图像对照架','ship'):'水箱行程签',
('槐安 · 末班保全台','cal'):'两站钟差',
('市档案馆 · 双层门外廊','fuel'):'油罐交割票',
('望津市档案馆 · 冷备外廊','seal'):'外门封条',
}
# Clay seals, exposed emulsion and old paper must be examined without
# moving the original. Selection still refers to the evidence itself.
VIEW_ONLY={
 '望津外层 · 旧纸退卷复核桌':{'familyfile'},
 '档案井 · 独立验片桌':{'original','extract'},
 '槐安 · 原手工收件隔间':{'rkready','rksign','rkwho'},
 '望津市档案馆 · 冷备外廊':{'seal'},
 '市档案馆 · 双层门外廊':{'shelf'},
 '过渡清点间 · 灰潮目录台':{'stamp'},
 '档案馆 · 胶片阅读架':{'film','pair'},
 '望津外层 · 第七组临开卷架':{'change'},
 '三合口 · 邮务外封保全间':{'v6cap'},
 '槐安 · 旧戏声带寄存室':{'v4touch'},
 '三合口 · 受潮信封保全室':{'v6stitch'},
 '槐安 · 末班保全台':{'summary'},
 '旧借还处 · 图书与装订牌':{'rpbk'},
 '堤图工作架 · 多层数码对读':{'rkplate','rkmeas'},
}
def physical_names(node):
    if node.get('type')!='field' or node.get('bg')!='archive':return
    labels=set()
    for prop in node['spots']:
        show=EXCEPTIONS.get((node['loc'],prop['id']),COVERS[prop['id']])
        assert show not in labels and 0<len(show)<=9, (node['loc'],show)
        labels.add(show)
        prop['label']=show
        if prop['id'] in VIEW_ONLY.get(node['loc'],()):prop['view_only']=True
