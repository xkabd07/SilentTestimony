"""Compile the visible transfer model from surveyed records, not the guessed trip.
The original beat goal is part of the save signature and stays byte-for-byte.
"""

# headline, constraints, what needs citing, required field record(s), follow-up,
# iconic representations in the original node order, two operational clock values
PLANS = {
 1: ('赶上九号湾的末班车','十分钟内把牌送到尾车，司机才能用今晚的电额。',
     '哪份记录能核对验牌岗到尾车要走多久？',['v1a00witness'],
     '查验牌岗到尾车的实测用时，别把雨棚当作验牌岗。',
     'ticket press console gate awning train',0,-1),
 2: ('开演前，把灯签交到幕绳旁','报到后十二分钟落门。灯具要经过本场验收。',
     '哪份材料记着验收后到幕绳的脚程？',['v2a01floor'],
     '找平层验收后的那段。维修间走的是另一条路。',
     'ticket lamp stage gate forge curtain',0,-1),
 3: ('把温纸送到南苗床','矮窗只开十一分钟。园艺员报过的门才能走。',
     '要核实试窗时限，该调出哪份记录？',['v3a00shift'],
     '入口的牌只记着去哪里。查区尾值守给验收席的指引。',
     'console flower press garden heat sapling',0,-1),
 4: ('让最后一位观众也能进屋','引导员九分钟后换岗。按全组的脚程走，主厅未开放。',
     '哪份材料能确认引导员还能留多久？',['v4exit'],
     '实测表只能说明走多快。查今天谁能带人、通路开多久。',
     'gate stair ramp forge porch house',0,-1),
 5: ('从暖棚送老人到公房','接驳车还剩十五分钟。医护接人、当面签字要两分钟。',
     '哪份记录能确认老人仍保留原来的租约？',['v5ent'],
     '接驳时间不能替老人决定退租。查当事人签了什么。',
     'awning bridge clinic gate ramp house',2,-1),
 6: ('封舱前，把受潮的箱子送到转投口','十四分钟后封舱。验外封、两人签收要两分钟。',
     '要确认箱子能否平推过暖栈，查哪一份？',['v6store'],
     '时刻表只记了用时。找外箱朝向和栈面承重的记录。',
     'depot lift bridge console lamp porch dock',2,-1),
 7: ('货架来得及从医点运到冷槽吗？','按七月十日的路牌推算。抵达时间最晚可与收件时刻相同。',
     '哪两张原签能确定货架在路上有多久？',['vdepart','vcold'],
     '一张签出发，一张签实收。路牌只能给出各段用时。',
     'clinic scale lift ticket depot ice',0,300),
 8: ('推车能在夜班关门时赶到后院吗？','只试推车能走的夜路。门口核验已计时，最晚到关门那一刻。',
     '哪份原件记着今晚什么时候关门？',['vdoor'],
     '找当班报时的记录。车能通过的门，未必整晚都开着。',
     'window stair house tea curtain yard',0,1320)
}

# In-screen locations: the geography varies but left-to-right travel stays readable.
PINS = {
 1: [(148,440),(393,293),(440,562),(708,315),(760,556),(993,425)],
 2: [(150,463),(437,309),(367,546),(712,282),(692,564),(995,418)],
 3: [(160,422),(399,291),(367,539),(707,316),(752,566),(998,431)],
 4: [(143,435),(384,309),(429,561),(714,296),(763,552),(994,399)],
 5: [(145,430),(389,291),(376,550),(705,311),(711,556),(993,439)],
 6: [(118,432),(291,317),(297,547),(554,303),(551,565),(784,435),(1010,434)],
 7: [(147,454),(395,303),(431,568),(727,285),(717,536),(1005,394)],
 8: [(150,420),(413,285),(389,549),(704,315),(726,564),(995,437)]
}

def compile_dispatch(threads):
    report={}
    for vol, (title,task,query,need,tip,symbols,reserve,epoch) in PLANS.items():
        arc=threads[str(vol)]
        candidates=[(key,node['beats'],i) for key,node in arc['nodes'].items()
                    for i,b in enumerate(node['beats']) if b['type']=='path']
        assert len(candidates)==1
        key,beats,i=candidates[0]
        b=beats[i]
        field=beats[i-1]
        assert field['type']=='field'
        docs=[e['id'] for e in field['spots'] if not e.get('optional')]
        assert set(need)<=set(docs) and len(set(docs))==len(docs)==3
        pins=PINS[vol]
        assert len(pins)==len(b['nodes'])==len(symbols.split())
        assert b['nodes'][0]==b['start'] and b['nodes'][-1]==b['end']
        # The inner stair is walkable on foot but does not accept a cart.
        # Keep old stair attempts readable, and reject them on dispatch.
        avoid=[1] if vol==8 else []
        edges={(a,c):m for a,c,m in b['edges']}
        assert len(edges)==len(b['edges'])
        assert all(0<=a<c<len(pins) and 0<m<=10 for (a,c),m in edges.items())
        paths=[]
        def visit(path,mins):
            if path[-1]==len(pins)-1:
                paths.append([path,mins,not set(path)&set(avoid) and mins<=b['limit']])
                return
            for (a,c),m in edges.items():
                if a==path[-1]: visit(path+[c],mins+m)
        visit([0],0)
        ok=[r for r in paths if r[-1]]
        assert len(ok)==1 and ok[0][1]==b['limit']
        assert b['limit']+reserve==[10,12,11,9,15,14,11,7][vol-1]
        b['dispatch25']=dict(title=title,task=task,query=query,need=need,tip=tip,symbols=symbols.split(),
                             reserve=reserve,epoch=epoch,docs=docs,pins=pins,avoid=avoid,volume=vol)
        report[vol]=dict(chapter=arc['at'][len(key)-1],key=key,records=docs,paths=paths)
    print('Dispatch',len(report),'desks',sum(len(r['paths']) for r in report.values()),'itineraries')
    return report
