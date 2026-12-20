import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/api_service.dart';
import '../../core/app_theme.dart';
import '../../models/event_model.dart';
import '../../widgets/tactile_widgets.dart';
import 'create_event_screen.dart';
import 'qr_scanner_screen.dart';

class CoordinatorEventManageScreen extends StatefulWidget {
  final EventModel initialEvent;

  const CoordinatorEventManageScreen({super.key, required this.initialEvent});

  @override
  State<CoordinatorEventManageScreen> createState() =>
      _CoordinatorEventManageScreenState();
}

class _CoordinatorEventManageScreenState
    extends State<CoordinatorEventManageScreen> {
  late EventModel _event;
  List _attendees = [];
  bool _loading = true;
  bool _broadcastBusy = false;

  final _broadcastFormKey = GlobalKey<FormState>();
  final _broadcastTitleCtrl = TextEditingController();
  final _broadcastMsgCtrl = TextEditingController();
  final _attendeeSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _event = widget.initialEvent;
    _loadAll();
  }

  @override
  void dispose() {
    _broadcastTitleCtrl.dispose();
    _broadcastMsgCtrl.dispose();
    _attendeeSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.dio.get('/events/${_event.id}'),
        ApiService.dio.get('/events/${_event.id}/attendees'),
      ]);

      final eventPayload =
          results[0].data['event'] ??
          results[0].data['data'] ??
          results[0].data;
      final attendeeList =
          (results[1].data['attendees'] ??
                  results[1].data['rsvps'] ??
                  results[1].data['data'] ??
                  [])
              as List;

      final parsedAttendees = [];
      for (final item in attendeeList) {
        if (item is Map) {
          parsedAttendees.add(item);
        }
      }

      if (mounted) {
        setState(() {
          if (eventPayload is Map) {
            _event = EventModel.fromJson(
              Map<String, dynamic>.from(eventPayload),
            );
          }
          _attendees = parsedAttendees;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        _showSnack(ApiService.extractError(e), isError: true);
      }
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.deepSlate,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _sendBroadcast() async {
    if (!_broadcastFormKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _broadcastBusy = true);
    try {
      await ApiService.dio.post(
        '/events/${_event.id}/updates',
        data: {
          'title': _broadcastTitleCtrl.text.trim(),
          'message': _broadcastMsgCtrl.text.trim(),
        },
      );
      _broadcastTitleCtrl.clear();
      _broadcastMsgCtrl.clear();
      _showSnack('Update broadcast sent to registered students.');
      await _loadAll();
    } catch (e) {
      _showSnack(ApiService.extractError(e), isError: true);
    } finally {
      if (mounted) {
        setState(() => _broadcastBusy = false);
      }
    }
  }

  Future<void> _openReplyDialog(EventQuestionModel q) async {
    final formKey = GlobalKey<FormState>();
    final replyCtrl = TextEditingController(text: q.answer ?? '');

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reply to Student'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                q.question,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepSlate,
                ),
              ),
              const SizedBox(height: 12),
              TactileTextField(
                controller: replyCtrl,
                label: 'Official Answer',
                hint: 'Write a clear reply...',
                icon: Icons.reply_rounded,
                maxLines: 3,
                validator: (val) {
                  final v = (val ?? '').trim();
                  if (v.length < 2) {
                    return 'Answer must be at least 2 characters.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.sageTeal,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) {
                return;
              }
              try {
                await ApiService.dio.patch(
                  '/events/${_event.id}/questions/${q.id}',
                  data: {'answer': replyCtrl.text.trim()},
                );
                if (ctx.mounted) {
                  Navigator.pop(ctx, true);
                }
              } catch (e) {
                _showSnack(ApiService.extractError(e), isError: true);
              }
            },
            child: const Text('Post Reply'),
          ),
        ],
      ),
    );

    replyCtrl.dispose();
    if (submitted == true) {
      _showSnack('Answer posted.');
      await _loadAll();
    }
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Event?'),
        content: const Text(
          'This will permanently remove the event and its RSVPs.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (ok != true) {
      return;
    }

    try {
      await ApiService.dio.delete('/events/${_event.id}');
      if (mounted) {
        _showSnack('Event deleted.');
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showSnack(ApiService.extractError(e), isError: true);
    }
  }

  Future<void> _launchScanner() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QrScannerScreen(eventId: _event.id, eventTitle: _event.title),
      ),
    );
    _loadAll();
  }

  Future<void> _openEditEvent() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateEventScreen(existingEvent: _event),
      ),
    );
    if (updated == true) {
      _loadAll();
    }
  }

  List get _filteredAttendees {
    final q = _attendeeSearchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      return _attendees;
    }
    return _attendees.where((a) {
      final user = a['user'] ?? a['student'];
      final name = user is Map
          ? (user['fullName'] ?? '').toString().toLowerCase()
          : '';
      final roll = user is Map
          ? (user['rollNumber'] ?? '').toString().toLowerCase()
          : '';
      final ticket = (a['ticketCode'] ?? a['qrCode'] ?? '')
          .toString()
          .toLowerCase();
      return name.contains(q) || roll.contains(q) || ticket.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final attendedCount = _attendees
        .where(
          (a) => (a['status'] ?? '').toString().toUpperCase() == 'ATTENDED',
        )
        .length;
    final goingCount = _attendees
        .where((a) => (a['status'] ?? '').toString().toUpperCase() == 'GOING')
        .length;
    final waitCount = _attendees
        .where(
          (a) => (a['status'] ?? '').toString().toUpperCase() == 'WAITLISTED',
        )
        .length;
    final filteredAttendees = _filteredAttendees;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_event.title, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(
              tooltip: 'Edit Event',
              icon: const Icon(Icons.edit_outlined),
              onPressed: _openEditEvent,
            ),
            IconButton(
              tooltip: 'Open QR Scanner',
              icon: const Icon(Icons.qr_code_scanner_rounded),
              onPressed: _launchScanner,
            ),
            IconButton(
              tooltip: 'Delete Event',
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.danger,
              ),
              onPressed: _confirmDelete,
            ),
          ],
          bottom: const TabBar(
            labelColor: AppColors.darkSlate,
            unselectedLabelColor: AppColors.deepSlate,
            indicatorColor: AppColors.sageTeal,
            tabs: [
              Tab(text: 'Attendees'),
              Tab(text: 'Broadcast'),
              Tab(text: 'Q&A'),
            ],
          ),
        ),
        body: TactileBackground(
          child: TabBarView(
            children: [
              // TAB 1: ATTENDEES & QR SCANNER
              RefreshIndicator(
                color: AppColors.deepSlate,
                onRefresh: _loadAll,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TactileButton(
                      label: 'Launch Live QR Gate Scanner',
                      icon: Icons.qr_code_scanner_rounded,
                      onPressed: _launchScanner,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _StatPill(
                            label: 'GOING',
                            count: goingCount,
                            color: AppColors.sageTeal,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatPill(
                            label: 'CHECKED IN',
                            count: attendedCount,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatPill(
                            label: 'WAITLIST',
                            count: waitCount,
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.deepSlate,
                          ),
                        ),
                      )
                    else if (_attendees.isEmpty)
                      const TactileCard(
                        child: Center(
                          child: Text(
                            'No student registrations yet.',
                            style: TextStyle(color: AppColors.deepSlate),
                          ),
                        ),
                      )
                    else ...[
                      TextField(
                        controller: _attendeeSearchCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText:
                              'Search attendee by name, roll no, or ticket...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.sageTeal,
                            size: 20,
                          ),
                          suffixIcon: _attendeeSearchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    _attendeeSearchCtrl.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.92),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.mistLight,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.sageTeal,
                              width: 1.8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (filteredAttendees.isEmpty)
                        const TactileCard(
                          child: Center(
                            child: Text(
                              'No matching attendees found.',
                              style: TextStyle(color: AppColors.deepSlate),
                            ),
                          ),
                        )
                      else
                        ...filteredAttendees.map((a) {
                          final user = a['user'] ?? a['student'];
                          final name = user is Map
                              ? (user['fullName'] ?? 'Student').toString()
                              : 'Student';
                          final roll = user is Map
                              ? (user['rollNumber'] ?? '').toString()
                              : '';
                          final status = (a['status'] ?? 'GOING')
                              .toString()
                              .toUpperCase();
                          final ticket = (a['ticketCode'] ?? a['qrCode'] ?? '')
                              .toString();
                          final color = status == 'ATTENDED'
                              ? AppColors.success
                              : status == 'WAITLISTED'
                              ? AppColors.warning
                              : AppColors.sageTeal;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TactileCard(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (roll.isNotEmpty ||
                                            ticket.isNotEmpty)
                                          Text(
                                            [roll, ticket]
                                                .where((s) => s.isNotEmpty)
                                                .join(' • '),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.deepSlate,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ],
                ),
              ),

              // TAB 2: BROADCAST LIVE UPDATES
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TactileCard(
                    child: Form(
                      key: _broadcastFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Send Announcement to Attendees',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          TactileTextField(
                            controller: _broadcastTitleCtrl,
                            label: 'Update Title',
                            hint: 'e.g., Venue Changed to Seminar Hall 2',
                            icon: Icons.campaign_outlined,
                            validator: (val) {
                              final v = (val ?? '').trim();
                              if (v.length < 2) {
                                return 'Title must be at least 2 characters.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TactileTextField(
                            controller: _broadcastMsgCtrl,
                            label: 'Message',
                            hint: 'Share timing, room, or checklist details...',
                            icon: Icons.message_outlined,
                            maxLines: 3,
                            validator: (val) {
                              final v = (val ?? '').trim();
                              if (v.length < 5) {
                                return 'Message must be at least 5 characters.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TactileButton(
                            label: 'Broadcast Update',
                            icon: Icons.send_rounded,
                            loading: _broadcastBusy,
                            onPressed: _sendBroadcast,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._event.updates.map(
                    (u) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TactileCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    u.title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.darkSlate,
                                    ),
                                  ),
                                ),
                                Text(
                                  DateFormat(
                                    'MMM d, h:mm a',
                                  ).format(u.createdAt.toLocal()),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.sageTeal,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              u.message,
                              style: const TextStyle(fontSize: 13.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // TAB 3: STUDENT Q&A REPLIES
              RefreshIndicator(
                color: AppColors.deepSlate,
                onRefresh: _loadAll,
                child: _event.questions.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(18),
                        children: const [
                          TactileCard(
                            child: Center(
                              child: Text(
                                'No student questions yet.',
                                style: TextStyle(color: AppColors.deepSlate),
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _event.questions.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, idx) {
                          final q = _event.questions[idx];
                          final hasReply =
                              q.answer != null && q.answer!.isNotEmpty;
                          return TactileCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      q.authorName,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.sageTeal,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      hasReply ? 'ANSWERED' : 'PENDING',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: hasReply
                                            ? AppColors.success
                                            : AppColors.warning,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  q.question,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (hasReply) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceCanvas,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text('Your Reply: ${q.answer}'),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: () => _openReplyDialog(q),
                                    icon: const Icon(
                                      Icons.reply_rounded,
                                      size: 17,
                                    ),
                                    label: Text(
                                      hasReply ? 'Edit Reply' : 'Answer',
                                    ),
                                  ),
                                ),
                              ],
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
}

class _StatPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatPill({
    required this.label,
    required this.count,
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
            count.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.deepSlate,
            ),
          ),
        ],
      ),
    );
  }
}
