"""Seamless, original PBR surfaces. Value noise and beveled coursed masonry."""
import numpy as np
from scipy.ndimage import gaussian_filter
from PIL import Image
from pathlib import Path
rng=np.random.default_rng(905)
d=Path('assets/textures')
n=512
y,x=np.indices((n,n))/n
def noise(s):
    a=gaussian_filter(rng.standard_normal(x.shape),s,mode="wrap")
    return a/a.std()
def save(name,a):
    Image.fromarray(np.clip(a*255,0,255).astype('uint8')).save(d/(name+'.png'))
def mat(name,v,h,r,patina=0):
    col=np.stack([v+patina*.5,v+patina,v+patina*.78],2)
    gy,gx=[(np.roll(h,1,k)-np.roll(h,-1,k))*.5 for k in (0,1)]
    norm=np.stack([gx,gy,np.ones(x.shape)],2)
    norm=norm/np.linalg.norm(norm,axis=2)[:,:,None]
    save(name,col)
    save(name+'_n',norm*.5+.5)
    save(name+'_r',np.clip(r+.18*(.7-v),.2,1))
f=noise(.4)
b=noise(3)
c=noise(18)
z=noise(43)
for key,rows in [('paving',9),('wall',11)]:
    xx=x*6+.016*b+.04*c
    yy=y*rows+.023*b+.01*f+.045*z
    xx+=np.floor(yy)%2*.5
    dist=np.minimum(np.abs(xx-np.round(xx)),np.abs(yy-np.round(yy)))
    bevel=np.clip((dist-.015+.012*f)/.085,0,1)**.42
    stone=rng.uniform(.62,.9,(rows,6))[np.floor(yy).astype(int)%rows,np.floor(xx).astype(int)%6]
    mat(key,.16+bevel*(stone-.18)+.07*b+.055*f+.07*c,bevel*2+.34*b+.14*f+.6*c,.83,np.maximum(z-.35,0)*.11)
mat('slate',.75+.06*b+.065*f+.06*c+.05*z,.45*b+.19*f+.58*c,.8)
mat('iron',.79+.055*b+.075*f+.04*c-.15*np.maximum(z-.85,0),.09*b+.06*f,.41,-np.maximum(c-1,0)*.1)
v=.77+.06*f+.04*b+.05*np.sin(x*np.pi*312)*np.sin(y*np.pi*326)
mat('weave',v,v*.54,.89)
w=np.sin(250*x+2*c+5*z+.19*b)
mat('bark',.67+w*.13+.06*f+.09*b+.05*z,w*.83+.24*b+.16*f,.88)
mat('earth',.66+.1*b+.095*f+.06*c+.09*z,.48*b+.19*f+.65*c,.88,.08*c)
