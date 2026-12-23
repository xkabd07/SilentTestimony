"""The player's catalogue names the evidence carrier, not a new finding.

Only the presentation changes. Old carrier numbers remain part of save schema 5.
Never treat a digital image as evidence that a physical negative was recovered.
"""
import re
from collections import Counter

TITLES = ('文书 簿册 纸联 信函 卷宗 许可 录音 介质 测读 星片 工牌 校时 '
          '纤维 指印 搪瓷缸 取样 图纸 封箱 底片 腕带 票据 记录 手记 留档 '
          '封样 印记 权限 影像 孔卡 封套').split()
ART=['register25'+x for x in 'abcde']
# These are the old *group* numbers. Old sample/medical/photograph groups
# do not assert threads, fingerprints, analogue film or a patient wristband.
MIGRATE={12:24,13:25,15:24,18:27,19:4}
def ref(n):
    assert 0<=n<len(TITLES)
    return ART[n//6],n%6

# Reviewed names have priority over a legacy tag assigned by partial word
# matches. E.g. 实物流向 is a shipping report, not a biological sample.
DECISIONS={
    0:'原命令停签回执 临时修订令 照护既有权利 公示的封存申请 续存契约第四条 临时代行誓书 原授权与评分副联 代守细则 当事人叙述许可 许可修改记录 代管签收细则 独立执行条 照护保留栏 正式停止医嘱 现有住房租约 代维工单旧底 先前签收页 处置册内页 新车采购冻结 临时照护共管令 独立暂停正令 仓库归责撤销 退运物权提示 谷底共有留树约 民用临时共热协议 许荫转运原约 托管原约 被采用的定案页',
    1:'边签领件簿 夜巡走道纸本 井底值班规程 独立瞭望镜登记 真实车辆驶出表 当晚安静时段 地下温度日志 《河谱》首刊 四十七页缺口',
    2:'轮换告示撤销联 诊室原始夹页 随身物移交单 现场旁证原页 撤离时的通行记录 灯具维修单 汇流回执 船方发送副联 校准签收 旧登记残联 注销回收签 第九条待处置联 纸本注销页 当前转交供述 盲井到达纪要 各区纠错并排联 异地包的发到戳 影像采集回执 入站时的伤情 共享牌工人受访联 三张时间页 船医签章页 银行存签出库页 入院搬运检视 急诊原始请求 远地运输受理 门实际开启纸时刻 远端历史终止凭据 急诊分诊签 望津交班纸牌 当事人笔录 养老预接收 出庭认证项',
    3:'祖父写给家的条 独立邮政封皮 人格续费信封 未署名的薄信 两封示警纸 债权异议函 占用与登记分栏函',
    4:'报告模板页 新运营预算申请 盲井医方附页 找近标导读夹 合并页目录 站内汽阀维护记录 公证页递件记录 线下图折边 两案调用同模板 家属亲见笔录 窗口经办笔录 礼仪演示样页 争议程序引导 就医本名副本 六页应急件 失效回传叠页 分院总机抄件 对读迁移表',
    5:'公共灯柱编号 迁梯批准老票 课程听讲许可 市场摊证 教学车操作卡',
    6:'声明全段 对讲录音 留堂录音 独立收听带 门柱独立听见陈述 谈话留存片段 三份戏中声',
    7:'预约记录冷备 原模块仓位签 本地频段切入卡',
    8:'井外轮距扫描记录 双站实测原纸 三份扰动摘要 上月扫描留存 井口与井底的往返测试 双表测温卡 热工回报 旧版轨道预期 发货计重 库房计重与封号 空载皮重记 板架磁扣留压数',
    9:'星野底片 星历演算原卡 原始星位格纸 星图试挂样张',
    10:'皮工牌验签 工牌定位 遗失维护通卡 原持号人注销卡 回声馆名片',
    11:'二号晚轮值钟点 两端的校时记录 广场共同钟差表 停走的铜钟 站钟双纸比差 药房主钟再校',
    12:'巡夜房蓝毡屑',
    13:'旧案指纹附页',
    14:'有缺口的搪瓷缸',
    16:'救援疏散牌 接驳暗路图 冷备架位图 两处可通行路线 旧街丈量图 学校两门示意图 邢毓岗图 楼梯转角素图 堤面验险手图 雨棚绕行手图 接驳保守计时图 观众手绘位置',
    17:'双签封箱 家用工具箱',
    18:'潮损母片',
    20:'居民照护票 反光站旧收条 深井原始票根 窗台压着的换玻璃票 转押车现场票 单位借物票 邻居的探视回票 失领标票 背刻铜票 台班轮替券 会合点换领小券 出医点时刻票',
    21:'水箱实物流向 闸口抽验轨 老电梯维修停次 赞反票汇总 报告取值记录 读卡记录 办公电话详单 两端的求助回执 车间排班 签字位置与墨 门禁首轮摘录 排程匿名消息 计费恢复与代扣 七号泊位旧往来户 实际接触与保管 建议及周转时间轴 判读来源与分区留存 纪念展查询页 当值核验页 批次托管支付 零值导出字段 匿名三样本输出 线上出库串号 当班另区巡检 实体接触核验 库存印纸用途表 温场与散热签 取消与追溯字段 罐车在门外实到 老探伤出具物列 错号校读表 馆员当年核封表 取药屏失配',
    22:'来访人的手书 封存复审草案 幼童换鞋记 采购付款备注 行政别名注 销毁线当场抄记 战后整理旁注',
    24:'纸卡相似印纹 墓前硬蜡样 台纸压痕 窗框旧钉孔 天线基座磨印 旧衣服的内侧补丁 断缆端头 白沙排槽 压轮斜纹 篮底的漆纹 碗底印记 垫款单外层的油迹',
    25:'四十分封签 白序的原始骑缝 七号销号印 控制盒旧印 带外侧缺口原印',
    26:'工位提交权限',
    27:'口内参考照 左肩首张影像 未签见证页照片 三次影像复核 雾前后同夜相片 现场焦痕照 旧复盘模拟图 原照片读签 原位标尺照 值班屏留影与收件外封 坡印和低亮反光 走车轮印原照 换景实际一格照 红纸的断口照',
    28:'东区打孔套卡 旧冲孔计时带',
    29:'换班封套 水箱工务照原袋 重放事务外封 洗好的旧封单 旧预约登记外封'}
EXACT={label:n for n,names in DECISIONS.items() for label in names.split()}
assert len(EXACT)==sum(len(t.split()) for t in DECISIONS.values())

# Generic records are stored as copies. Keep a neutral sleeve when the
# carrier isn't specified rather than hallucinating a device at the scene.
FALLBACK=[
 (29,'外封|封套|封袋|封单'),
 (21,'记录|取值|摘要|时段|班次|轮班|统计|预约|排班|汇总|发到|出入|通信|变更|流量|时轴|清扫|工价|申报|预算'),
 (27,'留影|底照|图像|旧照|原片|母片|参考照'),
 (2,'单$|联$|条$|收件|签收|交接|取回|黄联|移交|底表|登记表|凭证|回单|纸本|散页|原页|见证|点收'),
 (1,'名册|登记|手册|账|值守表|值班|章册|班表|续记本|接返本|收竿本|签表|名单'),
 (0,'标准|申请|条文|限制|异议|法庭|决定|许可|说明|意见|准许|定义|撤正|执行|文书|规定|条例|规则|签核|委任|通知|批准|指引|告示|原稿|正本|备案|证书|确认|告知|须知|讲义|命令|草案'),
 (20,'票根|车票|工票|交割票|旧票|船票'),
 (26,'权限|通行权|使用权|读取权'),
 (16,'地图|路线|示意图|架位图|通道图'),
 (10,'通卡|工牌|证件|工人卡|胸卡'),
 (22,'批注|签注|留言|画的|备忘|手写'),
 (8,'扫描|测量|双表|标线|实测|压力|测试|回波|监测|测温'),
 (24,'取样|压痕|擦痕|残界|碎片|污渍|附着片|磨印|指痕|纤维|补丁|芯样')]

def family(name,legacy):
    if name in EXACT:return EXACT[name]
    if legacy!=23:return MIGRATE.get(legacy,legacy)
    return next((k for k,p in FALLBACK if re.search(p,name)),23)

def compile_families(groups):
    by_name={}
    totals=Counter()
    changed=unresolved=0
    def walk(o):
        if isinstance(o,list):
            for v in o:yield from walk(v)
        elif isinstance(o,dict):
            if 'carrier' in o and 'name' in o:yield o
            for v in o.values():yield from walk(v)
    for o in walk(groups):
        name=o['name']
        legacy=o['carrier']
        new=family(name,legacy)
        totals[TITLES[new]]+=1
        if new!=legacy:changed+=1
        if new==23:unresolved+=1
        if name in by_name and by_name[name]!=new:
            raise ValueError(('ambiguous carrier',name,new,by_name[name]))
        by_name[name]=new
    report={'entries':sum(totals.values()),'specific_names':len(EXACT.keys()&by_name.keys()),
            'unused':sorted(EXACT.keys()-by_name.keys()),'changed_family':changed,
            'sleeves':unresolved,'types':dict(totals),'neutral':[k for k,v in by_name.items() if v==23]}
    return {'art':ART,'titles':TITLES,'names':by_name},report
