import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/services.dart';
import '../models/queue_models.dart';
import '../widgets/screen_header.dart';
import '../widgets/ticket_chip.dart';

/// Dashboard petugas: pilih loket, panggil nomor, layani, selesai.
/// TODO(DB): loket sebaiknya otomatis dari akun petugas yang login.
class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  String _counterId = 't1';

  ButtonStyle get _filled => ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: const StadiumBorder(),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: Services.queue,
        builder: (context, _) {
          final q = Services.queue;
          final state = q.state;
          final counter = state.counterById(_counterId)!;
          final current = state.currentFor(_counterId);
          final waiting = state.waiting(counter.service);

          return Column(
            children: [
              const ScreenHeader(title: 'Dashboard Petugas'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final c in state.counters)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(c.name),
                                selected: c.id == _counterId,
                                selectedColor: AppColors.primary,
                                labelStyle: TextStyle(
                                  color: c.id == _counterId
                                      ? Colors.white
                                      : AppColors.ink,
                                ),
                                showCheckmark: false,
                                onSelected: (_) =>
                                    setState(() => _counterId = c.id),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _currentCard(counter, current),
                    const SizedBox(height: 16),
                    _actions(current, waiting.isNotEmpty),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        MiniStat(label: 'Menunggu', value: '${waiting.length}'),
                        const SizedBox(width: 10),
                        MiniStat(label: 'Selesai', value: '${state.doneCount}'),
                        const SizedBox(width: 10),
                        MiniStat(
                            label: 'Rata² tunggu',
                            value: '${state.avgWaitMinutes.round()} mnt'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text('Antrean ${counter.service.label} (${waiting.length})',
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    if (waiting.isEmpty)
                      const Text('Tidak ada nasabah yang menunggu.',
                          style: TextStyle(color: AppColors.muted))
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [for (final t in waiting) TicketChip(ticket: t)],
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _currentCard(Counter counter, Ticket? current) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Text(counter.name,
              style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(height: 4),
          Text(
            current?.number ?? '—',
            style: const TextStyle(
                color: Colors.white, fontSize: 64, fontWeight: FontWeight.w500),
          ),
          Text(
            current == null ? 'Loket siap memanggil' : current.status.label,
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _actions(Ticket? current, bool hasWaiting) {
    final queue = Services.queue;
    if (current == null) {
      return ElevatedButton.icon(
        style: _filled,
        onPressed: hasWaiting ? () => queue.callNext(_counterId) : null,
        icon: const Icon(Icons.campaign_outlined),
        label: const Text('Panggil berikutnya'),
      );
    }
    if (current.status == TicketStatus.called) {
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        children: [
          ElevatedButton(
            style: _filled,
            onPressed: () => queue.startServing(_counterId),
            child: const Text('Mulai layani'),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            ),
            onPressed: () => queue.recall(_counterId),
            icon: const Icon(Icons.replay),
            label: const Text('Panggil ulang'),
          ),
          TextButton(
            onPressed: () => queue.skip(_counterId),
            child: const Text('Lewati',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      );
    }
    return ElevatedButton.icon(
      style: _filled,
      onPressed: () => queue.finish(_counterId),
      icon: const Icon(Icons.check),
      label: const Text('Selesai'),
    );
  }
}
