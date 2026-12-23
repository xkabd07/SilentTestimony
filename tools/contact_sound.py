"""Wangjin chapter 01: material cues tied to contact, not a success melody.
Synthesis only, stereo 44.1 kHz. No outside recordings or speech signals.
"""
from mix import bus, place, grain, t, shot, OUT, sf, rms, SR, np
from small_sounds import touch, rustle
from personal_foley import bake

def store(key, a, target, max_peak=.32, room=.32):
    bake(key, a, target, max_peak, room)
    data, rate = sf.read(OUT / (key + '.ogg'))
    assert np.isfinite(data).all() and rate == SR
    edge = np.flatnonzero(np.max(np.abs(data), axis=1) > .003)
    assert len(edge) and edge[0] < SR * .066
    print(key, len(data), 'rms %.5f peak %.4f onset %.2fms' %
          (rms(data), np.max(np.abs(data)), 1000 * edge[0] / SR))

def render():
    # Spring tongue, felted runners and a short lower stop.
    a=bus(.81)
    touch(a,.0,-.13,318.,.21,.051)
    touch(a,.014,-.16,729.,.075,.027)
    rustle(a,.013,.416,.65,-.21,159,1254)
    for t0,f in [(.377,189),(.401,311),(.439,172)]:
        touch(a,t0,-.27,f,.33 if f==189 else .108,.073)
    store('drawer22',a,.027,.30)
    # The vapour cover traverses a fine, progressively closer wave profile.
    a=bus(.62)
    touch(a,0.,-.29,1185,.109,.045)
    rustle(a,.011,.235,.61,-.26,360,4160)
    for j in range(7):
        hit=.032+.211*(1.-(1.-j/7.)**1.19)
        touch(a,hit,-.23,697+16*j,.019+j*.002,.016)
    touch(a,.251,-.18,362,.24,.036)
    touch(a,.274,-.18,796,.073,.035)
    store('slide22',a,.022)
    # A polarising filter moves in three shallow detents with no power.
    a=bus(.56)
    rustle(a,0.,.258,.47,-.07,147,1450)
    for j in range(3):
        hit=[.009,.145,.226][j]
        touch(a,hit,-.17+.19*j,559+6*j,.099+.043*j,.025)
        touch(a,hit+.008,-.16+.18*j,297,.075,.049)
    store('iris22',a,.017)
    # The cradle moves the grazing reflector, never the shoe in custody.
    a=bus(.67)
    touch(a,.003,-.27,337,.08,.036)
    rustle(a,.01,.16,.32,-.23,407,1570)
    touch(a,.149,-.19,841,.18,.079)
    touch(a,.168,-.22,451,.061,.064)
    store('tilt22',a,.019)
    # Corners of a transparent slip slide out from under a paper spine.
    a=bus(.63)
    rustle(a,0.,.097,.61,.22,800,7200)
    rustle(a,.057,.32,.65,.14,358,3300)
    touch(a,.308,.14,333,.092,.053)
    touch(a,.317,.14,1691,.043,.022)
    store('slip22',a,.022)
    # Press the upper face of the photo holder. The little steel tongue
    # and the padded back make a very dissimilar pair of transients.
    a=bus(.61)
    touch(a,.0,.01,631,.229,.04)
    touch(a,.007,.0,1237,.068,.028)
    rustle(a,.002,.093,.38,.02,116,2857)
    touch(a,.075,-.03,252,.24,.055)
    touch(a,.088,.0,641,.061,.024)
    store('capture22',a,.022)
    # Bend in a new evidence sleeve, then the closure pressed home.
    a=bus(.71)
    for start,d,lo,hi,p in [(.0,.21,480,7642,.48),(.08,.26,165,4433,.66),(.21,.099,273,6523,.46)]:
        rustle(a,start,d,p,-.36,lo,hi)
    for j in range(5):
        touch(a,.292+.012*j,-.375+.035*j,348+32*j,.046,.023)
    touch(a,.36,-.26,767.,.147,.071)
    store('packet22',a,.021)
    # Stylus on a film, in two directions. A tapered tail prevents repeated
    # dabs from producing an unrealistically regular seam.
    for j in range(2):
        a=bus(.317)
        v=t(.173)
        stroke=grain(.173,390,5910,.128)
        amp=np.sin(v*np.pi/.173)**1.1*(.55+.37*np.sin((273-36*j)*v+.092*np.sin(281*v)))
        place(a,stroke*amp,.001,1.,.14-.18*j)
        touch(a,.002,.09,1396-28*j,.061,.031)
        store('chalk'+str(j)+'22',a,.013,.16,.16)
    # Approaching different partitions produces a local change of room tone.
    a=bus(.82)
    rustle(a,.002,.5,.92,.0,220,1930)
    rustle(a,.057,.52,.44,.21,632,2774)
    touch(a,.341,.19,311,.068,.038)
    store('curtain22',a,.017,.23)
    a=bus(1.04)
    rustle(a,.0,.6,.65,-.05,195,1365)
    rustle(a,.083,.66,.24,.22,1320,4721)
    place(a,shot(123.,.54,.081,.158),.002,.2,-.15)
    touch(a,.274,.19,271,.067,.064)
    store('coldair22',a,.018,.24,.62)
    a=bus(.82)
    rustle(a,.0,.41,.53,-.1,227,1967)
    for j in range(3):
        touch(a,.003+j*.013,-.18+.13*j,[643,1058,322][j],[.099,.05,.17][j],.112)
    store('brassarch22',a,.014,.21,.61)

if __name__=='__main__':
    render()
