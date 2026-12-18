#!/usr/bin/env python3
"""Tạo nhạc nền và hiệu ứng cho Dungeon Restaurant (chỉ dùng thư viện chuẩn). Chạy: python3 CongCu/am_thanh.py"""
import array, math, os, random, wave
from concurrent.futures import ProcessPoolExecutor
SR = 22050
RA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio")
hz = lambda m: 440 * 2 ** ((m - 69) / 12)

def ghi(ten, b, muc=.8):
    d = max(max(map(abs, b)), 1e-6)
    with wave.open(os.path.join(RA, ten + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(array.array("h", [int(x / d * muc * 32767) for x in b]).tobytes())

def day(m, s, rd, sang=.5):
    """Dây gảy Karplus-Strong."""
    n = max(2, int(SR / hz(m))); q = [rd.uniform(-1, 1) for _ in range(n)]
    for i in range(1, n): q[i] = q[i] * sang + q[i - 1] * (1 - sang)
    ra = []
    for i in range(int(s * SR)):
        k = i % n; ra.append(q[k]); q[k] = .4985 * (q[k] + q[(k + 1) % n])
    return ra

def sao(m, s):
    f = hz(m); n = int(s * SR); ra = []
    for i in range(n):
        t = i / SR; e = min(1, t / .05) * min(1, (n - i) / SR / .08); v = t + .0006 * math.sin(TAU * 5 * t)
        ra.append(e * (math.sin(TAU * f * v) + .25 * math.sin(2 * TAU * f * v) + .08 * math.sin(3 * TAU * f * v)))
    return ra
TAU = math.tau

def trong(rd, f=80, s=.3, on=.15):
    return [math.exp(-i / SR * 13) * (math.sin(TAU * (f * i / SR + 4 * (1 - math.exp(-i / SR * 30)) / 3)) + on * rd.uniform(-1, 1)) for i in range(int(s * SR))]

def bai(ten, nhip, hop, giai, hat, cach):
    """hop: hợp âm mỗi ô; giai: giai điệu (nốt, số phách). Đuôi âm vòng lại đầu nên lặp liền mạch."""
    rd = random.Random(hat); o = 60 / nhip; dai = int(len(hop) * 3 * o * SR) if cach == "quan" else int(len(hop) * 4 * o * SR)
    b = [0.0] * dai; nho = {}
    def dat(t, x, g):
        j = int(t * SR)
        for i, v in enumerate(x): b[(j + i) % dai] += v * g
    def gay(m, s):
        if (m, s) not in nho: nho[m, s] = day(m, s, rd)
        return nho[m, s]
    p = 3 if cach == "quan" else 4
    for i, h in enumerate(hop):
        t = i * p * o
        if cach == "quan":
            dat(t, gay(h[0] - 12, 1.6), .55)
            for k, m in enumerate([h[0], h[1], h[2], h[1] + 12, h[2], h[1]]): dat(t + k * o / 2, gay(m, 1.1), .27)
            dat(t, trong(rd, 75), .28)
            for k in (1, 2): dat(t + k * o, trong(rd, 210, .08, .8), .07)
        else:
            for k in range(8): dat(t + k * o / 2, gay(h[0] - (12 if k % 2 == 0 else 0), .5), .45)
            for k in range(4): dat(t + k * o, trong(rd, 62 if k % 2 == 0 else 95, .35), .6)
            for k in (3, 7): dat(t + k * o / 2, trong(rd, 220, .1, .9), .16)
            for m in h: dat(t, gay(m + 12, 1.5), .22)
    t = 0.0
    for m, s in giai:
        if m:
            dat(t, sao(m, s * o * .95), .17 if cach == "quan" else .2)
            dat(t, gay(m, 1.2), .2)
        t += s * o
    ghi(ten, b, .7)

def nhac_quan():
    D, G_, A, Bm, Em, F = [50, 57, 62], [55, 59, 62], [57, 61, 64], [47, 54, 59], [52, 55, 59], [54, 57, 61]
    hop = [D, D, G_, D, Bm, Em, A, A, D, F, G_, D, Em, A, D, D, Bm, Bm, G_, D, Em, Em, A, A, D, F, G_, D, G_, A, D, D]
    g = [(74, 1), (76, .5), (78, 1), (76, .5), (74, 2), (69, 1), (71, 1), (74, 1), (71, 1), (69, 3), (66, 1), (69, 1), (74, 1), (76, 1.5), (74, .5), (71, 1), (73, 2), (69, 1), (0, 3),
         (74, 1), (76, .5), (78, 1), (81, .5), (78, 2), (76, 1), (74, 1), (71, 1), (74, 1), (69, 3), (71, 1), (74, 1), (76, 1), (73, 1.5), (71, .5), (69, 1), (74, 3), (0, 3),
         (78, 1.5), (79, .5), (78, 1), (74, 2), (71, 1), (79, 1.5), (78, .5), (76, 1), (78, 2), (74, 1), (76, 1), (79, 1), (83, 1), (81, 1.5), (79, .5), (76, 1), (73, 3), (0, 3),
         (74, 1), (76, .5), (78, 1), (81, .5), (78, 2), (81, 1), (83, 1), (81, 1), (79, 1), (78, 3), (79, 1), (78, 1), (76, 1), (73, 1), (76, 1), (73, 1), (74, 3), (0, 3)]
    bai("nhac_quan", 132, hop, g, 5, "quan")

def nhac_dau():
    Dm, C, Bb, A, Gm, F = [50, 57, 62], [48, 55, 60], [46, 53, 58], [45, 52, 57], [43, 50, 55], [53, 57, 60]
    hop = [Dm, Dm, Bb, C, Dm, F, Gm, A, Dm, C, Bb, A, Gm, Bb, A, A]
    g = [(74, 1.5), (74, .5), (77, 1), (76, 1), (74, 3), (69, 1), (70, 1.5), (72, .5), (74, 2), (72, 2), (67, 2), (74, 1.5), (76, .5), (77, 1), (79, 1), (81, 3), (77, 1), (79, 1), (77, 1), (74, 1), (70, 1), (73, 4),
         (81, 1.5), (79, .5), (77, 1), (74, 1), (76, 1.5), (74, .5), (72, 2), (74, 1), (70, 1), (74, 1), (77, 1), (76, 2), (73, 2), (74, 1), (79, 1), (77, 1), (74, 1), (77, 1), (74, 1), (70, 2), (69, 1), (73, 1), (76, 1), (79, 1), (81, 4)]
    bai("nhac_dau", 150, hop, g, 9, "dau")

def hieu_ung():
    rd = random.Random(3)
    def chuong(ns, b, s, tat):
        n = int((len(ns) * b + s) * SR); ra = [0.0] * n
        for k, m in enumerate(ns):
            j = int(k * b * SR); f = hz(m)
            for i in range(n - j):
                t = i / SR; ra[j + i] += math.exp(-t * tat) * (math.sin(TAU * f * t) + .4 * math.sin(TAU * 2.76 * f * t) * math.exp(-t * 9))
        return ra
    ghi("xu", chuong([88, 95], .06, .35, 11), .5)
    ghi("thang", chuong([74, 78, 81, 86], .13, 1.1, 4), .7)
    ghi("thua", chuong([69, 65, 62, 57], .2, 1.0, 4), .6)
    ghi("len_cap", chuong([74, 78, 81, 86, 90, 93], .08, .9, 5), .6)
    ghi("chuong", chuong([86, 81], .18, .8, 5), .45)
    ghi("phep", [math.exp(-i / SR * 6) * math.sin(TAU * (500 * i / SR + 900 * (i / SR) ** 2) + 3 * math.sin(TAU * 31 * i / SR)) for i in range(int(.45 * SR))], .45)
    ghi("chem", [math.exp(-i / SR * 24) * (rd.uniform(-1, 1) * .7 + math.sin(TAU * 1900 * i / SR) * math.exp(-i / SR * 30)) for i in range(int(.2 * SR))], .5)
    ghi("trung", trong(rd, 110, .22, .5), .6)
    ghi("sap", [math.exp(-i / SR * 5) * (math.sin(TAU * 48 * i / SR) + rd.uniform(-1, 1) * .6 * math.exp(-i / SR * 7)) for i in range(int(.8 * SR))], .8)
    ghi("bao_dong", [min(1, (i / SR % .5) / .02) * math.exp(-(i / SR % .5) * 2.5) * (math.sin(TAU * (330 if int(i / SR / .5) % 2 else 262) * i / SR) + .5 * math.sin(TAU * (660 if int(i / SR / .5) % 2 else 524) * i / SR)) for i in range(2 * SR)], .6)
    ghi("xay", [x for k in range(3) for x in trong(rd, 190 - 20 * k, .16, .9)], .6)

if __name__ == "__main__":
    with ProcessPoolExecutor(3) as ex:
        for f in [ex.submit(nhac_quan), ex.submit(nhac_dau), ex.submit(hieu_ung)]: f.result()
