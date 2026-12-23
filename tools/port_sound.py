"""Procedural handling sounds for the orbital receiving bay, 44.1 kHz stereo."""
from small_sounds import touch, rustle
from mix import *

def emit(k, a, target=.034, peak=.41):
    export(k, space(a,.57,.099),False,target,peak)

def render():
    a=bus(.78)
    rustle(a,.011,.236,.36,-.09,160,4600)
    for start,f,p in [(.113,721,-.3),(.143,536,.27),(.229,142,.03)]:
        touch(a,start,p,f,.23,.075 if f>300 else .097)
    emit('rackfit',a)
    a=bus(.63)
    for n in range(4):
        touch(a,.003+.016*n,-.11+.05*n,162+n*19,.19,.032)
    rustle(a,.025,.181,.37,.02,870,6120)
    touch(a,.102,.1,905,.065,.083)
    emit('crimp',a,.029,.36)
    for i,period in enumerate([.8,1.2]):
        d=2.84;a=bus(d); u=t(d)
        phi=TAU*u/period
        damp=np.exp(-.053*phi)
        x=np.clip(damp*(np.cos(phi)+.053*np.sin(phi)),-1,1)
        v=damp*np.abs(np.sin(phi))
        friction=grain(d,113,1305,.139)+grain(d,1700,3750,.022)
        soft=friction*v
        soft+=np.sin(TAU*np.cumsum((104-i*13)+24*v)/SR)*.051*v
        soft*=np.clip((2.5-u)/.19,0,1)*env(d,.021,.13)
        a[:,0]=soft*np.sqrt(1-.58*x)
        a[:,1]=soft*np.sqrt(1+.58*x)
        touch(a,.005,.43,372-i*69,.31,.043)
        for peak in np.arange(period*.5,2.411,period*.5):
            touch(a,peak,.37*(-1)**round(peak*2/period),786-119*i,.08*np.exp(-peak*.51),.075)
        touch(a,2.52,0,240,.27,.083)
        emit('railfull' if i else 'railfree',a,.039,.35)
    a=bus(.91)
    rustle(a,.01,.38,.22,.19,145,3800)
    touch(a,.16,.19,1317,.11,.04)
    touch(a,.19,.1,732,.12,.15)
    rustle(a,.24,.131,.2,-.15,115,2600)
    emit('sightplate',a,.026,.34)
    a=bus(2.76)
    for j in range(14):
        p=.4+1.68*(j/14)**1.16
        touch(a,p,.18-.053*j,187+12*math.sin(j*3),.067,.041)
    rustle(a,.26,1.49,.46,-.03,87,1585)
    rustle(a,1.16,1.04,.32,-.39,103,987)
    touch(a,2.18,-.55,269,.14,.063)
    touch(a,2.23,-.57,128,.17,.107)
    emit('wheelhome',a,.032,.38)
    a=bus(1.42)
    touch(a,.021,.18,287,.27,.079)
    touch(a,.132,.18,1164,.075,.19)
    rustle(a,.301,.76,.49,.1,208,5323)
    touch(a,.923,.16,566,.071,.08)
    emit('dockreturn',a,.034,.41)
    # Decode every asset and check sample rate, duration, finite stereo data.
    for k in 'dockreturn wheelhome sightplate railfree railfull rackfit crimp'.split():
        samples,fs=sf.read(OUT/(k+'.ogg'))
        assert fs==SR and samples.ndim==2 and np.isfinite(samples).all() and samples.shape[1]==2
        assert .001<rms(samples) and np.max(np.abs(samples))<.85
if __name__=='__main__': render()

