import 'package:flutter/material.dart';

enum ServiceType { teller, customerService }

extension ServiceTypeX on ServiceType {
  String get label =>
      this == ServiceType.teller ? 'Teller' : 'Customer Service';
  String get prefix => this == ServiceType.teller ? 'A' : 'B';
  String get hint => this == ServiceType.teller
      ? 'Setor, tarik, dan transfer tunai'
      : 'Buka rekening, kartu, dan keluhan';
  IconData get icon => this == ServiceType.teller
      ? Icons.payments_outlined
      : Icons.support_agent;
}

enum TicketStatus { waiting, called, serving, done, skipped }

extension TicketStatusX on TicketStatus {
  bool get isActive =>
      this == TicketStatus.waiting ||
      this == TicketStatus.called ||
      this == TicketStatus.serving;

  String get label {
    switch (this) {
      case TicketStatus.waiting:
        return 'Menunggu';
      case TicketStatus.called:
        return 'Dipanggil';
      case TicketStatus.serving:
        return 'Dilayani';
      case TicketStatus.done:
        return 'Selesai';
      case TicketStatus.skipped:
        return 'Dilewati';
    }
  }
}

class Ticket {
  final String id;
  final ServiceType service;
  final int sequence;
  final DateTime createdAt;
  final TicketStatus status;
  final String? counterId;
  final DateTime? calledAt;
  final DateTime? finishedAt;

  const Ticket({
    required this.id,
    required this.service,
    required this.sequence,
    required this.createdAt,
    this.status = TicketStatus.waiting,
    this.counterId,
    this.calledAt,
    this.finishedAt,
  });

  /// Contoh: A012 (teller) atau B003 (customer service).
  String get number => '${service.prefix}${sequence.toString().padLeft(3, '0')}';

  Ticket copyWith({
    TicketStatus? status,
    String? counterId,
    DateTime? calledAt,
    DateTime? finishedAt,
  }) =>
      Ticket(
        id: id,
        service: service,
        sequence: sequence,
        createdAt: createdAt,
        status: status ?? this.status,
        counterId: counterId ?? this.counterId,
        calledAt: calledAt ?? this.calledAt,
        finishedAt: finishedAt ?? this.finishedAt,
      );

  // TODO(DB): tambahkan fromJson / toJson.
}

class Counter {
  final String id;
  final String code; // singkat, tampil di kotak "Loket"
  final String name;
  final ServiceType service;

  const Counter({
    required this.id,
    required this.code,
    required this.name,
    required this.service,
  });
}

/// Potret seluruh antrean pada satu waktu.
class QueueState {
  static const avgServiceMinutes = 3;

  final List<Ticket> tickets;
  final List<Counter> counters;

  const QueueState({required this.tickets, required this.counters});

  Ticket? byId(String id) {
    for (final t in tickets) {
      if (t.id == id) return t;
    }
    return null;
  }

  Counter? counterById(String? id) {
    if (id == null) return null;
    for (final c in counters) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Ticket> waiting(ServiceType s) {
    final list = tickets
        .where((t) => t.service == s && t.status == TicketStatus.waiting)
        .toList();
    list.sort((a, b) => a.sequence.compareTo(b.sequence));
    return list;
  }

  /// Tiket yang sedang dipanggil/dilayani di sebuah loket.
  Ticket? currentFor(String counterId) {
    for (final t in tickets) {
      if (t.counterId == counterId &&
          (t.status == TicketStatus.called ||
              t.status == TicketStatus.serving)) {
        return t;
      }
    }
    return null;
  }

  int ahead(Ticket t) => tickets
      .where((x) =>
          x.service == t.service &&
          x.status == TicketStatus.waiting &&
          x.sequence < t.sequence)
      .length;

  int estimatedWait(Ticket t) {
    final n = counters.where((c) => c.service == t.service).length;
    if (n == 0) return 0;
    return (ahead(t) / n).ceil() * avgServiceMinutes;
  }

  int get totalCount => tickets.length;
  int get waitingCount =>
      tickets.where((t) => t.status == TicketStatus.waiting).length;
  int get doneCount =>
      tickets.where((t) => t.status == TicketStatus.done).length;

  /// Rata-rata menit dari ambil nomor sampai dipanggil.
  double get avgWaitMinutes {
    final called = tickets.where((t) => t.calledAt != null).toList();
    if (called.isEmpty) return 0;
    final seconds = called
        .map((t) => t.calledAt!.difference(t.createdAt).inSeconds)
        .reduce((a, b) => a + b);
    return seconds / called.length / 60;
  }
}
