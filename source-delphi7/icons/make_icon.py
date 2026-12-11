"""Create the 24px, 16-color Delphi palette glyph without external packages."""
from pathlib import Path
import struct, zlib

root=Path(__file__).parent
palette=[(255,0,255),(27,46,67),(255,255,255),(222,232,239),
         (166,185,201),(87,112,134),(28,151,195),(74,208,225),
         (67,177,112),(239,159,48),(238,245,250),(114,134,152),
         (0,0,0),(255,255,0),(128,128,128),(192,192,192)]
pixels=[[0]*24 for _ in range(24)]
def box(x1,y1,x2,y2,color):
    for y in range(y1,y2+1):
        for x in range(x1,x2+1): pixels[y][x]=color
box(6,1,17,10,1); box(7,2,16,9,2)
box(9,4,14,4,6); box(9,6,14,6,4)
box(4,8,19,8,1); box(3,9,20,17,1)
box(4,9,19,16,3); box(4,9,19,10,10)
box(4,13,19,16,4); box(5,11,18,11,11)
box(17,10,18,10,8); box(5,17,18,19,1)
box(5,18,6,20,5); box(17,18,18,20,5)
box(6,14,17,16,1)
box(7,15,16,22,1); box(8,16,15,21,2)
for dy,row in enumerate(['110','101','110','100','100']):
    for dx,c in enumerate(row):
        if c=='1': pixels[16+dy][9+dx]=6
box(13,17,14,17,4); box(13,19,14,19,9)

stride=((24*4+31)//32)*4
data=bytearray()
for row in reversed(pixels):
    packed=bytes((row[x]<<4)|row[x+1] for x in range(0,24,2))
    data+=packed+b'\0'*(stride-len(packed))
offset=14+40+16*4
bmp=struct.pack('<2sIHHI',b'BM',offset+len(data),0,0,offset)
bmp+=struct.pack('<IiiHHIIiiII',40,24,24,1,4,0,len(data),3780,3780,16,16)
bmp+=b''.join(bytes((b,g,r,0)) for r,g,b in palette)+data
(root/'TPRINTTOOL.bmp').write_bytes(bmp)

def png(scale,name):
    size=24*scale
    raw=bytearray()
    for y in range(size):
        raw.append(0)
        for x in range(size):
            i=pixels[y//scale][x//scale]
            if i==0 and scale>1:
                raw+=bytes((245,247,250,255))
            elif i==0:
                raw+=bytes((0,0,0,0))
            else:
                raw+=bytes((*palette[i],255))
    def chunk(kind,data):
        return struct.pack('>I',len(data))+kind+data+struct.pack('>I',zlib.crc32(kind+data)&0xffffffff)
    out=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',size,size,8,6,0,0,0))
    out+=chunk(b'IDAT',zlib.compress(raw,9))+chunk(b'IEND',b'')
    (root/name).write_bytes(out)
png(1,'TPRINTTOOL.png')
png(10,'TPRINTTOOL-preview.png')
print('Created: 24x24 4bpp BMP, transparent PNG, 10x preview.')
