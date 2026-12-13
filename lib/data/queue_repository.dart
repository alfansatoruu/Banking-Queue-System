import '../models/queue_models.dart';

/// KONTRAK data antrean. UI & controller hanya mengenal class ini.
///
/// Untuk backend sungguhan (Firestore / Supabase / REST + WebSocket):
///  - `watch()` -> stream realtime, supaya layar nasabah, petugas, dan monitor
///    di perangkat berbeda saling sinkron.
///  - nomor antrean (`sequence`) HARUS dibuat server (transaksi atomik),
///    jangan dari aplikasi, agar tidak ada nomor ganda.
///  - tentukan aturan reset nomor harian (tengah malam) di server.
abstract class QueueRepository {
  QueueState get current;
  Stream<QueueState> watch();

  Future<Ticket> takeTicket(ServiceType service);
  Future<void> cancel(String ticketId);

  // Operasi petugas, per loket.
  Future<Ticket?> callNext(String counterId);
  Future<void> recall(String counterId);
  Future<void> startServing(String counterId);
  Future<void> finish(String counterId);
  Future<void> skip(String counterId);
}
