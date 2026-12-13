import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/services.dart';
import '../models/queue_models.dart';
import '../widgets/screen_header.dart';
import '../widgets/ticket_chip.dart';

/// Monitoring antrean: layar yang dipasang di ruang tunggu cabang
/// (juga berguna bagi supervisor).
/// TODO(DB): riwayat harian & laporan -> ambil dari server, bukan memori.
class MonitorScreen extends StatelessWidget {
  const MonitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: Services.queue,
        builder: (context, _) {
          final state = Services.queue.state;
          return Column(
            children: [
              const ScreenHeader(title: 'Monitoring Antrean'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Row(
                      children: [
                        MiniStat(label: 'Total', value: '${state.totalCount}'),
                        const SizedBox(width: 10),
                        MiniStat(
                            label: 'Menunggu', value: '${state.waitingCount}'),
                        const SizedBox(width: 10),
                        MiniStat(label: 'Selesai', value: '${state.doneCount}'),
                        const SizedBox(width: 10),
                        MiniStat(
                            label: 'Rata² tunggu',
                            value: '${state.avgWaitMinutes.round()}m'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Sedang dipanggil',
                        style:
                            TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.25,
                      children: [
                        for (final c in state.counters)
                          _CounterBoard(
                              counter: c, ticket: state.currentFor(c.id)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    for (final s in ServiceType.values) ...[
                      Text('Berikutnya • ${s.label}',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      _nextList(state.waiting(s)),
                      const SizedBox(height: 18),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _nextList(List<Ticket> list) {
    if (list.isEmpty) {
      return const Text('Tidak ada antrean.',
          style: TextStyle(color: AppColors.muted));
    }
    final shown = list.take(12).toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final t in shown) TicketChip(ticket: t),
        if (list.length > shown.length)
          Text('+${list.length - shown.length} lagi',
              style: const TextStyle(color: AppColors.muted)),
      ],
    );
  }
}

class _CounterBoard extends StatelessWidget {
  final Counter counter;
  final Ticket? ticket;
  const _CounterBoard({required this.counter, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final busy = ticket != null;
    final calling = ticket?.status == TicketStatus.called;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: busy ? AppColors.primary : AppColors.mint,
        borderRadius: BorderRadius.circular(18),
        border: calling ? Border.all(color: AppColors.warn, width: 3) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(counter.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: busy ? Colors.white : AppColors.primaryDark,
                  fontWeight: FontWeight.w500)),
          Center(
            child: Text(
              ticket?.number ?? '—',
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w600,
                color: busy ? Colors.white : AppColors.muted,
              ),
            ),
          ),
          Text(
            ticket?.status.label ?? 'Tersedia',
            style: TextStyle(
                fontSize: 12, color: busy ? Colors.white : AppColors.muted),
          ),
        ],
      ),
    );
  }
}
