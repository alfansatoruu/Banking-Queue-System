import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/services.dart';
import '../models/queue_models.dart';
import '../widgets/pill_button.dart';
import '../widgets/queue_illustration.dart';
import '../widgets/screen_header.dart';
import '../widgets/stat_box.dart';

/// Sisi nasabah: pilih layanan -> ambil nomor -> pantau antrean virtual.
class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  ServiceType _selected = ServiceType.teller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: Services.queue,
        builder: (context, _) {
          final q = Services.queue;
          final t = q.myTicket;
          final active = t != null && t.status.isActive;
          return Column(
            children: [
              const ScreenHeader(title: 'Antrean Digital'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: active ? _ticketView(t!) : _takeView(t),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------
  // Belum punya nomor aktif
  // ------------------------------------------------------------
  Widget _takeView(Ticket? last) {
    final state = Services.queue.state;
    return Column(
      children: [
        if (last != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              last.status == TicketStatus.done
                  ? 'Nomor ${last.number} selesai dilayani. Terima kasih!'
                  : 'Nomor ${last.number} tidak aktif lagi.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.primaryDark),
            ),
          ),
        const SizedBox(height: 8),
        const Text('Selamat datang,',
            style: TextStyle(fontSize: 22, color: AppColors.ink)),
        const Text('Ambil Nomor Antrean',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 32, color: AppColors.primary, height: 1.2)),
        const SizedBox(height: 16),
        const QueueIllustration(),
        const SizedBox(height: 16),
        for (final s in ServiceType.values) ...[
          _ServiceCard(
            service: s,
            selected: _selected == s,
            waiting: state.waiting(s).length,
            waitMinutes: (state.waiting(s).length /
                        state.counters.where((c) => c.service == s).length)
                    .ceil() *
                QueueState.avgServiceMinutes,
            onTap: () => setState(() => _selected = s),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 12),
        PillButton(
          label: 'Ambil Nomor',
          icon: Icons.confirmation_number_outlined,
          onTap: () => Services.queue.takeTicket(_selected),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // Punya nomor aktif -> tampilan "Virtual Queue"
  // ------------------------------------------------------------
  Widget _ticketView(Ticket t) {
    final queue = Services.queue;
    final state = queue.state;
    final counter = state.counterById(t.counterId);
    final called = t.status != TicketStatus.waiting;

    return Column(
      children: [
        const SizedBox(height: 8),
        Text(called ? 'Giliran Anda!' : 'Anda sekarang di',
            style: const TextStyle(fontSize: 24, color: AppColors.ink)),
        Text(
          called ? 'Menuju ${counter?.name ?? ''}' : 'Antrean Virtual',
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 34, color: AppColors.primary, height: 1.2),
        ),
        const SizedBox(height: 16),
        const QueueIllustration(),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StatBox(label: 'Nomor', value: t.number),
            const SizedBox(width: 24),
            StatBox(label: 'Loket', value: counter?.code ?? '-'),
          ],
        ),
        const SizedBox(height: 20),
        if (t.status == TicketStatus.waiting) ...[
          Text(
            'Di depan Anda ${state.ahead(t)} orang  •  estimasi ${state.estimatedWait(t)} menit',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          PillButton(
            label: queue.reminderOn ? 'Pengingat aktif' : 'Ingatkan saya',
            icon: queue.reminderOn
                ? Icons.notifications_active
                : Icons.notifications_none,
            onTap: () {
              queue.toggleReminder();
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text(queue.reminderOn
                      ? 'Kami akan mengingatkan saat giliran Anda dekat'
                      : 'Pengingat dimatikan'),
                  duration: const Duration(seconds: 2),
                ));
            },
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => queue.cancelMyTicket(),
            child: const Text('Batalkan antrean',
                style: TextStyle(color: AppColors.danger)),
          ),
        ] else
          Text(
            t.status == TicketStatus.called
                ? 'Silakan menuju ${counter?.name ?? 'loket'} sekarang.'
                : 'Anda sedang dilayani.',
            style: const TextStyle(
                color: AppColors.primaryDark, fontWeight: FontWeight.w500),
          ),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final ServiceType service;
  final bool selected;
  final int waiting;
  final int waitMinutes;
  final VoidCallback onTap;

  const _ServiceCard({
    required this.service,
    required this.selected,
    required this.waiting,
    required this.waitMinutes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.mint : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFE0E0E0),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(service.icon, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.label,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w600)),
                  Text(service.hint,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$waiting',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary)),
                Text('±$waitMinutes mnt',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
