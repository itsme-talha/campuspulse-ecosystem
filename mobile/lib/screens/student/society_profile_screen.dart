import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/api_service.dart';
import '../../core/app_theme.dart';
import '../../models/event_model.dart';
import '../../models/society_model.dart';
import '../../widgets/tactile_widgets.dart';
import 'event_detail_screen.dart';

class SocietyProfileScreen extends StatefulWidget {
  final String societyId;
  final SocietyModel? initialSociety;

  const SocietyProfileScreen({
    super.key,
    required this.societyId,
    this.initialSociety,
  });

  @override
  State<SocietyProfileScreen> createState() => _SocietyProfileScreenState();
}

class _SocietyProfileScreenState extends State<SocietyProfileScreen> {
  SocietyModel? _society;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _society = widget.initialSociety;
    _loadSociety();
  }

  Future<void> _loadSociety() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.dio.get('/societies/${widget.societyId}');
      final data = res.data['society'] ?? res.data['data'] ?? res.data;
      if (data is Map && mounted) {
        setState(() {
          _society = SocietyModel.fromJson(Map<String, dynamic>.from(data));
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = ApiService.extractError(e);
          _loading = false;
        });
      }
    }
  }

  Future<void> _openEvent(EventModel event) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(initialEvent: event),
      ),
    );
    _loadSociety();
  }

  @override
  Widget build(BuildContext context) {
    final s = _society;

    return Scaffold(
      appBar: AppBar(title: Text(s?.name ?? 'Society Profile')),
      body: TactileBackground(
        child: RefreshIndicator(
          color: AppColors.deepSlate,
          onRefresh: _loadSociety,
          child: _loading && s == null
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepSlate),
                )
              : _error != null && s == null
              ? ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    TactileCard(
                      child: Column(
                        children: [
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          TactileButton(
                            label: 'Retry',
                            onPressed: _loadSociety,
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                  children: [
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: LinearProgressIndicator(
                          color: AppColors.sageTeal,
                        ),
                      ),
                    if (s != null) ...[
                      TactileCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _SocietyAvatar(
                                  name: s.name,
                                  logoUrl: s.logoUrl,
                                  size: 56,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              s.name,
                                              style: const TextStyle(
                                                fontSize: 19,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.darkSlate,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.verified_rounded,
                                            size: 18,
                                            color: AppColors.sageTeal,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.mistLight.withValues(
                                            alpha: 0.7,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          s.departmentCode != null
                                              ? '${s.departmentCode} Department'
                                              : 'University-Wide Society',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.darkSlate,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              s.description.isNotEmpty
                                  ? s.description
                                  : 'Official student society on CampusPulse.',
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.5,
                                color: AppColors.darkSlate,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                _MiniStat(
                                  icon: Icons.event_rounded,
                                  label: '${s.eventsCount} Events',
                                ),
                                const SizedBox(width: 14),
                                _MiniStat(
                                  icon: Icons.badge_outlined,
                                  label:
                                      '${s.coordinators.isNotEmpty ? s.coordinators.length : s.coordinatorsCount} Coordinators',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (s.coordinators.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        const Text(
                          'SOCIETY COORDINATORS',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: AppColors.deepSlate,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...s.coordinators.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: TactileCard(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: AppColors.deepSlate,
                                    child: Text(
                                      c.fullName.isNotEmpty
                                          ? c.fullName[0].toUpperCase()
                                          : 'C',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          c.fullName,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          c.email,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.deepSlate,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      const Text(
                        'HOSTED EVENTS',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                          color: AppColors.deepSlate,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (s.events.isEmpty)
                        const TactileCard(
                          child: Center(
                            child: Text(
                              'No events published by this society yet.',
                              style: TextStyle(color: AppColors.deepSlate),
                            ),
                          ),
                        )
                      else
                        ...s.events.map(
                          (ev) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TactileCard(
                              onTap: () => _openEvent(ev),
                              padding: const EdgeInsets.all(15),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ev.category,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.sageTeal,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          ev.title,
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${DateFormat('MMM d • h:mm a').format(ev.startTime.toLocal())} • ${ev.venue}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.deepSlate,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _SocietyAvatar extends StatelessWidget {
  final String name;
  final String? logoUrl;
  final double size;

  const _SocietyAvatar({required this.name, this.logoUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    final hasLogo = logoUrl != null && logoUrl!.trim().isNotEmpty;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColors.deepSlate,
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: hasLogo
          ? Image.network(
              logoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _fallbackText(),
            )
          : _fallbackText(),
    );
  }

  Widget _fallbackText() {
    return Text(
      name.isNotEmpty ? name[0].toUpperCase() : 'S',
      style: TextStyle(
        color: Colors.white,
        fontSize: size * 0.42,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.sageTeal),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.deepSlate,
          ),
        ),
      ],
    );
  }
}