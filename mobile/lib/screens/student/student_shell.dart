import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_service.dart';
import '../../core/app_theme.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/tactile_widgets.dart';
import 'event_detail_screen.dart';
import 'feed_screen.dart';
import 'my_tickets_screen.dart';
import 'societies_screen.dart';

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _index = 0;

  static const _titles = [
    'CampusPulse Explore',
    'My Hub',
    'Campus Societies',
    'Student Profile',
  ];

  Future<void> _openNotifications() async {
    final items = [];
    try {
      final res = await ApiService.dio.get('/users/me/notifications');
      final raw = (res.data['notifications'] ?? res.data['data'] ?? []) as List;
      for (final item in raw) {
        if (item is Map) {
          items.add(item);
        }
      }
    } catch (_) {}

    if (!mounted) {
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        margin: const EdgeInsets.all(14),
        height: MediaQuery.of(context).size.height * 0.6,
        child: TactileCard(
          child: Column(
            children: [
              Row(
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      await ApiService.dio.patch(
                        '/users/me/notifications/read-all',
                      );
                      if (mounted) {
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Mark All Read'),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: items.isEmpty
                    ? const Center(
                        child: Text(
                          'No notifications yet.',
                          style: TextStyle(color: AppColors.deepSlate),
                        ),
                      )
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const Divider(height: 12),
                        itemBuilder: (_, i) {
                          final n = items[i];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.notifications_active_outlined,
                              color: AppColors.sageTeal,
                            ),
                            title: Text(
                              (n['title'] ?? 'CampusPulse').toString(),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              (n['body'] ?? n['message'] ?? '').toString(),
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = const [
      FeedScreen(),
      _MyHubTab(),
      SocietiesScreen(),
      _StudentProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: _openNotifications,
          ),
        ],
      ),
      body: TactileBackground(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFFF7FBFB),
        indicatorColor: AppColors.mistLight,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number_rounded),
            label: 'My Hub',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_2_outlined),
            selectedIcon: Icon(Icons.groups_2_rounded),
            label: 'Societies',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _MyHubTab extends StatelessWidget {
  const _MyHubTab();

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            labelColor: AppColors.darkSlate,
            unselectedLabelColor: AppColors.deepSlate,
            indicatorColor: AppColors.sageTeal,
            tabs: [
              Tab(text: 'My RSVPs & Passes'),
              Tab(text: 'Bookmarked'),
            ],
          ),
          Expanded(
            child: TabBarView(children: [MyTicketsScreen(), _SavedEventsTab()]),
          ),
        ],
      ),
    );
  }
}

class _SavedEventsTab extends StatefulWidget {
  const _SavedEventsTab();

  @override
  State<_SavedEventsTab> createState() => _SavedEventsTabState();
}

class _SavedEventsTabState extends State<_SavedEventsTab> {
  List<EventModel> _saved = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.dio.get('/users/me/bookmarks');
      final raw = (res.data['bookmarks'] ?? res.data['data'] ?? []) as List;
      final events = <EventModel>[];
      for (final item in raw) {
        if (item is Map) {
          final ev = item['event'] is Map
              ? Map<String, dynamic>.from(item['event'] as Map)
              : Map<String, dynamic>.from(item);
          events.add(EventModel.fromJson(ev));
        }
      }
      if (mounted) {
        setState(() {
          _saved = events;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.deepSlate,
      onRefresh: _loadSaved,
      child: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.deepSlate),
            )
          : _saved.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(22),
              children: const [
                TactileCard(
                  child: Column(
                    children: [
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 40,
                        color: AppColors.sageTeal,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'No Saved Events',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Bookmark events you want to revisit later.',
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
              itemCount: _saved.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, idx) {
                final ev = _saved[idx];
                return TactileCard(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventDetailScreen(initialEvent: ev),
                      ),
                    );
                    _loadSaved();
                  },
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.bookmark_rounded,
                        color: AppColors.sageTeal,
                      ),
                      const SizedBox(width: 12),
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
                              ev.venue,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.deepSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _StudentProfileTab extends StatelessWidget {
  const _StudentProfileTab();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final user = auth.user!;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        TactileCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.deepSlate,
                    child: Text(
                      user.fullName.isNotEmpty
                          ? user.fullName[0].toUpperCase()
                          : 'S',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          user.email,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.deepSlate,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 10),
              _ProfileRow(label: 'Role', value: user.role),
              _ProfileRow(
                label: 'Roll Number',
                value: user.rollNumber ?? 'Not set',
              ),
              _ProfileRow(
                label: 'Department',
                value: user.department != null
                    ? '${user.department!.code} — ${user.department!.name}'
                    : 'Not set',
              ),
              _ProfileRow(
                label: 'Semester',
                value: user.semester != null
                    ? 'Semester ${user.semester}'
                    : 'Not set',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        TactileButton(
          label: 'Sign Out',
          icon: Icons.logout_rounded,
          color: AppColors.danger,
          onPressed: () {
            ScaffoldMessenger.of(context).clearSnackBars();
            auth.logout();
          },
        ),
      ],
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.deepSlate,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.darkSlate,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
