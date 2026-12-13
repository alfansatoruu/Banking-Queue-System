import 'dart:async';

import '../models/queue_models.dart';
import 'queue_repository.dart';

/// Implementasi sementara: data hidup di memori dan berisi contoh antrean.
class InMemoryQueueRepository implements QueueRepository {
  final _stream = StreamController<QueueState>.broadcast();
  final List<Ticket> _tickets = [];
  final Map<ServiceType, int> _seq = {
    ServiceType.teller: 0,
    ServiceType.customerService: 0,
  };
  int _idSeq = 0;

  static const _counters = <Counter>[
    Counter(id: 't1', code: 'T1', name: 'Teller 1', service: ServiceType.teller),
    Counter(id: 't2', code: 'T2', name: 'Teller 2', service: ServiceType.teller),
    Counter(id: 't3', code: 'T3', name: 'Teller 3', service: ServiceType.teller),
    Counter(
        id: 'cs1',
        code: 'CS1',
        name: 'Customer Service 1',
        service: ServiceType.customerService),
    Counter(
        id: 'cs2',
        code: 'CS2',
        name: 'Customer Service 2',
        service: ServiceType.customerService),
  ];

  InMemoryQueueRepository({bool seed = true}) {
    if (seed) _seed();
  }

  @override
  QueueState get current =>
      QueueState(tickets: List.unmodifiable(_tickets), counters: _counters);

  @override
  Stream<QueueState> watch() => _stream.stream;

  void _emit() => _stream.add(current);

  Ticket _create(ServiceType s, DateTime at) {
    final seq = (_seq[s] ?? 0) + 1;
    _seq[s] = seq;
    final t = Ticket(
      id: 'T${++_idSeq}',
      service: s,
      sequence: seq,
      createdAt: at,
    );
    _tickets.add(t);
    return t;
  }

  Ticket _replace(Ticket old, Ticket updated) {
    final i = _tickets.indexWhere((t) => t.id == old.id);
    if (i != -1) _tickets[i] = updated;
    return updated;
  }

  Counter _counter(String id) => _counters.firstWhere((c) => c.id == id);

  void _seed() {
    final now = DateTime.now();
    Duration m(int x) => Duration(minutes: x);

    // Dua tiket teller selesai (untuk statistik).
    for (var i = 0; i < 2; i++) {
      final t = _create(ServiceType.teller, now.subtract(m(45 - i * 5)));
      _replace(
        t,
        t.copyWith(
          status: TicketStatus.done,
          counterId: 't1',
          calledAt: t.createdAt.add(m(3)),
          finishedAt: t.createdAt.add(m(7)),
        ),
      );
    }
    final cs0 = _create(ServiceType.customerService, now.subtract(m(40)));
    _replace(
      cs0,
      cs0.copyWith(
        status: TicketStatus.done,
        counterId: 'cs1',
        calledAt: cs0.createdAt.add(m(4)),
        finishedAt: cs0.createdAt.add(m(12)),
      ),
    );

    // Teller: satu dilayani, satu dipanggil, empat menunggu.
    final a3 = _create(ServiceType.teller, now.subtract(m(18)));
    _replace(a3,
        a3.copyWith(status: TicketStatus.serving, counterId: 't1', calledAt: a3.createdAt.add(m(5))));
    final a4 = _create(ServiceType.teller, now.subtract(m(14)));
    _replace(a4,
        a4.copyWith(status: TicketStatus.called, counterId: 't2', calledAt: now));
    for (var i = 0; i < 4; i++) {
      _create(ServiceType.teller, now.subtract(m(12 - i * 2)));
    }

    // Customer service: satu dilayani, tiga menunggu.
    final b2 = _create(ServiceType.customerService, now.subtract(m(20)));
    _replace(b2,
        b2.copyWith(status: TicketStatus.serving, counterId: 'cs1', calledAt: b2.createdAt.add(m(6))));
    for (var i = 0; i < 3; i++) {
      _create(ServiceType.customerService, now.subtract(m(9 - i * 2)));
    }
  }

  // ---------------- nasabah ----------------

  @override
  Future<Ticket> takeTicket(ServiceType service) async {
    final t = _create(service, DateTime.now());
    _emit();
    return t;
  }

  @override
  Future<void> cancel(String ticketId) async {
    final i = _tickets.indexWhere((t) => t.id == ticketId);
    if (i == -1 || _tickets[i].status != TicketStatus.waiting) return;
    _tickets[i] = _tickets[i]
        .copyWith(status: TicketStatus.skipped, finishedAt: DateTime.now());
    _emit();
  }

  // ---------------- petugas ----------------

  @override
  Future<Ticket?> callNext(String counterId) async {
    if (current.currentFor(counterId) != null) return null; // loket sibuk
    final next = current.waiting(_counter(counterId).service);
    if (next.isEmpty) return null;
    final t = _replace(
      next.first,
      next.first.copyWith(
        status: TicketStatus.called,
        counterId: counterId,
        calledAt: DateTime.now(),
      ),
    );
    _emit();
    return t;
  }

  @override
  Future<void> recall(String counterId) async {
    // Di backend: kirim ulang notifikasi push ke nasabah.
    _emit();
  }

  Future<void> _change(String counterId, TicketStatus status) async {
    final t = current.currentFor(counterId);
    if (t == null) return;
    final finished =
        status == TicketStatus.done || status == TicketStatus.skipped;
    _replace(
      t,
      t.copyWith(
        status: status,
        finishedAt: finished ? DateTime.now() : null,
      ),
    );
    _emit();
  }

  @override
  Future<void> startServing(String counterId) =>
      _change(counterId, TicketStatus.serving);

  @override
  Future<void> finish(String counterId) =>
      _change(counterId, TicketStatus.done);

  @override
  Future<void> skip(String counterId) =>
      _change(counterId, TicketStatus.skipped);
}
