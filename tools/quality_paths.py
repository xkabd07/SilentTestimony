"""Test and replay assets live beside the project. Savegames never use this module."""
from pathlib import Path
import os,re,json,hashlib
from functools import lru_cache
ROOT=Path(__file__).resolve().parents[1]
REPLAY=Path(os.environ.get('ST_REPLAY_ROOT',ROOT/'qa'/'frames'))
if not REPLAY.is_absolute() or REPLAY.name!='frames' or REPLAY.parent.name!='qa':
    raise ValueError('Expected an absolute qa/frames directory')
LEGACY=Path(os.environ['APPDATA'])/'SilentTestimony-Wangjin'/'quality'
def old_frame(rel):
    """Recover individual historical QA takes, never player files."""
    import sys
    if not (ROOT/'qa/storage25/replays').is_dir():return None
    if not (ROOT/'qa/media25.py').is_file():return None
    sys.path.append(str(ROOT/'qa'))
    try:
        from media25 import catalogue,restore
        if rel in catalogue():return restore(rel)
    finally:sys.path.pop()
    return None

def quality_job(name):
    if not re.fullmatch(r'[a-zA-Z0-9_\-]+',name):raise ValueError(name)
    primary=REPLAY/name
    old=LEGACY/name
    available={p.resolve() for p in (primary,ROOT/'qa'/'frames'/name,old) if p.exists()}
    if len(available)>1:
        raise RuntimeError(('two QA recordings share a name',available))
    return next(iter(available),primary)

def rushes(name):
    """Only picture/sound go to the optional scratch disk. Keep the stream
    seals, launch command, input logs and provenance beside the project."""
    if not re.fullmatch(r'[a-zA-Z0-9_\-]+',name):raise ValueError(name)
    base=ROOT/'capture'/name/'encoded'
    if 'ST_CAPTURE_CACHE' not in os.environ:return base
    cache=Path(os.environ['ST_CAPTURE_CACHE'])
    if not cache.is_absolute() or cache.name!='rushes':raise ValueError('Expected absolute rushes folder')
    if (base/'picture.mp4').exists():return base
    return cache/name/'encoded'

def recording_env():
    REPLAY.mkdir(exist_ok=True,parents=True)
    return dict(os.environ,ST_REPLAY_ROOT=str(REPLAY.resolve()))
@lru_cache(maxsize=2)
def still_aliases(path):
    output={}
    for group in json.loads(path.read_text('utf-8-sig')):
        key=group['keep']
        if not re.fullmatch(r'[A-Za-z0-9_-]+/[A-Za-z0-9_.-]+\.png',key):raise ValueError(key)
        for alias in group['aliases']:
            if alias in output:raise ValueError(alias)
            output[alias]=(key,group['sha256'].lower())
    return output

def shared_frame(name,filename):
    key25=name+'/'+filename
    for ver in ('24','25'):
        index=ROOT/'qa'/('stills-aliases-'+ver+'.json')
        if not index.is_file():continue
        match=still_aliases(index).get(key25)
        if match:break
    else:return None
    key,sha=match
    keep=ROOT/'qa'/'stills'/key
    if ver=='25':
        if not keep.is_file() or hashlib.sha256(keep.read_bytes()).hexdigest()!=sha:raise IOError('QA keeper does not match '+key)
        return keep
    backup=Path.home()/'Documents'/'ChatGPT'/'游戏开发'/'校验记录'/'0.24'/'往期重复帧'/(sha.upper()+'.png')
    for retained in (keep,backup):
        if retained.is_file() and hashlib.sha256(retained.read_bytes()).hexdigest()==sha:
            return retained
    saved=old_frame('0.24/往期重复帧/'+sha.upper()+'.png')
    if saved and hashlib.sha256(saved.read_bytes()).hexdigest()==sha:return saved
    raise IOError('Neither historical QA copy matches '+key)

def qa_frame(name,filename):
    if Path(filename).name!=filename or not filename.endswith('.png'):raise ValueError(filename)
    source=quality_job(name)/filename
    if source.exists():return source
    source=ROOT/'qa'/'stills'/name/filename
    if source.is_file():return source
    for v in ('0.25','0.24','0.23','0.22','往期测试'):
        available=old_frame(v+'/qa/frames/'+name+'/'+filename)
        if available:return available
    shared=shared_frame(name,filename)
    if shared:return shared
    # Old automated PNGs have a byte-identical, manifest-backed archive.
    if name in ('demo18deep','demo19deep','demo20deep'):
        where=Path.home()/'Documents'/'ChatGPT'/'游戏开发'/'校验记录'/'往期测试'/'qa'
        archived=where/'frames'/name/filename
        if (where/'qa-manifest.json').is_file() and archived.is_file():return archived
    return source
