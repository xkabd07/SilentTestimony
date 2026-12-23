"""Record actual x64 releases, no virtual camera, editor, desktop or microphone.
Example: python tools/capture_edition.py 21 play210 chapter
          python tools/capture_edition.py 21 after210 after --from-take play210
The 'after' session continues a completed chapter; all inputs are logged.
Use validate_footage.py to verify and publish a sealed take.
"""
import argparse, os, re, sys, json
from quality_paths import ROOT,LEGACY,quality_job
from movie_pipe import record,store,digest
from record_build import input_save
def choice_point(take):
    assert re.fullmatch(r'[a-zA-Z0-9_]+',take)
    source=input_save(take)
    folder=LEGACY/'showcase'/source
    q=json.loads((quality_job(take)/'result.json').read_text('utf8'))
    pt=q['choice_save']
    assert pt['at'].endswith('_route') and 0<pt['frame']<q['frames']
    assert [digest(folder/f) for f in ('entrywalk001.json','entrywalk001_profile.json')]==pt['sha256']
    return source+'@walk001'
def job(mode,save='',take='',version='21'):
    if mode=='chapter':
        if version in ('23','24','25'):return 'ChapterOne','--guided --pair=00 --hands-on --wrong-hands --morning --threshold-print --direct-morgue --return-to-case --nib'.split()
        if version=='22':
            return 'ChapterOne','--guided --pair=00 --tripod --nib --hands-on --hands-before-case --return-to-case --morning --threshold-print --direct-morgue --leaf-through --cargo-return'.split()
        return 'ChapterOne',['--guided','--pair=00','--tripod','--nib','--hands-on','--hands-before-case']
    if mode=='cargo':
        assert version=='22' and not save
        return 'ChapterOne',['--feature','--pair=00','--qa-load='+choice_point(take),'--jobcopy','--chapters=001']
    if mode=='after':
        assert re.fullmatch(r'[\w-]+',take) and not save
        return 'ChapterOne',['--feature','--qa-load='+input_save(take),'--hands-on','--chapters=001','--jobcopy']
    if mode=='quiet':
        assert re.fullmatch(r'[\w-]+',take) and not save
        return 'ChapterOne',['--feature','--qa-load='+input_save(take),'--chapters=001','--duo=031']
    ch={'tide':'075','echo':'098','med':'006','verify':'008','hearing':'012','home':'100'}[mode]
    assert re.fullmatch(r'[0-9]+-[0-9]+',save) and (LEGACY/'showcase'/save/('entry'+ch+'.json')).is_file()
    opts=['--feature','--qa-load='+save+'@'+ch,'--chapters='+ch]
    if mode=='echo':opts+=['--hands-on']
    return 'Complete',opts
def main():
    p=argparse.ArgumentParser()
    p.add_argument('ver')
    p.add_argument('name')
    p.add_argument('mode',choices=('chapter','after','quiet','cargo','tide','echo','med','verify','hearing','home'))
    p.add_argument('--save',default='')
    p.add_argument('--from-take',default='')
    p.add_argument('--dry',action='store_true',help='Real window, accelerated automated QA only, never a recording.')
    p.add_argument('--probe',type=int,default=0,help='end through normal game shutdown after 1 to 12 actions, no delivery receipt')
    a=p.parse_args()
    assert re.fullmatch(r'[0-9]{2}',a.ver) and re.fullmatch('[a-zA-Z0-9_]{2,28}',a.name)
    sku,args=job(a.mode,a.save,a.from_take,a.ver)
    if a.dry:
        assert not a.probe
        import desktop_check
        desktop_check.published=True
        desktop_check.play(a.ver,a.name,' '.join(args),sku=='ChapterOne',fps=30)
        return
    if a.probe:
        assert 1<=a.probe<=12
        args=[*args,'--short='+str(a.probe)]
    folder=ROOT/'capture'/a.name
    meta=record(a.name,a.ver,sku,args)
    obj=dict(version=a.ver,name=a.name,mode=a.mode,sku=sku,flags=args,save=a.save,take=a.from_take,probe=a.probe,frames=meta['frames'])
    if not a.probe:
        raw=quality_job(a.name)
        copy=folder/'encoded'
        result=json.loads((raw/'result.json').read_text('utf8'))
        assert not result['quick'] and result['pass'] and result['final_mode']=='finish'
        assert result['input']=='Viewport.push_input' and result['build']=='0.'+a.ver+'.0'
        assert 0<=meta['frames']-result['frames']<=10,(meta['frames'],result['frames'])
        for name in ['input.jsonl','result.json']:
            with (copy/name).open('xb') as fp:fp.write((raw/name).read_bytes())
        files=[copy/'input.jsonl',copy/'result.json',copy/'stream.json',folder/'launch.json',folder/'writer.json',
               ROOT/'qa'/(a.name+'.txt'),ROOT/'qa'/(a.name+'.err')]
        game=ROOT/'release'/'Windows'/('0.'+a.ver)/sku
        files.extend(game/n for n in ('manifest.json','SilentTestimony.exe','SilentTestimony.pck','TestimonyFilm.x86_64.dll'))
        obj['sources']={f.relative_to(ROOT).as_posix():digest(f) for f in files}
    store(folder/'origin.json',obj)
    print('Recorded',a.name,a.mode,meta['frames'],round(meta['frames']/30,2),flush=True)
if __name__=='__main__':main()
