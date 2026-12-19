"""Redimensiona mapas de um GLB, preservando todos os acessores de geometria."""
import io
import json
import struct
import sys
from pathlib import Path
from PIL import Image

for arg in sys.argv[1:]:
    file=Path(arg)
    container=file.read_bytes()
    length,kind=struct.unpack_from("<I4s",container,12)
    assert kind==b"JSON"
    model=json.loads(container[20:20+length])
    source=memoryview(container)[28+length:]
    images={image['bufferView']:image for image in model["images"]}
    data=bytearray()
    for index,view in enumerate(model["bufferViews"]):
        offset=view.get("byteOffset",0)
        chunk=source[offset:offset+view["byteLength"]]
        if index in images:
            exported=images[index]
            with Image.open(io.BytesIO(chunk)) as image:
                image.thumbnail((512,512),Image.Resampling.LANCZOS)
                new=io.BytesIO()
                if image.mode=="RGBA" and image.getchannel("A").getextrema()[0]<255:
                    image.save(new,format="PNG",optimize=True)
                    exported["mimeType"]="image/png"
                else:
                    image.convert("RGB").save(new,format="JPEG",quality=91,subsampling=0,optimize=True)
                    exported["mimeType"]="image/jpeg"
                chunk=new.getvalue()
        data.extend(b"\0"*(-len(data)%4))
        view["byteOffset"]=len(data); view["byteLength"]=len(chunk)
        data.extend(chunk)
    data.extend(b"\0"*(-len(data)%4))
    model["buffers"][0]["byteLength"]=len(data)
    meta=json.dumps(model,separators=(",",":"),ensure_ascii=False).encode()
    meta+=b" "*(-len(meta)%4)
    with file.open("wb") as f:
        f.write(struct.pack("<4sIIII",b"glTF",2,28+len(meta)+len(data),len(meta),0x4e4f534a))
        f.write(meta)
        f.write(struct.pack("<I4s",len(data),b"BIN\0"))
        f.write(data)
    print(file.name,len(container),file.stat().st_size)
