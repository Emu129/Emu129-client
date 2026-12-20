# Écrit un SWF minimal à 60 images/s, de la taille du SWF donné : fond noir, une image, un DoAction vide (EMU129-55).
import sys,zlib,struct
src,dst=sys.argv[1],sys.argv[2]
d=open(src,'rb').read(); body=zlib.decompress(d[8:])
nbits=body[0]>>3; off=(5+nbits*4+7)//8
rect=body[:off]
def tag(code,data):
    return struct.pack('<H',(code<<6)|0x3f)+struct.pack('<I',len(data))+data if len(data)>=63 else struct.pack('<H',(code<<6)|len(data))+data
b=rect+bytes([0,60])+struct.pack('<H',1)
b+=tag(9,b'\x00\x00\x00')   # SetBackgroundColor noir
b+=tag(12,b'\x00')           # DoAction vide
b+=tag(1,b'')+tag(0,b'')
out=b'FWS'+bytes([8])+struct.pack('<I',len(b)+8)+b
open(dst,'wb').write(out)
