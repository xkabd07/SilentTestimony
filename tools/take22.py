"""Sequence and provenance guards for the release .22 main and optional paths.
Markers come from the input log and visible mode boundaries on this take.
Cue points have no effect on rendering.
"""
from quality_paths import ROOT, LEGACY, quality_job
import json,re,hashlib

CHAPTERS=[
 ('title','静默证词'),('001_0_slate','十三点零七分十二秒'),
 ('001_1_talk_wake','从水声醒来'),('001_2_field_room1','望津旧港 · 公寓'),
 ('001_2_bench_gauge_2','平校片上校零'),('001_2_bench_gauge_4','三号接头 · 找同径的完好处'),
 ('001_2_talk_gauge_bad','误取宽凹，重找原位'),('001_5_talk_knock','门外的警正'),
 ('001_9_bench_reports','三份报告'),('001_13_talk_rail','往第三殡仪馆'),
 ('001_14_field_room2','封条的旧印'),('001_14_bench_bag_0_seal','封口的折痕'),
 ('001_15_talk_keeper','老廖的巡更记录'),('001_21_talk_visitor','返航人'),
 ('001_26_bench_writes','返程 · 写入记录'),('001_29_talk_soup','一碗汤'),
 ('001_32_bench_registry','同一登记号'),('001_36_talk_morning','乔氏齿科 · 初见纪行舟'),
 ('001_39_field_room3','附件库'),('001_40_bench_dental','磨牙上的两道痕迹'),
 ('001_45_route','留下的委托'),('001_47_link','关联证据'),('001_48_bench_verdict','有限意见'),
 ('001_49_choice','谁来署名'),('001_50_talk_closing','机械表'),('001_51_finish','首章归档')]

def check_main(r,events):
    scenes=[t['at']for t in r['scenes']]
    for key,label in CHAPTERS:
        assert any(sc.startswith(key) for sc in scenes),(key,label)
    assert r['build']=='0.22.0' and r['feature'] and r['guided'] and r['pair']=='00'
    assert r['speech']>=150 and r['actions']>=510
    assert {'diaphragm','home','bytouch','grazing','tripod','redsight','leaves','tracenib','sign','pair'}<=set(r['achievements'])
    assert {'oldpen','receipt','coat','window','heater','homebook','seal','body','tray','ship'}<=set(r['evidence'])
    assert 'rkmanifest' not in r['evidence']
    flags=r['flags']
    assert flags['001.rr']==3 and flags['001.i11']==1 and '边缘角度照原样' in flags['001.testimony.l']['note']
    assert len(r['choices'])>=7 and r['trust']==2
    t=r['trace']
    assert t['paths']==[6,12] and t['linked'] and t['error']<.01 and t['contacts']>=100 and t['margin']>4
    rec=r['records22']
    for name in ('window','heater'):
        assert rec[name]['source']==name and sorted(rec[name]['order'])==[0,1,2]
    assert sorted(rec['seal']['order'])==[0,1] and rec['seal']['datum']=='20mm'
    for k in ('chair','body'):
        assert sorted(x[0] for x in rec[k]['frames'])==[0,1,2] and rec[k]['kind']==k
    assert all(sorted(rec[k][prop])==[0,1,2] for k,prop in [('writes','links'),('contract','filed'),('p7','sheets')])
    assert rec['local']==dict(part='B-114',v=1,tooth=27,form=[0,1],dates=[1,0],check='receipt')
    pt=r['choice_save']
    assert pt['at']=='001_45_route' and 0<pt['frame']<next(a['frame'] for a in events if a['id']=='route:3')
    assert len(pt['sha256'])==2 and all(re.fullmatch('[a-f0-9]{64}',k) for k in pt['sha256'])

def branch_source(take,r):
    from capture_edition import choice_point
    folder=ROOT/'capture'/take/'encoded'
    # Reopening testimony has to start with the identical first half of this
    # play file. Check byte identity of both the safety save and profile.
    prev=json.loads((folder/'result.json').read_text('utf8'))
    original=json.loads((folder/'receipt.json').read_text('utf8'))
    assert original['mode']=='chapter' and original['continuous'] and not original['fast']
    assert original['source']==hashlib.sha256((folder.parent/'origin.json').read_bytes()).hexdigest()
    assert prev['build']==r['build'] and prev['pass'] and prev['choices'][:5]==r['choices'][:5]
    # The court form does not yet exist at the fork. In this route clause
    # three is challenged once before signing. Retain that change in its
    # audit trail and require every other detail (and final grounds) to match.
    old=prev['records22']
    assert old['contract']['returned']==[] and prev['errors']==0
    assert r['records22']=={**old,'contract':{**old['contract'],'returned':[2]}}
    assert r['errors']==1 and 'honest' in r['achievements']
    assert r['flags']['001.grounds']==prev['flags']['001.grounds']
    assert r['flags']['001.testimony.l']==prev['flags']['001.testimony.l']
    assert r['flags']['001.gauge']==prev['flags']['001.gauge']
    assert prev['flags']['001.rr']==3 and r['flags']['001.rr']==1
    assert prev['records22']['local']==r['records22']['local']
    assert prev['choice_save']['sha256']==json.loads((quality_job(take)/'result.json').read_text('utf8'))['choice_save']['sha256']
    return choice_point(take)

def check_cargo(r,events,expect):
    assert r['build']=='0.22.0' and not r['guided'] and events[0]['id']=='continue_last'
    assert {'rkmanifest','rktray','rklocal'}<=set(r['evidence'])
    assert 'custody' in r['achievements'] and r['flags']['001.rr']==1
    assert r['flags']['001.i11']==1 and r['flags']['001.sign']==0
    assert r['flags']['001.rkstamp']==0 and r['trust']==3
    assert [a['screen'] for a in events if a['id']=='choose:0']==['001_50_choice','001_56_choice']
    assert r['speech']>=20 and r['actions']>=120
    expect('route:1','分歧续档 · 交接中失踪的盒子')
    expect('spot:rkmanifest','两地的运单')
    expect('spot:rktray','轮架空载')
    expect('rail:launch','手推空轮架','drag')
    expect('rail:curve','沿轨取样','drag','rail:time:80')
    expect('rail:dock','','drag')
    expect('rail:curve','复验回程','drag','rail:time:120')
    expect('spot:rklocal','当班收联')
    expect('box:0','复核净重')
    expect('base','','drag')
    expect('reel','','drag')
    expect('stampdie:0','核对两联的压记','drag','folio:1')
    expect('stampdie:1','','drag','folio:2')
    expect('stampdie:0','','drag','folio:0')
    expect('stampdie:1','','drag','folio:3')
    expect('choose:0','','click','choose:0')
    expect('node:0','回到主案','drag')
    expect('cite:0','','drag','clause:2')
    expect('rule:4','第三句 · 先试一种推断')
    expect('stamp','','drag','impress')
    expect('wing:lift','','drag','clause:2')
    expect('confirm','纪行舟退回第三句')
    expect('rule:5','改写证明范围')
    expect('stamp','签署修正后的意见','drag','impress')
    expect('wing:lift','','drag','clause:2')
    expect('confirm')
    expect('tree','回看两次决定')
    expect('choose:0','','click','choose:0')
    err=next(a['frame'] for a in events if a['id']=='rule:4')
    fixed=next(a['frame'] for a in events if a['id']=='rule:5')
    discussion=[x['quote'] for x in r['scenes'] if err<x['f']<fixed and x.get('quote')]
    assert len(discussion)==5 and '两行只比过同一个登记号' in discussion[0] and '待复核' in discussion[-1]
    expect('jobcopy','委托留底')
    expect('turncopy')
    expect('turncopykey')
