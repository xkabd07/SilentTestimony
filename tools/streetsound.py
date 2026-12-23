"""Object-specific micro-sounds for the promenade. Procedural instrument models."""
from mix import *
from foley import hit
def rustle(name,d,low,high,freq,slow,times,wet=.10):
    a=bus(d);u=t(d)
    lowpart=grain(d,low,high,.19)
    highpart=grain(d,high+60,high+3510,.052)
    run=.42+.28*np.sin(TAU*freq*u)+.19*np.cos(TAU*2.23*freq*u)+.17*np.sin(TAU*4.5*freq*u)
    p=lowpart*run+highpart*(run**2)
    for at,vol,side in times:
        r=.65+.35*np.sin(118.*u+.1*at)
        place(a,p*env(d,.014,.041)*np.exp(-slow*u)*r,at,vol,side)
    export(name,space(a,.55,wet),False,.077,.51)
def reed():
    d=1.02;u=t(d);a=bus(d)
    for n in [0,1]:
        center=261.625*(1.+(n-.5)*.006)
        phase=TAU*(center*u-.011*np.exp(-36*u)+.043*np.cos(27.*u))
        wave=sum(np.sin((i+1)*phase+.3*i)*amp for i,amp in enumerate([.65,.44,.26,.19,.132,.086,.04,.025]))
        env1=env(d,.027,.21)*np.exp(-u*3.8)*(.93+.07*np.sin(u*TAU*6.6))
        place(a,(wave+grain(d,4010,7811,.04))*env1,n*.004,.33,(n-.5)*.64)
    place(a,grain(.13,600,2600,.13)*env(.13,.002,.10),.003,.44)
    export('reed',space(a,.79,.16),False,.092,.60)
if __name__=='__main__':
    reed()
    hit('foil',[(482,.081,.75),(1206,.095,.72),(3671,.064,.48),(6011,.026,.21)],(1897,7377),.39,1)
    hit('slat',[(223,.057,.91),(598,.076,.82),(919,.091,.59),(2110,.021,.28)],(520,4522),.49,2)
    hit('bead',[(742,.059,.88),(1057,.083,.59),(1382,.072,.55),(2113,.041,.48)],(837,4922),.39,2)
    hit('shoe',[(105,.049,.93),(215,.052,.82),(325,.055,.66),(1153,.026,.23)],(337,2153),.30,1)
    rustle('canopy',.49,440,3940,27.,13.,[(0.,.64,-.3),(.062,.82,.12),(.13,.52,.32)])
    rustle('powder',.38,125,1810,112.,20.,[(0.,.79,.4),(.038,.87,.06),(.104,.71,-.13),(.155,.57,-.38)])

