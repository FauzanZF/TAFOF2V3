! iri_batch.F90 -- driver batch IRI-2020 / IRI-2026 untuk foF2 jam-jaman.
!
! Dikompilasi bersama kode Fortran dari repo:
!   IRI-2020: https://github.com/space-physics/iri2020   (src/iri2020/src/*.for)
!   IRI-2026: https://github.com/xnchu/iri2026           (src/iri2026/src/*.for)
! Saklar JF di bawah disalin persis dari iri_driver.f90 milik masing-masing repo.
!
! Pakai:  iri_batch  masukan.txt  keluaran.txt  [lintang bujur]
!   masukan : satu baris per waktu UT -> "tahun bulan tanggal jam_UT"
!   keluaran: "tahun bulan tanggal jam_UT NmF2(m^-3) hmF2(km) foF2_model(MHz)"
!             NmF2 sudah dengan koreksi badai (jf(26)=.true., standar IRI)
!             foF2_model = OARR(100) = foF2 sebelum koreksi badai
!
! Lokasi bawaan Sumedang (koordinat geografis): LAT -6.91, LON 107.83.
! Program harus dijalankan di folder yang berisi file data IRI (ccir*.asc,
! ursi*.asc, mcsat*.dat, dgrf*/igrf*.dat, apf107.dat, ig_rz.dat, ...).

program iri_batch
  implicit none

  real               :: glat = -6.91      ! Sumedang (bisa diganti lewat argumen 3 dan 4)
  real               :: glon = 107.83
  integer, parameter :: jmag = 0           ! 0 = koordinat geografis

  logical :: jf(50)
  real    :: oarr(100), outf(20,1000)
  real    :: hut
  integer :: iy, mm, dd, mmdd, ios, uin, uout, n
  character(len=1024) :: infile, outfile, arg

  if (command_argument_count() /= 2 .and. command_argument_count() /= 4) then
    write(*,*) 'Pemakaian: iri_batch masukan.txt keluaran.txt [lintang bujur]'
    write(*,*) 'Tanpa lintang/bujur dipakai Sumedang: -6.91 107.83'
    stop 1
  end if
  call get_command_argument(1, infile)
  call get_command_argument(2, outfile)
  if (command_argument_count() == 4) then
    call get_command_argument(3, arg); read(arg, *) glat
    call get_command_argument(4, arg); read(arg, *) glon
  end if

  open(newunit=uin,  file=trim(infile),  status='old',     action='read',  iostat=ios)
  if (ios /= 0) then
    write(*,*) 'Gagal membuka masukan: ', trim(infile)
    stop 2
  end if
  open(newunit=uout, file=trim(outfile), status='replace', action='write', iostat=ios)
  if (ios /= 0) then
    write(*,*) 'Gagal membuat keluaran: ', trim(outfile)
    stop 3
  end if

  ! baca file indeks (ig_rz.dat, apf107.dat) sekali saja, seperti iri_driver.f90
  call read_ig_rz
  call readapf107

  n = 0
  do
    read(uin, *, iostat=ios) iy, mm, dd, hut
    if (ios /= 0) exit

    call set_jf(jf)
    mmdd = mm*100 + dd
    outf = 0.0
    oarr = 0.0

    ! DHOUR + 25 -> jam dinyatakan dalam UT. Rentang tinggi 100-110 km sudah
    ! cukup: NmF2/hmF2/foF2 tidak bergantung pada rentang tinggi profil.
    call IRI_SUB(jf, jmag, glat, glon, iy, mmdd, hut + 25., &
                 100., 110., 10., outf, oarr)

    write(uout, '(I5,1X,I2,1X,I2,1X,F5.1,1X,ES15.7,1X,F9.2,1X,F13.8)') &
          iy, mm, dd, hut, oarr(1), oarr(2), oarr(100)

    n = n + 1
    if (mod(n, 2000) == 0) write(*,'(A,I8)') 'selesai baris: ', n
  end do

  close(uin)
  close(uout)
  write(*,'(A,I8,A)') 'Selesai: ', n, ' baris.'

contains

  subroutine set_jf(jf)
    logical, intent(out) :: jf(50)
    jf = .true.
#ifdef IRI2026
    ! ---- salinan dari iri_driver.f90 (xnchu/iri2026) ----
    jf(4:6)   = .false.   ! B0,B1 ABT-2009; foF2 URSI; Ni RBV-2010 & TBT-2015
    jf(22:23) = .false.   ! ion dalam m^-3; Te topside TBPS-2026
    jf(30)    = .false.
    jf(33)    = .false.
    jf(34)    = .false.   ! pesan mati
    jf(35)    = .false.
    jf(39:40) = .false.
    jf(47)    = .false.
#else
    ! ---- salinan dari iri_driver.f90 (space-physics/iri2020) ----
    jf(4:6)   = .false.   ! B0,B1 ABT-2009; foF2 URSI; Ni RBV-2010 & TBT-2015
    jf(22:23) = .false.
    jf(30)    = .false.
    jf(33)    = .false.
    jf(34)    = .false.   ! pesan mati
    jf(35)    = .false.
    jf(39:40) = .false.
    jf(47)    = .false.
#endif
    ! jf(26) (model badai foF2) tetap .true. = standar IRI.
  end subroutine set_jf

end program iri_batch
