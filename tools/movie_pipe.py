"""A bounded, local-only capture pipeline. No player data or desktop capture.
The only source is MovieWriter from the exported executable. For longer runs,
FLAC stereo and x264 feed the archival mux; verify every block and sequence."""
from pathlib import Path
import ctypes as C, ctypes.wintypes as W, struct, secrets, subprocess as sp
import os, time, json, sys, hashlib, re, shutil, threading
from quality_paths import ROOT,recording_env,quality_job,rushes
from footage import FF
from record_build import verify_origin
def check_film(exe):
    film=exe.parent/'TestimonyFilm.x86_64.dll'
    manifest=json.loads((exe.parent/'manifest.json').read_text('utf8'))
    if digest(film)!=manifest['files'][film.name]['sha256']:raise ValueError('Incorrect capture binary')
k=C.WinDLL('kernel32',use_last_error=True)
def api(f,ret,*arg):
    fn=getattr(k,f);fn.restype=ret;fn.argtypes=arg
    return fn
d,h,v=W.DWORD,W.HANDLE,C.c_void_p
mk=api('CreateNamedPipeW',h,W.LPCWSTR,d,d,d,d,d,d,v)
start=api("ConnectNamedPipe",W.BOOL,h,v)
consume=api('ReadFile',W.BOOL,h,v,d,C.POINTER(d),v)
close=api('CloseHandle',W.BOOL,h)
client_pid=api('GetNamedPipeClientProcessId',W.BOOL,h,C.POINTER(d))
def digest(path):
    with path.open('rb') as fp:return hashlib.file_digest(fp,'sha256').hexdigest()
def store(p,data):p.write_text(json.dumps(data,ensure_ascii=False,indent=2),'utf8')
def stamp(*a):print(time.strftime('%H:%M:%S'),*a,flush=True)
def exact(pipe,b,n):
    read=d();ptr=C.addressof(b);left=n
    while left:
        if not consume(pipe,ptr,left,C.byref(read),None) or not read.value:raise OSError(('stream closed early',left,C.get_last_error()))
        left-=read.value;ptr+=read.value
    return memoryview(b).cast('B')[:n]
def catch_stream(pipe,out,check_pid,media):
    out.mkdir(exist_ok=False)
    if media!=out:media.mkdir(exist_ok=False,parents=True)
    header=C.create_string_buffer(24)
    client=d()
    if not client_pid(pipe,C.byref(client)) or client.value!=check_pid:raise RuntimeError('Unexpected movie stream')
    magic,w,h,f,rate,channels=struct.unpack('<6I',exact(pipe,header,24))
    if magic!=0x31435453 or (w,h,f,rate,channels)!=(1920,1080,30,48000,2):raise ValueError((magic,w,h,f,rate,channels))
    pixels=C.create_string_buffer(w*h*4);audio=C.create_string_buffer(rate//f*channels*4)
    frames=0;fmt=None
    vhash=hashlib.sha256();ahash=hashlib.sha256()
    begin=time.monotonic()
    from contextlib import ExitStack
    with ExitStack() as stack:
        def encode(cmd,log):
            stderr=stack.enter_context((out/log).open('xb'))
            return stack.enter_context(sp.Popen([str(FF),'-hide_banner','-loglevel','warning','-nostdin','-n',*cmd],
               creationflags=sp.CREATE_NO_WINDOW,stdin=sp.PIPE,stderr=stderr,stdout=sp.DEVNULL))
        sound=encode(['-f','s32le','-ar',str(rate),'-ac','2','-i','pipe:0','-c:a','flac','-sample_fmt','s32','-bits_per_raw_sample','32','-strict','experimental','-compression_level','4',str(media/'sound.flac')],'flac.log')
        while True:
            tag,num,pix,n,m=struct.unpack('<5I',exact(pipe,header,20))
            if num!=frames:raise ValueError(('discontinuity',num,frames))
            if tag==0x21444E45 and not (pix or n or m) and frames:break
            if tag!=0x4D415246 or pix not in (4,5) or n!=w*h*(pix-1) or m!=len(audio):raise ValueError((tag,pix,n,m))
            if fmt is None:
                fmt=pix
                video=encode(['-f','rawvideo','-pix_fmt','rgba' if fmt==5 else 'rgb24','-s:v',f'{w}x{h}','-framerate',str(f),'-i','pipe:0',
                  '-an','-vf','scale=in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p',
                  '-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-color_range','tv',
                  '-c:v','libx264','-crf','17','-preset','veryfast','-threads','5','-g','60','-fps_mode','passthrough',str(media/'picture.mp4')],'x264.log')
            if fmt!=pix:raise ValueError('pixel format change')
            vb=exact(pipe,pixels,n);ab=exact(pipe,audio,m)
            vhash.update(vb);ahash.update(ab)
            if video.stdin.write(vb)!=n or sound.stdin.write(ab)!=m:raise OSError('encoder write incomplete')
            frames+=1
            if frames==1 or not frames%900:
                stamp('Frame',frames,'speed',round(frames/max(.001,time.monotonic()-begin),1),'fps | GB free',round(shutil.disk_usage(media).free/1e9,3))
                if shutil.disk_usage(media).free<1.1e9:raise OSError('Capture reserve reached')
                if shutil.disk_usage(out).free<51*1024**3:raise OSError('Project reserve reached')
        for enc in [video,sound]:
            enc.stdin.close()
            if enc.wait(timeout=120):raise RuntimeError('ffmpeg failed')
    result=dict(protocol=1,client=client.value,frames=frames,fps=f,width=w,height=h,channels=channels,sample_rate=rate,
        samples=frames*rate//f,format='RGBA8' if fmt==5 else 'RGB8',raw_pixel_sha256=vhash.hexdigest(),raw_pcm_sha256=ahash.hexdigest(),
        picture=digest(media/'picture.mp4'),sound=digest(media/'sound.flac'))
    store(out/'stream.json',result);stamp('Sequence sealed',frames)
    return result
def record(name,version,sku,flags,probe=0,dev=None,executable=None):
    assert re.fullmatch(r'[a-zA-Z0-9_-]{2,30}',name)
    assert not any(x in flags for x in ['--quick','--contact','--qa'])
    media=rushes(name)
    if media.exists():raise FileExistsError(media)
    if not probe and (shutil.disk_usage(media.anchor).free<2.4e9 or shutil.disk_usage(ROOT).free<52*1024**3):
        raise RuntimeError('Insufficient space for take')
    exe=ROOT/'release/Windows'/('0.'+version)/sku/'SilentTestimony.exe'
    if executable is not None:
        exe=Path(executable).resolve(strict=True)
        if exe.name!='SilentTestimony.exe' or version=='probe':raise ValueError('Expected a complete export')
    bench=version=='probe' and bool(probe)
    if bench:exe=ROOT/'tools/bin/godot/Godot_v4.8-stable_win64.exe'
    else:verify_origin(exe,version,sku);check_film(exe)
    dev=dev or ROOT/'qa/record21dev'
    paths=[(dev if bench else exe.parent)/'TestimonyFilm.x86_64.dll',ROOT/'tools/recorder/stream.gdextension']
    folder=ROOT/'capture'/name;log=ROOT/'qa'/(name+'.txt');errors=log.with_suffix('.err')
    if any(p.exists() for p in [folder,log,errors,quality_job(name)]):raise FileExistsError(name)
    folder.mkdir()
    cmd=[str(exe),'--position','-5600,-5600','--disable-vsync','--fixed-fps','30',
        '--write-movie',str(folder/'film.stcap')]
    if probe:cmd+=['--quit-after',str(probe),'--verbose']
    cmd+=['--','--showcase','--report='+name,*flags]
    store(folder/'launch.json',cmd)
    store(folder/'writer.json',{p.name:digest(p) for p in paths+[ROOT/'tools/recorder/stream.c',Path(__file__),Path(FF)]})
    nonce=secrets.token_hex(16)
    pipe=mk(r'\\.\pipe\SilentTestimony_'+nonce,0x80001,8,1,4096,8388608,0,None)
    if pipe==C.c_void_p(-1).value:raise C.WinError(C.get_last_error())
    try:
        connected=threading.Event();state=[]
        def wait():
            rc=start(pipe,None)
            state.append(0 if rc else C.get_last_error());connected.set()
        threading.Thread(target=wait,daemon=True).start()
        stamp("Recording",name,'in',exe)
        with log.open('xb') as stdout,errors.open('xb') as stderr,sp.Popen(cmd,cwd=dev if bench else ROOT,
            env=dict(recording_env(),ST_MOVIE_TOKEN=nonce),stdout=stdout,stderr=stderr,creationflags=sp.CREATE_NO_WINDOW) as proc:
            try:
                timeout=time.monotonic()+90
                while not connected.wait(.15):
                    if proc.poll() is not None or time.monotonic()>timeout:raise RuntimeError(('Writer did not open',proc.poll()))
                if state[0] not in (0,535):raise C.WinError(state[0])
                meta=catch_stream(pipe,folder/'encoded',proc.pid,media)
                if proc.wait(timeout=120):raise RuntimeError(('engine',proc.returncode))
            finally:
                if proc.poll() is None:proc.terminate()
    finally:
        if not connected.is_set():
            try:
                with open(r'\\.\pipe\SilentTestimony_'+nonce,'wb',buffering=0):pass
            except OSError:pass
            connected.wait(.6)
        close(pipe)
    report=log.read_text('utf8',errors='replace')
    bad=errors.read_text('utf8',errors='replace')
    if 'STCAP sealed '+str(meta['frames']) not in report or 'Done recording movie' not in report or any(s in report+bad for s in ('SCRIPT ERROR','ERROR:','POINTER FAIL','CRASH:','CAPTURE:')):raise ValueError((report[-720:],bad[-480:]))
    if not probe and 'POINTER PASS' not in report:raise RuntimeError('Not a completed run')
    if not bench:verify_origin(exe,version,sku);check_film(exe)
    stamp('Engine OK',name,meta['frames'])
    return meta
if __name__=='__main__':
    if len(sys.argv)!=3:raise SystemExit('Smoke test: movie_pipe.py <name> <frames>')
    record(sys.argv[1],'probe','ChapterOne',['--guided','--pair=00'],int(sys.argv[2]))

