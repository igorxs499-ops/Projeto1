"""Faz atlas repetíveis com borda copiada para preservar os mapas menores."""
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[2]
BASE=ROOT/"assets/environments/salfrio"
EDGE=512
PADDING=12
MAPS=("timber","floor","plaster","reed","turf","soil","stone","cloth")
for suffix in ("cor","normal"):
    normal=suffix=="normal"
    fill=(128,128,255) if normal else (255,255,255)
    atlas=Image.new("RGB",(4*EDGE,3*EDGE),fill)
    for i,key in enumerate(MAPS):
        path=BASE/f"{key}-{suffix}.jpg"
        if not path.exists(): continue
        source=Image.open(path).convert("RGB").resize((EDGE-PADDING*2,EDGE-PADDING*2),Image.Resampling.LANCZOS)
        tile=Image.new("RGB",(EDGE,EDGE),fill)
        w=source.width
        for y in (-1,0,1):
            for x in (-1,0,1):
                tile.paste(source,(PADDING+x*w,PADDING+y*w))
        atlas.paste(tile,(i%4*EDGE,i//4*EDGE))
    atlas.save(BASE/"lotes"/f"arquitetura-{suffix}.jpg",quality=90,subsampling=0,optimize=True)
