"""Give each address an illustrated room while keeping old scene ids stable.

A scene id drives music, assistant states, old sessions and chapter logic. The
address determines the actual plate, floor and physical mounting points.
A new address is a build error until it has an intentional assignment.
"""
from pathlib import Path
from collections import Counter,defaultdict
import re
P=Path(__file__).resolve().parents[1]
TARGET={'archive','tower','hall','morgue','ward','clinic','office'}
# Positions in thousandths of the *complete* plate, not the cropped camera.
# n = in original drawing, f = table overlay, m = held against wall, v = upright.
ANCHOR={}
def points(text):
 out={}
 for descriptor in text.split():
  key,x,y,m=descriptor.split(':')
  if key in out or m not in ['f','v','m','n']:raise ValueError(descriptor)
  out[key]=(int(x),int(y),m)
 return out
def place(name,plate,marks):
 if name in ANCHOR:raise ValueError(name)
 ANCHOR[name]=(plate,points(marks))

place('三号塔 · 检修平台','higharray','strip:155:350:n badgepos:431:579:n intercom:875:532:n')
place('中继站 · 公共广播卷带台','radiobooth25','loop:145:514:n school:394:603:n capacity:611:563:n sign:848:526:n')
place('深井 · 停火回执收集台','helixforum','out:104:595:n outer:410:566:n ack:577:569:n')
place('槐安 · 交接礼厅舞台后','oathsilk','dummy:130:463:n trueoath:487:580:f phot:807:520:n')
place('槐安 · 名册厅预备会议室','mandateseats','term:780:594:n slot:323:636:n copy:485:636:n house:619:636:n')
place('槐安 · 名册厅代投第十七位','proxyvault25','badges:285:589:n door:552:581:n cam:952:481:n')
place('槐安 · 新任临时文书交接桌','mandateseats','welfare:323:636:n demand:485:636:n transfer:619:636:n')
place('槐安 · 议会清算台','clerkbay25','pool:114:543:n roles:371:594:n wire:594:530:n board:840:633:n')
place('槐安 · 长明厅裁定公示桌','verdictbay25','ballot:120:574:n reform:319:588:n route:718:591:n roster:881:591:n')
place('槐安 · 第七墓园新账实地复核','northroad25','funds:137:579:n foot:451:643:n localfee:854:623:n')
place('三合口 · 候检厅互助行程桌','porthaven25','route:86:575:n medx:235:573:n copyx:372:485:n')
place('旧礼堂 · 条款工作台','councilrepair','samedoc:414:543:n contrast:121:524:n depth:633:575:f redact:894:570:n')
place('宁川 · 市立医院核验室','signedpalm','contact:713:521:n transfer:557:568:f clinic:438:568:f verdict:840:570:v')
place('第三殡仪馆 · 封存公证台','notaryice','form:91:501:n cuff:311:625:n stamp:692:626:n names:804:628:n')
place('第三殡仪馆 · 西三小桌','notaryice','id:91:501:n admission:691:626:n receipt:804:628:n roll:311:625:n')
place('第三殡仪馆 · 核验灯下','morilight','anatomy:99:549:n teeth:378:609:f med:582:610:f bag:789:593:n')
place('第三殡仪馆 · 领取廊道与旧柜','returnward','brace:178:467:n walkin:392:612:f notpay:503:624:f work:610:612:f fold:787:518:n')
place('宁川 · 医院衣物与家属服务台','returnward','clothes:391:612:f rules:503:624:f new:610:612:f')
place('宁川 · 独立身份与人身保全台','signedpalm','body:712:514:n dissent:430:565:f trap:559:564:f custody:840:551:v')

place('乔氏齿科 · 诊室','pearlchair','note:76:671:n img:917:346:n intake:927:614:n')
place('中央医疗中心 · 放射科阅片室','scanloft25','called:299:596:n pass:490:600:n deskcopy:691:593:n')
place('中央医疗中心 · 医务处阅览间','deedbay25','main:505:590:n ninth:331:565:n speech:689:579:n')
place('中央医疗中心 · 原件核看室','inkbay25','prints:316:583:n reissue:516:609:n system:696:590:n')
place('中央医疗中心 · 九床交接复核点','wardline25','board:200:539:n order:390:563:f witness:553:563:f')
place('中央医疗中心 · 床位调度复核','wardline25','broken:200:539:n held:390:564:f edge:555:564:f')
place('宁川 · 脊柱外科走廊旁证桌','carebridge','cust:317:562:f form:498:562:f clip:683:562:f')
place('宁川 · 监区医疗护送外候台','passage25','phone:154:604:n keys:500:510:n sheet:847:597:n')
place('急诊 · 手工交接台','emergency25','med:166:541:n form:376:535:n monitor:606:508:n queue:771:581:n')
place('中央医疗中心 · 交通券留存台','carebridge','rppart:320:565:f rplog:506:565:f rppanel:680:565:f')
place('中央医疗中心 · 示范台及放映边桌','irismed','v2acard:447:637:n v2astring:756:627:n v2aproject:275:610:n')
place('家事登记处 · 原件阅览台','dualwills','paperwill:177:569:n compare:483:448:n ticks:789:441:n')
place('宁川 · 静水公寓1104室','fallenseat','chair:143:556:n forensic:427:566:n after:893:777:n zero:610:491:n')
place('槐安 · 名册厅公开排号处','mandateseats','rpneed:323:636:n rpseat:485:636:n rpstaff:619:636:n')
place('槐安 · 边区值班公开台','gingkohall','rplist:102:593:n rpgate:321:629:f rphalt:548:625:n')
place('宁川 · 审计楼前公开说明室','signedpalm','rpaward:339:567:n rpban:557:566:v rpschool:844:552:f')
place('旧港街公所 · 一楼登记台','dualwills','rpnotice:816:437:n rpentry:173:562:n rpstaff:626:589:f')
place('礼堂后间 · 刻印检查台','councilrepair','rkedge:632:575:f rkcopy:115:510:n rkhold:891:565:n')

place('深井 · 站医疗临时证物桌','wellcare','send:331:594:n receiver:479:633:f orderold:623:634:f act:768:594:n')
place('深井 · 可移动听证阅件台','tugtray25','send:201:484:n exec:511:591:n read:802:453:n')
place('深井 · 门帘内侧与伤情见证台','mendtray25','dressing:204:522:n image:493:440:n accounted:791:553:n')
place('深井 · 见证原件台','hearingloop25','full:278:559:n independent:481:574:n stop:731:575:n')
place('深井 · 合并封存工作面','triagevault25','aid:245:603:n signal:472:543:n access:817:592:n')
place('深井 · 枯灯号观测与引航台','beaconbay25','mirror:208:518:n broadcast:467:549:n yardbits:752:550:n')
place('深井 · 病床前更正卷','wellcare','rpsearch:331:594:n rpload:479:633:f rpnotice:768:594:n')
place('深井 · 借调清册与原落点示意','wellcare','rksign:331:594:n rkbox:624:634:f rkdoor:768:594:n')
place('三合口 · 音像与病历隔离桌','portinterview25','bridge:210:567:n book:376:590:n uid:532:576:n shore:679:615:n label:824:585:n')
place('三合口 · 临检室本人照护记录','portcare25','self:405:598:n old:565:568:n treat:750:560:n')
place('三合口 · 自愿复核室的档案见证台','portconsent25','only:354:610:n time:502:606:n fee:716:578:n')
place('三合口 · 楼口药车交接','portdelivery25','drug:286:608:n door:502:467:n faildrug:892:462:n')
place('三合口 · 照护走廊的个人复查位','portcare25','selfreport:405:596:n relletter:565:562:n carepers:751:565:n')
place('三合口 · 临时学堂走廊','rivernotes','rlpen:305:524:n rlbox:622:500:n rlteacher:749:534:n')
place('药品转运台 · 封口与时间对照','nightdrug25','rkstamp:228:495:n rkbag:612:495:n rkclock:420:258:n')
place('临时医点 · 失物三份原件','dockaid25','vbox:185:594:n vloose:487:750:n vclock:838:594:n')

place('槐安 · 戏场衣扣店后桌','arc4a','v4now:439:593:f v4owed:593:593:f v4get:780:642:f')
place('槐安 · 茶摊巷内公开排演','arc4b','v4tail:359:585:f v4sit:530:585:f v4lic:673:585:f')
place('望津治安署 · 二楼值班室','policebay25','book:184:619:n cache:493:679:n index:807:605:n')
place('治安署 · 纸质保全台','exhibithall25','ink:832:551:n form:387:573:n lens:171:627:n ticket:609:557:n')
place('治安署 · 两案分存台','silverbook','notice:826:595:n register:184:598:n audit:615:582:n admit:420:617:n')
place('治安署 · 铁架物证库','greyarchive','finger:134:542:n holes:372:615:n rule:618:590:n ninth:846:585:n')
place('治安署 · 联单保全长台','silverbook','roll:182:588:n scale:830:596:n sig:413:615:n time:615:590:n')
place('槐安 · 北门管理房','northticket','stamp:235:655:f shift:345:610:n sleeve:577:534:n jam:887:532:n')
place('槐安 · 总统府交接室','mandatewing','oath:381:625:n trigger:621:546:n operator:815:565:n district:94:600:n')
place('槐安 · 数据中心访问值班间','tideshelf25','self:111:581:n budget:388:589:n media:816:536:n')
place('槐安 · 第一数据中心测试间','quorumbay25','profile:122:501:n corpus:348:470:n queue:632:655:n heat:878:456:n')
place('槐安 · 宪章阅览库临时柜','mandatewing','holdhome:376:632:n maintenance:839:550:n renter:94:603:n')
place('槐安 · 印务交接柜','northticket','rkstock:349:612:n rkcheck:889:539:n rkpress:768:656:n')
place('望津 · 原报签发夹与音轨桌','misprint','v2a0grant:223:555:n v2a0paper:469:571:n v2a0reel:738:520:n')
place('宁川 · 暖棚门侧受理桌','arc5a','v5blank:319:615:f v5owner:416:615:f v5visit:506:615:f')

place('中央医疗中心 · 器具周转厅','supportcare','rkclean:425:738:n rkwheel:347:711:n rkgate:629:520:n')
place('卫生署 · 清洗间与器具库窗口','supportcare','rkclass:448:526:n rklens:630:510:n rkstock:823:521:n')
place('东墙坡口 · 大人与孩子的视线','slope','rlslope:177:733:n rlglass:821:251:n rllamp:576:514:n')
place('望津 · 短场后台与旧道具台','propbench','v2a1turn:395:572:n v2a1dry:581:567:n v2a1door:782:565:n')
place('望津 · 公演首看与授权复核','propbench','v2a00plan:392:572:n v2a00poster:584:565:n v2a00crew:781:560:n')
place('望津 · 旧剧场走位实测','propbench','v2a10entry:396:567:n v2a10shadow:585:563:n v2a10close:785:566:n')
place('望津 · 暖台出入口与小器具桌','propbench','v2a11lamp:390:570:n v2a11row:583:565:n v2a11offer:779:560:n')
place('深井 · 访客带来的暖房交替原簿','shaftglass','v3a0gift:356:605:n v3a0wash:500:609:n v3a0vent:615:609:f')
place('深井 · 分户养护见证台','shaftglass','v3a1held:736:561:n v3a1guest:507:603:n v3a1room:352:600:n')
place('三合口 · 临邮台与旧回邮信夹','portfront25','v6note:236:590:n v6empty:424:497:n v6wet:664:541:n v6slot:852:523:n')

SITES={}
def at(plate,names):
 for loc in names.split('|'):
  if not loc.strip():continue
  if loc in SITES:raise ValueError((loc,plate))
  SITES[loc.strip()]=plate

at('higharray','望津港 · 三号塔门岗')
at('darktower25','旧港区 · 港区中继站')
at('signalspine','港区中继塔 · 上层值班隔间|旧港中继站 · 外门钥匙板')
at('radiobooth25','望津港 · 中继站公共广播机房|中继站 · 北坡公告发回查收|中继站 · 从北坡回来的交班窗')
at('deep','深井 · 三号阵列检修平台')
at('helixforum','深井 · 防务档案受理厅|深井 · 公开复核厅')
at('mandateseats','槐安 · 名册厅二楼|槐安 · 名册厅表决席|槐安 · 名册厅封箱与异议台|槐安 · 名册厅新务登记桌|槐安 · 名册厅背侧换岗说明台')
at('westwindow25','槐安 · 名册厅二楼侧窗')
at('proxyvault25','槐安 · 名册厅地下二层')
at('rollporch25','槐安 · 名册厅门廊')
at('gingkohall','槐安 · 长明厅听证|槐安 · 合议庭廊下|槐安 · 长明厅侧登记台|槐安 · 宪章阅览库外廊|槐安 · 长明厅外庭讲席|槐安 · 交接礼外侧公开台')
at('verdictbay25','槐安 · 长明厅外庭说明台|槐安 · 长明厅限阅席')
at('rollporch25','槐安 · 长明厅外庭')
at('porthaven25','三合口 · 二号候检厅|三合口 · 候检厅内廊')
at('relaylobby','三合口 · 候船通廊|三合口 · 候检厅水茶间')
at('civicstairs25','望津市政厅 · 台阶')
place('九号院 · 临时民政桌','courtyard25','tag:167:593:n civil:593:578:n map:372:604:n stamp:815:600:n')
at('courtyard25','南区 · 九号院染布棚')
at('medoffice','旧市政厅 · 会计室')
at('silverbook','监察院 · 楼梯间临时收件桌')
at('councilrepair','望津旧礼堂 · 重建宪章提案会|旧礼堂后间 · 具名效验台|旧礼堂 · 证词付印小窗|望津 · 旧礼堂家属窗')
at('morilight','第三殡仪馆 · 地下二层核验室|第三殡仪馆 · 三号冷柜')
at('notaryice','第三殡仪馆 · 西三公证室|第三殡仪馆 · 避雨廊')
at('reedrack','第三殡仪馆 · 门厅|望津第三公墓 · 北坡小寄存室')
at('returnward','宁川 · 医院纸衣存领柜|宁川 · 临收袋共用窗|宁川 · 市立医院家属服务台')
at('signedpalm','宁川 · 市立医院前台|宁川 · 市立医院手写收件桌|分院 · 封缄费用核页')
at('scanloft25','中央医疗中心 · 阅片预约窗|中央医疗中心 · 影像阅片室')
at('irismed','中央医疗中心 · 公共展示廊')
at('medoffice','中央医疗中心 · 医务处|中央医疗中心 · 部署演示会议室|中央医疗中心 · 质量与安全办公室|中央医疗中心 · 医患调解室|望津卫生署 · 听证厅西廊|卫生署 · 北廊备用等候室|望津医事法庭 · 冬青院问询台')
at('wardline25','中央医疗中心 · 医务处门外')
at('wardline25','中央医疗中心 · 九层重症医学科|中央医疗中心 · 护士站|中央医疗中心 · 交接箱前|中央医疗中心 · 九层交班走廊|中央医疗中心 · 重症病区|中央医疗中心 · 重症区缓冲间|中央医疗中心 · 重症调度区')
at('emergency25','望津中央医疗中心 · 四楼临时护士站|望津中央医疗中心 · 急诊候诊区')
at('nightdrug25','望津中央医疗中心 · 应急药房')
at('medramp25','医院接驳廊 · 车载回放|医院接驳廊 · 回车台|医院接驳廊 · 派工柜|医院接驳廊 · 签收窗')
at('nightbay','望津 · 中央医疗中心纸号窗|中央医疗中心 · 护理台的公用热壶|槐安 · 安渡第二医院交班栅|中央医疗中心 · 投递柜侧门')
at('thirdlanding25','中央医疗中心 · 后门消防梯')
at('carebridge','中央医疗中心 · 九层等候区|中央医疗中心 · 住院大厅|中央医疗中心 · 更衣间门外|槐安 · 安渡第二医院后门|槐安 · 安渡医院换班侧廊|宁川 · 市立医院脊柱外科|宁川 · 市立医院急诊入口|中央医疗中心 · 门诊交通券窗口|中央医疗中心 · 后门雨棚|宁川 · 市立医院安置廊')
at('restbay25','中央医疗中心 · 康复病房|中央医疗中心 · 第七层病床边')
at('coveward','宁川 · 市立医院临时观察区')
at('patientleave25','中央医疗中心 · 东区特需病房')
at('winterinn','槐安 · 北门旅社客房|槐安 · 夜间客房')
at('guestroom','宁川 · 淮安里旅社客房')
at('palminn25','宁川 · 淮安里旅社柜台|宁川 · 淮安里旅社')
at('innlobby','槐安 · 北门旅社')
at('wellcare','深井 · 生活区医疗室|深井 · 主区询问小窗|深井 · 医疗复核室|深井 · 病区见证室|深井 · 临时问询室|深井 · 防务厅下层急救点|深井 · 病床旁的后勤见证台|深井 · 站医疗借物还件窗|深井 · 门信息联络台|深井 · 生活区医疗帘外|深井 · 家属受援转交窄窗|深井 · 港口民用暂存联校验台|深井 · 家属见证室归还桌|深井 · 医疗归还篮的实物桌|深井 · 复核室汤桌|深井 · 内窗复核旁桌|深井 · 诊疗室旁保管台|深井 · 医疗区家属换条处|深井 · 家属见证与报失侧窗')
at('bedwell','深井 · 站医疗留观床|深井 · 外窗病床|深井 · 黎奶奶床边|深井 · 病床边独立接待点|深井 · 医疗留观区外帘|深井 · 病床边疏散物复核桌|深井 · 病床外借物桌|深井 · 闻讯处与病房交界窗')
at('dockaid25','望津港临时医点 · 货门')
at('stepboy25','望津治安署 · 正门台阶')
at('memorial25','第三殡仪馆 · 一楼接待窗')
at('inkshop25','旧港区 · 水泥巷墨铺')
at('nightdrug25','北区 · 临时药品转运')
at('register20','监察院 · 应急档案分收处')
at('deedhall25','望津市政厅 · 三号窗口后室')
at('harbormedic','望津临时医疗点 · 证物外台|临时医务点 · 学校撤离接收|过渡库 · 撤出校工和记者的确认处|临时病区 · 家属签收窗')
at('portclinic25','三合口 · 四层临检室')
at('rivernotes','三合口 · 临检层居民讨论桌|三合口 · 临检室外候诊席')
at('rivercare','三合口 · 照护临区换牌桌|三合口 · 临检室外就诊物品柜|三合口 · 临检室平层回廊|三合口 · 临检室床边桌|三合口 · 临住物资门槛旁')
at('dualwills','身份法庭 · 副庭长办公室|家事登记处 · 二号窗口|家庭事务署 · 当值档案台|同渡婚介 · 前店')

at('registrar25','星际条约监察院 · 院长办公室')
at('policebay25','治安署 · 代领争议受理室')
at('silverbook','星际条约监察院 · 夜间值班室|望津治安署 · 询问室|监察院 · 夜间值班室')
at('greyarchive','望津治安署 · 东区灰潮物证库|商业银行旧城支行 · 档案库')
at('misprint','望津 · 健康周报排印间|宁川 · 边巷公告修版桌')
at('arc4a','槐安 · 戏场衣扣店债权核对桌')
at('arc4b','槐安 · 侧房安全演出席')
at('arc1b','旧港 · 骑楼边援助小桌')
at('duo1','锚检站 · 晚班取物窗')
at('mealport','槐安 · 名册厅厨房侧廊')
at('claimport','旧港 · 理赔临时借还窗')
at('arc3c','深井 · 居民组借影桌')
at('arc5c','宁川 · 过渡公房窗边')
at('arc5a','宁川 · 旧楼干区复居屋')
at('twinhooks','水泥巷 · 私物看样间')
at('duo7','旧港 · 晚班借用示范台')
at('portbook25','三合口 · 私人取件后面的临窗桌')
at('nightbay','中央医疗中心 · 送餐缓冲门外|中央医疗中心 · 七层热食架|中央医疗中心 · 余餐复核点')
at('coveward','三合口 · 临住层矮床试用间')

at('propbench','望津 · 夜场木偶小戏间|望津 · 公益剧场更正版展示台|望津 · 旧剧场合作试台|望津 · 社区共享屋木偶暖台')
at('shaftglass','深井 · 病区边的街坊复核组|深井 · 病区外侧园艺接应桌')
at('slope','旧港中继站 · 东墙下坡')
at('supportcare','卫生署 · 康复器具兼用库|中央医疗中心 · 器具缓冲间|中央医疗中心 · 西门公用借椅窗|中央医疗中心 · 器具归还点')
at('wafermail','宁川 · 留港信箱副收处')
at('portfront25','三合口 · 旧书店临邮台')
at('rivernotes','中央医疗中心 · 读物与小额结款台|中央医疗中心 · 等候间有声书角|中央医疗中心 · 等候间书车|中央医疗中心 · 公用书车登记处')
at('spares25','宁川 · 旧备件库事务附柜')
at('arc5a','宁川 · 漕善里临时暖棚')
at('northticket','槐安 · 长明园后工钱台|槐安 · 长明园临时领料台')
at('misprint','望津 · 后街合作坊出纳角')


# Stand-alone rooms for scenes which have not yet been assigned at the
# district level. Track them through the same art and location checks.
place('临床信息科 · 双终端阅查位','twinclinic25','schema:201:564:n scans:501:556:n legacy:783:582:n')
at('twinclinic25','中央医疗中心 · 临床信息科|中央医疗中心 · 信息科检验桌')
at('westdock25','中央医疗中心 · 西门通道')
at('swornbay25','望津卫生署 · 医事听证厅|望津卫生署 · 床位续查听证')
place('望津卫生署 · 听证阅件席','swornbay25','model:185:580:n final:500:606:n schedule:816:582:n')
at('admit25','中央医疗中心 · 住院接待台|中央医疗中心 · 住院结算处')
at('hollycourt25','望津医事法庭 · 正门引道|医事法庭 · 大门台阶|医事法庭 · 冬青院')
at('eclipsegallery25','望津医事法庭 · 审理席')
place('望津医事法庭 · 三处原档并置','eclipsegallery25','phys:170:447:n bio:500:505:n end:825:472:n')
EXTRA={('transit','中央医疗中心 · 西门通道'),('lab','中央医疗中心 · 临床信息科'),('lab','临床信息科 · 双终端阅查位'),('lab','中央医疗中心 · 信息科检验桌'),('street','旧港东边 · 周荻洗衣店'),('lab','监察院 · 异地会见室')}
at('rinsearc20','旧港东边 · 周荻洗衣店')
EXTRA.update(('court',loc) for loc in ('望津卫生署 · 医事听证厅','望津卫生署 · 听证阅件席','望津卫生署 · 床位续查听证'))
EXTRA.update(('court',loc) for loc in ('望津医事法庭 · 审理席','望津医事法庭 · 三处原档并置'))
EXTRA.update(('garden',loc) for loc in ('望津医事法庭 · 正门引道','医事法庭 · 大门台阶','医事法庭 · 冬青院'))
at('signalbooth20','监察院 · 异地会见室')
place('深井 · 防务受理厅侧室','deedhall25','old:230:505:n current:496:469:n gap:798:498:n')
EXTRA.update([('lab','监察院 · 应急档案分收处'),('street','南区 · 九号院染布棚'),('street','九号院 · 临时民政桌'),('lab','监察院 · 楼梯间临时收件桌')])
EXTRA.add(('relay','深井 · 防务受理厅侧室'))
at('polarward25','深井 · 防务厅出入口')
at('cavernpier25','深井 · 井口客运栈桥|深井 · 离港栈桥|深井 · 栈桥下层')
EXTRA.update([('harbor','深井 · 井口客运栈桥'),('harbor','深井 · 离港栈桥'),('deep','深井 · 井口客运栈桥')])
EXTRA.add(('deep','深井 · 防务厅出入口'))
EXTRA.update([('street','旧港区 · 水泥巷墨铺'),('lab','望津市政厅 · 三号窗口后室')])
place('深井 · 阵列只读阅件层','readbay25','suggest:190:457:n receipt:501:489:n work:809:469:n')
EXTRA.add(('relay','深井 · 阵列只读阅件层'))
at('coldgate20','深井 · 通信层观察室')
EXTRA.add(('relay','深井 · 通信层观察室'))
place('深井 · 盲井上层栈桥','navbridge25','bridge:129:416:n message:500:428:n emerg:873:529:n')
at('navbridge25','深井 · 井口维修平台|深井 · 盲井维护入口|深井 · 三号平台外桥')
at('wellmouth20','深井 · 盲井岔口')
at('polarward25','深井 · 医疗区通道')
at('beaconbay25','深井 · 旧数据观测台')
for bg,room,site,desk,marks in [
 ('deep','heatgarden25','公共暖房复工试窗','暖房南苗床复验出入口',
  'v3a00map:176:646:n v3a00film:481:652:n v3a00shift:727:609:n'),
 ('yard','dyewaste25','染房余热寄育台','染房闲热架与保温时段牌',
  'v3a01slots:214:604:n v3a01waste:516:597:n v3a01name:767:601:n'),
 ('deep','seedtransit25','街坊公用暖廊入口','暖廊车道与值守墙',
  'v3a10out:114:687:n v3a10aisle:476:555:n v3a10watch:883:424:n'),
 ('street','nurseryphoto25','井口老照相棚领苗点','交换会实际领取台',
  'v3a11old:203:584:n v3a11pass:476:613:n v3a11pledge:744:602:n')]:
    site,desk=['深井 · '+s for s in (site,desk)]
    at(room,site)
    place(desk,room,marks)
    EXTRA.update(((bg,site),(bg,desk)))
EXTRA.update(('observatory',loc) for loc in ['深井 · 旧数据观测台','深井 · 枯灯号观测与引航台'])
SITES['深井 · 病区见证室']='hearingloop25'
SITES['深井 · 医疗复核室']='triagevault25'
EXTRA.add(('ward','深井 · 生活区医疗室'))
at('arc3b','深井 · 中继食堂')
EXTRA.add(('cafe','深井 · 中继食堂'))
EXTRA.update(('well',loc) for loc in ['深井 · 盲井上层栈桥','深井 · 井口维修平台','深井 · 盲井维护入口','深井 · 三号平台外桥','深井 · 盲井岔口'])
from archive_places import install as install_archives
at('quorumbay25','槐安 · 第一数据中心')
at('northforum25','槐安 · 长明园北道')
place('槐安 · 长明园与议事台阶','northforum25','sign:697:408:n map:302:417:n fee:57:609:n dispatch:951:580:n')
place('槐安 · 长明园西坡扶手','westrail25','plaque:134:336:n bill:751:362:n clerk:877:509:n')
EXTRA.update(('garden','槐安 · '+name) for name in ('长明园北道','长明园与议事台阶','长明园西坡扶手'))
EXTRA.add(('audit','槐安 · 议会清算台'))
EXTRA.add(('garden','槐安 · 第七墓园新账实地复核'))
place('槐安 · 中车台等候区','fleetdesk25','urgent:222:604:n fleet:499:581:n cab:766:651:n')
at('fleetdesk25','槐安 · 边区保障站中车台')
EXTRA.update([('relay','槐安 · 边区保障站中车台'),('relay','槐安 · 中车台等候区')])
EXTRA.update([('lab','槐安 · 第一数据中心'),('lab','槐安 · 第一数据中心测试间')])
place('槐安 · 长明厅计票室','relayvote25','chime:166:531:n service:346:612:n read:542:487:n totals:820:549:n')
place('槐安 · K-17 代投亭','ballotdoor25','wax:204:776:n maint:361:494:n fail:617:457:n paper:807:539:n')
at('ballotdoor25','槐安 · 第七墓园北门')
EXTRA.update([('garden','槐安 · 第七墓园北门'),('garden','槐安 · K-17 代投亭'),('lab','槐安 · 长明厅计票室')])
from field_names import physical_names
install_archives(place,at)
place('三合口 · 老书店借件后桌','portbook25','v6sign:211:566:n v6map:503:574:n v6ask:787:550:n')
place('三合口 · 老书店私人取件桌','portbook25','v6hold:211:566:n v6outer:503:574:n v6no:787:550:n')
EXTRA.update(('cafe','三合口 · '+s) for s in ('老书店借件后桌','老书店私人取件桌'))
at('eastgate25','宁川 · 东堤入境闸|宁川 · 东堤线车厢')
EXTRA.update(('city','宁川 · '+s) for s in ('东堤入境闸','东堤线车厢'))
place('宁川 · 梧桐里六号楼走廊','wutong25','rail:127:576:n track:374:780:n arrival:683:436:n scores:934:419:n')
at('wutong25','宁川 · 梧桐里六号楼')
EXTRA.update(('street','宁川 · 梧桐里六号楼'+s) for s in ('','走廊'))
def shore(art,bg,rooms):
 for room in rooms:
  name='宁川 · '+room if ' · ' not in room else room
  if rooms[room]:place(name,art,rooms[room])
  else:at(art,name)
  EXTRA.add((bg,name))
at('passage25','望津治安署 · 安全羁押入口')
at('policebay25','羁押站 · 现场保全值守台')
at('portcare25','望津旧港 · 羁押站外医务室|望津临时医疗点 · 观察病房')
shore('alleycall25','street',{'水泥巷 · 升降台外和两间窗':'vwall:455:595:n vpaper:528:531:n vcare:788:554:n','水泥巷 · 旧升降台侧槽':'','升降台 · 固定收录和临时点位':'vrail:223:483:n vpaper:529:532:n vother:803:558:n','东水泥巷 · 双处新铃试停':'','升降台楼梯下 · 改位后的现场对照':'vfloor:220:476:n vsleep:536:539:n vnotice:801:552:n'})
shore('alleycall25','loft',{'水泥巷 · 雨窗外的楼梯坪':''})
shore('souparcade25','kitchen',{'旧港 · 后巷汤台':'','旧港 · 汤摊归还座':'','旧港 · 夜门汤台':''})
shore('clearance25','street',{'旧港区 · 档案井侧墙':'','望津旧港 · 档案井侧墙':''})
shore('emergency25','court',{'望津旧礼堂 · 救援来件台':'','旧港临时接件窗 · 错拘预备案':''})
shore('shafttest25','relay',{'港区中继站 · 夜班公示桌':'','工勤换班桌 · 影印和原件对列':'rpclaim:317:583:n rpact:673:575:n rpbox:851:609:n'})
shore('radiobooth25','relay',{'中继站 · 公用账单接收窗':'','接收窗 · 双时标检查架':'rkout:142:518:n rkin:406:597:n rkmin:840:552:n','旧中继站 · 夜间封存台':''})
shore('coverdesk25','court',{'旧礼堂 · 原记录及撤销说明':''})
shore('northyard25','street',{'北坡小学 · 两处布告栏':'schools:138:600:n minute:298:651:n loop2:503:632:n guard:680:625:n ear:891:688:n'})
shore('shafttest25','relay',{'旧港中继站 · 隔离维护间':'','中继站 · 封闭台架':'inside:114:512:n else:310:608:n tray:855:601:n ledger:683:578:n','中继站 · 审核收件台':'vacant:114:512:n late:310:608:n reserve:683:578:n appeal:855:601:n'})
shore('coverdesk25','court',{'望津分院旧礼堂 · 临时共同记录台':'','旧礼堂 · 三证对读长椅':'tape:169:637:n desk:365:631:n other:581:652:n copies:804:629:n'})
shore('clearance25','blackout',{'望津 · 三号冷井外警戒线':'','望津 · 过渡库侧廊':'','望津过渡库 · 现场调配板':'meet:255:537:n seal:405:545:n exit:587:526:n joint:758:513:n'})
shore('countervacant25','lab',{'监察院 · 原院长室':'','监察院 · 临时回避交接':''})
shore('mendingbay25','harbor',{'旧港 · 冷槽公开验物桌':'','冷槽 · 林铁成的在场检物台':'vfold:333:681:n vcarry:526:611:n vlog:820:581:n'})
shore('linerroom25','clinic',{'冷槽后室 · 共同验物':'','隔间验物台 · 私物脱离架':'vident:326:732:n vfract:512:529:n vpermit:803:623:n','旧港临时修配 · 配置保护台':'','修配室 · 可使用和保全区':'vfilled:514:607:n vistore:201:580:n vworker:809:630:n'})
shore('switchlid25','office',{'旧港 · 训练物押运核对桌':'','押运核对桌 · 两个灰容器':'vslit:909:626:n vschool:528:556:n vtime:204:599:n'})
shore('eastpier25','harbor',{'望津旧港 · 东侧货运栈桥':'','旧港 · 东栈桥交接台':'bank:160:625:n dock:359:582:n plan:626:629:n cargo:850:644:n'})
shore('emergentmail25','lab',{'望津分院 · 应急收件窗':''})
shore('countersealed25','lab',{'监察院 · 担保会签室':''})
shore('stairfive25','street',{'五号梯 · 封墙下住户实勘':'stair:129:675:n arrival:382:498:n actual:540:528:n lines:736:510:n chat:899:466:n','三号楼 · 临时住户门前':''})
shore('belongings25','relay',{'望津 · 中继塔楼下寄存台':''})
shore('relaydrawer25','relay',{'望津 · 中继迟到件值守间':'','中继值守间 · 迟到件存台':'old:165:559:n receipt:387:547:n raw:628:575:n route:842:559:n'})
shore('freightramp25','harbor',{'港务 · 医点回车线':'','三道闸转运台 · 路牌和独立签':'vdepart:199:568:n vcold:522:572:n vmap:814:585:n'})
shore('windreceiver25','relay',{'港区闸口 · 风棚收音小间':'','风棚 · 两个收音点回执':'vrough:283:555:n vlisten:566:568:n vwork:854:588:n'})
shore('souparcade25','court',{'南街 · 粥棚公开询问桌':'','粥棚 · 三联临时查票桌':'rpslip:680:491:n rpmark:266:712:n rptab:548:332:n'})
shore('twinrise25','street',{'南街 · 灶台和共用楼梯':'','共用楼梯 · 居民面签处':'rlstep:500:675:n rldoor:217:734:n rlcart:808:733:n'})
shore('darkstreet25','street',{'旧港区 · 南街寻人桌':''})
shore('porthome25','orbit',{'三合口联程船 · 邮夹':''})
shore('portgarden25','garden',{'三合口 · 安置医院露台':'','三合口 · 露台临时文书桌':'account:182:615:n route:368:674:n keep:627:644:n reach:815:551:n'})
shore('portaccess25','garden',{'三合口 · 独立遗忘权接待台':'limit:218:548:n leak:500:475:n rights:779:557:n'})
shore('portthermal25','relay',{'三合口 · 旧维护平台':''})
shore('porthome25','orbit',{'三合口 · 联程船舷窗':''})
shore('portmail25','harbor',{'三合口 · 邮务转投小桥':'v6dur:500:518:n v6gate:160:581:n v6store:839:573:n','三合口 · 转投口箱检桌':''})
shore('portfront25','border',{'三合口 · 匿名返件摊':'v6cancel:851:529:n v6name:222:590:n v6real:662:543:n','三合口 · 匿名返件摊结束':'','三合口 · 受潮件返领窗':''})
shore('portindex25','city',{'三合口 · 旧地图停用台':'','三合口 · 站务与医务并列接收台':'hide:227:557:n prompt:345:548:n outpost:567:521:n copy:797:599:n'})
shore('portdelivery25','ward',{'三合口 · 四层东口接驳座':''})
shore('portcare25','ward',{'三合口 · 临检室休息舱':''})
shore('portcare25','clinic',{'三合口 · 四层休息舱':''})
shore('portinterview25','clinic',{'三合口 · 四层访谈室':''})
shore('portconsent25','clinic',{'三合口 · 自愿复核室':''})
shore('portrelay25','relay',{'三合口 · 第三站信号联查台':'rkfirst:210:611:n rkold:499:539:n rknew:779:578:n'})
shore('portinn25','cafe',{'三合口 · 老旅社后面的候客桌':'','三合口 · 老旅社候客桌':'rlpot:234:395:n rlroof:565:511:n rlhand:827:519:n'})
shore('portfull25','court',{'三合口 · 三方公开听证厅':'','三合口 · 公开听证证物墙':'file:139:600:n water:374:609:n born:583:628:n delay:822:625:n'})
shore('portpetition25','court',{'三合口 · 听证厅第一排':'','三合口 · 听证附议文书台':'pay:365:444:n teach:548:510:n wrong:812:482:n','三合口 · 听证台空席旁':'','三合口 · 听证见习书记桌':'rpchair:246:546:n rpmail:548:510:n rproom:812:482:n'})
shore('porthaven25','hall',{'三合口 · 听证厅门外':''})
shore('riverstove25','cafe',{'储运巷面馆':''})
shore('returnward','ward',{'市立医院遗物领取窗':''})
shore('eastgate25','transit',{'东堤客车站':''})
shore('stilllab25','street',{'静水公寓夜班工具间':'','公寓夜班工具间':'chem:209:493:n shift:375:531:n alarm:512:484:n oldmail:649:528:n'})
shore('stilldesk25','street',{'静水公寓门房':'','静水公寓接件小桌':'shoe:270:562:n hab:457:567:n lift:665:564:n'})
shore('drywell25','street',{'静水公寓十一层':'','静水公寓一楼晾物间':''})
shore('auditgate25','audit',{'北岸审计楼通勤闸':''})
shore('baycourt25','court',{'预防处置庭听证台':'notice:176:548:n release:404:576:n visits:638:573:n door:834:575:n'})
shore('seaclerk25','court',{'预防处置庭候审区':'','城民异议旁席':'off:248:530:n recalc:468:516:n recv:665:520:n'})
shore('wardturn25','street',{'市立医院外巷':'','医院外巷街坊看护口':'','西巷独立维护台':''})
shore('wardturn25','ward',{'市立医院侧门回叫处':''})
shore('brakerack25','yard',{'北线公交车辆库':'','北线收货台':'cast:181:508:n floor:399:542:n witness:614:569:n transfer:814:548:n'})
shore('baycorrect25','yard',{'北线领料窗':'','北线更正台':'take:218:528:n family:496:590:n ref:722:531:n'})
shore('trainingshell25','yard',{'北线教学车棚':'kidline:122:584:n testbus:232:485:n bath:746:526:n choicecard:854:578:n'})
shore('northdepot25','street',{'北线公交总站':''})
shore('coachcall25','transit',{'北线返程公交':''})
shore('spares25','yard',{'北岸备件库职工钥匙台':'','北岸库统一收件台':''})
shore('lobbydawn25','ward',{'淮安里旅社门厅':''})
shore('palminn25','ward',{'淮安里旅社客房门外':''})
shore('passage25','ward',{'监区东门':''})
shore('seaclerk25','court',{'急诊年报查阅窗':'rpline:247:530:n rpdel:470:513:n rpstat:704:516:n'})
shore('stilllab25','audit',{'总控维修隔间':'rktag:385:532:n rknode:514:496:n rknurse:651:527:n'})
shore('riverstove25','cafe',{'河边暖炉小铺':'','河边暖炉小铺后桌':'rlpick:287:521:n rlbag:505:542:n rlmeal:727:557:n'})
shore('carebridge','ward',{'市立医院病房外':''})
shore('quayframe20','harbor',{'港务 · 七号泊位':''})
shore('routelab25','relay',{'南岸中继维修间':'','南岸中继候班席':'',
        '南岸中继路由侧柜':'probe:192:503:n receipt:398:517:n docket:613:526:n cover:799:538:n',
        '南岸中继维修间接柜':'paper:398:517:n claim:613:526:n users:799:538:n'})
shore('routevault25','relay',{'维修间交接室':'',
        '维修间实体保全柜':'view:378:492:n rootdoc:602:490:n oldpass:805:538:n'})
shore('rainrail25','street',{'南岸中继坡道':''})
shore('hengroom25','audit',{'衡总控隔离室':'notify:146:573:n restore:373:542:n ward:608:553:n power:815:575:n',
                             '衡总控双柜':'freeze:146:573:n post:373:542:n remote:608:553:n aid:815:575:n'})
shore('visitorpane25','court',{'监狱会见处':''})
shore('seaclerk25','court',{'监区侧门异议窗口':''})
shore('frostlane25','yard',{'南岸冷链货场':'','南岸货场三号柜':'glove:159:510:n tire:366:755:n weigh:716:588:n heat:902:533:n'})
shore('frostdock25','yard',{'南岸三号保冷单元':'','南岸车道与保冷单元':'tour:102:500:n lock:897:534:n shell:661:589:n bell:378:620:n'})
shore('frostbench25','yard',{'货场向光检修位':'bolt:158:620:n training:500:512:n schedule:840:562:n'})
shore('baycourt25','court',{'处置庭临时审理间':''})
shore('seaclerk25','court',{'处置庭侧门雨棚':'','处置庭送达厅':''})
shore('checkin25','audit',{'江北行为复核站':'before:189:522:n appeal:391:484:n permit:603:486:n watch:812:525:n'})
shore('riverfish25','street',{'淮安里桥口临时受理':'','过桥受理与配货台':'right:155:435:n gate:458:538:n warn:910:535:n'})
shore('hengroom25','audit',{'江北双接收柜':'ride:128:565:n fast:384:491:n power:629:490:n law:817:560:n'})
shore('hengroom25','audit',{'衡本地隔离审计台':'','北岸风险审计室':'','北岸风险审计室封存台':'roster:142:571:n course:377:558:n route:606:561:n scale:820:565:n'})
shore('warmalley25','street',{'漕善里低巷':'','漕善里低巷干段':'v5sill:170:661:n v5warm:399:717:n v5mean:723:563:n v5hold:960:548:n'})
shore('canalpressure25','relay',{'漕善里上游供热泵房外查台':'','供热泵房外查台':'v5tap:267:583:n v5out:499:571:n v5move:732:583:n'})
shore('canaltest25','street',{'漕善里外圈独立验修':'v5grad:271:640:n v5tag:500:633:n v5gate:728:640:n'})
shore('quayshuttle25','street',{'学校暖棚接驳区':'v5vest:186:528:n v5time:740:419:n v5ent:484:511:n','北线换乘坡台':''})
shore('canalrepair25','court',{'漕善里小铺公开听证位':'','漕善里公开听证位':'v5box:288:570:n v5load:499:566:n v5fold:747:491:n'})
shore('canalrepair25','street',{'漕善里住户交还现场':''})
shore('canalrepair25','yard',{'漕善里湿物回取台':'v5machine:151:595:n v5borrow:494:581:n v5quiet:747:486:n'})
shore('canalrepair25','cafe',{'暖棚口临时修补摊':''})
for which,site in [('transit','南岸替代班等候点'),('harbor','南岸接递站候车道'),('yard','南岸公交夜靠站')]:
 shore('quayshuttle25',which,{site:''})

shore('portlanes25','border',{'三合口 · 临时交接及值班台':'','三合口 · 三边临时交接值班台':'care:258:527:n lane:561:506:n claim:874:547:n'})
shore('portbinding25','border',{'三合口 · 证照材料核验间':'','三合口 · 证照材料核验台':'fiber:145:481:n press:377:595:n admit:663:518:n invoice:852:608:n'})
shore('portbirth25','border',{'三合口 · 旧原籍更正柜':'caseid:202:566:n fold:433:586:n clinic:696:574:n','三合口 · 临诊旅客转运门':''})
shore('portseals25','border',{'三合口 · 三方核验公桌':'union:182:484:n outer:505:484:n republic:811:484:n pass:327:639:n chalk:667:638:n'})

shore('portscope25','observatory',{'三合口 · 观星厅':'','三合口 · 观星厅望远镜层':'sky:135:582:n range:378:591:n echo:604:629:n room:853:573:n','三合口 · 北辰旧展复原台':'glim:152:571:n child:853:593:n sound:608:627:n'})
shore('portglass25','observatory',{'三合口 · 双台比对舱':'aimg:168:504:n bimg:410:502:n belt:670:469:n oldmark:884:553:n'})

shore('portsignal25','observatory',{'三合口 · 外环射电观测台':'','三合口 · 射电台接收库':'pred:155:572:n truth:387:531:n report:625:568:n physical:843:566:n'})
shore('portthermal25','observatory',{'三合口 · 检修舱':'','三合口 · 飞掠船检修投影':'att:152:518:n rad:491:432:n acc:745:537:n'})
# Painted hands' reach, not a gallery floor. A first-person inspection
# uses the existing hotspot IDs. Keep special actor/remote controls intact.
shore('recordslate25','lab',{'分院 · 旧案开放保全桌':'due:132:523:n med:298:535:n acts:469:534:n bucket:646:540:n folded:859:595:n','分院 · 保全桌授权区':'due:176:509:n med:397:525:n acts:625:523:n bucket:861:532:n'})
shore('exhibithall25','lab',{'望津分院 · 待裁证据室':''})
shore('shafttest25','relay',{'中继站 · 补薪窗口':''})
shore('apronporch','kitchen',{'旧港区 · 白序家玄关':''})
at('coldgate20','旧冷库 · 更正公示窗')
CLOSE_PLATES25=set("""recordslate25 coverdesk25 clearance25 mendingbay25 linerroom25 switchlid25 phonotheque20 dualwills concord20 folio20 suture20 portfilm20 register20 northticket rolltest20 mandatewing fleetdesk25 deputy20 charter20 clerkbay25 baycourt25 seaclerk25 brakerack25 baycorrect25 stores20 sourcepair20 crossdesk20 riveratlas20 wellprint20 portbinding25 pulpbend20 portscope25 portglass25 portatlas25 portledger25 ringfolio25 ringprivacy25 portfull25 portgarden25 portaccess25 policebay25 courtyard25 wick20 exhibithall25 greytable25 emulsionglass20 silverbook greyarchive nightseal25 redress20 wheelproof20 pledges20 packetline20 rivernotes bookkeep20 quayframe20 weft20 misprint propbench waxstage20 portbook25 stitchroom20 protective shaftglass portseals25 portbirth25 portmail25 portrelay25 stilldesk25 wellcare supportcare""".split())
def apply_places(groups,required=True):
 from blocking import HOME_MARKS,feasible
 catalog=defaultdict(dict)
 bypath={}
 addresses=set()
 missing=set()
 unknown=[]
 plates=Counter()
 def walk(node,path):
  if type(node)==dict:
   bg=node.get('bg')
   if bg in TARGET or (bg,node.get('loc','')) in EXTRA:
    loc=node.get('loc',node.get('place',''))
    if path.startswith('book/001/') or path.startswith('routes/001/') or path.startswith('partners/') or path.startswith('rehearsals/') or (path.startswith('events/') and '第三殡仪馆' in loc):
     # Chapter one uses its own multi-room and portable layers. Re-enactments
     # and partners have their own stage geometry. Never remount these.
     return
    if loc in ANCHOR:plate,marks=ANCHOR[loc]
    else:plate,marks=SITES.get(loc),{}
    if not plate:
     unknown.append((path,bg,loc,node.get('type')))
    else:
     if node.get('type')=='field':
      physical_names(node)
      if plate in CLOSE_PLATES25 and not any(k in node for k in ('linkup25','walker25','bedtray25')):
       node['tablelens25']=True
      spot_ids={s['id'] for s in node['spots']}
      if spot_ids!=set(marks) or not feasible(list(marks.values())):raise ValueError((path,loc,spot_ids,marks))
      if not all(40<=x<=960 and 195<=y<=785 for x,y,_ in marks.values()):raise ValueError((loc,marks))
      if loc in HOME_MARKS and HOME_MARKS[loc]!=marks:raise ValueError(('conflicting mounts',path,loc))
      HOME_MARKS[loc]=marks
      addresses.add(loc)
     old=catalog[bg].setdefault(loc,plate)
     if old!=plate:raise ValueError(('conflicting places',path))
     if not (P/'source/art'/(plate+'.png')).is_file():missing.add(plate)
     plates[plate]+=1
     bypath[path]={'scene':bg,'loc':loc,'art':plate,'type':node.get('type','entry'),'spots':len(node.get('spots',[]))}
   for k,v in node.items():
    if type(v) in (dict,list):walk(v,path+'/'+str(k))
  elif type(node)==list:
   for i,v in enumerate(node):walk(v,path+'/'+str(i))
 for name,payload in groups.items():walk(payload,name)
 unlocked=sorted(set(ANCHOR)-addresses)
 if required and (unknown or missing or unlocked):
  raise ValueError(('districts',unknown,sorted(missing),unlocked))
 print('Physical rooms',len(plates),'drawings',len(bypath),'scenes',len(addresses),'field layouts',sum(len(ANCHOR[s][1]) for s in addresses),'points')
 return dict(catalog),dict(plates=plates,fields=sorted(addresses),scenes=bypath,unassigned=unknown,unused=unlocked,missing=sorted(missing))

if __name__=='__main__':
 from pack import read,directory
 data=P/'source/data'
 groups={'book':directory('book'),'rare':directory('rare'),'routes':directory('routes')}
 for k,src in [('letters','letters'),('threads','threads'),('events','intersections'),('afters','afters')]:
  groups[k]=read(data/(src+'.json'))
 from prop_direction import apply
 apply(groups["book"],groups["rare"])
 catalog,info=apply_places(groups,False)
 for x in info['unassigned']:print(*x)
 print('Missing',info['missing'],'Unused',info['unused'])

