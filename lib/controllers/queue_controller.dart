import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/queue_repository.dart';
import '../models/queue_models.dart';

/// Penghubung UI <-> repository. Tidak peduli data dari memori atau database.
class QueueController extends ChangeNotifier {
  final QueueRepository _repo;
  late final StreamSubscription<QueueState> _sub;
  late QueueState _state;

  String? _myTicketId;
  bool reminderOn = false;

  QueueController(this._repo) {
    _state = _repo.current;
    _sub = _repo.watch().listen((s) {
      _state = s;
      notifyListeners();
    });
  }

  QueueState get state => _state;

  // ---------- nasabah ----------

  Ticket? get myTicket => _myTicketId == null ? null : _state.byId(_myTicketId!);

  Future<void> takeTicket(ServiceType service) async {
    final t = await _repo.takeTicket(service);
    _myTicketId = t.id;
    reminderOn = false;
    notifyListeners();
  }

  Future<void> cancelMyTicket() async {
    final t = myTicket;
    if (t != null) await _repo.cancel(t.id);
  }

  void toggleReminder() {
    reminderOn = !reminderOn;
    notifyListeners();
    // TODO: kirim notifikasi lokal/push saat sisa antrean <= 2
    // (flutter_local_notifications / Firebase Cloud Messaging).
  }

  // ---------- petugas ----------

  Future<void> callNext(String counterId) async {
    final t = await _repo.callNext(counterId);
    if (t != null) _announce();
  }

  Future<void> recall(String counterId) async {
    await _repo.recall(counterId);
    _announce();
  }

  Future<void> startServing(String counterId) => _repo.startServing(counterId);
  Future<void> finish(String counterId) => _repo.finish(counterId);
  Future<void> skip(String counterId) => _repo.skip(counterId);

  /// Pemanggilan: bunyi + getar.
  /// TODO: untuk suara "Nomor antrean A 0 0 4, silakan ke Teller 2",
  /// tambahkan paket `flutter_tts` dan ucapkan teksnya di sini.
  void _announce() {
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
