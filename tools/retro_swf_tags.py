# Lecture et écriture minimales des balises SWF, pour assembler les icônes de sorts Retro
import zlib, struct
def read_swf(path):
    b=open(path,'rb').read()
    sig=b[:3]; ver=b[3]
    if sig==b'CWS': body=zlib.decompress(b[8:])
    elif sig==b'FWS': body=b[8:]
    else: raise ValueError('unsupported '+str(sig))
    nbits=body[0]>>3; rect_len=(5+4*nbits+7)//8
    rect=body[:rect_len]; rate=body[rect_len:rect_len+2]; count=body[rect_len+2:rect_len+4]
    tags=parse_tags(body[rect_len+4:])
    return {'version':ver,'rect':rect,'rate':rate,'tags':tags}
def parse_tags(d):
    i=0; out=[]
    while i<len(d):
        h=struct.unpack_from('<H',d,i)[0]; i+=2
        code=h>>6; ln=h&0x3f
        if ln==0x3f: ln=struct.unpack_from('<I',d,i)[0]; i+=4
        out.append([code,d[i:i+ln]]); i+=ln
        if code==0: break
    return out
def tag_bytes(code,data):
    if len(data)>=0x3f or code in (2,22,32,83,39,20,36,21,35,90,6,46,84):
        return struct.pack('<HI',(code<<6)|0x3f,len(data))+data
    return struct.pack('<H',(code<<6)|len(data))+data
def write_swf(path,version,rect,rate,tags,frames=1):
    body=rect+rate+struct.pack('<H',frames)+b''.join(tag_bytes(c,d) for c,d in tags)
    out=b'CWS'+bytes([version])+struct.pack('<I',len(body)+8)+zlib.compress(body,9)
    with open(path,'wb') as f: f.write(out)
