"""Foley built from short impulses and coloured noise. Never samples the voice bus."""
from mix import *

def touch(track, start, pan_at, f, volume=.42, tail=.11):
    for partial,mul,length in [(1,.8,1.),(2.304,.31,.57),(3.69,.27,.79),(6.17,.12,.27)]:
        if partial*f>15100:continue
        place(track,shot(f*partial,1.,.00064,tail*length),start,volume*mul,pan_at)
    place(track,grain(.073,208,4600,.37)*env(.073,.0017,.009)*np.exp(-t(.073)*82.),start,.73*volume,pan_at)

def rustle(a,at,d,vol,pan_at,lo=90,hi=3800):
    v=t(d)
    wind=np.sin(v*np.pi/d)**1.5
    cast=.48+.34*np.abs(np.sin(v*28.+.6*np.sin(v*72)))+.093*np.sin(v*79.)
    place(a,grain(d,lo,hi)*cast*wind,at,vol,pan_at)
def render():
    a=bus(1.51)
    rustle(a,.0,.68,1.,-.32,265,6310)
    rustle(a,.28,.6,.41,.034)
    touch(a,.347,.11,962,.124,.078)
    touch(a,.372,.11,541,.068,.063)
    export('pocketseam',space(a,.46,.077),False,.021,.25)
    a=bus(2.06)
    rustle(a,.052,.41,.85,-.29,110,3900)
    rustle(a,.41,.36,.79,.06,190,6890)
    rustle(a,.77,.59,.67,.47,120,5680)
    touch(a,.76,.122,1420,.108,.04)
    touch(a,1.197,.39,866,.22,.154)
    touch(a,1.23,.39,545,.08,.064)
    export('enamelturn',space(a,.46,.088),False,.029,.36)
    a=bus(2.4)
    for at,pan_at in [(.03,-.51),(.5,-.18),(.555,.12),(.635,.35),(.8,.41)]:
        rustle(a,at,.11,.57,pan_at,240,7800)
        touch(a,at+.06,pan_at,535+47*pan_at,.13,.036)
        touch(a,at+.065,pan_at,1459+62*pan_at,.046,.057)
    export('spokes',space(a,.56,.095),False,.022,.33)
    a=bus(2.34)
    rustle(a,.015,.414,.37,.11)
    rustle(a,.55,.37,.23,.17,120,1360)
    rustle(a,1.36,.42,.31,.25,157,3280)
    for at in [1.598,1.63,1.677]:
        touch(a,at,.33,128,.083,.04)
        rustle(a,at-.012,.051,.23,.3,160,1470)
    export('sleevefall',space(a,1.19,.302),False,.013,.212)
    a=bus(1.67)
    rustle(a,.02,.39,.41,.08,136,1610)
    touch(a,.331,.02,1279,.108,.082)
    touch(a,.425,.14,1087,.051,.063)
    rustle(a,.59,.36,.31,.21,210,2660)
    export('joinhands',space(a,.37,.088),False,.017,.23)
    a=bus(1.32)
    rustle(a,.01,.6,.68,-.09)
    touch(a,.309,-.1,274,.14,.043)
    touch(a,.341,-.09,737,.062,.032)
    rustle(a,.39,.34,.47,.03,160,5200)
    export('paperweight',space(a,.4,.084),False,.029,.34)
    a=bus(2.9)
    rustle(a,.526,1.4,.63,-.13,123,833)
    for j in range(5):
        delay=1.018+j*.018
        for f,l in [(121,.31),(248,.21),(91,.53),(982,.074)]:
            place(a,shot(f*(.948+j*.016),.87,.0008,.134),delay,l,-.57+.29*j)
        rustle(a,delay-.017,.11,1.35,-.57+.29*j,90,4630)
    export('quaydrop',space(a,1.66,.26),False,.049,.61)

if __name__=='__main__':render()
