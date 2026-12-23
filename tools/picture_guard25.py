"""Measure empty frames in the playing area separately from valid file/container checks."""
import subprocess as sp,re,sys
from pathlib import Path
from footage import FF
def inspect(f):
    result=sp.run([str(FF),'-nostdin','-hide_banner','-nostats','-filter_threads','2','-threads','3','-i',str(f),'-vf','scale=192:108,crop=164:60:14:15,blackdetect=d=0.13:pix_th=0.125:pic_th=0.98','-an','-f','null','-'],stdout=sp.PIPE,stderr=sp.STDOUT,creationflags=sp.CREATE_NO_WINDOW,check=True)
    text=result.stdout.decode("utf8","replace")
    runs=[tuple(map(float,row)) for row in re.findall(r"black_start:([0-9.]+) black_end:([0-9.]+) black_duration:([0-9.]+)",text)]
    print("Interior only, excluding HUD and text:",Path(f).name,"dark intervals",runs[:20],flush=True)
    if any(seconds>.55 for a,b,seconds in runs):raise ValueError("Review dark interval longer than a normal transition")
    print("SCENE LIGHT OK",flush=True)
if __name__=="__main__":
    for file in sys.argv[1:]:inspect(file)
