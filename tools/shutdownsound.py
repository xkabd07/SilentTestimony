"""A diegetic decelerating rotor, contact relay and the quiet floor after it stops."""
from mix import *
def decay():
    d=4.42
    a=bus(d)
    u=t(d)
    v=np.clip((u-.25)/2.82,0.,1.)
    angle=np.cumsum((182.*(1.-v)**1.56+38.)/SR)*TAU
    fan=(np.sin(angle)*.32+np.sin(angle*2-.5)*.21+np.sin(angle*5)*.056+grain(d,84,2310,.22)*(1.+.12*np.sin(.21*angle)))
    fan*=env(d,.07,.7)*(1.-v)**1.43
    place(a,fan,0,.6,-.04)
    for k in range(4):
        p=grain(.1,1284,5530,.33)*env(.1,.0008,.04)*np.exp(-t(.1)*66.)
        q=.37+k*.33
        place(a,p,q,.31,-.64+k*.43)
        place(a,shot(690-27*k,.15,.0008,.045),q,.061,.33)
    export('spindown',space(a,1.13,.21),False,.045,.43)
    a=bus(1.94)
    for q,sc in [(.875,1.),(.967,.46)]:
        p=(grain(.16,530,5490,.42)+osc(205.+108*sc,.16)*.39)*env(.16,.0009,.044)*np.exp(-t(.16)*44.)
        place(a,p,q,sc,.08)
    export('isolator',space(a,.9,.225),False,.026,.46)
if __name__=='__main__': decay()

