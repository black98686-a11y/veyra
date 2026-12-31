import math, wave, struct, os, random

OUT = "assets/audio"
SR = 22050
def write_wav(path, samples, sr=SR, channels=1):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "w") as w:
        w.setnchannels(channels)
        w.setsampwidth(2)
        w.setframerate(sr)
        if channels == 1:
            w.writeframes(struct.pack("<" + "h"*len(samples), *[int(max(-32767, min(32767, s*32767))) for s in samples]))
        else:
            interleaved = []
            for frame in samples:
                for ch in frame:
                    interleaved.append(int(max(-32767, min(32767, ch*32767))))
            w.writeframes(struct.pack("<" + "h"*len(interleaved), *interleaved))

def tone(freq, dur, amp=0.3, sr=SR, phase=0.0):
    n = int(sr*dur)
    return [amp*math.sin(2*math.pi*freq*(i/sr)+phase) for i in range(n)]

def mix(a,b):
    n=max(len(a),len(b))
    out=[0.0]*n
    for i in range(len(a)): out[i]+=a[i]
    for i in range(len(b)): out[i]+=b[i]
    return out

def fade(samples, fade_in=0.01, fade_out=0.05):
    n=len(samples)
    fi=int(SR*fade_in); fo=int(SR*fade_out)
    out=list(samples)
    for i in range(min(fi,n)):
        out[i]*=i/fi if fi else 1.0
    for i in range(min(fo,n)):
        out[n-1-i]*=i/fo if fo else 1.0
    return out

def music(name, pattern_func, dur=8.0):
    samples = pattern_func(dur)
    # ensure seamless loop: remove any fade that breaks periodicity by not fading music
    write_wav(os.path.join(OUT, "music", name+".wav"), samples)

def sfx(name, samples):
    write_wav(os.path.join(OUT, "sfx", name+".wav"), fade(samples, 0.005, 0.08))

# Music generators: periodic over dur (fundamental 1/dur)
def make_music_a(dur):
    f0=1.0/dur
    out=[0.0]*int(SR*dur)
    # simple arpeggio harmonics
    for k in range(1,9):
        freq=k*110.0
        amp=0.12/(k)
        for i in range(len(out)):
            out[i]+=amp*math.sin(2*math.pi*freq*i/SR)
    # amplitude modulation at f0
    for i in range(len(out)):
        out[i]*=(0.7+0.3*math.sin(2*math.pi*f0*i))
    return out

def make_music_b(dur):
    out=[0.0]*int(SR*dur)
    for k in range(1,6):
        freq=220.0*k/2.0
        amp=0.15/k
        for i in range(len(out)):
            out[i]+=amp*math.sin(2*math.pi*freq*i/SR + k)
    for i in range(len(out)):
        out[i]*=(0.6+0.4*math.cos(2*math.pi*(1.0/dur)*i))
    return out

def make_music_c(dur):
    out=[0.0]*int(SR*dur)
    for k in range(1,7):
        freq=165.0*k/3.0
        amp=0.14/k
        for i in range(len(out)):
            out[i]+=amp*math.sin(2*math.pi*freq*i/SR + 0.5*k)
    return out

def make_music_d(dur):
    out=[0.0]*int(SR*dur)
    for k in range(1,8):
        freq=130.81*k/2.0
        amp=0.13/k
        for i in range(len(out)):
            out[i]+=amp*math.sin(2*math.pi*freq*i/SR)
    for i in range(len(out)):
        out[i]*=(0.8+0.2*math.sin(2*math.pi*0.5*i/SR))
    return out

def make_music_e(dur):
    out=[0.0]*int(SR*dur)
    for k in range(1,5):
        freq=98.0*k
        amp=0.18/k
        for i in range(len(out)):
            out[i]+=amp*math.sin(2*math.pi*freq*i/SR)
    return out

def make_music_f(dur):
    out=[0.0]*int(SR*dur)
    for k in range(1,10):
        freq=146.83*k/4.0
        amp=0.11/k
        for i in range(len(out)):
            out[i]+=amp*math.sin(2*math.pi*freq*i/SR)
    return out

def make_music_g(dur):
    out=[0.0]*int(SR*dur)
    for k in range(1,6):
        freq=196.0*k/2.0
        amp=0.16/k
        for i in range(len(out)):
            out[i]+=amp*math.sin(2*math.pi*freq*i/SR)
    for i in range(len(out)):
        out[i]*=(0.75+0.25*math.sin(2*math.pi*(1.0/dur)*i*2))
    return out

def make_music_h(dur):
    out=[0.0]*int(SR*dur)
    for k in range(1,7):
        freq=261.63*k/3.0
        amp=0.12/k
        for i in range(len(out)):
            out[i]+=amp*math.sin(2*math.pi*freq*i/SR)
    return out

tracks = {
 "title": make_music_a,
 "world_day": make_music_b,
 "world_night": make_music_c,
 "village": make_music_d,
 "dungeon": make_music_e,
 "boss": make_music_f,
 "crown_spire": make_music_g,
 "ending": make_music_h,
}
for name, fn in tracks.items():
    music(name, lambda dur, f=fn: f(dur), 8.0)

# SFX
def noise(dur, amp=0.2):
    return [amp*(random.random()*2-1) for _ in range(int(SR*dur))]

# footsteps
for name, freqs in [("footstep_grass",[80,120]),("footstep_stone",[200,300]),("footstep_water",[500,900])]:
    s=[0.0]*int(SR*0.12)
    for f in freqs:
        for i in range(len(s)):
            s[i]+=0.2*math.sin(2*math.pi*f*i/SR)*math.exp(-i/(SR*0.03))
    sfx(name,s)

# melee
s=[0.0]*int(SR*0.25)
for i in range(len(s)):
    s[i]=0.5*math.sin(2*math.pi*(300+i*20)*i/SR)*math.exp(-i/(SR*0.08))
sfx("melee_swing",s)
s=[0.0]*int(SR*0.35)
for i in range(len(s)):
    s[i]=0.6*math.sin(2*math.pi*(200+i*15)*i/SR)*math.exp(-i/(SR*0.12))
sfx("heavy_swing",s)
# hit
s=[0.0]*int(SR*0.15)
for i in range(len(s)):
    s[i]=0.7*math.sin(2*math.pi*180*i/SR)*math.exp(-i/(SR*0.05))+0.3*(random.random()*2-1)*math.exp(-i/(SR*0.03))
sfx("hit",s)
# block
s=[0.0]*int(SR*0.18)
for i in range(len(s)):
    s[i]=0.5*math.sin(2*math.pi*400*i/SR)*math.exp(-i/(SR*0.06))
sfx("block",s)
# dodge
s=[0.0]*int(SR*0.2)
for i in range(len(s)):
    s[i]=0.4*math.sin(2*math.pi*(600-i*5)*i/SR)*math.exp(-i/(SR*0.07))
sfx("dodge",s)
# flameburst
s=[0.0]*int(SR*0.4)
for i in range(len(s)):
    s[i]=0.6*math.sin(2*math.pi*220*i/SR)*math.exp(-i/(SR*0.15))+0.4*math.sin(2*math.pi*440*i/SR)*math.exp(-i/(SR*0.1))
sfx("flameburst",s)
# lantern ignite
s=[0.0]*int(SR*0.3)
for i in range(len(s)):
    s[i]=0.5*math.sin(2*math.pi*660*i/SR)*math.exp(-i/(SR*0.12))
sfx("lantern_ignite",s)
# lantern low fuel
s=[0.0]*int(SR*0.6)
for i in range(len(s)):
    s[i]=0.3*math.sin(2*math.pi*440*i/SR)*(0.5+0.5*math.sin(2*math.pi*4*i/SR))
sfx("lantern_low_fuel",s)
# beacon kindle
s=[0.0]*int(SR*0.8)
for i in range(len(s)):
    s[i]=0.4*math.sin(2*math.pi*523*i/SR)*math.exp(-i/(SR*0.3))+0.3*math.sin(2*math.pi*784*i/SR)*math.exp(-i/(SR*0.2))
sfx("beacon_kindle",s)
# pickups
s=[0.0]*int(SR*0.12)
for i in range(len(s)):
    s[i]=0.5*math.sin(2*math.pi*880*i/SR)*math.exp(-i/(SR*0.05))
sfx("coin_pickup",s)
s=[0.0]*int(SR*0.15)
for i in range(len(s)):
    s[i]=0.4*math.sin(2*math.pi*660*i/SR)*math.exp(-i/(SR*0.06))
sfx("item_pickup",s)
# quests
s=[0.0]*int(SR*0.2)
for i in range(len(s)):
    s[i]=0.4*math.sin(2*math.pi*440*i/SR)*math.exp(-i/(SR*0.08))+0.3*math.sin(2*math.pi*660*i/SR)*math.exp(-i/(SR*0.06))
sfx("quest_accept",s)
s=[0.0]*int(SR*0.4)
for i in range(len(s)):
    s[i]=0.5*math.sin(2*math.pi*523*i/SR)*math.exp(-i/(SR*0.15))+0.4*math.sin(2*math.pi*784*i/SR)*math.exp(-i/(SR*0.1))
sfx("quest_done",s)
# dialogue open
s=[0.0]*int(SR*0.15)
for i in range(len(s)):
    s[i]=0.3*math.sin(2*math.pi*330*i/SR)*math.exp(-i/(SR*0.06))
sfx("dialogue_open",s)
# page turn
s=[0.0]*int(SR*0.12)
for i in range(len(s)):
    s[i]=0.2*(random.random()*2-1)*math.exp(-i/(SR*0.04))
sfx("page_turn",s)
# chest open
s=[0.0]*int(SR*0.35)
for i in range(len(s)):
    s[i]=0.4*math.sin(2*math.pi*200*i/SR)*math.exp(-i/(SR*0.12))+0.3*math.sin(2*math.pi*400*i/SR)*math.exp(-i/(SR*0.08))
sfx("chest_open",s)
# door
s=[0.0]*int(SR*0.3)
for i in range(len(s)):
    s[i]=0.4*math.sin(2*math.pi*150*i/SR)*math.exp(-i/(SR*0.1))
sfx("door",s)
# gate lock
s=[0.0]*int(SR*0.25)
for i in range(len(s)):
    s[i]=0.5*math.sin(2*math.pi*900*i/SR)*math.exp(-i/(SR*0.04))
sfx("gate_lock",s)
# enemy alert
s=[0.0]*int(SR*0.25)
for i in range(len(s)):
    s[i]=0.5*math.sin(2*math.pi*300*i/SR)*math.exp(-i/(SR*0.08))+0.3*math.sin(2*math.pi*600*i/SR)*math.exp(-i/(SR*0.06))
sfx("enemy_alert",s)
# enemy deaths
s=[0.0]*int(SR*0.4)
for i in range(len(s)):
    s[i]=0.6*math.sin(2*math.pi*(400-i*3)*i/SR)*math.exp(-i/(SR*0.15))
sfx("enemy_death_1",s)
s=[0.0]*int(SR*0.45)
for i in range(len(s)):
    s[i]=0.6*math.sin(2*math.pi*(350-i*2)*i/SR)*math.exp(-i/(SR*0.18))+0.2*(random.random()*2-1)*math.exp(-i/(SR*0.1))
sfx("enemy_death_2",s)
# boss roar
s=[0.0]*int(SR*0.7)
for i in range(len(s)):
    s[i]=0.7*math.sin(2*math.pi*(120+i*0.5)*i/SR)*math.exp(-i/(SR*0.25))+0.3*(random.random()*2-1)*math.exp(-i/(SR*0.15))
sfx("boss_roar",s)
# boss phase change
s=[0.0]*int(SR*0.5)
for i in range(len(s)):
    s[i]=0.5*math.sin(2*math.pi*220*i/SR)*math.exp(-i/(SR*0.2))+0.4*math.sin(2*math.pi*440*i/SR)*math.exp(-i/(SR*0.15))
sfx("boss_phase_change",s)
# water splash
s=[0.0]*int(SR*0.35)
for i in range(len(s)):
    s[i]=0.4*(random.random()*2-1)*math.exp(-i/(SR*0.12))+0.3*math.sin(2*math.pi*200*i/SR)*math.exp(-i/(SR*0.1))
sfx("water_splash",s)
# wind gust
s=[0.0]*int(SR*0.6)
for i in range(len(s)):
    s[i]=0.3*(random.random()*2-1)*(0.5+0.5*math.sin(2*math.pi*0.5*i/SR))*math.exp(-i/(SR*0.25))
sfx("wind_gust",s)
# Ambience loops
for name, fn in [
 ("rain", lambda dur: [0.15*(random.random()*2-1)*(0.6+0.4*math.sin(2*math.pi*0.25*i/SR)) for i in range(int(SR*dur))]),
 ("wind", lambda dur: [0.12*(random.random()*2-1)*(0.5+0.5*math.sin(2*math.pi*0.125*i/SR)) for i in range(int(SR*dur))]),
 ("sea", lambda dur: [0.18*math.sin(2*math.pi*0.5*i/SR)+0.08*(random.random()*2-1) for i in range(int(SR*dur))]),
 ("village", lambda dur: [0.1*math.sin(2*math.pi*220*i/SR)+0.05*(random.random()*2-1) for i in range(int(SR*dur))]),
 ("dungeon", lambda dur: [0.2*math.sin(2*math.pi*120*i/SR)*math.exp(- (i%int(SR*0.8))/(SR*0.2)) for i in range(int(SR*dur))]),
].items() if False else []:
    pass

def amb(name, samples):
    write_wav(os.path.join(OUT, "ambience", name+".wav"), samples)

amb("rain", [0.15*(random.random()*2-1)*(0.6+0.4*math.sin(2*math.pi*0.25*i/SR)) for i in range(int(SR*8))])
amb("wind", [0.12*(random.random()*2-1)*(0.5+0.5*math.sin(2*math.pi*0.125*i/SR)) for i in range(int(SR*8))])
amb("sea", [0.18*math.sin(2*math.pi*0.5*i/SR)+0.08*(random.random()*2-1) for i in range(int(SR*8))])
amb("village", [0.1*math.sin(2*math.pi*220*i/SR)+0.05*(random.random()*2-1) for i in range(int(SR*8))])
amb("dungeon", [0.2*math.sin(2*math.pi*120*i/SR) for i in range(int(SR*8))])
print("done")
