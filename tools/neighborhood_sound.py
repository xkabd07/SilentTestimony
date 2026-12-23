"""Local Foley synthesized from interleaved damped contact tones and noise.
No speech or external recordings. Keep headroom for dialogue."""
from port_sound import touch, rustle, emit, bus, sf, OUT, SR, np, rms
def render():
    sounds={}
    a=sounds["feestring"]=bus(.81)
    for k in range(7):
        touch(a,.012+k*.025,-.28+k*.03,264+29*k,.066,.029)
    rustle(a,.026,.334,.54,-.21,306,4882)
    rustle(a,.163,.439,.22,-.18,593,1921)
    a=sounds["feeclip"]=bus(.72)
    for k in range(6): touch(a,.01+k*.014,k*.08-.3,536+k*31,.113,.025)
    touch(a,.113,.08,1285,.078,.104)
    touch(a,.128,.16,303,.251,.073)
    a=sounds["feeprint"]=bus(1.16)
    for k in range(24):
        x=k/24
        touch(a,.021+.55*x,.12,156+(x*1.5-x*x)*275,.089,.043)
    rustle(a,.01,.72,.42,.1,350,4132)
    touch(a,.623,.02,227,.255,.086)
    a=sounds["leafup"]=bus(.74)
    for k in range(9):
        touch(a,.014+.153*(k/9)**1.5,-.17+k*.03,485+k*38,.081,.038)
    rustle(a,.002,.28,.6,.12,634,7421)
    rustle(a,.083,.32,.27,-.19,214,1680)
    a=sounds["rainwipe"]=bus(1.29)
    for k in range(3): rustle(a,.048+k*.134,.47,.38,-.45+k*.22,165,869+k*776)
    for k in range(5): touch(a,.17+.154*k,-.22+np.sin(6*k)*.25,951+k*278,.041,.072)
    a=sounds["mealclick"]=bus(.59)
    touch(a,.011,-.16,963,.15,.061)
    touch(a,.039,.12,1271,.11,.083)
    touch(a,.096,.0,426,.35,.117)
    a=sounds["mealrise"]=bus(1.32)
    touch(a,.02,-.23,547,.17,.147)
    touch(a,.047,.26,1610,.096,.214)
    rustle(a,.069,.77,.35,.05,717,3853)
    touch(a,.491,-.06,971,.18,.156)
    touch(a,.513,-.14,483,.16,.139)
    a=sounds["placard"]=bus(.961)
    for i in range(3):
        touch(a,.009+.052*i,.28,687-i*49,.1,.053)
    rustle(a,.089,.252,.21,.19,184,1554)
    touch(a,.305,.27,362,.26,.156)
    for tag,a in sounds.items():
        emit(tag,a,.023 if tag=="rainwipe" else .029,.35)
        value,fs=sf.read(OUT/(tag+'.ogg'))
        assert fs==SR and value.ndim==2 and value.shape[1]==2 and np.isfinite(value).all()
        assert .004<rms(value) and np.max(np.abs(value))<.81
        print(tag,value.shape,fs,'peak',round(np.max(np.abs(value)),3))
if __name__=='__main__':render()
