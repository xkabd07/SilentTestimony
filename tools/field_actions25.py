"""The preserved goal is part of a historical save signature. Publish the
current description as brief25, and verify both stages against every mask."""
from itertools import product
from crosscheck import grids
GOALS={
 '4111':'给四件事找对去处，别让送衣人误闯病区',
 '5111':'把四项请求分别交给有权办理的人',
 '3210':'衣包挂好以后，离窗口关闭还剩几分钟？',
 '4211':'遇到这几种灯号，各该找谁？',
 '3111':'分别查清街坊领了多少水、哪里漏水、谁来维修',
 '3310':'每一步交接，谁能亲自作证？',
 '4310':'按三处设施的检查结果，决定哪些路段可以开放',
 '5311':'哪些话是司机能凭亲眼所见说的？',
 '6110':'核实领用、选床和改牌，分别找谁确认？',
 '6111':'扣掉潮毯和已经领走的毯子，还能铺几张床？',
 '1201':'对齐两份押金凭据，查找后来添上的续押记号',
 '2101':'重叠两次扫描，查清封条上后来多了哪些印记',
 '2301':'核对铭牌上的归还印，确认这把轮椅是否回库',
 '3101':'对齐水桶交接记录，找出到站后补盖的收件印',
 '3201':'对齐衣扣的位置，查找衣物入柜后添的印记',
 '3301':'把篮底旧漆和现状对齐，找出新增的痕迹',
 '4101':'以固定孔为准，对比夜窗两版告示',
 '4201':'对齐两版通知，查明哪些字是另一班添的',
 '4301':'比对两份领料单，查找新添的用料记录',
 '5101':'把新公告和核准稿叠在一起，找出后加的内容',
 '5201':'用针孔对齐两张存根，找出手写补记',
 '5301':'叠看两份北线换乘公告，找出变更的地方',
 '6101':'把柜签叠回原位，找出后来加装的固定件',
 '6201':'对照获准展出的星图，找出试挂时多出的印记',
 '6301':'比对安置原件和陪阅记录，辨认新盖的见证印',
 '7101':'比对往返单，查找后来留下的孔',
 '7111':'对齐卷篷交接单，找出原来没有的印记',
 '7201':'用夹痕对齐两次扫描，判断哪些地方新沾了水',
 '7211':'比较封套收发时的影像，找出新增的湿痕',
 '7301':'按压纹对齐油布夹，查找后来沾上的油迹',
 '8101':'对齐新旧窗框的扫描图，找出要留给灯的孔位',
 '8111':'用防雨夹的旧压痕定位，查看后来压到的地方',
 '8201':'比对朗读稿和转载稿，找出擅自添上的注解',
 '8211':'对齐送达记录，查找领件人没有签过的附注',
 '8301':'把公开样张和原稿对齐，查找应当遮住的私密信息',
 '8311':'核对木柄原来的纹路，找出返修时留下的孔'
}

def prepare(events,actions):
    tests={}
    assigned=set()
    for eid,e in events.items():
        for code,p in e['branches'].items():
            key=eid[1:]+code
            for b in p['beats']:
                if key in GOALS and 'goal' in b:
                    b['brief25']=GOALS[key]
                    assigned.add(key)
                if b['type']!='grid' or key=='1100':continue
                label,mark,goal,question,area,condition,expected=actions[key]
                assert key not in tests and len(grids(b))==1 and len(b['pattern'])==3
                assert set(area)<=set('012345678') and condition in (0,1) and len(set(area))==len(area)
                assert len(b['cols'])==len(b['rows'])==3
                pattern=''.join(b['pattern'])
                solution=[int(n) for n in area if pattern[int(n)]==str(condition)]
                assert solution and solution==list(map(int,expected)), (key,solution)
                candidates=[a for a in product([0,1],repeat=9) if all((i in solution)==bool(v) for i,v in enumerate(a))]
                assert len(candidates)==1 and len(question)<56
                b['brief25']=goal
                b['act25']=dict(name=label,mark=mark,question=question,targets=solution)
                tests[key]=dict(checked=512,targets=solution,records=len(grids(b)))
    if len(events)==24:
        assert set(tests)==actions.keys() and assigned==GOALS.keys(),(set(actions)-set(tests),GOALS.keys()-assigned)
    return tests
