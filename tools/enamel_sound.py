"""Ceramic snap-on, grazing the outer glass, and release of the rubbing."""
from contact_sound import bus, touch, rustle, store

def make():
    a=bus(.48)
    rustle(a,.001,.096,.19,-.07,680,3151)
    touch(a,.004,.36,768.,.086,.036)
    touch(a,.039,.23,531.,.16,.056)
    touch(a,.042,.23,1416.,.084,.024)
    store('opticseat22',a,.019,.21,.18)
    a=bus(.213)
    rustle(a,.001,.138,.28,.1,845,3150)
    touch(a,.005,.15,1261.,.027,.025)
    touch(a,.022,.14,2834.,.018,.016)
    store('opticgrain22',a,.010,.16,.12)
    a=bus(.61)
    rustle(a,.002,.248,.47,-.34,320,5600)
    touch(a,.02,.2,796.,.086,.032)
    touch(a,.092,-.37,912.,.121,.024)
    touch(a,.173,-.42,416.,.174,.055)
    touch(a,.176,-.48,1065.,.036,.042)
    store('opticsnap22',a,.023,.23,.2)

if __name__=='__main__':make()
