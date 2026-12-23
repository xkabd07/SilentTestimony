"""Two surfaces stop at one angle. All sounds synthesized locally.
They are non-diegetic focus cues, not a powered buzzer inside the tool.
"""
from contact_sound import bus, touch, rustle, store
def render():
    a=bus(.32)
    rustle(a,.002,.089,.18,-.12,1211,5420)
    touch(a,.005,-.09,774.,.087,.041)
    touch(a,.010,-.07,2067.,.022,.062)
    store("glassmark22",a,.013,.197,.17)
    a=bus(.72)
    for p,r,dt in [(-.46,882.,.005),(.37,900.,.019),(0,891.,.075)]:
        touch(a,dt,p,r,.072,.126)
        touch(a,dt+.003,p,r*2.88,.028,.042)
    rustle(a,.002,.136,.41,.11,340,2650)
    touch(a,.087,.0,308.,.09,.06)
    store("glintset22",a,.021,.24,.24)
    a=bus(.54)
    for side,t,k in [(-.12,.0,0),(.21,.089,1)]:
        rustle(a,t,.148,.38,side,332,2295)
        touch(a,t+.055,side,481.-k*38.,.161,.055)
        touch(a,t+.061,side,1340.+k*93.,.058,.075)
    store("finhinge22",a,.021,.24,.21)
    a=bus(.47)
    rustle(a,.009,.11,.35,-.12,170,2694)
    touch(a,.0,-.12,217.,.185,.057)
    touch(a,.063,.08,575.,.105,.092)
    touch(a,.073,.1,1217.,.063,.043)
    store("finsafe22",a,.024,.26,.22)
if __name__=='__main__':render()
