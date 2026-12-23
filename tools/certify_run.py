"""Collect a compact test receipt without rewriting the game's raw QA logs."""
import sys, json, hashlib, os, re, struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
from quality_paths import quality_job,qa_frame
def sha(path):
    with path.open('rb') as handle:return hashlib.file_digest(handle,'sha256').hexdigest()
def read(name):
    folder=quality_job(name)
    a=json.loads((folder/'result.json').read_text(encoding='utf8'))
    assert a['pass'] is True and a['final_mode']=='finish' and a['input']=='Viewport.push_input',name
    err=ROOT/'qa'/(name+'.err')
    if err.is_file():assert not re.search(r'(script error|error:|crash|backtrace)',err.read_text('utf-8-sig',errors='replace'),re.I),str(err)
    assert (folder/'input.jsonl').stat().st_size>0
    path=[]
    for step in a['scenes']:
        x=step['at'].split('_')[0]
        if re.fullmatch(r'\d{3}[a-z]?',x) and x not in path:path.append(x)
    if path and path[0]=='001':
        from required_art import check_visits
        check_visits(a,'010' if name.startswith('demo') and 'deep' in name else '')
    if name.startswith('whole') and path[-1]=='100':
        assert len(path)==102 and path==sorted(f.stem for f in (ROOT/'source/data/book').glob('*.json')),path
    data={k:v for k,v in a.items() if k not in ('captures','choices','director','flags','scenes','interiors')}
    data['chapter_path']=path
    data['interiors']=a.get('interiors',{})
    data['input_digest']=sha(folder/'input.jsonl')
    data['result_digest']=sha(folder/'result.json')
    data['screenshots']=len(a['captures'])
    if a.get('captures'):
        widths=set()
        for frame in a['captures']:
            image=qa_frame(name,frame+'.png')
            with image.open('rb') as h:hdr=h.read(24)
            assert hdr[:8]==b'\x89PNG\r\n\x1a\n',image
            widths.add(struct.unpack('>II',hdr[16:24]))
        data['captured_pixels']=sorted(widths)
    exe=Path(a['exe'])
    data['standalone']=(exe.is_relative_to(ROOT/'build') or exe.is_relative_to(ROOT/'release'/'Windows')) and exe.name=='SilentTestimony.exe'
    if data['standalone']: data['pck_sha256']=sha(exe.with_suffix('.pck'))
    (ROOT/'qa'/(name+'.json')).write_text(json.dumps(data,indent=1,ensure_ascii=False),'utf8')
    print(name,a['build'],len(path),path[-1],a['actions'],a.get('desk_count'),data.get('captured_pixels',''),data['standalone'],flush=True)
if __name__=='__main__':
    for name in sys.argv[1:]:read(name)

