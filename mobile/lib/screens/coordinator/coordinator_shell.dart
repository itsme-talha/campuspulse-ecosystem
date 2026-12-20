import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/api_service.dart';
import '../../core/app_theme.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/tactile_widgets.dart';
import 'coordinator_event_manage_screen.dart';
import 'create_event_screen.dart';
import 'qr_scanner_screen.dart';

class CoordinatorShell extends StatefulWidget {
  const CoordinatorShell({super.key});

  @override
  State<CoordinatorShell> createState() => _CoordinatorShellState();
}

class _CoordinatorShellState extends State<CoordinatorShell> {
  int _index = 0;
  String _statusFilter = 'ALL'; // ALL | UPCOMING | COMPLETED | CANCELLED
  List<EventModel> _events = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMyEvents();
  }

  Future<void> _loadMyEvents() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.dio.get('/events/my/coordinator');
      final raw = (res.data['events'] ?? res.data['data'] ?? []) as List;
      final parsed = <EventModel>[];
      for (final item in raw) {
        if (item is Map) {
          parsed.add(EventModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      if (mounted) {
        setState(() {
          _events = parsed;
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

  Future<void> _openCreateEvent() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CreateEventScreen()),
    );
    if (created == true) {
      _loadMyEvents();
    }
  }

  Future<void> _openManage(EventModel event) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CoordinatorEventManageScreen(initialEvent: event),
      ),
    );
    _loadMyEvents();
  }

  List<EventModel> get _filteredEvents {
    if (_statusFilter == 'ALL') {
      return _events;
    }
    if (_statusFilter == 'UPCOMING') {
      return _events
          .where((e) => e.status == 'UPCOMING' || e.status == 'ONGOING')
          .toList();
    }
    return _events.where((e) => e.status == _statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final user = auth.user!;

    final titles = [
      user.society?.name ?? 'Coordinator Console',
      'QR Gate Check-In',
      'Coordinator Profile',
    ];

    return Scaffold(
      appBar: AppBar(title: Text(titles[_index])),
      body: TactileBackground(
        child: _index == 0
            ? _buildEventsTab()
            : _index == 1
            ? _buildScanPickerTab()
            : _buildProfileTab(auth),
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.deepSlate,
              foregroundColor: Colors.white,
              onPressed: _openCreateEvent,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'New Event',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFFF7FBFB),
        indicatorColor: AppColors.mistLight,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'My Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner_rounded),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.badge_outlined),
            selectedIcon: Icon(Icons.badge_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildEventsTab() {
    final totalRsvps = _events.fold<int>(0, (sum, e) => sum + e.rsvpCount);
    final activeEvents = _events
        .where((e) => e.status == 'UPCOMING' || e.status == 'ONGOING')
        .length;
    final filtered = _filteredEvents;

    return RefreshIndicator(
      color: AppColors.deepSlate,
      onRefresh: _loadMyEvents,
      child: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.deepSlate),
            )
          : _error != null
          ? ListView(
              padding: const EdgeInsets.all(22),
              children: [
                TactileCard(
                  child: Column(
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      TactileButton(label: 'Retry', onPressed: _loadMyEvents),
                    ],
                  ),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
              children: [
                // KPI Summary Row (M-11)
                Row(
                  children: [
                    Expanded(
                      child: _KpiTile(
                        label: 'ACTIVE',
                        value: activeEvents.toString(),
                        color: AppColors.sageTeal,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _KpiTile(
                        label: 'TOTAL EVENTS',
                        value: _events.length.toString(),
                        color: AppColors.deepSlate,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _KpiTile(
                        label: 'TOTAL RSVPS',
                        value: totalRsvps.toString(),
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Status Filter Pills
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['ALL', 'UPCOMING', 'COMPLETED', 'CANCELLED'].map(
                      (status) {
                        final selected = _statusFilter == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _statusFilter = status),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 140),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.deepSlate
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.deepSlate
                                      : AppColors.mistLight,
                                ),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.deepSlate,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ).toList(),
                  ),
                ),
                const SizedBox(height: 14),

                if (filtered.isEmpty)
                  const TactileCard(
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_available_rounded,
                          size: 42,
                          color: AppColors.sageTeal,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'No Events In This View',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tap "New Event" below to publish a society event.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.deepSlate,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...filtered.map(
                    (ev) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TactileCard(
                        onTap: () => _openManage(ev),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.mistLight.withValues(
                                      alpha: 0.7,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    ev.category,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (ev.status != 'UPCOMING') ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ev.status == 'CANCELLED'
                                          ? AppColors.danger
                                          : AppColors.deepSlate,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      ev.status,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                Text(
                                  ev.capacity > 0
                                      ? '${ev.rsvpCount}/${ev.capacity} RSVPs'
                                      : '${ev.rsvpCount} RSVPs',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.sageTeal,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              ev.title,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkSlate,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${DateFormat('MMM d • h:mm a').format(ev.startTime.toLocal())} • ${ev.venue}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.deepSlate,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Row(
                              children: [
                                Icon(
                                  Icons.qr_code_scanner_rounded,
                                  size: 16,
                                  color: AppColors.deepSlate,
                                ),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Manage attendees, updates, Q&A & QR Scan',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.deepSlate,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildScanPickerTab() {
    final scannable = _events.where((e) => e.status != 'CANCELLED').toList();

    return RefreshIndicator(
      color: AppColors.deepSlate,
      onRefresh: _loadMyEvents,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const TactileCard(
            child: Row(
              children: [
                Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 32,
                  color: AppColors.sageTeal,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Event For Gate Check-In',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Tap any society event below to launch the live camera QR scanner.',
                        style: TextStyle(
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
          const SizedBox(height: 14),
          if (scannable.isEmpty)
            const TactileCard(
              child: Center(
                child: Text(
                  'Publish an event first to start scanning student QR passes.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.deepSlate),
                ),
              ),
            )
          else
            ...scannable.map(
              (ev) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TactileCard(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QrScannerScreen(
                          eventId: ev.id,
                          eventTitle: ev.title,
                        ),
                      ),
                    );
                    _loadMyEvents();
                  },
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ev.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${DateFormat('MMM d • h:mm a').format(ev.startTime.toLocal())} • ${ev.rsvpCount} RSVPs',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.deepSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.camera_alt_rounded,
                        color: AppColors.sageTeal,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileTab(AppAuthProvider auth) {
    final user = auth.user!;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        TactileCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.fullName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user.email,
                style: const TextStyle(color: AppColors.deepSlate),
              ),
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Role: ${user.role}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Assigned Society: ${user.society?.name ?? 'Unassigned'}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Account Status: ${user.isActive ? 'ACTIVE' : 'SUSPENDED'}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TactileButton(
          label: 'Send Password Reset Email',
          icon: Icons.lock_reset_rounded,
          color: AppColors.deepSlate,
          onPressed: () async {
            final err = await auth.sendPasswordReset(user.email);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    err ?? 'Password reset link sent to ${user.email}',
                  ),
                  backgroundColor: err != null
                      ? AppColors.danger
                      : AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        ),
        const SizedBox(height: 12),
        TactileButton(
          label: 'Sign Out',
          icon: Icons.logout_rounded,
          color: AppColors.danger,
          onPressed: () => auth.logout(),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return TactileCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      borderRadius: 14,
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: AppColors.deepSlate,
            ),
          ),
        ],
      ),
    );
  }
}
