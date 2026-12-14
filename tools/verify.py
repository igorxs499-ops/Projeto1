"""Independent glTF structure, mesh and texture checks. Run from project root."""
import pathlib, json, struct, hashlib, math
from pathlib import Path
def validate(path):
    raw=path.read_bytes()
    magic,version,size,jlen,jtype=struct.unpack_from('<4s4I',raw)
    assert magic==b'glTF' and size==len(raw) and version==2 and jtype==0x4e4f534a
    j=json.loads(raw[20:20+jlen])
    blen,btype=struct.unpack_from('<2I',raw,20+jlen)
    assert btype==0x004e4942 and blen+28+jlen==size
    buf=memoryview(raw)[28+jlen:]
    for view in j['bufferViews']:
        assert view.get('byteOffset',0)+view['byteLength']<=blen
    acc=j['accessors']
    def values(i):
        a=acc[i];v=j['bufferViews'][a['bufferView']]
        offset=v.get('byteOffset',0)+a.get('byteOffset',0)
        width={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]
        fmt=struct.Struct('<'+str(width)+{5121:'B',5123:'H',5125:'I',5126:'f'}[a['componentType']])
        stride=v.get('byteStride',fmt.size)
        for k in range(a['count']):yield fmt.unpack_from(buf,offset+k*stride)
    triangles=0
    for mesh in j['meshes']:
        assert mesh['primitives']
        for p in mesh['primitives']:
            attributes=p['attributes']
            assert p.get('mode',4)==4 and set(['NORMAL','POSITION','TEXCOORD_0'])<=attributes.keys()
            count=acc[attributes['POSITION']]['count']
            assert max(max(i) for i in values(p['indices']))<count
            triangles+=acc[p['indices']]['count']//3
            for key in ['NORMAL','POSITION','TEXCOORD_0']:
                assert acc[attributes[key]]['count']==count
                for row in values(attributes[key]):
                    assert all(math.isfinite(v) for v in row)
            if 'skins' in j:
                assert {'JOINTS_0','WEIGHTS_0'}<=attributes.keys()
                for row in values(attributes['WEIGHTS_0']):assert abs(sum(row)-1)<.001
    names=[a['name'] for a in j.get('animations',[])]
    if 'Vigilia' in path.name:
        assert len(j['skins'][0]['joints'])==16
        assert {'Vigil','Cut','Roll','Guard','Run','Drink','Invoke','Fall'}<=set(names)
        for a in j['animations']:
            assert a['channels'] and a['samplers']
    assert any('normalTexture' in m for m in j['materials'])
    assert any('baseColorFactor' in m['pbrMetallicRoughness'] for m in j['materials'])
    assert len(j.get('images',[]))>0
    return dict(file=str(path),sha256=hashlib.sha256(raw).hexdigest(),bytes=len(raw),meshes=[m['name'] for m in j['meshes']],triangles=triangles,images=len(j['images']),animations=names)
models=sorted(Path('assets').rglob('*.glb'))
assert len(models)>=2
report=[validate(m) for m in models]
for m in report:print(m['file'],len(m['meshes']),'meshes',m['triangles'],'triangles',len(m['animations']),'clips')
Path('documentation/assets-verified.json').write_text(json.dumps(report,indent=2)+'\n')
