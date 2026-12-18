"""Síntese mono original, sem amostras externas. Requer numpy e scipy."""
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
from scipy.io.wavfile import write
ROOT=Path(__file__).resolve().parents[1]/'assets'/'audio'
sr=24000
rng=np.random.default_rng(25)
for name,duration in [('eco',2.2),('impacto',.49),('vento',12),('passo',.34),('corte',.38)]:
 t=np.arange(0,duration,1/sr)
 def metal(f,d):
  return np.sin(t*f*6.2831853)*np.exp(-t*d)
 def hiss(a,b):
  return sosfilt(butter(3,[a,b],btype='bandpass',fs=sr,output='sos'),rng.normal(size=t.size))
 if name=='eco':sig=metal(292,2)+metal(439,2.3)*.56+metal(872,3.1)*.24+metal(1169,4)*.25
 if name=='impacto':sig=metal(94,19)+metal(801,14)*.64+metal(1640,9)*.31+hiss(100,4200)*np.exp(-26*t)*3
 if name=='vento':sig=hiss(48,290)*.78+hiss(480,800)*(.08+.05*np.cos(1.7*t))+hiss(700,3500)*.014
 if name=='passo':sig=(hiss(150,550)+.25*hiss(2800,5300))*np.exp(-13*t)
 if name=='corte':sig=hiss(170,1450)*np.sin(np.pi*t/duration)**4
 sig*=np.minimum(1,t*235)*np.minimum(1,(duration-t)*50)
 write(ROOT/(name+'.wav'),sr,(sig*25000/np.max(abs(sig))).astype(np.int16))
