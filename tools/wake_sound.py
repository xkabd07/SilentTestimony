"""Original stereo foley. Two different carriers and the dual detent."""
from contact_sound import bus, rustle, touch, store
def render():
    a=bus(.64)
    for x,t in [(-.34,0.),(.36,.106)]:
        rustle(a,t,.116,.34,x,143,3071)
        touch(a,t+.012,x,368.,.28,.067)
        touch(a,t+.043,x,183.,.26,.142)
        touch(a,t+.051,x,1172.,.084,.06)
    store('wakehook22',a,.024,.273,.23)
    for j in range(2):
        a=bus(.51)
        x=(-.12,.14)[j]
        rustle(a,.005,.234,.61,x,284+141*j,4900-j*2482)
        for i in range(5):
            t=.003+i*.024+i*i*.0057
            touch(a,t,x,(992.,583.)[j]-i*19.,.064,.026)
        touch(a,.215,x,382.-97*j,.148,.059)
        store(['waketop22','wakebase22'][j],a,.017,.21,.14)
    a=bus(.58)
    rustle(a,.0,.105,.58,.31,291,3126)
    for i,t in enumerate([.023,.099,.125]):
        touch(a,t,.37,217.+396.*i,.24-.058*i,.08)
        touch(a,t+.01,.37,414.+813.*i,.088-.021*i,.051)
    store('wakepin22',a,.026,.276,.15)
    a=bus(.72)
    rustle(a,.0,.273,.71,-.3,728,5227)
    touch(a,.019,-.31,718.,.134,.061)
    touch(a,.189,-.31,435.,.155,.065)
    touch(a,.207,-.31,1093.,.079,.072)
    store('wakelens22',a,.021,.248,.182)
    a=bus(.7)
    rustle(a,.0,.323,.77,.001,218,1971)
    for i,t in enumerate([.011,.042,.086,.176,.21]):
        touch(a,t,-.11+.08*i,414.-i*14.,.069+.009*i,.043)
    touch(a,.249,.1,244.,.199,.055)
    store('wakeleaf22',a,.021,.25,.17)
if __name__=='__main__':render()
