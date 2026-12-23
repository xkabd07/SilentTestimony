"""The borrowed binder in the archive. Original synthetic foley, no samples."""
from contact_sound import bus, rustle, touch, store

def render():
    # Left pad has one heavy landing, the unseated side rattles twice.
    for key, x, loose in [('courtsteady22',-.31,0),('courtskip22',.25,1)]:
        a=bus(.79)
        rustle(a,.009,.13,.45,x,255,1710)
        touch(a,.013,x,327.,.134,.037)
        touch(a,.071,x,212.,.29,.087)
        for n in range(1+2*loose):
            t=.079+.092*(n**.78)
            touch(a,t,x,1126.-142.*n,.091/(n+1),.071)
            touch(a,t+.006,x,507.,.113/(1.+n),.039)
        store(key,a,.024,.282,.21)
    # A pair of discs settles into two opposing slots.
    a=bus(.61)
    rustle(a,0.,.135,.51,.18,512,4122)
    for n in range(2):
        touch(a,.083+n*.063,.14-n*.2,1393.-n*278.,.134,.051)
        touch(a,.089+n*.063,.14-n*.2,451.+n*95.,.173,.067)
    store('courtpair22',a,.024,.265,.16)
    a=bus(.86)
    touch(a,.011,.11,194.,.45,.094)
    touch(a,.026,.08,397.,.19,.056)
    for n in range(5):
        t=.081+n*.046
        rustle(a,t,.051,.26,.13-.045*n,224,1491+260*n)
        touch(a,t,.13-.045*n,517.+38.*n,.113,.023)
    touch(a,.319,-.11,271.,.205,.061)
    store('courtcone22',a,.03,.316,.174)
    a=bus(.86)
    rustle(a,.008,.37,.56,.21,275,2198)
    rustle(a,.107,.423,.65,-.13,1214,5874)
    touch(a,.026,.35,560.,.073,.021)
    touch(a,.428,-.22,361.,.116,.034)
    store('courtread22',a,.021,.256,.21)
if __name__=='__main__':render()
