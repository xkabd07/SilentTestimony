"""Offline content mapping for the verified Windows packages only.
Does not import the Steam SDK, invoke a client, read credentials or upload.
The two package directories are next to this kit under release/Windows.
"""
import argparse,os,hashlib,json,re,sys
from pathlib import Path
NAMES=['SilentTestimony.exe','SilentTestimony.pck','TestimonyFilm.x86_64.dll',
       'Notices/GODOT_LICENSE.txt','Notices/THIRD_PARTY.txt',
       'Notices/barlowcondensed-OFL.txt','Notices/ibmplexmono-OFL.txt',
       'Notices/notosanssc-OFL.txt','Notices/notoserifsc-OFL.txt']
def guard(ok,message):
    if not ok:raise ValueError(message)
def sha256(path):
    with path.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def store(p,b):
    p.parent.mkdir(parents=True,exist_ok=True)
    if p.exists():
        guard(p.is_file() and p.read_bytes()==b,'Existing output differs: '+str(p))
    else:
        with p.open('xb') as f:f.write(b)
def verified(folder,edition,ver,expected):
    guard(edition in ['ChapterOne','Complete'] and re.fullmatch(r'0\.[0-9]+',ver),'edition/version')
    folder=folder.absolute()
    guard(folder.resolve()==folder,'Package links are not supported')
    mf=folder/'manifest.json'
    guard(mf.is_file() and mf.resolve()==mf and sha256(mf)==expected, 'Package manifest changed')
    m=json.loads(mf.read_bytes())
    guard(m['edition']==edition and m['build']==ver+'.0','Wrong local release')
    guard(set(m['files'])==set(NAMES),'Wrong file list')
    for name in NAMES:
        p=folder/name
        guard(p.resolve()==p and p.is_file() and not p.is_symlink(),name)
        guard(p.stat().st_size==m['files'][name]['size'] and sha256(p)==m['files'][name]['sha256'],'Changed file: '+name)
    return m
def valid_id(v):
    return type(v)==str and re.fullmatch('[1-9][0-9]{0,9}',v) and int(v)<2**32
def generate(edition,ver,app_id=None,depot_id=None):
    guard(edition in ['ChapterOne','Complete'] and re.fullmatch(r'0\.[0-9]+',ver),'edition/version')
    if app_id is None and depot_id is None:
        app_id='@APP_ID@';depot_id='@DEPOT_ID@'
    else:
        guard(valid_id(app_id) and valid_id(depot_id) and app_id!=depot_id,'Use the two actual decimal Steamworks identifiers for this edition.')
    # Script lives in release/Steam/<ver>/Depot. Output is outside ContentRoot.
    root='..\\..\\..\\Windows\\'+ver+'\\'+edition+'\\'
    out='.\\preview-output\\'+edition+'\\'
    lines=['"AppBuild"','{',f'    "AppID" "{app_id}"',f'    "Desc" "Silent Testimony {ver}.0 {edition} offline file check"',
           '    "Preview" "1"',f'    "ContentRoot" "{root}"',f'    "BuildOutput" "{out}"',
           '    "Depots"','    {',f'        "{depot_id}"','        {']
    for name in NAMES:
        local=name.replace('/','\\')
        remote='Notices\\' if name.startswith('Notices/') else '.'
        lines+=['            "FileMapping"','            {',f'                "LocalPath" "{local}"',
              f'                "DepotPath" "{remote}"','                "Recursive" "0"','            }']
    lines+=['        }','    }','}']
    return '\r\n'.join(lines)+'\r\n'
def inspect(folder,base,script):
    guard(script.count('"Preview" "1"')==1 and 'SetLive' not in script and not any(c in script for c in '*?'),'Non-preview statement')
    guard((folder/re.search(r'"ContentRoot" "([^"]+)"',script)[1]).resolve()==base.resolve(),'Unexpected content root')
    files=re.findall(r'"LocalPath" "([^"]+)"\s+"DepotPath" "([^"]+)"\s+"Recursive" "0"',script)
    guard(len(files)==len(NAMES) and script.count('"FileMapping"')==len(NAMES),'Bad mapping count')
    for (loc,depot),rel in zip(files,NAMES):
        p=Path(loc)
        guard(not p.is_absolute() and p.as_posix()==rel and (Path(depot)/p.name).as_posix()==rel,'Invalid mapping')
def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--edition',choices=('ChapterOne','Complete'))
    parser.add_argument('--app');parser.add_argument('--depot')
    parser.add_argument('--verify',action='store_true')
    args=parser.parse_args()
    guard(os.name=='nt' and sys.version_info>=(3,11),'Run on Windows with Python 3.11 or higher')
    folder=Path(__file__).resolve().parent
    table=json.loads((folder/'manifests.json').read_bytes())
    ver=table['version']
    guard(folder.name=='Depot' and folder.parent.name==ver and folder.parent.parent.name=='Steam','Keep the original kit layout')
    guard(args.verify or (args.app and args.depot and args.edition),'Specify --verify or a single edition with both assigned IDs.')
    guard(not args.verify or not(args.app or args.depot),'--verify does not use IDs')
    for ed in ([args.edition] if args.edition else ['ChapterOne','Complete']):
        base=folder.parents[2]/'Windows'/ver/ed
        m=verified(base,ed,ver,table['manifest_sha256'][ed])
        script=generate(ed,ver,args.app,args.depot)
        inspect(folder,base,script)
        data=script.encode('utf8')
        if args.verify:
            guard((folder/(ed+'.vdf.template')).read_bytes()==data,'Edited template')
        else:
            store(folder/(ed+'.preview.vdf'),data)
        print('OK',ed,m['build'],len(m['files']),'verified files, preview only. No client invoked.')
if __name__=='__main__':main()
