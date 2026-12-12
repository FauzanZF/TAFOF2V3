# foF2 jam-jaman IRI-2020 dan IRI-2026, Sumedang (2014 dan 2018)

Lokasi: LAT -6.91, LON 107.83 (geografis). Semuanya berjalan di Windows, tanpa Linux/WSL.

## Isi paket

| Item | Fungsi |
|---|---|
| `hasil\` | Hasil yang sudah dihitung (siap pakai) |
| `iri_smd.py` | Menghitung ulang semuanya dan membuat CSV |
| `iri2020\`, `iri2026\` | File data IRI untuk tiap versi; executable dibangun secara lokal |
| `iri_batch.F90` | Sumber program batch (memanggil `IRI_SUB`) |
| `sumber\` | Kode Fortran IRI (dari repo GitHub) + lisensi |

## File hasil (`hasil\`)

| File | Isi |
|---|---|
| `iri2020_smd.csv`, `iri2026_smd.csv` | `year,doy,hour,fof2`, jam dalam **WIB (= UT + 7)**, 0..23 |

Tiap file: 17.520 baris (2014 dan 2018, masing-masing 8.760 jam).

Catatan waktu: baris `2014,1,0` pada file WIB dihitung pada 17:00 UT tanggal 31 Desember 2013.

## Menghitung ulang di Windows

1. Ekstrak ZIP ke folder biasa, misalnya `C:\iri_smd` (hindari folder yang dilindungi seperti `C:\Program Files`).
2. Pasang Python 3 dari python.org (centang **Add python.exe to PATH**). Tidak perlu paket tambahan.
3. Buka CMD di folder itu dan ketik `python iri_smd.py`.
   Untuk satu versi saja: `python iri_smd.py iri2026`.
4. Hasil muncul di `hasil\`. Proses memakan beberapa menit.

Executable `iri_batch.exe` tidak disertakan di repository ini. Bangun executable secara lokal
mengikuti langkah di bawah. Windows SmartScreen atau antivirus mungkin memperingatkan file `.exe`
yang tidak bertanda tangan.

## Membangun `iri_batch.exe` sendiri (opsional, tetap native Windows)

1. Pasang MSYS2 dari msys2.org, buka **MSYS2 UCRT64**, jalankan:
   `pacman -S --needed mingw-w64-ucrt-x86_64-gcc-fortran`
2. Di jendela itu, pindah ke folder paket (`cd /c/iri_smd`), lalu:
   ```
   gfortran -cpp -O2 -w -o iri2020/iri_batch.exe iri_batch.F90 sumber/iri2020/*.for
   gfortran -cpp -DIRI2026 -O2 -w -o iri2026/iri_batch.exe iri_batch.F90 sumber/iri2026/*.for
   ```
   Kalau `iri_batch.exe` hasil build ini dijalankan dari CMD biasa dan muncul error DLL,
   tambahkan `-static` pada perintah gfortran di atas.

## Metode dan keterangan

- Model: kode Fortran dari `github.com/space-physics/iri2020` dan `github.com/xnchu/iri2026`
  (IRI-2020 dan IRI-2026 dengan tambalan kecil dari pembuat wrapper), saklar `JF` persis
  seperti `iri_driver.f90` masing-masing repo. File indeks `apf107.dat` dan `ig_rz.dat`
  yang dipakai adalah yang ada di repo tersebut.
- Kolom `fof2` = `OARR(100)` = `foF2` pada wrapper Python (MHz). Ini nilai model **sebelum**
  koreksi badai geomagnetik; inilah yang cocok dengan contoh data Anda.
- IRI-2020 dan IRI-2026 memberi foF2 yang hampir identik untuk titik ini (selisih maksimum
  sekitar 0,0006 MHz); model foF2 tidak berubah antar versi.
- Validasi: kasus uji bawaan repo (13 Des 2015 10 UT, 65,1 N, 147,5 W) menghasilkan NmF2 dan hmF2
  yang sama dengan nilai acuan repo.
- IRI memberi rata-rata bulanan (klimatologi), bukan nilai pengamatan harian.

## Sitasi dan lisensi

Kode IRI mengikuti lisensi IRI (`sumber\LICENSE-IRI.txt`), wrapper berlisensi MIT.
Sebutkan IRI Working Group dan kutip: Bilitza dkk. (2022), Reviews of Geophysics, 60,
e2022RG000792, doi:10.1029/2022RG000792, serta rilis IRI-2026 (irimodel.org/IRI-2026/).
Sebutkan juga saklar JF non-default bila ada.
