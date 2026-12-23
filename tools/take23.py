"""Checks specific to the shared-return editions. This never changes the recording."""
def review(r, events):
    flags=r['flags']
    assert r['errors']==0 and r['done_pair'] and r['returns_pair']>=1
    assert r['speech']==0 and r['trust']>0 and 1 in r['slots']
    assert {'sign','home','bytouch','tracenib','salt','voice','pair','onloan'}<=set(r['achievements'])
    assert {'heater','window','homebook','receipt','delta','p7','stub','statement','chair',
            'contract','local','dental','twins','oldpen','seal','body','writes','gap'}<=set(r['evidence'])
    assert {'valve','reports','registry','dental','link','cross','verdict'}<=set(r['lessons'])
    obs=flags['001.return_net']
    assert obs['mm']==[1.5,2] and obs['source']=='local' and obs['reference']=='09.13' and obs['attempts']>=2
    assert flags['001.touched_pair']=='j' and flags['001.nib'] and flags['001.sign']==0
    assert set(flags['001.grounds'])=={'dental','contract','p7','statement'}
    assert {frozenset((li['a'],li['b'])) for li in r['links'] if li['proved']}=={
        frozenset(p) for p in [('p7','stub'),('statement','chair'),('contract','twins'),('local','dental')]}
    assert len(r['choices'])>=5
    scenes=[e['at'] for e in r['scenes']]
    keys=['001_1_talk_wake','bench_net_0','bench_net_1','bench_net_2','bench_net_3','bench_reports','_talk_rail',
          'bench_bag','bench_chair','bench_body','ui_save','ui_load','_cross','_link','bench_dental',
          '_talk_visitor','_talk_registry','_talk_sign_together','_handling_pair','finish']
    for k in keys:assert any(k in sc for sc in scenes),k
    result=[('title','静默证词　主菜单'),('001_0_slate','旧港区　凌晨四点四十'),
            ('001_1_talk_wake','第十七滴'),('001_5_talk_knock','上门的委托'),
            ('001_13_talk_rail','列车上核对封存单'),('001_21_talk_visitor','来认人的陆原'),
            ('001_31_talk_salt','楼梯转角'),('001_51_finish','首章归档')]
    it=iter(events)
    def step(key, label='', dest=None):
        a=next((e for e in it if e['id']==key),None)
        assert a is not None, ('missing input in sequence',key)
        if dest:assert a['kind']=='drag' and a['dest']==dest,(key,a)
        if label:
            loc='marker_%04d'%len(result)
            r['scenes'].append({'at':loc,'f':a['frame']+1})
            result.append((loc,label))
        return a['frame']
    step('new','新游戏')
    step('spot:heater','住舱轮供时间')
    step('spot:window','检查窗边气路')
    step('spot:homebook','舱内留存帧')
    step('spot:leak','三号接头')
    t=step('rn:demo','重放演示')
    t1=step('rn:play','对照两次声响')
    if r['build'] in ('0.24.0','0.25.0'):assert t1-t>=195, (t1,t)
    step('rn:begin','公共回路模拟')
    step('port:0')
    step('rn:test','一次失败的试算')
    for k in [2,1,3]:step('port:'+str(k))
    step('rn:test','检查隔离和排水')
    step('past:0','压力记录能作参照吗')
    step('past:1')
    step('rn:join','同径管段叠合')
    step('read:1')
    step('rn:save')
    step('answer_loop','接受委托以前','choose:0')
    step('report:0','三张报告的出单源')
    step('reed:catch','重建同一秒的来历')
    step('spot:seal','门封留影')
    step('save','手动存档')
    step('slot:1')
    step('tab:load','读取手动存档')
    step('slot:1')
    step('accept')
    step('spot:bag','检查封存袋')
    step('nib:k0','隔片摹下裂口','nib:k2')
    for _ in range(3):step('crease')
    step('unfold','收据背面的批注')
    step('spot:chair','夹持器上的三处痕迹')
    for _ in range(3):step('cm:take')
    step('spot:body','检材封存像')
    step('proof:1','用新焦痕质询馆员','statement:1')
    step('iw_bar','预约与是否开机')
    step('iw_apply')
    step('proof:5','向返航人出示齿科收据','statement:2')
    step('iw_fold','翻回批注位置')
    step('iw_ink:1')
    step('iw_apply')
    step('wr:lock','核对锚的写入记录')
    step('cup:catch','白栩送汤','cup:rim')
    step('op:slide','两处登记')
    step('op:class')
    step('tooth:27','左上第二磨牙')
    for k in [0,1]:
        step('wear:'+str(k))
        step('med_trace:pen')
    step('med_trace:ticket','把收据连回拓片','med_trace:1')
    step('med_open:1','船医卷')
    step('med_roll')
    step('med_date:2')
    step('med_open:0','本地检材')
    step('med_ring')
    step('med_date:1')
    step('med_pin:1','同一齿位的两次修复','med_pin:0')
    step('node:0','核对来源与证明范围')
    for i,label in enumerate(['三份报告','修复记录','合法承名','焦痕与预约']):
        if i:step('node:'+str(i))
        step('line:opinion:'+str([1,0,2,1][i]),label)
        step('plait_ok')
    step('submit','有限意见')
    step('stamp','核准范围','impress')
    step('tree','决策树与关系')
    step('answer_loop','共同署名','choose:0')
    step('hf:pair','二人时刻　路上核一页')
    step('hf:j','纪行舟视角')
    step('hf:full','超出阅片许可')
    step('hf:seal','只核封签')
    step('hf:stamp')
    step('hf:time')
    step('hf:revoke','到站收回')
    return result
