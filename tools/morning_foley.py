"""In-scene fingerprints, cloth and condensation. All signals synthesised here."""
from contact_sound import np, touch, rustle, store, bus, t, place, grain
def render():
    for key,hz,tail,pan,lo,hi in (
        ('fin22',793.,.051,-.18,300,2480),
        ('cap22',1262.,.093,.12,185,3320),
        ('sill22',279.,.037,.005,109,5442),
        ('cloth22',151.,.029,-.12,142,1851),
    ):
        a=bus(.51)
        touch(a,.003,pan,hz,.044 if key=='cloth22' else .16,tail)
        touch(a,.009,pan,hz*.52,.12,tail*.77)
        rustle(a,.0,.172,.43,pan,lo,hi)
        store(key,a,.0145,.22,.22)
    a=bus(.65)
    rustle(a,.0,.385,.83,-.025,233,3149)
    v=t(.39)
    # Finger skidding across the pane. Vary pressure, not musical pitch.
    r=(.12+.071*np.sin(68*v+.34))*np.sin(np.pi*v/.39)**1.6
    phase=(719*v+15*np.sin(v*8.1)+.6*np.sin(v*73.82))*2*np.pi
    place(a,r*(.88*np.sin(phase)+.28*np.sin(2.16*phase)),.008,.25,.14)
    place(a,grain(.39,489,5860)*r,.002,.42,-.08)
    touch(a,.0,-.09,369.,.044,.053)
    store('mist22',a,.019,.25,.2)
    a=bus(.62)
    rustle(a,.0,.17,.47,-.39,315,3370)
    for u,f,vol in ((.0,482.,.149),(.011,819.,.073),(.039,389.,.089),(.053,1403.,.037)):
        touch(a,u,-.26,f,vol,.04)
    store('louver22',a,.021,.254,.34)

if __name__=='__main__':render()
