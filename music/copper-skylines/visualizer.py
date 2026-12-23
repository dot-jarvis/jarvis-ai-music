"""Render a copper-toned radial spectrum video from the actual LMMS WAV.
Requires Python 3, NumPy, Pillow, and FFmpeg. Never modifies the audio source.
"""
from pathlib import Path
import argparse,math,subprocess,wave
import numpy as np
from PIL import Image,ImageDraw,ImageFont
p=argparse.ArgumentParser();p.add_argument('wav');p.add_argument('output');a=p.parse_args()
wav=Path(a.wav);output=Path(a.output)
if output.exists():raise SystemExit("Choose a fresh output filename")
with wave.open(str(wav),'rb') as f:
 assert f.getnchannels()==2 and f.getsampwidth()==2
 sr=f.getframerate();n=f.getnframes();mix=np.frombuffer(f.readframes(n),dtype='<i2').astype(np.float32).reshape((-1,2))/32768
mono=mix.mean(axis=1);duration=n/sr
W,H=1280,720;fps=24;cx,cy=W//2,326;N=2048
font='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'; bold='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
title=ImageFont.truetype(bold,38);sm=ImageFont.truetype(font,18);brand=ImageFont.truetype(bold,29)
yy,xx=np.ogrid[:H,:W];r2=((xx-cx)/W)**2+((yy-cy)/H)**2;glow=np.exp(-r2*9)
base=np.zeros((H,W,3),np.uint8);base[:,:,:]=(11,13,19)
for i,g in enumerate((30,19,12)):base[:,:,i]=(base[:,:,i]+glow*g).astype(np.uint8)
bg=Image.fromarray(base);d=ImageDraw.Draw(bg)
for px in range(64,W,96):d.line((px,0,px,H),fill=(29,30,34),width=1)
for py in range(48,H,96):d.line((0,py,W,py),fill=(29,30,34),width=1)
d.text((cx,610),'COPPER SKYLINES',font=title,anchor='mm',fill=(250,233,215))
d.text((cx,657),'ORIGINAL MELODIC EDM  /  132 BPM',font=sm,anchor='mm',fill=(183,160,140))
d.text((cx,42),'JARVIS AI MUSIC',font=sm,anchor='mm',fill=(206,181,159))
freq=np.fft.rfftfreq(N,1/sr);edges=np.geomspace(45,12000,65);window=np.hanning(N)
bins=[(np.nonzero((freq>=lo)&(freq<hi))[0]) for lo,hi in zip(edges[:-1],edges[1:])]
angles=np.arange(64)*2*np.pi/64-np.pi/2;old=np.zeros(64)
cmd=['ffmpeg','-hide_banner','-loglevel','error','-n','-f','rawvideo','-pixel_format','rgb24','-video_size',f'{W}x{H}','-framerate',str(fps),'-i','-','-i',str(wav),'-c:v','libx264','-preset','veryfast','-crf','21','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-shortest','-movflags','+faststart',str(output)]
enc=subprocess.Popen(cmd,stdin=subprocess.PIPE)
try:
 for num in range(math.ceil(duration*fps)):
  pos=int((num+0.5)*sr/fps);part=mono[max(0,pos-N//2):min(n,pos+N//2)];x=np.zeros(N);x[:len(part)]=part
  fft=abs(np.fft.rfft(x*window))
  level=np.array([np.max(fft[q]) if len(q) else 0 for q in bins])
  old=np.maximum(level,old*.70)
  pulse=min(1,float(np.max(fft[2:8]))/100);r=143+int(pulse*12)
  image=bg.copy();d=ImageDraw.Draw(image)
  d.ellipse((cx-r-7,cy-r-7,cx+r+7,cy+r+7),outline=(112,63,38),width=3)
  d.ellipse((cx-r,cy-r,cx+r,cy+r),outline=(245,176,102),width=2)
  d.ellipse((cx-r+12,cy-r+12,cx+r-12,cy+r-12),outline=(94,132,141),width=2)
  for j,(v,angle) in enumerate(zip(old,angles)):
   h=6+min(90,math.log1p(v)*24);t=(1+math.sin(angle))/2
   col=(int(219+25*t),int(102+77*t),int(63+78*t))
   d.line((cx+(r+13)*math.cos(angle),cy+(r+13)*math.sin(angle),cx+(r+13+h)*math.cos(angle),cy+(r+13+h)*math.sin(angle)),fill=col,width=4)
  d.text((cx,cy-13),'JARVIS',font=brand,anchor='mm',fill=(247,232,212));d.text((cx,cy+26),'AI MUSIC',font=sm,anchor='mm',fill=(202,165,126))
  d.rectangle((96,690,96+int((W-192)*min(1,num/fps/duration)),692),fill=(215,142,82))
  enc.stdin.write(image.tobytes())
finally:enc.stdin.close()
assert enc.wait()==0
print(f'Rendered {duration:.6f} s from input audio, {math.ceil(duration*fps)} FFT-driven frames.')
