"""Recupera cor/alpha das passagens volumétricas e prepara o atlas para Godot."""
from pathlib import Path
from PIL import Image
import numpy as np
from scipy.ndimage import gaussian_filter
ROOT=Path(__file__).resolve().parents[2]
WORK=ROOT.parent/"work/salfrio-v3"
OUT=ROOT/"assets/vfx/fogo"
W,H=132,160
tiles=Image.new("RGBA",(W*6,H*4),(0,0,0,0))
for i in range(24):
    image=Image.open(WORK/"fogo"/f"{i:02}.png").convert("RGBA")
    v=np.asarray(image,dtype=np.float32)/255.0
    light=np.max(v[:,:,:3],axis=2)
    cov=v[:,:,3]
    alpha=gaussian_filter(cov,.78)
    field=gaussian_filter(cov*light,.77)
    height=(1-np.arange(H)[:,None]/H)
    hot=np.clip(alpha*1.5+field*.53-.13*height,0.,1.)
    # A matização mantém a luminância animada e recupera a cor da passagem de emissão.
    fire=np.stack([.67+.33*hot,
                   np.clip(.12+.76*hot**1.86,0,1),
                   np.clip(.018+.50*hot**3.1,0,1)],axis=2)
    smoke=np.full_like(fire,.23)
    smoke[:,:,0]=.282
    flame_weight=np.clip(field*7.2,0,1)[:,:,None]
    rgb=smoke*(1-flame_weight)+fire*flame_weight
    embers=(cov>.31)&(alpha<.145)&(height>.44)
    rgb[embers]=(.99,.41,.11)
    alpha=np.where(embers,cov,np.clip(alpha*.93+field*.36,0,1))
    alpha[alpha<.018]=0
    rgba=np.dstack((rgb,alpha))
    tile=Image.fromarray(np.rint(rgba*255).astype(np.uint8),"RGBA")
    tiles.paste(tile,(i%6*W,i//6*H))
    poster=Image.new("RGBA",tile.size,(24,24,24,255));poster.alpha_composite(tile)
    poster.convert("RGB").save(WORK/"fogo"/f"prev-{i:02}.png")
tiles.save(OUT/"chamas.png",optimize=True)
