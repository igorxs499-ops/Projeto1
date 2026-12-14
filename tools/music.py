"""Original procedural score and effects. No recorded samples."""
import numpy as np
from scipy.signal import butter,sosfilt
from pathlib import Path
import subprocess
r=np.random.default_rng(993)
rate=24000
dest=Path('assets/audio')
def t(n):return np.arange(round(n*rate))/rate
def noise(x,lo,hi):
    a=sosfilt(butter(3,[lo,hi],fs=rate,btype='band',output='sos'),r.normal(size=len(x)))
    return a/np.std(a)
def save(k,a,vol=.78):
    a=np.tanh(a/(np.max(abs(a))+.0001)*1.42)*vol
    subprocess.run(['ffmpeg','-nostdin','-loglevel','error','-y','-f','f32le','-ar',str(rate),'-ac','1','-i','pipe:','-c:a','libvorbis','-q:a','3',str(dest/(k+'.ogg'))],input=a.astype('<f4').tobytes(),check=True)
def note(x,f,mode):
    phase=2*np.pi*x*f+.13*np.sin(x*27)
    if mode==0:
        return np.sin(np.pi*x/(x[-1]+.0001))**1.4*sum(np.sin(phase*i+.005*phase*(i%2))/(i**1.52) for i in range(1,6))
    if mode==1:return (1-np.exp(-65*x))*np.exp(-x*1.45)*(np.sin(phase)+.3*np.sin(phase*2.01)+.18*np.sin(phase*4.07))
    return np.exp(-x*4.1)*(np.sin(phase+5*(1-np.exp(-x*41)))+.14*noise(x,120,780))
for zone,f in enumerate([73.42,65.41,82.41,55,87.31,61.74,77.78]):
    for boss in range(2 if zone<6 else 1):
        x=t(24);a=noise(x,48,315)*.035
        scale=[0,2,3,5,7,8,10,12,14,15]
        def add(start,dur,n,mode,amp):
            b=note(t(dur),f*2**(n/12),mode)*amp
            pos=(int(start*rate)+np.arange(len(b)))%len(x)
            a[pos]+=b
        for j in range(8):
            root=[0,0,8,5,0,3,-2,-5][(j+zone)%8]
            for shift in (0,7,12):add(j*3,5.96,root+shift,0,.32 if shift==0 else .13)
            add(j*3+.3,4.4,scale[(j*3+zone)%8]+19,0,.092)
            for k in range(4 if boss else 2):
                add(j*3+k*.75,3.4,scale[(j*2+k+zone*3)%10]+(12 if boss else 24),1,.14 if k else .28)
            if boss:
                for k in [0,.75,1.5,2.625]:add(j*3+k,1.25,-5,2,.77 if k==0 else .43)
        save(('duel' if boss else 'land')+str(zone),a)
x=t(4)
for name,l,h in [('rain',1200,8200),('wind',73,485),('pyre',140,1080)]:
    save(name,noise(x,l,h)*(.45+.15*np.sin(x*np.pi)+.22*np.cos(x*np.pi*1.5))+(r.normal(size=len(x))*(r.random(len(x))<.002) if name=='pyre' else 0),.46)
for k,l,h,s in [('step',55,1230,.26),('mud',44,460,.23),('snow',172,3112,.31),('steel',2221,6825,.68),('slash',610,2460,.35),('crash',73,1147,.51),('gate',61,545,1.8),('growl',63,254,1.27),('flask',600,1200,.52)]:
    x=t(s);env=np.sin(np.pi*x/s)**(.45 if k=='slash' else .25)*np.exp(-x/s*(.91 if k in ['slash','gate','growl'] else 5))
    a=noise(x,l,h)*env
    if k in ['steel','gate']:a+=env*(np.sin(x*8232)+np.sin(x*14375))
    if k=='growl':a+=np.sin(435*x+22*np.sin(13*x))*env
    save(k,a)
for i in range(10):
    x=t(1.55);f=225*2**(i/12)
    save('peal'+str(i),note(x,f,1)+.56*note(x,f*1.502,1)+.24*note(x,f*2.07,1))
