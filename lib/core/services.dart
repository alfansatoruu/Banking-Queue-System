import '../controllers/queue_controller.dart';
import '../data/in_memory_queue_repository.dart';
import '../data/queue_repository.dart';

/// ============================================================
/// TITIK GANTI DATA
/// ============================================================
/// Semua layar membaca data lewat `Services.queue`.
/// Saat memakai database/backend, cukup ganti satu baris di init():
///
///   repository = FirestoreQueueRepository();   // atau ApiQueueRepository()
///
/// TODO(DB): login petugas.
///   Buat `AuthRepository` (email/PIN petugas + peran), lalu batasi tab
///   "Petugas" dan "Monitor" hanya untuk akun berperan staff/admin.
class Services {
  Services._();

  static late QueueRepository repository;
  static late QueueController queue;

  static void init() {
    repository = InMemoryQueueRepository(); // TODO(DB): ganti implementasi
    queue = QueueController(repository);
  }
}
