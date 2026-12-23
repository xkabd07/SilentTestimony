"""The four pulses of the apartment chime are scheduled by threshold_home.gd.
Rests belong to the scene, not to samples, so the next ring cannot follow
the player into the next room. Include the pressure pad and drawer noises.
"""
from contact_sound import touch, rustle, store, bus, place, grain, t, np
from mix import shot, osc, env

def render():
    for k,d in (("toll22",.161),("longtoll22",.577)):
        a=bus(d+.234)
        tone=osc(589,d)+osc(881.6,d,.32)+osc(1178,d,.174)+osc(1493,d,.077)
        place(a,tone*env(d,.008,.041 if d<.2 else .119),.0,.39,.13)
        place(a,shot(196,.29,.001,.024),.006,.23,.14)
        place(a,grain(.063,1567,4781)*env(.063,.004,.051),0.,.27,.129)
        store(k,a,.061 if d>.3 else .05,.357,.25)
    a=bus(1.14)
    touch(a,0.,.21,209.,.22,.047)
    touch(a,.019,.19,593.,.157,.058)
    rustle(a,.018,.325,.4,.17,351,1957)
    for j in range(5):
        rustle(a,.116+.077*j,.254,.41,.25-.119*j,94,1876-j*185)
    touch(a,.635,-.35,113.,.31,.07)
    place(a,shot(91.,.293,.007,.092),.631,.22,-.34)
    store('leafseat22',a,.032,.35,.31)
    a=bus(1.361)
    touch(a,.0,-.08,271.,.197,.045)
    rustle(a,.017,.308,.77,-.24,153,2483)
    for i in range(8):
        rustle(a,.16+.063*i,.25,.48,-.29+.063*i,79,621+i*98)
    touch(a,.799,.09,378.,.241,.08)
    touch(a,.811,.11,786.,.18,.044)
    touch(a,.846,.11,175.,.126,.074)
    store('boottray22',a,.027,.264,.24)
if __name__=='__main__':render()
