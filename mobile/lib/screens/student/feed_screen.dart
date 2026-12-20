import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/api_service.dart';
import '../../core/app_theme.dart';
import '../../models/event_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/tactile_widgets.dart';
import 'event_detail_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _searchCtrl = TextEditingController();
  final List<String> _categories = const [
    'ALL',
    'WORKSHOP',
    'SEMINAR',
    'COMPETITION',
    'SPORTS',
    'NOTICE',
  ];

  String _selectedCategory = 'ALL';
  String _selectedDeptFilter = 'ALL'; // ALL | MY_DEPT | <departmentId>
  List<DepartmentModel> _departments = [];
  List<EventModel> _events = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    await Future.wait([_loadDepartments(), _loadEvents()]);
  }

  Future<void> _loadDepartments() async {
    try {
      final res = await ApiService.dio.get('/auth/departments');
      final raw = (res.data['departments'] ?? []) as List;
      final parsed = <DepartmentModel>[];
      for (final item in raw) {
        if (item is Map) {
          parsed.add(DepartmentModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      if (mounted) {
        setState(() => _departments = parsed);
      }
    } catch (_) {}
  }

  Future<void> _loadEvents() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.dio.get('/events');
      final rawList = (res.data['events'] ?? res.data['data'] ?? []) as List;
      final parsed = <EventModel>[];
      for (final item in rawList) {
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

  List<EventModel> _getFilteredEvents(String? myDeptId) {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _events.where((e) {
      final matchesCat =
          _selectedCategory == 'ALL' || e.category == _selectedCategory;

      bool matchesDept = true;
      if (_selectedDeptFilter == 'MY_DEPT' && myDeptId != null) {
        matchesDept = e.departmentId == null || e.departmentId == myDeptId;
      } else if (_selectedDeptFilter != 'ALL' &&
          _selectedDeptFilter != 'MY_DEPT') {
        matchesDept = e.departmentId == _selectedDeptFilter;
      }

      final matchesQuery =
          q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.venue.toLowerCase().contains(q) ||
          (e.societyName ?? '').toLowerCase().contains(q);

      return matchesCat && matchesDept && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppAuthProvider>().user;
    final myDeptId = user?.department?.id;
    final filtered = _getFilteredEvents(myDeptId);
    final pinned = filtered.where((e) => e.isPinned).toList();
    final regular = filtered.where((e) => !e.isPinned).toList();

    return Column(
      children: [
        // Search Input
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search events, societies, or venues...',
              hintStyle: TextStyle(
                color: AppColors.deepSlate.withValues(alpha: 0.55),
                fontSize: 13.5,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.sageTeal,
              ),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.92),
              contentPadding: const EdgeInsets.symmetric(vertical: 11),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.mistLight,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.sageTeal,
                  width: 2,
                ),
              ),
            ),
          ),
        ),

        // Department Filter Chips (M-04)
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _FilterChipPill(
                label: 'All Depts',
                selected: _selectedDeptFilter == 'ALL',
                onTap: () => setState(() => _selectedDeptFilter = 'ALL'),
              ),
              if (myDeptId != null) ...[
                const SizedBox(width: 8),
                _FilterChipPill(
                  label: 'My Dept (${user!.department!.code})',
                  selected: _selectedDeptFilter == 'MY_DEPT',
                  onTap: () => setState(() => _selectedDeptFilter = 'MY_DEPT'),
                ),
              ],
              ..._departments.map(
                (d) => Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _FilterChipPill(
                    label: d.code,
                    selected: _selectedDeptFilter == d.id,
                    onTap: () => setState(() => _selectedDeptFilter = d.id),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Category Filter Chips
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final cat = _categories[idx];
              final selected = cat == _selectedCategory;
              return _FilterChipPill(
                label: cat,
                selected: selected,
                accentColor: AppColors.sageTeal,
                onTap: () => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),

        const SizedBox(height: 10),

        // Main List
        Expanded(
          child: RefreshIndicator(
            color: AppColors.deepSlate,
            onRefresh: _loadEvents,
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.deepSlate,
                    ),
                  )
                : _error != null
                ? ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      TactileCard(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              size: 40,
                              color: AppColors.danger,
                            ),
                            const SizedBox(height: 10),
                            Text(_error!, textAlign: TextAlign.center),
                            const SizedBox(height: 14),
                            TactileButton(
                              label: 'Retry',
                              onPressed: _loadEvents,
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : filtered.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(24),
                    children: const [
                      TactileCard(
                        child: Column(
                          children: [
                            Icon(
                              Icons.event_busy_rounded,
                              size: 42,
                              color: AppColors.sageTeal,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'No Matching Campus Events',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Try clearing filters or pull down to refresh.',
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
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      if (pinned.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            'PINNED / URGENT NOTICES',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                              color: AppColors.deepSlate,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 168,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: pinned.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, idx) {
                              final ev = pinned[idx];
                              return SizedBox(
                                width: 285,
                                child: _PinnedCarouselCard(
                                  event: ev,
                                  onTap: () => _openDetail(ev),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (regular.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            'UPCOMING EVENTS',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                              color: AppColors.deepSlate,
                            ),
                          ),
                        ),
                        ...regular.map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _EventFeedCard(
                              event: e,
                              onTap: () => _openDetail(e),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _openDetail(EventModel event) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventDetailScreen(initialEvent: event)),
    );
    _loadEvents();
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color accentColor;

  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.accentColor = AppColors.deepSlate,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? accentColor : Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? accentColor : AppColors.mistLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppColors.deepSlate,
          ),
        ),
      ),
    );
  }
}

class _PinnedCarouselCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;

  const _PinnedCarouselCard({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.deepSlate, AppColors.darkSlate],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepSlate.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    'PINNED • ${event.category}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.push_pin_rounded,
                  size: 16,
                  color: AppColors.mistLight,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              event.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            Text(
              '${DateFormat('MMM d • h:mm a').format(event.startTime.toLocal())} • ${event.venue}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.mistLight,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventFeedCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;

  const _EventFeedCard({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TactileCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.mistLight.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  event.category,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkSlate,
                  ),
                ),
              ),
              if (event.departmentCode != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.deepSlate,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    event.departmentCode!,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (event.capacity > 0)
                Text(
                  '${event.rsvpCount}/${event.capacity} seats',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: event.isFull
                        ? AppColors.warning
                        : AppColors.sageTeal,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            event.title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.darkSlate,
            ),
          ),
          if (event.societyName != null) ...[
            const SizedBox(height: 4),
            Text(
              event.societyName!,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.sageTeal,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 15,
                color: AppColors.deepSlate,
              ),
              const SizedBox(width: 5),
              Text(
                DateFormat('MMM d • h:mm a').format(event.startTime.toLocal()),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.deepSlate,
                ),
              ),
              const SizedBox(width: 14),
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: AppColors.deepSlate,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  event.venue,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepSlate,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
