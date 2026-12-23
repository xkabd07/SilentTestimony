"""Five close sounds for the evening insert, and the exterior cut.
Procedural source only. Render into the active Godot audio tree.
"""
from contact_sound import np, touch, rustle, store, bus, t, place, grain
from mix import shot, env

def liquid(a, start, pan, f, gain):
    # Short water resonances rising in pitch, with no glassy notification tone.
    for j, ratio in enumerate((.69,1.03,.87,1.81,1.33,1.09,1.86)):
        d=.062+.011*(j%4)
        v=t(d)
        phase=(v+v*v*(1.9+j*.083))*np.pi*2*f*ratio
        y=np.sin(phase)*np.exp(-v*66)*env(d,.003,.008)
        place(a,y,start+.011*j+.0023*j*j,gain*(1.-.097*j),pan+.038*j)
    rustle(a,start,.267,gain*1.86,pan,365,4120)

def render():
    a=bus(.9)
    touch(a,.0,-.29,872.,.087,.064)
    rustle(a,.003,.354,.54,-.25,118,2115)
    liquid(a,.07,-.34,395.,.208)
    liquid(a,.276,-.18,359.,.086)
    store('sway22',a,.020,.255,.23)
    a=bus(.76)
    touch(a,.001,.19,1271.,.084,.044)
    rustle(a,.003,.21,.54,.21,136,1996)
    rustle(a,.102,.311,.25,-.21,108,1495)
    liquid(a,.067,.055,475.,.086)
    store('catch22',a,.018,.212,.25)
    a=bus(.81)
    for hz,k,d in ((147.,.31,.051),(545.,.146,.061),(1128.,.159,.073),(2149.,.062,.104)):
        place(a,shot(hz,.7,.0016,d),.004,k,-.026)
    touch(a,0.,.001,232.,.224,.044)
    touch(a,.027,-.016,731.,.073,.059)
    rustle(a,0.,.137,.41,.02,86,1616)
    liquid(a,.049,-.145,367.,.083)
    store('linen22',a,.024,.283,.34)
    a=bus(.86)
    # A thin return leaf, followed by the much heavier flush stop.
    touch(a,.002,-.4,394.,.13,.046)
    rustle(a,.004,.281,.62,-.4,78,1400)
    for sec,hz,gain in ((.177,184.,.32),(.18,438.,.18),(.224,911.,.077)):
        touch(a,sec,-.37,hz,gain,.061)
    store('fanhome22',a,.026,.30,.24)
    a=bus(.87)
    touch(a,.0,.24,196.,.36,.069)
    rustle(a,.0,.263,.29,.29,124,1867)
    touch(a,.192,.27,351.,.21,.057)
    touch(a,.219,.27,118.,.36,.115)
    rustle(a,.24,.183,.23,.25,57,1130)
    store('close22',a,.031,.32,.4)
    a=bus(.77)
    # Later steps are more distant. Playback also drops gain at each contact.
    touch(a,.003,.07,101.,.37,.064)
    touch(a,.076,.046,246.,.24,.042)
    rustle(a,.0,.193,.36,.09,80,1327)
    rustle(a,.04,.224,.35,-.024,558,6422)
    liquid(a,.017,-.073,576.,.046)
    store('wetsole22',a,.027,.329,.59)
    a=bus(.79)
    touch(a,.0,.46,989.,.079,.054)
    touch(a,.018,.43,248.,.167,.046)
    rustle(a,.0,.125,.35,.48,370,2960)
    store('falloff22',a,.019,.198,.41)

if __name__=='__main__':render()
