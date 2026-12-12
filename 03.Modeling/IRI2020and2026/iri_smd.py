#!/usr/bin/env python3
"""foF2 jam-jaman IRI-2020/2026, Sumedang. Keluaran: hasil/<model>_smd.csv (year,doy,hour,fof2), jam WIB."""
import csv
import math
import os
import subprocess
import sys
import time
from datetime import datetime, timedelta
from pathlib import Path

HERE = Path(__file__).resolve().parent
TAHUN = (2014, 2018)
MODEL = ("iri2020", "iri2026")
EXE = "iri_batch.exe" if os.name == "nt" else "iri_batch"
OUT = HERE / "hasil"


def jam_tahun(tahun):
    t = datetime(tahun, 1, 1, 0)
    while t.year == tahun:
        yield t
        t += timedelta(hours=1)


def hitung(model, tahun):
    folder = HERE / model
    exe = folder / EXE
    if not exe.exists():
        sys.exit(f"Tidak ada {exe}")
    waktu = list(jam_tahun(tahun))
    f_in = folder / f"masukan_{tahun}.txt"
    f_out = folder / f"keluaran_{tahun}.txt"
    with open(f_in, "w") as f:
        for t in waktu:
            f.write(f"{t.year} {t.month} {t.day} {t.hour}\n")
    t0 = time.time()
    subprocess.run([str(exe), f_in.name, f_out.name], cwd=folder, check=True,
                   stdout=subprocess.DEVNULL)
    print(f"  {model} {tahun}: {len(waktu)} jam, {time.time()-t0:.0f} detik")
    with open(f_out) as f:
        baris = [l.split() for l in f if l.strip()]
    if len(baris) != len(waktu):
        sys.exit(f"{f_out}: {len(baris)} baris, seharusnya {len(waktu)}")
    hasil = {}
    for t, b in zip(waktu, baris):
        if (int(b[0]), int(b[1]), int(b[2]), int(float(b[3]))) != (t.year, t.month, t.day, t.hour):
            sys.exit(f"Urutan tidak cocok: {t}")
        hasil[t] = float(b[6])      # OARR(100)
    f_in.unlink()
    f_out.unlink()
    return hasil


def fmt(x):
    return "" if math.isnan(x) or x <= 0 else f"{x:.8f}"


def proses(model):
    OUT.mkdir(exist_ok=True)
    with open(OUT / f"{model}_smd.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["year", "doy", "hour", "fof2"])
        for th in TAHUN:
            for t, fo in hitung(model, th).items():
                w.writerow([t.year, t.timetuple().tm_yday, t.hour, fmt(fo)])
    print(f"  -> hasil/{model}_smd.csv")


if __name__ == "__main__":
    pilih = sys.argv[1:] or MODEL
    for m in pilih:
        if m not in MODEL:
            sys.exit(f"Model tidak dikenal: {m}")
    for m in pilih:
        print(f"== {m}")
        proses(m)
    print("Selesai.")