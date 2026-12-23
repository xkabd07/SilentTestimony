"""Archive an already closed raw take without re-encoding a second copy."""
from pathlib import Path
import json,sys,shutil,hashlib
from footage import ROOT, quality_job, unpack
from movie_index import archive

def seal(name):
    origin=ROOT/'capture'/name
    movie=origin/'film.avi'
    out=origin/'encoded'
    raw=quality_job(name)
    driver=json.loads((raw/'result.json').read_text('utf8'))
    assert driver.get('pass') is True and not driver.get('quick',True)
    assert driver['final_mode']=='finish' and driver['input']=='Viewport.push_input'
    exe=Path(driver['exe'])
    assert exe.exists() and exe.suffix.lower()=='.exe'
    assert movie.stat().st_size>1_000_000
    out.mkdir(exist_ok=True)
    info=out/'demux.json'
    meta=unpack(out,movie) if not info.exists() else json.loads(info.read_text('utf8'))
    assert meta['size']==movie.stat().st_size and meta['full_recording'] and meta['fps']==30
    assert 0<=meta['frames']-driver['frames']<=10
    receipt={}
    for f in [exe,exe.with_suffix('.pck'),raw/'result.json',raw/'input.jsonl']:
        with f.open('rb') as stream:
            receipt[f.name]=hashlib.file_digest(stream,'sha256').hexdigest()
    (out/'sources.json').write_text(json.dumps(receipt,indent=2),'utf8')
    archive(name)

if __name__=='__main__':seal(sys.argv[1])
