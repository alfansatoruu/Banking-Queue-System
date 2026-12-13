# Digital Banking Queue System

1. `flutter create .`
2. `flutter pub get`
3. `flutter run`

Satu aplikasi memuat 3 peran lewat navigasi bawah:
Nasabah (ambil & pantau nomor), Petugas (dashboard loket), Monitor (layar kantor cabang).

Data disimpan di memori (hilang saat aplikasi ditutup). Untuk backend sungguhan,
buat implementasi baru dari `QueueRepository` (lib/data/queue_repository.dart)
lalu pasang di `lib/core/services.dart`.

## Preview Aplikasi

<p align="center">
  <img src="assets/images/Digital-Queue-Management-System-from-Modefin-612x1024.png"
       alt="Preview Sistem antrean digital untuk pelayanan kantor cabang."
       width="800">
</p>