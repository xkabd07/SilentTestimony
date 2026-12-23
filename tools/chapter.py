"""Build the opening case from Sol's scene keys. This file contains the level, UI prompts and inspectable dossier data."""
from pathlib import Path
import json
P=Path(__file__).resolve().parents[1]
def make():
 d=json.loads((P/'writing/ch1.json').read_text('utf-8-sig'))
 beats=[]
 def add(node_type,**kw): beats.append(dict(type=node_type,**kw))
 def say(k,**kw): add('talk',key=k,lines=d[k],**kw)
 def evidence(id,name,source,note,**extra): return dict(id=id,name=name,source=source,note=note,**extra)
 def get(*a,**kw): add("get",**evidence(*a,**kw))
 def spot(k,x,y,name,source,note,opt=False,**more):
  return evidence(k,name,source,note,at=[x,y],optional=opt,lines=d[k],**more)
 def branch(key,ask,a,aid,b,bid,delta=(0,0)):
  add("choice",id=key,ask=ask,options=[dict(label=l,key=k,lines=d[k],delta=n) for (l,k),n in zip([(a,aid),(b,bid)],delta)])
 def cross(who,topic,claims,prs,idx,proof,wrong,hit):
  add('cross',who=who,topic=topic,statements=[dict(claim=c,press=d[p]) for c,p in zip(claims,prs)],index=idx,proof=proof,wrong=d[wrong] if wrong else [],hit=d[hit],key=hit)
 def job(tool,name,hint,**kw): add("bench",tool=tool,goal=name,hint=hint,**kw)
 add("slate",title="十三点零七分十二秒",sub="望津旧港区    /    11842.10.13    04:40",bg="loft",music="home")
 say("wake",cue="water",cg="wakecg",cuts={"3":"risecg"},until=4)
 add("field",bg="loft",loc="望津旧港  /  白序家",goal="到右侧厨房，启动住舱扫描",exit="查看回水管线",spots=[
 spot("heater",.291,.664,"供暖时段","睡眠舱 · 轮供记录","旧港区本月轮供，凌晨两点停暖，六点恢复。",True),
 spot("homebook",.66,.613,"上月扫描留存","住舱智核 · 本地缓存","上月记录包含三号接头和附近同径管壁，凹深约 1.5 毫米。",True),
 spot("window",.525,.156,"雾中缆灯","旧港窗外","轨道电梯的两根主缆没入低云。信号灯间隔出现，窗内只能看到穿过雾的光。",True,tool="air"),
 dict(id="leak",name="扫描三号接头",at=[.950,.357],optional=False,lines=[],action="valve")])
 say("valve",cue="signal")
 get("mail","匿名委托","智核本地收件 · 04:40","旧港区北，第三殡仪馆，B-114。没有署名。白序删除收件前在纸本留下了编号与时间。",kind="文书")
 say("knock",music="noir",loc="旧港公寓  /  玄关",time="05:06",cuts={"1":"doorcg"},until=6)
 branch("fee","接下委托以前，先问哪一件事？","这趟差事谁付钱？","fee_yes","前两位为什么推掉？","fee_no")
 get("claim","来访人的手书","谭峻转交 · 本人自述","署名陆原，五十五岁，二十一年前离港，七天前随织女三号返航。他称 B-114 中的是自己的堂弟。",kind="证言")
 say("paper",cue="paper",cg="papercg")
 job("reports","三份报告，能算几路独立的计时？","先并读三份报告的时间字段，再检查推算页脚与各页的出单来源。")
 get("p7","三张时间页","现场、法医、身份锚 · P-7","成文时间同为 13:07:12.000，出单源都是 P-7。体温推算未列误差区间。需要分别调原始信号。",kind="记录")
 get("stub","身份锚读取摘要","案发日 10.06 · B-114","登记号 W-7-0311-442。只追加，末次写入 13:07:12。计数五次，每次四字节。",kind="记录")
 say("paper_ok",cue="stamp")
 say("rail",bg="rail23",loc="货运线  /  前往第三殡仪馆",time="06:18",cue="train",music="lab",switch_at=5,switch_bg="morgue",switch_loc="第三殡仪馆  /  B2")
 add("field",bg="morgue",loc="第三殡仪馆  /  身份核验室",goal="核对遗体、夹持器与随身物证",exit="询问当班馆员",spots=[
 spot("seal",.944,.455,"门缝的封条","核验室 · 门下沿","封条编号吻合，纸纤维接得上，下方有灰。仅凭这一绺灰无法判断谁进过屋。",True,tool="optic"),
 spot("boots",.842,.525,"磨偏的工靴","证物台 · 靴底","右靴外侧磨偏，钉孔有灰白粗沙。货场有同类材料，具体来源和进入时间待查。",True,tool="optic"),
 spot("palm",.022,.354,"手部近照","柜侧 · 法医附页","右手指甲缝有油性暗红粉末，左手虎口有旧茧。旧茧和长期握工具相容，不能指认具体工种。",True,tool="optic"),
 spot("body",.157,.567,"B-114 检材照","法医原始封签","遗体左上第二磨牙有充填修复，磨耗较浅，估计约九个月。左无名指有旧伤，膝、肘留有低温损伤。",action="body"),
 spot("chair",.364,.51,"夹持器焦痕","核验台 · 垫面","软垫有三处弧形收缩，边沿有新翻起的焦屑。提示设备出现异常，形成准确时间仍待查。",action="chair",label="核验台"),
 dict(id="bag",name="随身物证袋",at=[.78,.51],optional=False,lines=d["bag"],action="bag")])
 say("keeper",time="07:02")
 cross("w","老廖  /  巡更记录",["核验的时候，门从里面锁。","上周三之后，没人用过这台子。","我摸过他的脖子，随后叫医务来。"],["press_lock","press_use","press_help"],1,"chair","fault","keeper_hit")
 get("statement","修订口供","馆员老廖 · 当面更正","约 13:20 闻到焦味后进门。老廖只看过预约表，无法证明之后未开机。",kind="证言")
 branch("keeper","如何记下老廖的更正？","保留两句，请他再念一遍","keeper_kind","请他亲笔签字确认","keeper_hard")
 add("if",id="keeper",index=0,lines=d["tray"],item=evidence("tray","巡查附条","老廖 · 自愿提供","小车的借还另记在手工附条上，可独立复查馆员巡查的大致时段，不能据此精确到秒。",kind="文书"))
 say("visitor",bg="waiting",time="08:10",loc="第三殡仪馆  /  等候室",music="sea",cg="lucg",until=2)
 get("letter","未署名的薄信","来访者陆原 · 纸本","『别去零号庭。』印字留有细小断点。这封信与今早智核收到的匿名消息渠道不同。",kind="文书")
 cross("l","陆原  /  归并前的准备",["母亲的位置在北区十七排。","我走时，修造厂拖欠了工钱。","他应该只等我回来办手续，没另外准备。"],["mother","yard","return_home"],2,"receipt","","dental_ask")
 get("ship","船医摘要的去向","陆原 · 口述及调阅许可","船时第九年补过左上牙。早期摘要随授权书转递，签收人未知。随返航交存的原始日志可另行调阅。",kind="证言")
 say("after_lu",bg="transit",time="16:15",loc="港区环线  /  返程",cue="train",music="pulse")
 job("writes","将锚的写入记录与法定签收页对齐","把同年同月的写入和签收拨到窗心，按铜舌留扣。再看卷尾折层，申请是否已有签收？")
 get("writes","多出的两条写入","签收页 × 物理计数","法定签收三次，另有一月九日和十月六日两次写入。摘要不含现场人员与流程发起者。",kind="核验")
 say("writes_ok")
 say("soup",bg="kitchen",time="19:42",loc="旧港公寓  /  家",music="home",cue="bowl",cg="soupcg",until=5)
 branch("soup","关于港区掉线，怎么答白栩？","别替我查，照工单值班","protect","只看公开的停机时段","allow")
 say("salt",cue="close22",cuts={"2":"saltcg"},places={"0":"旧港公寓  /  外廊","2":"旧港公寓  /  家"},sound_on={"2":"bowl"})
 job("registry","将返港与殡仪馆的两次登记投到同一列","展开双片，比对调档所用的字段，查看灰字的日期与原话。",time="21:03",music="noir")
 get("twins","两行在册","公示层 · 登记人陆原","十月六日，进港和馆内核验均在册，共用登记号 W-7-0311-442。11836 年灰注为“锚编号重复，建议人工复核。”",kind="记录")
 say("registry",music="noir",cue="signal",time="21:03")
 get("gap","空白预约段","治安署 · 回复","系统查不到对应预约，原始日志有缺段。档案馆已收冷备申请，预计三日。",kind="记录")
 say("morning",bg="street",time="08:00",date="11842.10.14",loc="旧港骑楼  /  乔氏齿科",music="sea",cue="wind",cuts={"2":"meetcg"},until=6)
 branch("permission","给纪行舟哪一种保全权限？","一起查原件，各签经手栏","permit","仅放行与本次核验有关的节录","limit",(1,0))
 say("dental_intro",bg="lab",time="09:20",loc="锚检站  /  附件库",music="lab",cue="paper")
 get("contract","续存契约","身份法庭 · 原契身份页","陆原远航期间由堂弟陆衡依法承名。归并需要核验，返港登记不足以证明身体归属。",kind="文书")
 job("dental","两颗左上第二磨牙，是同一次修复吗？","确认齿位，检查充填面。分别读船医卷和检材盘，圈出港历里的修复时间，再按齿位对读。")
 get("dental","船医签章页","织女三号 · 返航交存","左上第二磨牙，船时第九年，折合港历 11831。银汞合金 T-3-8827。随船日志约十一年前写成。",kind="核验")
 get("local","检材与门诊账","B-114 × 乔氏齿科","遗体检材对应望津 11841 进货批次，现金账为 11842.01.09。两份记录指向同一齿位、不同材料来源。",kind="核验")
 say("dental_ok",cue="stamp",cuts={"3":"jointcg"})
 add("if",id="permission",index=0,lines=d["promise"])
 say("desk",time="10:26",music="trial",cue="tick")
 pairs=[["p7","stub","成文时钟能代替锚原始读数吗？","同秒仅见于同一出单源。锚的底记录须单独保全。"],["dental","local","同一齿位留下了几条材料链？","船医记在港历 11831，望津记在 11842 年 1 月 9 日。两次用料批次不同。"],["contract","twins","谁能合法使用同一个名字？","契约容许承名，公示同号仍需两地原读数才能核实。"],["statement","chair","预约空白能否排除开机？","未预约不等于未使用。需用独立记录追查异常。"]]
 add("link",goal="将能互相检验的证据连起来",pool=["p7","dental","contract","statement","chair","stub","twins","local"],pairs=[dict(a=a,b=b,why=c,result=z) for a,b,c,z in pairs],done=[])
 job("verdict","写下可以共同承担的核验意见","分别判断计时、身体和公示登记能证明到哪一步。任何一项越过检材边界都要更正。",remedy=d["overreach"])
 branch("sign","原始读取还没到。如何递交这份意见？","只就查明的部分一起签字","sign_together","分列技术意见和程序保留","sign_separate",(1,0))
 say("closing",cg="watchcg",until=2,music="after",cue="stamp")
 return dict(vol=1,title='十三点零七分十二秒',loc='望津旧港  /  白序家',date='11842.10.13',bg='loft',side=0,beats=beats)
if __name__=='__main__':
 path=P/'source/data/book/001.json'
 result=make()
 path.write_text(json.dumps(result,ensure_ascii=False,indent=1),encoding='utf8')
 print('001 ->',len(result['beats']),'beats')
