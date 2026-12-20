import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/api_service.dart';
import '../../core/app_theme.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/tactile_widgets.dart';
import 'society_profile_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel initialEvent;

  const EventDetailScreen({super.key, required this.initialEvent});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late EventModel _event;
  bool _loading = true;
  bool _rsvpBusy = false;
  bool _bookmarkBusy = false;
  bool _questionBusy = false;

  final _questionFormKey = GlobalKey<FormState>();
  final _questionCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _event = widget.initialEvent;
    _fetchDetails();
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchDetails() async {
    try {
      final res = await ApiService.dio.get('/events/${_event.id}');
      final data = res.data['event'] ?? res.data['data'] ?? res.data;
      if (data is Map<String, dynamic> && mounted) {
        setState(() {
          _event = EventModel.fromJson(data);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : AppColors.deepSlate,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleRsvp() async {
    setState(() => _rsvpBusy = true);
    try {
      final res = await ApiService.dio.post('/events/${_event.id}/rsvp');
      final msg = res.data['message']?.toString() ?? 'Registration confirmed!';
      _showSnack(msg);
      await _fetchDetails();
    } catch (e) {
      _showSnack(ApiService.extractError(e), isError: true);
    } finally {
      if (mounted) {
        setState(() => _rsvpBusy = false);
      }
    }
  }

  Future<void> _handleCancelRsvp() async {
    setState(() => _rsvpBusy = true);
    try {
      await ApiService.dio.delete('/events/${_event.id}/rsvp');
      _showSnack('RSVP cancelled. Next waitlisted student will be promoted.');
      await _fetchDetails();
    } catch (e) {
      _showSnack(ApiService.extractError(e), isError: true);
    } finally {
      if (mounted) {
        setState(() => _rsvpBusy = false);
      }
    }
  }

  Future<void> _toggleBookmark() async {
    setState(() => _bookmarkBusy = true);
    try {
      await ApiService.dio.post('/events/${_event.id}/bookmark');
      await _fetchDetails();
      _showSnack(
        _event.isBookmarked ? 'Saved to bookmarks.' : 'Removed from bookmarks.',
      );
    } catch (e) {
      _showSnack(ApiService.extractError(e), isError: true);
    } finally {
      if (mounted) {
        setState(() => _bookmarkBusy = false);
      }
    }
  }

  Future<void> _submitQuestion() async {
    if (!_questionFormKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _questionBusy = true);
    try {
      await ApiService.dio.post(
        '/events/${_event.id}/questions',
        data: {'question': _questionCtrl.text.trim()},
      );
      _questionCtrl.clear();
      _showSnack('Question posted to event coordinator.');
      await _fetchDetails();
    } catch (e) {
      _showSnack(ApiService.extractError(e), isError: true);
    } finally {
      if (mounted) {
        setState(() => _questionBusy = false);
      }
    }
  }

  void _openQrPassSheet(RsvpModel rsvp) {
    final user = context.read<AppAuthProvider>().user;
    final code = rsvp.ticketCode ?? rsvp.id;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        child: TactileCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.mistLight,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'DIGITAL EVENT ENTRY PASS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: AppColors.sageTeal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _event.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkSlate,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.mistLight, width: 2),
                ),
                child: QrImageView(
                  data: code,
                  version: QrVersions.auto,
                  size: 195,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppColors.darkSlate,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.darkSlate,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCanvas,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  code,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: AppColors.deepSlate,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '${user?.fullName ?? 'Student'} • ${user?.rollNumber ?? ''}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkSlate,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${DateFormat('EEE, MMM d • h:mm a').format(_event.startTime.toLocal())} • ${_event.venue}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.deepSlate,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rsvp = _event.myRsvp;
    final dateFmt = DateFormat('EEE, MMM d, yyyy • h:mm a');
    final progress = _event.capacity > 0
        ? (_event.rsvpCount / _event.capacity).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            onPressed: _bookmarkBusy ? null : _toggleBookmark,
            icon: Icon(
              _event.isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: _event.isBookmarked
                  ? AppColors.sageTeal
                  : AppColors.deepSlate,
            ),
          ),
        ],
      ),
      body: TactileBackground(
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColors.deepSlate,
            onRefresh: _fetchDetails,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              children: [
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(color: AppColors.sageTeal),
                  ),

                // Main Event Hero Card
                TactileCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_event.bannerUrl != null &&
                          _event.bannerUrl!.trim().isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            _event.bannerUrl!,
                            height: 170,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _BadgeChip(
                            label: _event.category,
                            bg: AppColors.mistLight.withValues(alpha: 0.65),
                            fg: AppColors.darkSlate,
                          ),
                          if (_event.isPinned)
                            const _BadgeChip(
                              label: 'PINNED NOTICE',
                              bg: AppColors.warning,
                              fg: Colors.white,
                            ),
                          if (_event.departmentCode != null)
                            _BadgeChip(
                              label: _event.departmentCode!,
                              bg: AppColors.deepSlate,
                              fg: Colors.white,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _event.title,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkSlate,
                        ),
                      ),
                      if (_event.societyName != null) ...[
                        const SizedBox(height: 6),
                        InkWell(
                          onTap:
                              _event.societyId != null &&
                                  _event.societyId!.isNotEmpty
                              ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SocietyProfileScreen(
                                      societyId: _event.societyId!,
                                    ),
                                  ),
                                )
                              : null,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Hosted by ${_event.societyName}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.sageTeal,
                                ),
                              ),
                              if (_event.societyId != null &&
                                  _event.societyId!.isNotEmpty) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.open_in_new_rounded,
                                  size: 14,
                                  color: AppColors.sageTeal,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      _InfoRow(
                        icon: Icons.calendar_today_rounded,
                        text: dateFmt.format(_event.startTime.toLocal()),
                      ),
                      const SizedBox(height: 8),
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        text: _event.venue,
                      ),
                      if (_event.capacity > 0) ...[
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Seats Filled: ${_event.rsvpCount} / ${_event.capacity}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepSlate,
                              ),
                            ),
                            Text(
                              _event.isFull
                                  ? 'Waitlist Active'
                                  : '${_event.seatsLeft} left',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _event.isFull
                                    ? AppColors.warning
                                    : AppColors.success,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: AppColors.mistLight.withValues(
                              alpha: 0.45,
                            ),
                            color: _event.isFull
                                ? AppColors.warning
                                : AppColors.sageTeal,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        _event.description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.darkSlate,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Atomic RSVP / Ticket Action Section
                TactileCard(child: _buildRsvpSection(rsvp)),

                // Live Broadcast Updates
                if (_event.updates.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'ORGANIZER UPDATES',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                      color: AppColors.deepSlate,
                    ),
                  ),
                  const SizedBox(height: 8),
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
                                const Icon(
                                  Icons.campaign_rounded,
                                  size: 18,
                                  color: AppColors.sageTeal,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  DateFormat(
                                    'MMM d, h:mm a',
                                  ).format(u.createdAt.toLocal()),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepSlate,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              u.message,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.darkSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],

                // Student Q&A Section
                const SizedBox(height: 18),
                const Text(
                  'EVENT Q&A',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: AppColors.deepSlate,
                  ),
                ),
                const SizedBox(height: 8),
                TactileCard(
                  child: Form(
                    key: _questionFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TactileTextField(
                          controller: _questionCtrl,
                          label: 'Ask the Coordinator',
                          hint: 'e.g., Do we need to bring laptops?',
                          icon: Icons.help_outline_rounded,
                          maxLines: 2,
                          validator: (val) {
                            final v = (val ?? '').trim();
                            if (v.isEmpty) {
                              return 'Please type your question first.';
                            }
                            if (v.length < 6) {
                              return 'Question must be at least 6 characters.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TactileButton(
                          label: 'Post Question',
                          icon: Icons.send_rounded,
                          loading: _questionBusy,
                          onPressed: _submitQuestion,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_event.questions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No questions asked yet. Be the first to ask!',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.deepSlate,
                      ),
                    ),
                  )
                else
                  ..._event.questions.map(
                    (q) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TactileCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              q.authorName,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.sageTeal,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              q.question,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkSlate,
                              ),
                            ),
                            if (q.answer != null && q.answer!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceCanvas,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Coordinator: ${q.answer}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.deepSlate,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRsvpSection(RsvpModel? rsvp) {
    if (rsvp == null || rsvp.status == 'CANCELLED') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _event.isFull ? 'Event at Full Capacity' : 'Reserve Your Seat',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.darkSlate,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _event.isFull
                ? 'Join the FIFO waitlist to get auto-promoted if a seat opens up.'
                : 'Instant atomic seat locking with your scannable QR entry pass.',
            style: const TextStyle(fontSize: 12.5, color: AppColors.deepSlate),
          ),
          const SizedBox(height: 14),
          TactileButton(
            label: _event.isFull ? 'Join Waitlist' : 'Confirm RSVP',
            icon: _event.isFull
                ? Icons.hourglass_top_rounded
                : Icons.confirmation_number_outlined,
            color: _event.isFull ? AppColors.warning : AppColors.sageTeal,
            loading: _rsvpBusy,
            onPressed: _handleRsvp,
          ),
        ],
      );
    }

    if (rsvp.status == 'ATTENDED') {
      return Row(
        children: [
          const Icon(
            Icons.verified_rounded,
            color: AppColors.success,
            size: 28,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Checked In Successfully',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
                Text(
                  'Your attendance has been recorded at the venue.',
                  style: TextStyle(fontSize: 12, color: AppColors.deepSlate),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (rsvp.status == 'WAITLISTED') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Waitlisted${rsvp.waitlistPosition != null ? ' (#${rsvp.waitlistPosition})' : ''}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.warning,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'You will be promoted automatically when a confirmed student cancels.',
            style: TextStyle(fontSize: 12.5, color: AppColors.deepSlate),
          ),
          const SizedBox(height: 14),
          TactileButton(
            label: 'Leave Waitlist',
            icon: Icons.close_rounded,
            color: AppColors.danger,
            loading: _rsvpBusy,
            onPressed: _handleCancelRsvp,
          ),
        ],
      );
    }

    // Confirmed GOING
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 20,
            ),
            SizedBox(width: 6),
            Text(
              'Seat Confirmed (GOING)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TactileButton(
          label: 'Show Digital QR Pass',
          icon: Icons.qr_code_2_rounded,
          onPressed: () => _openQrPassSheet(rsvp),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: _rsvpBusy ? null : _handleCancelRsvp,
            child: Text(
              _rsvpBusy ? 'Cancelling...' : 'Cancel RSVP',
              style: const TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _BadgeChip({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.sageTeal),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.deepSlate,
            ),
          ),
        ),
      ],
    );
  }
}
