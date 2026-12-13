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

class CoordinatorShell extends StatefulWidget {
  const CoordinatorShell({super.key});

  @override
  State<CoordinatorShell> createState() => _CoordinatorShellState();
}

class _CoordinatorShellState extends State<CoordinatorShell> {
  int _index = 0;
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

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final user = auth.user!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _index == 0
              ? (user.society?.name ?? 'Coordinator Console')
              : 'Coordinator Profile',
        ),
      ),
      body: TactileBackground(
        child: _index == 0 ? _buildEventsTab() : _buildProfileTab(auth),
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
            icon: Icon(Icons.badge_outlined),
            selectedIcon: Icon(Icons.badge_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildEventsTab() {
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
          : _events.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(22),
              children: const [
                TactileCard(
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_available_rounded,
                        size: 44,
                        color: AppColors.sageTeal,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No Society Events Published',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tap "New Event" below to publish your first campus event.',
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
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 88),
              itemCount: _events.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, idx) {
                final ev = _events[idx];
                return TactileCard(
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
                              color: AppColors.mistLight.withValues(alpha: 0.7),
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
                          Text(
                            'Tap to manage attendees, broadcast, Q&A & QR Scan',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepSlate,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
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
            ],
          ),
        ),
        const SizedBox(height: 18),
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
