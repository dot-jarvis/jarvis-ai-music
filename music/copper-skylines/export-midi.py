import sys,struct,xml.etree.ElementTree as ET
from pathlib import Path
src=Path(sys.argv[1]); dest=Path(sys.argv[2]); root=ET.parse(src).getroot()
bpm=int(root.find('head').attrib['bpm']); ppq=480
def vlq(v):
 r=[v&127];v>>=7
 while v:r.append((v&127)|128);v>>=7
 return bytes(reversed(r))
def chunk(data):return b'MTrk'+struct.pack('>I',len(data))+data
def meta(t,data):return bytes([255,t])+vlq(len(data))+data
tempo=round(60_000_000/bpm)
chunks=[chunk(b'\x00'+meta(0x51,tempo.to_bytes(3,'big'))+b'\x00'+meta(0x58,b'\x04\x02\x18\x08')+b'\x00\xff\x2f\x00')]
programs=[79,10,81,89,89,38,38,0,0,0,0,0,0,95]
drumkey={7:36,8:38,9:39,10:42,11:46,12:49}
channels=[0,1,2,3,4,5,6,9,9,9,9,9,9,7]
count=0
for idx,track in enumerate(root.findall('./song/trackcontainer/track')):
 ch=channels[idx];name=track.attrib['name'].encode()
 events=[(0,0,meta(3,name))]
 if ch!=9:events.append((0,1,bytes([0xc0|ch,programs[idx]])))
 for p in track.findall('pattern'):
  start=int(p.attrib['pos'])
  for n in p.findall('note'):
   at=(start+int(n.attrib['pos']))*10;length=int(n.attrib['len'])*10
   key=drumkey[idx] if idx in drumkey else int(n.attrib['key'])+12
   vel=max(1,min(127,round(int(n.attrib['vol'])*1.27)));count+=1
   events.extend([(at,2,bytes([0x90|ch,key,vel])),(at+length,1,bytes([0x80|ch,key,0]))])
 last=0;buf=bytearray()
 for at,order,event in sorted(events,key=lambda v:(v[0],v[1])):
  buf.extend(vlq(at-last)+event);last=at
 buf.extend(b'\x00\xff\x2f\x00');chunks.append(chunk(buf))
out=b'MThd'+struct.pack('>IHHH',6,1,len(chunks),ppq)+b''.join(chunks);dest.write_bytes(out)
print(f'MIDI format 1: {len(chunks)} tracks, {count} notes, {bpm} BPM')