import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/api_service.dart';
import '../../core/app_theme.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/tactile_widgets.dart';

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  List<RsvpModel> _rsvps = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.dio.get('/users/me/rsvps');
      final list = (res.data['rsvps'] ?? res.data['data'] ?? []) as List;
      final parsed = <RsvpModel>[];
      for (final item in list) {
        if (item is Map) {
          final rsvp = RsvpModel.fromJson(Map<String, dynamic>.from(item));
          if (rsvp.status != 'CANCELLED') {
            parsed.add(rsvp);
          }
        }
      }
      if (mounted) {
        setState(() {
          _rsvps = parsed;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showQrPass(RsvpModel rsvp) {
    final user = context.read<AppAuthProvider>().user;
    final code = rsvp.ticketCode ?? rsvp.id;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        child: TactileCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'CAMPUSPULSE ENTRY PASS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColors.sageTeal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                rsvp.event?.title ?? 'Campus Event',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkSlate,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.mistLight, width: 2),
                ),
                child: QrImageView(
                  data: code,
                  version: QrVersions.auto,
                  size: 200,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                code,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: AppColors.deepSlate,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${user?.fullName ?? ''} • ${user?.rollNumber ?? ''}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.deepSlate,
      onRefresh: _loadTickets,
      child: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.deepSlate),
            )
          : _rsvps.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(22),
              children: const [
                TactileCard(
                  child: Column(
                    children: [
                      Icon(
                        Icons.confirmation_number_outlined,
                        size: 42,
                        color: AppColors.sageTeal,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No Event Tickets Yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'RSVP to any campus event from the Feed to generate your QR pass.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.deepSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: _rsvps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, idx) {
                final r = _rsvps[idx];
                final ev = r.event;
                final isGoing = r.status == 'GOING';
                final isAttended = r.status == 'ATTENDED';
                final statusColor = isAttended
                    ? AppColors.success
                    : isGoing
                    ? AppColors.sageTeal
                    : AppColors.warning;

                return TactileCard(
                  onTap: isGoing || isAttended ? () => _showQrPass(r) : null,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          isGoing || isAttended
                              ? Icons.qr_code_2_rounded
                              : Icons.hourglass_bottom_rounded,
                          color: statusColor,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ev?.title ?? 'Campus Event',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkSlate,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (ev != null)
                              Text(
                                '${DateFormat('MMM d • h:mm a').format(ev.startTime.toLocal())} • ${ev.venue}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.deepSlate,
                                ),
                              ),
                            const SizedBox(height: 6),
                            Text(
                              r.status == 'WAITLISTED' &&
                                      r.waitlistPosition != null
                                  ? 'WAITLISTED (#${r.waitlistPosition})'
                                  : r.status,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isGoing || isAttended)
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.deepSlate,
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
