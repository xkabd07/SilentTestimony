"""Versioned Windows store kit: installables, editorial sources and previews never overlap.
Read only game/QA assets; no calls to storefronts, no client or credentials.
"""
from pathlib import Path
import hashlib,json,csv,io,os,re,struct,sys,subprocess as sp,shutil
from PIL import Image
from portable import hashfile,R
from depot_preview import store,generate,inspect,verified,valid_id,NAMES
from footage import FF
read=lambda f:json.loads(f.read_bytes())
from curation22 import workspace
from quality_paths import rushes
edition='0.22'
screens_dir=workspace()/'stills'
def cut_folder():
    name=sys.argv[1]
    assert re.fullmatch('cut22[a-z]+',name)
    p=rushes(name).parent
    info=read(p/'timeline.json')
    assert info['sha256']==hashfile(next(video.glob('05_*.mp4')))
    return p
out=R/'release/Steam'/edition
config=out/'Depot'
video=R/'release/视频'/edition
root=R/'release/Windows'/edition
proof=R/'qa/proof21e'
def save(p,content):
    store(p,content if isinstance(content,bytes) else content.encode('utf8'))
def data(p,obj):
    save(p,json.dumps(obj,ensure_ascii=False,indent=2)+'\n')
def duplicate(p,q):
    if q.is_file():assert hashfile(p)==hashfile(q),q
    else:
        assert not q.exists()
        q.parent.mkdir(exist_ok=True,parents=True)
        shutil.copyfile(p,q)
        assert hashfile(p)==hashfile(q)
def assess(p,dim,alpha=False):
    with Image.open(p) as a:
        a.verify()
    with Image.open(p) as a:
        assert a.size==dim,(p,a.size,dim)
        if alpha:
            assert 'A' in a.getbands()
            channel=a.getchannel('A')
            x,y,u,v=channel.getbbox()
            assert min(x,y,dim[0]-u,dim[1]-v)>=14,(p,(x,y,u,v))
            assert channel.getextrema()==(0,255)
        elif 'A' in a.getbands():
            assert a.getchannel('A').getextrema()==(255,255),p
    return dict(file=p.relative_to(out).as_posix(),w=dim[0],h=dim[1],alpha=alpha,sha256=hashfile(p))
def copy_art():
    checked=[]
    for name,dim in [('store_header',(920,430)),('store_main',(1232,706)),('store_vertical',(748,896)),('store_small',(462,174)),('library_capsule',(600,900)),('library_logo',(1280,516))]:
        for product,prefix in [('Complete',''),('ChapterOne','demo_')]:
            for locale,suffix in [('schinese',''),('english','_en')]:
                path=out/'Graphics'/product/locale/(name+'.png')
                duplicate(proof/(prefix+name+suffix+'.png'),path)
                checked.append(assess(path,dim,name=='library_logo'))
    for file,dim in [('library_hero.png',(3840,1240)),('page_background.png',(1438,810)),('app_icon.jpg',(184,184)),('shortcut_icon.png',(256,256))]:
        path=out/'Graphics/Common'/file
        duplicate(proof/file,path)
        checked.append(assess(path,dim))
    ico=R/'source/icon.ico'
    icons=ico.read_bytes()
    assert struct.unpack_from('<HH',icons)==(0,1)
    widths=[tuple(i or 256 for i in icons[6+j*16:8+j*16]) for j in range(struct.unpack_from('<H',icons,4)[0])]
    assert (256,256) in widths
    duplicate(ico,out/'Production/windows_game.ico')
    for f in ['azimuth21','alignment21','umbra21','quayline21','tidecover']:
        for tail in ['.png','.prompt.json']:
            duplicate(R/'art'/(f+tail),out/'Production/Plates'/(f+tail))
    for f in ['press_layout.gd','cut21.py','cut22.py','cut_proof22.py','cut_score.py','scene_sampler.py','excerpt22.py','curation22.py','select22.py','publish_cut22.py','capture_edition.py','take22.py','validate_footage.py','fork_audit22.py','quality_paths.py']:
        duplicate(R/'tools'/f,out/'Production/Scripts'/f)
    edit=cut_folder()
    for f in ['score.json','score.flac']:
        duplicate(R/'qa/cut21a'/f,out/'Production/Cut'/f)
    for f in ['timeline.json','continuity.json','trailer.srt','mix.flac','cut.avfilter']:
        duplicate(edit/f,out/'Production/Cut'/f)
    assert hashfile(out/'Production/Cut/score.flac')==read(edit/'timeline.json')['audio']['score']
    assert hashfile(out/'Production/Cut/mix.flac')==read(edit/'timeline.json')['audio']['mix']
    for f in ['keyart.png','letterpress.png','wordmark.png']:
        duplicate(proof/f,out/'Production/Posters'/f)
    for f in ['mini_check.png','demo_mini_check.png','small_check.png']:
        duplicate(proof/f,out/'Production/Reduction'/f)
    return checked
def screens():
    # Genuine first chapter actions only. Cinematic frames go elsewhere.
    sampled={}
    for tag in ['play220','after220','cargo220']:
        refs=read(screens_dir/('source_'+tag+'.json'))
        meta=read(R/'capture'/tag/'encoded/stream.json')
        assert meta['picture']==refs['h264Source']
        base=R/'capture'/tag/'encoded'
        done=read(base/'receipt.json')
        assert done['build']=='0.22.0' and done['continuous'] and not done['fast'] and hashfile(video/done['name'])==done['sha256']
        pixel_report=screens_dir/('pixels_'+tag+'.json')
        pixels=read(pixel_report)
        assert pixels['movie']==done['sha256'] and pixels['build']==done['build']
        assert len(pixels['verified'])==len(refs['screens'])
        assert all(p['pixel_match'] and p['sha256']==r['sha256'] and p['frame']==r['zero_based_frame'] for p,r in zip(pixels['verified'],refs['screens']))
        duplicate(pixel_report,out/'Production/Frames'/pixel_report.name)
        duplicate(screens_dir/('source_'+tag+'.json'),out/'Production/Frames'/('source_'+tag+'.json'))
        trace=read(base/'result.json')['scenes']
        for row in refs['screens']:
            index=row['zero_based_frame']
            assert index>=0 and index<done['frames'] and row['source']==tag
            at=next(s['at'] for s in reversed(trace) if s['f']<=index+1)
            assert row['scene']==at
            no=int(row['file'][:2]);assert no not in sampled
            sampled[no]=row
    chosen=list(range(1,17))
    assert set(sampled)==set(chosen)
    log=[]
    for num,i in enumerate(chosen,1):
        row=sampled[i]
        assert row['build']=='0.22.0' and row['scene'].startswith('001_')
        original=screens_dir/row['file']
        assert hashfile(original)==row['sha256']
        exported=out/'Gameplay'/('%02d_%s'%(num,row['file'][3:]))
        duplicate(original,exported)
        item=assess(exported,(1920,1080))
        item.update(take=row['source'],capture_frame=row['zero_based_frame'],scene=row['scene'])
        log.append(item)
    d=next(video.glob('05_*.mp4'))
    timeline=read(d.with_suffix('.json'))
    assert timeline['sha256']==hashfile(d) and timeline['frames']==2400 and timeline['edit'][-1]['take']=='press'
    card=out/'Trailer/trailer_poster_1080p.png'
    card.parent.mkdir(parents=True,exist_ok=True)
    if not card.exists():
        sp.run([str(FF),'-n','-hide_banner','-loglevel','error','-nostdin','-ss','78','-i',str(d),'-an','-frames:v','1','-compression_level','5',str(card)],check=True,creationflags=sp.CREATE_NO_WINDOW)
    t=assess(card,(1920,1080))
    # Re-decode from an earlier second before checking the custom poster pixels.
    rgb=sp.check_output([str(FF),'-hide_banner','-loglevel','error','-nostdin','-ss','77','-i',str(d),'-an','-vf','select=eq(n\\,30)','-fps_mode','passthrough','-frames:v','1','-pix_fmt','rgb24','-f','rawvideo','pipe:1'],creationflags=sp.CREATE_NO_WINDOW)
    with Image.open(card) as img:assert img.mode=='RGB' and img.tobytes()==rgb
    t.update(frame=2340,source=str(d.relative_to(R)),source_sha256=timeline['sha256'])
    return log,t
def mapping():
    build={}
    for ed in ['ChapterOne','Complete']:
        h=hashfile(root/ed/'manifest.json')
        build[ed]=h
        m=verified(root/ed,ed,edition,h)
        preview=generate(ed,edition)
        inspect(config,root/ed,preview)
        save(config/(ed+'.vdf.template'),preview)
        assert set(m['files'])==set(NAMES)
    for s in ('','0','-2','001','22.2','42abc','1\n','999999999999','"SetLive"','4294967296','１２３'):
        assert not valid_id(s),s
    data(config/'manifests.json',dict(version=edition,manifest_sha256=build))
    duplicate(R/'tools/depot_preview.py',config/'depot_preview.py')
    return build
def platform():
    v=(R/'source/game/files.gd').read_text('utf-8')
    ach=json.loads(v.split('var ACHIEVES=')[1].split('\nfunc _init')[0])
    demo=json.loads(re.search(r'if k not in (\[[^\n]+\]): ACHIEVES.erase',v)[1])
    web=read(R/'source/data/platform.json')
    assert web['app_id']==0
    assert set(demo)<=set(ach) and set(web['achievements'])<=set(ach)
    table=io.StringIO(newline='')
    wr=csv.writer(table)
    wr.writerow(['本地编号','名称','达成条件','体验版内可达','平台拟用标识','工作包的映射','在线验证'])
    ids={}
    for id,pair in ach.items():
        code=web['achievements'].get(id,'ST_'+id.upper())
        assert code not in ids.values() and re.fullmatch('ST_[A-Z0-9_]+',code)
        ids[id]=code
        wr.writerow([id,*pair,'是' if id in demo else '否',code,'已有' if id in web['achievements'] else '待补','未接入'])
    data(out/'Platform/platform.proposed.json',dict(app_id=0,achievements=ids))
    missing=sorted(set(ach)-set(web['achievements']))
    assert (len(ach),len(demo),len(missing))==(67,37,0)
    save(out/'Platform/成就对照.csv',table.getvalue().encode('utf-8-sig'))
    info={}
    for ed,sub in [('Complete','SilentTestimony-Wangjin'),('ChapterOne','SilentTestimony-Wangjin\\chapter1')]:
        files=['profile.json']+[f'slot{i:02d}.json' for i in range(13)]
        files=files+[f+'.bak' for f in files]
        assert len(set(files))==28 and not any('/' in f or '\\' in f or 'writing' in f for f in files)
        info[ed]=dict(steam_root='WinAppDataRoaming',subdirectory=sub,platform='Windows',recursive=False,exact_files=files)
    data(out/'Platform/autocloud.proposed.json',dict(status='offline_review',shared_storage=False,rules=info))
    return dict(local=len(ach),demo=len(demo),current_mapping=len(web['achievements']),pending=missing)
def main():
    if not __debug__:raise RuntimeError('Requires ordinary Python mode')
    out.mkdir(exist_ok=True,parents=True)
    cards=copy_art()
    print('PLATES',len(cards),flush=True)
    scenes,poster=screens()
    print('SCREENSHOTS',len(scenes),'and trailer frame',poster['frame'],flush=True)
    stats=platform()
    print('PLATFORM',stats,flush=True)
    for i in range(8):
        f=R/'qa'/('steam21_%d.txt'%i)
        assert f.read_text('utf8').startswith('https://partner.steamgames.com/doc/')
    bibliography='\n'.join((R/'qa'/('steam21_%d.txt'%i)).read_text('utf8').splitlines()[0] for i in range(8))
    save(out/'Production/依据链接.txt',bibliography+'\n')
    build=mapping()
    data(out/'asset-index.json',dict(version=edition,graphics=cards,screenshots=scenes,poster=poster,platform=stats,install_manifests=build,online=False))
    print('VERIFIED',out,len(cards),len(scenes),build,flush=True)
if __name__=='__main__':
    if len(sys.argv)==2 and sys.argv[1]=='--check-offline':
        assert __debug__
        print('OFFLINE PREVIEW',platform(),mapping())
    else:main()
