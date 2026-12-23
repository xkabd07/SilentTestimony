"""Port South station identification, recorded in ch.82. Mono; no speech."""
from pathlib import Path
import math,subprocess,struct
import imageio_ffmpeg
from math import sin,pi
RATE=24000
ENVELOPE=((.052,.103,.175,659.26),(.248,.103,.175,783.99),(.466,.353,.48,659.26))
def soft(x):
    x=max(0.,min(1.,x))
    return x*x*(3-2*x)
def sample(index):
    for start,sustain,end,hz in ENVELOPE:
        t=index/RATE-start
        if 0<t<end:
            q=2*pi*hz*t
            gain=soft(t/.009)*soft((end-t)/(end-sustain))
            return round(5380*gain*(sin(q)+.121*sin(2*q)))
    return 0
if __name__=='__main__':
    out=Path(__file__).resolve().parents[1]/'source/audio/south25.ogg'
    buf=struct.pack('<%dh'%RATE,*map(sample,range(RATE)))
    subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),'-loglevel','error','-n','-f','s16le','-ar',str(RATE),'-ac','1','-i','-','-c:a','libvorbis','-q:a','6',str(out)],input=buf,check=True)
