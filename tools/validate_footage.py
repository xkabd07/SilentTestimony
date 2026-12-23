"""Validate MovieWriter records from capture_edition. No game frames are
generated, sampled away or retimed by this tool. The delivery copy contains
the identical compressed video bitstream and AAC of the game mix.
"""
from pathlib import Path
import json, hashlib, os, re, subprocess as sp, sys, shutil, argparse
from footage import FF, metadata, verify, CHAPTERS
from movie_pipe import ROOT, quality_job, digest, stamp, store, check_film
from movie_index import matches_take
from capture_edition import job
from quality_paths import rushes
from required_art import check_visits
import take22
TAKES={
 'chapter':('01_第一章_十三点零七分十二秒_连续实机','第一章　十三点零七分十二秒'),
 'after':('03_二人时刻_护套的浅棱_续档实机','二人时刻　护套的浅棱'),
 'cargo':('06_交接中失踪的盒子_分歧续档实机','交接中失踪的盒子　分歧续档'),
 'quiet':('04_两人分头走_续档实机','分头走　晚班取物窗'),
 'tide':('05_船头四角_续档实机','船头四角'),
 'echo':('06_交换座位_续档实机','交换座位'),
 'med':('02A_两个陆原_检验_续档实机','两个陆原　检验'),
 'verify':('02B_两个陆原_核验_续档实机','两个陆原　核验'),
 'hearing':('02C_两个陆原_听证_续档实机','两个陆原　听证'),
 'home':('07_归家_续档实机','归家')}
def read(p):return json.loads(p.read_text('utf-8-sig'))
def safe(fp,bs):
    if fp.exists():
        if fp.read_bytes()!=bs:raise FileExistsError(fp)
    else:
        with fp.open('xb') as out:out.write(bs)
def checksum_cmd(args):
    proc=sp.Popen([str(FF),'-nostdin','-v','error','-xerror',*map(str,args),'pipe:1'],stdout=sp.PIPE,creationflags=sp.CREATE_NO_WINDOW)
    h=hashlib.sha256()
    total=0
    with proc, proc.stdout as fp:
        for b in iter(lambda:fp.read(1<<20),b''):
            h.update(b)
            total+=len(b)
        if proc.wait():raise RuntimeError(args)
    assert total>0
    return h.hexdigest(),total
def pcm(path):return checksum_cmd(['-i',path,'-vn','-c:a','pcm_s32le','-f','s32le'])
def bitstream(path):return checksum_cmd(['-i',path,'-map','0:v:0','-an','-c:v','copy','-bsf:v','h264_mp4toannexb','-f','h264'])
def check_run(mode,r,events):
    assert r['pass'] and not r['quick'] and r['final_mode']=='finish'
    assert len(events)==r['events'] and len(events)>3 and r['input']=='Viewport.push_input'
    assert events[0]['screen']=='title'
    ordinals=[a['frame']for a in events]
    assert ordinals==sorted(ordinals) and ordinals[-1]<=r['frames']
    scenes=[e['at']for e in r['scenes']]
    assert len(scenes)>2 and scenes[0]=='title',scenes[:4]
    assert r['trust']>=0 or mode!='chapter'
    flags=r['flags']
    revised=r.get('build')=='0.22.0'
    custom=list(take22.CHAPTERS if revised else CHAPTERS) if mode=='chapter' else []
    if mode=='chapter':
        check_visits(r)
        if r.get('build') in ('0.23.0','0.24.0','0.25.0'):
            import take23
            return take23.review(r,events)
        assert r['guided'] and events[0]['id']=='new'
        assert {'delta','local','chair','statement','dental','oldpen','contract','twins','p7','stub'}<=set(r['evidence'])
        if revised:take22.check_main(r,events)
        else:assert {'tripod','leaves','custody','grazing','bytouch','tracenib','sign'}<=set(r['achievements'])
        assert flags['001.gauge']==[1.98,2.02] and flags['001.optical']['lines']==[3,2]
        assert all(flags['001.'+i] for i in ['waterline','support','touched_001','footprint','return_spring','nib'])
        assert set(flags['001.grounds'])>={'p7','dental','contract','statement'}
        assert len(r['choices'])>=5 and r['trust']>0 and 1 in r['slots']
        pairs={tuple(sorted([x['a'],x['b']])) for x in r['links'] if x['proved']}
        assert {('dental','local'),('contract','twins'),('p7','stub'),('chair','statement')}<=pairs
        for key in ['bench_gauge','bench_reports','bench_bag','_cross','choice','bench_dental','_link','ui_save','finish','sign_together']:
            assert any(key in sc for sc in scenes),key
        if not revised:custom.extend([('001_2_bench_valve','第三路轮供'),('001_2_bench_gauge_2','平校片上校零'),
            ('001_2_bench_gauge_4','三号接头　找同径的完好处'),('001_2_talk_gauge_bad','误取宽凹，重找原位'),
            ('001_14_bench_bag_0_seal','封口的三处折痕'),('001_16_cross','核对证言'),
            ('001_23_grid','门厅　蒲垫架'),('001_52_bench_weigh','复核空轮架'),('001_53_dial','验算净重'),
            ('001_54_sort','封存复核'),('001_58_link','重检证据'),('001_61_choice','谁来署名')])
    pending=iter(events)
    def expect(k,label='',kind='',dest=''):
        for act in pending:
            if act['id']==k:
                if kind:assert act['kind']==kind,(k,act)
                if dest:assert act['dest']==dest,(k,act)
                if label:
                    key='event%06d'%len(custom)
                    r['scenes'].append({'at':key,'f':act['frame']+1})
                    custom.append((key,label))
                return
        raise ValueError(('missing action or unexpected order',k))
    if mode=='chapter':
        if revised:
            expect('spot:heater','检查供热支路')
            expect('spot:window','检查窗边气路')
            expect('lc:flap','从防潮页还原上月记录','drag')
        expect('wheel','转动月牙关阀','drag')
        expect('flow:down','铜针与叶轮')
        expect('hf:001','掌中摸尺')
        expect('hf:body','','drag','hf:left')
        expect('hf:body','','drag','hf:right')
        expect('hf:press','按至簧片挡手处','drag')
        expect('cc:open','校片下的三处支承')
        expect('cc:ring','','drag')
        expect('cc:foot','','drag')
        expect('sh:turn','翻看梭腹','drag')
        expect('sh:cut','背簧与旧挡')
        expect('sh:deploy','收针口和两片弧翼')
        expect('g_window','借光调零','drag')
        expect('shoe:body','看清旧足印','drag')
        if revised:expect('eye:half','蓝窗里对正红菱','drag')
        expect('g_read','第一次读亮纹')
        if revised:expect('eye:half','从另一侧消除视差','drag')
        expect('g_read','重新落尺复测')
        def manual():
            expect('save','手动存档')
            expect('slot:1')
            expect('tab:load','读取手动存档')
            expect('slot:1')
            expect('accept')
        if revised:
            expect('spot:seal','外印留影')
            manual()
        expect('low_light','掠光检查封袋','drag')
        expect('pick:2','衣袋中的夹芯笔')
        expect('nib:k0','隔片摹下裂口','drag','nib:k2')
        if revised:
            expect('pick:3','胸口内袋的折件')
            for _ in range(3):expect('crease','','drag')
            expect('unfold','右下角的手写批注')
            expect('spot:chair','夹持器上的三处痕迹')
            expect('spot:body','检材留影')
        else:manual()
        expect('proof:1','用新焦痕质询馆员','drag','statement:1')
        expect('proof:5' if revised else 'proof:6','向返航人出示齿科收据','drag','statement:2')
        if revised:
            expect('iw_fold','翻回批注位置','drag')
            expect('iw_ink:1','指出要求照做的半句')
            expect('iw_apply')
            expect('wr:lock','','drag')
            expect('cup:catch','接住白栩递来的汤','drag','cup:rim')
            expect('op:slide','','drag')
        expect('tooth:27','选取左上第二磨牙')
        if revised:
            expect('wear:0','浅纹的方向')
            expect('med_trace:pen','','drag')
            expect('wear:1','合金边缘的弧线')
            expect('med_trace:pen','','drag')
            expect('med_trace:ticket','从收据牵回拓片','drag','med_trace:1')
        expect('med_open:1','返航交存的船医卷')
        expect('med_roll','','drag')
        expect('med_date:2')
        expect('med_open:0','本地检材与阅盘')
        expect('med_ring','','drag')
        expect('med_date:1')
        expect('med_pin:1','把同一齿位的两份记录接在一起','drag','med_pin:0')
        if revised:
            expect('crown_view','复查封存像')
            expect('cf:spot:1')
            expect('cf:clear','揭起拓片')
            expect('cf:clear')
            expect('cf:sheet:1','对读两处用料记录')
            expect('cf:sheet:2','核对日期的精度')
            expect('route:3','保留时间，回案桌')
        else:expect('stampdie:1','核对两联的压记')
        expect('node:0','比对来源和证明力','drag')
        expect('stamp','签署有限意见','drag')
        expect('tree','决策树与关系记录')
        expect('answer_loop','共同签名','drag','choose:0')
    elif mode=='cargo':
        take22.check_cargo(r,events,expect)
    elif mode=='after':
        assert r['done_pair'] and flags['001.touched_pair'] and r['stow_steps']==2
        expect('hf:pair','二人时刻')
        expect('hf:lower','一人扶尺','drag')
        expect('hf:loop','另一人牵住布环','drag')
        expect('hf:rest','照看回弹')
        expect('hf:pinhome','先让触针退回壳内','drag')
        expect('hf:nestslide','沿两道浅棱推进护套','drag')
    elif mode=='echo':
        assert r['done_098'] and flags['098.touched_098'] and 'tworows' in r['achievements']
        expect('hf:098','二人时刻')
        expect('hf:clock','右腕的表','drag')
        expect('hf:swap','交换座位')
        expect('hf:common','在两次所见中找共同处')
    elif mode=='quiet':
        assert any('_partners_' in s for s in scenes)
    if mode not in ('chapter','after','quiet','cargo'):
        ch={'tide':'075','med':'006','verify':'008','hearing':'012','echo':'098','home':'100'}[mode]
        assert any(s.startswith(ch+'_')and '_finish' in s for s in scenes)
        seen=set()
        labels={'slate':'章节','field':'现场调查','bench':'检视','choice':'选择','cross':'质询','link':'证据关联','device':'操作台','order':'时间顺序','finish':'归档'}
        for sc in scenes:
            p=sc.split('_')
            if len(p)>2 and p[0]==ch and p[2] in labels and p[2] not in seen:
                seen.add(p[2]);custom.append((sc,labels[p[2]]))
    return custom
def seal(take):
    assert re.fullmatch('[a-zA-Z0-9_]{2,28}',take)
    parent=ROOT/'capture'/take
    folder=parent/'encoded'
    origin=read(parent/'origin.json')
    assert not origin['probe'] and origin['name']==take
    for p,sha in origin['sources'].items():
        x=(ROOT/p).resolve()
        assert x.is_relative_to(ROOT) and digest(x)==sha,p
    driver=read(folder/'result.json')
    stream=read(folder/'stream.json')
    mode=origin['mode']
    sku,flags=job(mode,origin['save'],origin['take'],origin['version'])
    if mode=='cargo':
        assert '--qa-load='+take22.branch_source(origin['take'],driver) in flags
    assert (origin['sku'],origin['flags'])==(sku,flags)
    assert matches_take(driver,sku,origin['version'])
    exe=Path(driver['exe'])
    check_film(exe)
    argv=read(parent/'launch.json')
    assert Path(argv[0]).samefile(exe)
    assert argv[argv.index('--')+1:]==['--showcase','--report='+take,*flags]
    assert '--quick' not in argv and '--contact' not in argv and '--write-movie' in argv
    assert argv[argv.index('--fixed-fps')+1]=='30'
    for f in ('input.jsonl','result.json'):
        assert digest(folder/f)==digest(quality_job(take)/f)
    assert stream['protocol']==1 and stream['frames']==origin['frames']
    assert (stream['width'],stream['height'],stream['fps'],stream['sample_rate'],stream['channels'])==(1920,1080,30,48000,2)
    n=stream['frames']
    assert 0<=n-driver['frames']<=10
    assert stream['samples']==n*1600
    assert n>=900*30 if mode=='chapter' else n>150
    media=rushes(take)
    video=media/'picture.mp4'
    audio=media/'sound.flac'
    assert digest(video)==stream['picture'] and digest(audio)==stream['sound']
    assert pcm(audio)==(stream['raw_pcm_sha256'],n*1600*8)
    stamp('Lossless audio validated',n,stream['samples'])
    actions=[json.loads(s)for s in (folder/'input.jsonl').read_text('utf-8').splitlines()]
    base,title=TAKES[mode]
    custom=check_run(mode,driver,actions)
    title='静默证词　'+title
    stats=dict(frames=n,fps=30,seconds=n/30.,resolution=[1920,1080],pcm_rate=48000,full_recording=True)
    metadata(folder,stats,driver,title,custom)
    out=ROOT/'release/视频'/('0.'+origin['version'])/(base+'_1080p.mp4')
    out.parent.mkdir(exist_ok=True,parents=True)
    temp=out.with_suffix('.preflight.mp4')
    if not out.exists() and not temp.exists():
        if shutil.disk_usage(out.parent).free-video.stat().st_size-n*1050<51*1024**3:raise OSError('Free space too low to mux')
        cmd=[str(FF),'-n','-nostdin','-v','error','-xerror','-i',str(video),'-i',str(audio),'-i',str(folder/'chapters.ffmeta'),
            '-map','0:v:0','-map','1:a:0','-map_metadata','2','-map_chapters','2','-c:v','copy','-c:a','aac','-b:a','224k','-movflags','+faststart',str(temp)]
        sp.run(cmd,check=True,creationflags=sp.CREATE_NO_WINDOW)
    current=out if out.exists() else temp
    bs=bitstream(current)
    assert bs==bitstream(video)
    verify(current,stats,folder)
    summary=(folder/'verify.txt').read_text('utf8')
    assert '48000 Hz, stereo' in summary and '30 fps' in summary
    if mode=="chapter":
        assert '用新焦痕质询馆员' in summary and '向返航人出示齿科收据' in summary
        assert 900<=n/30<=1800
    if current==temp:temp.rename(out)
    receipt=dict(name=out.name,build=driver['build'],take=take,mode=mode,version=origin['version'],duration=n/30,frames=n,h264=bs[0],
        sha256=digest(out),source=digest(parent/'origin.json'),bytes=out.stat().st_size,actions=driver['actions'],events=driver['events'],
        chapters=len((folder/'chapters.txt').read_text('utf8').splitlines()),fast=False,continuous=True,start=actions[0]['id'],end=driver['final_mode'])
    safe(folder/'receipt.json',(json.dumps(receipt,ensure_ascii=False,indent=2)+'\n').encode())
    safe(out.with_suffix('.txt'),(folder/'chapters.txt').read_bytes())
    safe(out.with_suffix('.json'),(folder/'receipt.json').read_bytes())
    print('VERIFIED',receipt,flush=True)
    return receipt
if __name__=='__main__':
    if not __debug__:raise RuntimeError('Assertions must be enabled')
    for key in sys.argv[1:]:seal(key)
