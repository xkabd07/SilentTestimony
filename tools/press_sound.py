"""P-7 transfer films. All transients and tails synthesised, no samples."""
from contact_sound import bus, touch, rustle, store

def render():
    for name,i in (('wetstamp22',0),('reedlock22',1)):
        a=bus(.577)
        touch(a,0.,.26,324.+i*127.,.21,.038)
        rustle(a,.009,.097,.84,.183,210,3578-i*274)
        touch(a,.049,.213,571.+273*i,.107,.04)
        if i:
            touch(a,.099,.24,1506.,.072,.018)
            touch(a,.112,.24,311.,.191,.033)
            touch(a,.138,.08,669.,.063,.037)
        store(name,a,.023,.258,.18)
    a=bus(.88)
    for j in range(3):
        touch(a,.002+.092*j,.21-.063*j,611.+132*j,.114,.043)
        rustle(a,.013+.089*j,.19,.378,.187-.126*j,414+j*143,7115-621*j)
    touch(a,.32,-.07,259.,.118,.061)
    store('unspool22',a,.026,.276,.22)
    a=bus(.69)
    touch(a,.0,.29,197.,.34,.064)
    touch(a,.019,.27,447.,.14,.034)
    rustle(a,.024,.264,.53,.2,175,3739)
    for j in range(3):
        touch(a,.147+.025*j,.136-j*.025,1164.-j*103,.09,.044)
    touch(a,.271,.136,406.,.245,.062)
    store('pressheel22',a,.029,.314,.21)
if __name__=='__main__':render()
