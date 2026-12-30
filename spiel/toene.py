"""Erzeugt alle Geraeusche des Spiels (keine Fremdaufnahmen)."""
import numpy as np, wave
from pathlib import Path
R=44100; O=Path(__file__).parent/"ton"; r=np.random.default_rng(3)
def save(n,a,p=.85):
    a=a/np.abs(a).max()*p; w=wave.open(str(O/(n+'.wav')),'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((a*32767).astype('<i2').tobytes()); w.close()
def t(s): return np.arange(int(R*s))/R
def band(n,lo,hi):
    f=np.fft.rfft(r.standard_normal(n)); q=np.fft.rfftfreq(n,1/R); g=1/(1+(lo/np.maximum(q,1))**4)/(1+(q/hi)**4); return np.fft.irfft(f*g,n)
def ping(f,d,s):
    x=t(s); return sum(np.sin(2*np.pi*f*m*x+r.uniform(0,6))*a*np.exp(-x*d*(1+m*.3)) for m,a in((1,1),(2.76,.6),(5.4,.35),(8.9,.18)))
def kette(n,s,sp):
    a=np.zeros(int(R*s))
    for _ in range(n):
        st=int(R*min(s-.35,r.exponential(sp))); p=ping(r.uniform(1500,4200),r.uniform(14,38),.33)*r.uniform(.2,1)*np.exp(-st/R*1.6); a[st:st+len(p)]+=p
    return a
save('kette',kette(150,1.9,.33)); save('kette_leicht',kette(40,1.1,.16),.6)
x=t(.5); save('band',ping(410,9,.5)+ping(655,12,.5)*.6+band(len(x),200,3000)*np.exp(-x*60)*2)
x=t(.35); save('boden',np.sin(2*np.pi*(95-90*x)*x)*np.exp(-x*22)+band(len(x),150,1400)*np.exp(-x*38)*.8,.7)
x=t(.4); save('holz',(np.sin(2*np.pi*310*x)+.6*np.sin(2*np.pi*735*x))*np.exp(-x*34)+band(len(x),300,3500)*np.exp(-x*70))
x=t(.6); save('laub',band(len(x),1800,8500)*np.exp(-x*7)*(.5+.5*np.abs(np.sin(x*70))),.55)
x=t(1.2); save('platsch',band(len(x),250,2600)*np.exp(-x*5)*np.minimum(1,x*90)+.4*np.sin(2*np.pi*(260+500*x)*x)*np.exp(-x*9))
x=t(.35); save('wurf',band(len(x),350,2400)*np.sin(np.pi*x/.35)**2,.5)
def loop(a,k):  # nahtlos ueberblenden
    f=np.linspace(0,1,k); a=a.copy(); a[:k]=a[:k]*np.sqrt(f)+a[-k:]*np.sqrt(1-f); return a[:-k]
x=t(2.5); save('surren',loop(band(len(x),260,1100)*(1+.35*np.sin(2*np.pi*11*x)),R//4),.5)
x=t(21); w=band(len(x),90,620)*(.55+.3*np.sin(2*np.pi*x/9.3)+.15*np.sin(2*np.pi*x/3.7))
v=np.zeros(len(x))
for _ in range(17):
    st=int(R*r.uniform(1.2,18.5)); f0=r.uniform(2600,4800); g=r.uniform(.04,.2)
    for k in range(r.integers(2,7)):
        y=t(r.uniform(.05,.13)); f=f0*(1+r.uniform(-.12,.12)); q=np.sin(2*np.pi*(f*y+r.uniform(-4000,4000)*y*y))*np.sin(np.pi*y/y[-1])**2*g; v[st:st+len(q)]+=q; st+=int(R*r.uniform(.09,.2))
save('natur',loop(w/np.abs(w).max()*.5+v,R),.45)
