"""Tactile cues for white enamel, cloth, beech and phosphor-bronze.
All oscillators and filtered excitation are generated offline, no samples.
The impact begins within one 60 Hz frame of the scheduled contact.
"""
from small_sounds import touch, rustle
from mix import *

def bake(name,x,target=.032,peak=.37,room=.44):
    export(name,space(x,room,.089),False,target,peak)
    y,rate=sf.read(OUT/(name+'.ogg'))
    assert rate==SR and y.shape==x.shape and np.max(np.abs(y))<.72
    assert .004<rms(y)<.071
def key(which):
    pale=which=='ivorychime'
    pitch,side=(1543.,-.37) if pale else (1146.,.34)
    a=bus(1.23)
    # The rigid eye makes the first ringing contact. The suspended
    # ceramic then glances off the base, followed by a softer rebound.
    for at,strength in [(0,.31),(.071,.14),(.151,.056)]:
        touch(a,at,side,pitch,strength,.194)
        touch(a,at+.003,side,pitch*.664,strength*.48,.134)
    wood=248 if pale else 182
    touch(a,.018,side,wood,.25,.093)
    rustle(a,.003,.102,.26,side,430,5220)
    for ratio,s in [(1,.093),(2.061,.062),(4.71,.045)]:
        place(a,shot(pitch*ratio,.95,.001,.214/np.sqrt(ratio)),.004,s,side)
    bake(which,a,.033,.39)
def render():
    for k in ('ivorychime','indigochime'):key(k)
    a=bus(.63)
    touch(a,.001,-.28,256.,.21,.063)
    rustle(a,.0,.159,.82,-.18,82,1396)
    touch(a,.03,-.17,884.,.12,.046)
    touch(a,.041,-.29,368.,.172,.041)
    bake('feltbed',a,.036,.39)
    a=bus(.92)
    for pan_at,when,f in [(-.33,.002,1408),(.18,.039,1211)]:
        touch(a,when,pan_at,f,.18,.117)
        touch(a,when+.071,pan_at,482,.093,.051)
    # Brief string at rest after the return spring has taken up slack.
    for ratio,s in [(1,.091),(2.023,.044),(3.082,.053),(6.39,.02)]:
        v=t(.76)
        y=np.sin(TAU*ratio*(602*v+.94*np.exp(-45*v)))*np.exp(-v*5.93*ratio)
        place(a,y*env(.76,.003,.162),.05,s,.0)
    bake('reedlock',a)
    a=bus(.71)
    for at,f in [(.0,415.),(.038,656.)]:
        touch(a,at,.27,f,.16,.083)
        touch(a,at+.003,.27,1157,.071,.058)
    rustle(a,.0,.195,.3,.26,320,3627)
    bake('studpair',a)
    a=bus(.53)
    rustle(a,.0,.174,.56,-.23,466,4676)
    for at,f in [(0.,689.),(.035,293.),(.087,921.)]:
        touch(a,at,-.22,f,.17,.04)
    bake('keyroll',a,.028)
    a=bus(.48)
    rustle(a,.0,.1,.36,.33,142,2408)
    touch(a,.0,.2,184.,.22,.035)
    touch(a,.013,.2,731.,.13,.021)
    bake('woodshoe',a,.027,.32)
if __name__=='__main__':render()
