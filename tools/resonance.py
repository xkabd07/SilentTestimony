"""Small, local contact sounds for the three architectural discoveries, entirely synthetic."""
from pathlib import Path
import numpy as np
from scipy import signal
import soundfile as sf
OUT=Path(__file__).resolve().parents[1]/'source/audio'
SR=44100
rng=np.random.default_rng(611)
def filt(x,lo,hi):
    return signal.sosfilt(signal.butter(3,[lo,hi],fs=SR,btype='bandpass',output='sos'),x)
def build(code,tone,extra,noise,extent,attack=.002,level=.17):
    t=np.arange(round(SR*extent))/SR
    x=np.zeros_like(t)
    for i,(f,weight,decay) in enumerate([(tone,1.,.038)]+extra):
        x+=weight*np.sin(2*np.pi*f*t+i*.68)*np.exp(-t/decay)
    for lo,hi,vol,decay in noise:
        m=filt(rng.normal(size=len(t)),lo,hi)
        x+=m*vol*np.exp(-t/decay)/np.std(m)
    x*=np.minimum(1,t/attack)*np.minimum(1,(extent-t)/.03)
    x=x/np.max(abs(x))*level*2.
    halo=np.pad(filt(x,156,1700),(371,0))[:len(x)]
    a=np.stack([x+halo*.081,x+np.roll(halo,129)*.11],1)
    sf.write(OUT/('echo_'+code+'.ogg'),a,SR,format='OGG',subtype='VORBIS')
build('short',272,[(828,.58,.039),(1784,.16,.028),(169,.75,.069)],[(138,1200,.23,.018)],.225,level=.26)
build('return',205,[(284,.41,.051),(126,.72,.043),(658,.23,.021)],[(100,490,.16,.027)],.28,.0029,.204)
build('wood',445,[(808,.32,.042),(179,.5,.073)],[(132,3010,.36,.026)],.28,.0011,.247)
build('breath',135,[(558,.19,.106)],[(1720,7183,.44,.191),(341,683,1.1,.165)],.62,.075,.125)
build('basin',1235,[(2754,.68,.19),(894,.54,.064),(3862,.11,.086)],[(375,1800,.12,.025)],.74,.002,.238)
build('felt',117,[(261,.49,.022)],[(157,740,.31,.066)],.334,.006,.140)
print('6 stereo contact sounds')
