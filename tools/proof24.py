"""Post-export verification, offline. Requires original local replay logs. No change to either game."""
from pathlib import Path
import re, json, hashlib, os, shutil
from portable import R,version,hashfile
from build_windows import validate, fingerprint
from quality_paths import quality_job
import revision24

def read(f):return json.loads(f.read_text('utf-8-sig'))
def log(tag,needed):
    s=(R/'qa'/(tag+'.txt')).read_text('utf-8-sig')
    assert needed in s and not re.search(r'SCRIPT ERROR|POINTER FAIL|^FAIL |ERROR:',s,re.M),tag
    er=R/'qa'/(tag+'.err')
    if er.exists():assert not er.read_bytes(),tag
    return s

def run():
    assert __debug__ and version()=='0.24.0'
    res={'version':version(),'kind':'post-export consistency check','commercial_clearance':False,'builds':{}}
    allowed={'66d65a368e602aac51','b46cc26bed1981e0f1','e407fb09248b923dcc'}
    for edition,tag in [('ChapterOne','demo_export'),('Complete','full24fin')]:
        folder=R/'release/Windows/0.24'/edition
        files=read(folder/'manifest.json')['files']
        x=validate(folder,version())
        assert all(files[k]==v for k,v in x.items())
        for name in set(files)-set(x):assert hashfile(folder/name)==files[name]['sha256']
        report=log(tag,'savepack')
        clips=re.findall(r'res://voices/([a-f0-9]{18})\.ogg\.import',report)
        assert set(clips)==allowed and len(clips)==3
        for art in ['temple24','sidelight24','apogee24','red23','sling23','cooperate23','glovecels23']:
            assert 'art/'+art+'.png.import' in report,art
        res['builds'][edition]=dict(files=len(files),game=x,voices=clips)
        print('Windows',edition,len(files),flush=True)
    assert not list((R/'source').glob('~*.dll'))
    res['source_after_export']=fingerprint()
    print('SOURCE',res['source_after_export'],flush=True)
    # The demo was exported before the second pass on the full edition.
    # Reproduce every staging decision in memory with writes disabled.
    import inspect,demo
    seen=set()
    def inspect_entry(path,data):
        assert path.read_bytes()==data,path
        seen.add(path.relative_to(demo.stage).as_posix())
    material=inspect.getsource(demo.stage_one).split('    ledger=')[0]
    assert (demo.stage/'.ST-DEMO').is_file() and 'write(stage/rel,value)' in material
    local={**demo.__dict__,'write':inspect_entry}
    exec(material,local)
    local['stage_one']()
    assert seen==set((demo.stage/'.ST-index').read_text('utf8').splitlines())
    res['demo_inputs_equal']=len(seen)
    print('DEMO',len(seen),flush=True)
    res['changes']=len(list(revision24.changes()))
    res['reviewed_files']=len({r['file'] for r in revision24.changes()})
    assert read(R/'source/data/compat24.json')==revision24.mapping()
    assert len(list((R/'source/data/book').glob('*.json')))==102
    assert not re.search('游标卡尺|比对尺|白耳机|沈砚|沈弥|裴寂',(R/'source/data/book/001.json').read_text('utf8'))
    meta=read(R/'release/授权/0.24/media.json')
    assert not meta['unknown_art'] and not meta['unlinked_prompt']
    assert meta['digest']==hashfile(R/'release/授权/0.24/逐文件检查表.csv')
    res['source_media']=meta['files']
    for tag,expect in [('rooms24b','ROOMS PASS'),('nooks24','INTERIORS PASS'),('museum24fin','MUSEUM PASS'),('upgrade24fin','0 failed'),('readings24fin','READINGS PASS'),('holds24d','HELD PASS'),('pack24fin','0 issues'),('validate240','VERIFIED'),('cut240e','05_列车')]:
        log(tag,expect)
    journey=log('journey24fin','QA PASS')
    res['routes']=[json.loads(line[5:]) for line in journey.splitlines() if line.startswith('PASS {')]
    assert len(res['routes'])==8 and all(x['chapters']==102 for x in res['routes'])
    assert all((x['end']=='rare')==x['gate'] for x in res['routes'])
    res['playbacks']={}
    for name in ['play240','buildmotion24','branch24b']:
        log(name,'POINTER PASS')
        run=read(quality_job(name)/'result.json')
        assert run['pass'] and run['final_mode']=='finish' and run['build']==version() and run['speech']==0
        res['playbacks'][name]={k:run[k] for k in ['pair','size','actions','input','frames','speech','quick','trust']}
        if name=='buildmotion24':
            assert len(run['hand_targets'])==28 and all(x['safe'] for x in run['hand_targets'])
            assert run['support']['over']==0 and run['support']['samples']>3000
            assert len(run['interiors'])==3 and all(i['egg'] and i['door'] for i in run['interiors'].values())
            res['hand_count']=len(run['hand_targets'])
            res['max_abs_miss_rig_units']=max(abs(x['miss']) for x in run['hand_targets'])
            res['support']=run['support']
        if name!='play240':
            res['playbacks'][name]['interiors']=[i['choice'] for i in run['interiors'].values()]
    res['film']={}
    for movie in sorted((R/'release/视频/0.24').glob('*.mp4')):
        data=read(movie.with_suffix('.json'))
        assert hashfile(movie)==data['sha256']
        if movie.name.startswith('01_'):
            assert data['continuous'] and data['frames']==36850
            src=data['sha256']
        else:
            assert data['master_sha256']==src and sum(v['frames'] for v in data['cut'])==data['frames']
        res['film'][movie.name]=dict(frames=data['frames'],sha256=data['sha256'])
    assert len(res['film'])==5
    print('MEDIA HASHES OK',flush=True)
    assert shutil.disk_usage(R).free>54*1024**3
    out=R/'docs/0.24_构建与复测.json'
    out.write_text(json.dumps(res,ensure_ascii=False,indent=2)+'\n','utf8')
    print('VERIFIED',len(res['routes']),'routes,',len(res['film']),'movies,',len(res['playbacks']),'playbacks',flush=True)
if __name__=='__main__':run()
