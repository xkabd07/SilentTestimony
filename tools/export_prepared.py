"""Offline x64 export from the prepared source tree in the editable project ZIP.
No writing tools, history, ML model, or audio sample library needed.
"""
from pathlib import Path
import argparse, hashlib,json,sys,re,subprocess,os
import demo
from portable import R,SRC,version,package,shell_version,hashfile
from build_windows import validate
from required_art import require_regions
def verify_tree():
    known=R/'SHA256.json'
    if not known.is_file():raise FileNotFoundError('Use the manifest at the root of the unpacked editable project.')
    table=json.loads(known.read_text('utf-8'))
    checked=0
    for key,sha in table.items():
        p=(R/key).resolve()
        if not p.is_relative_to(R.resolve()) or not p.is_file():raise ValueError(key)
        if hashfile(p)!=sha:raise ValueError('Changed: '+key)
        checked+=1
    found={p.relative_to(R).as_posix() for p in SRC.rglob('*') if p.is_file() and '.godot' not in p.parts}
    assert found=={k for k in table if k.startswith('source/')},'Unlisted source file or missing asset'
    print('VERIFIED',checked,'package files, including',len(found),'in source')
def main():
    args=argparse.ArgumentParser()
    args.add_argument('--verify',action='store_true',help='check all original ZIP hashes and exit')
    args.add_argument('--edition',choices=['ChapterOne','Complete','Both'],default='Both')
    args.add_argument('--editor',type=Path,default=R/'tools/bin/godot/Godot_v4.8-stable_win64_console.exe')
    args.add_argument('--package',action='store_true')
    flags=args.parse_args()
    if flags.verify:return verify_tree()
    if not __debug__:raise RuntimeError('Validation requires standard, non-optimized Python mode.')
    if os.name!='nt':raise OSError('Windows x64 only')
    editor=flags.editor.resolve(strict=True)
    stamp=subprocess.check_output([str(editor),'--version'],cwd=R,creationflags=subprocess.CREATE_NO_WINDOW,text=True)
    if not stamp.startswith('4.8.stable'):raise ValueError(stamp)
    assert (R/'tools/bin/godot/templates/windows_release_x86_64.exe').is_file()
    ver=version()
    n=ver.split('.')[1]
    require_regions(SRC)
    def invoke(base,job,*cmd):
        p=subprocess.run([str(editor),'--headless','--path',str(base),*cmd],cwd=R,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,creationflags=subprocess.CREATE_NO_WINDOW)
        data=p.stdout.decode('utf-8','replace')
        log=R/'qa'/('export_'+job+'.txt')
        log.write_text(data,'utf-8')
        if p.returncode or 'ERROR:' in data or 'SCRIPT ERROR' in data:raise RuntimeError(log)
    (R/'qa').mkdir(exist_ok=True)
    for name in ['ChapterOne','Complete'] if flags.edition=='Both' else [flags.edition]:
        out=R/'build'/(name+n)
        if out.exists() and any(out.glob('SilentTestimony.*')):raise FileExistsError(out)
        out.mkdir(exist_ok=True,parents=True)
        base=SRC
        if name=='ChapterOne':
            demo.stage_one()
            base=demo.stage
            require_regions(base,demo=True)
        app=out/'SilentTestimony.exe'
        invoke(base,name+'_import','--import')
        invoke(base,name+'_export','--export-release','Windows Desktop',str(app))
        if shell_version(app)!=ver+'.0':raise ValueError('Missing Windows version. Check the editor resource settings.')
        # Validate the runtime extension even on --edition runs without --package.
        for filename,item in validate(out,ver).items():
            print(name,filename,item['size'],item['sha256'])
        if flags.package:package(name)
if __name__=='__main__':main()
