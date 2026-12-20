import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/api_service.dart';
import '../../core/app_theme.dart';
import '../../models/event_model.dart';
import '../../models/user_model.dart';
import '../../widgets/tactile_widgets.dart';

class CreateEventScreen extends StatefulWidget {
  final EventModel? existingEvent;

  const CreateEventScreen({super.key, this.existingEvent});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _venueCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController();
  final _bannerCtrl = TextEditingController();

  final List<String> _categories = const [
    'WORKSHOP',
    'SEMINAR',
    'COMPETITION',
    'SPORTS',
    'NOTICE',
  ];

  final List<String> _statuses = const [
    'UPCOMING',
    'ONGOING',
    'COMPLETED',
    'CANCELLED',
  ];

  String _category = 'WORKSHOP';
  String _status = 'UPCOMING';
  String? _departmentId;
  List<DepartmentModel> _departments = [];

  late DateTime _eventDate;
  late DateTime _endDate;
  late DateTime _rsvpDeadline;

  bool _submitting = false;
  String? _scheduleError;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEvent;
    if (existing != null) {
      _titleCtrl.text = existing.title;
      _descCtrl.text = existing.description;
      _venueCtrl.text = existing.venue;
      if (existing.capacity > 0) {
        _capacityCtrl.text = existing.capacity.toString();
      }
      if (existing.bannerUrl != null && existing.bannerUrl!.isNotEmpty) {
        _bannerCtrl.text = existing.bannerUrl!;
      }
      if (_categories.contains(existing.category)) {
        _category = existing.category;
      }
      if (_statuses.contains(existing.status)) {
        _status = existing.status;
      }
      _departmentId = existing.departmentId;
      _eventDate = existing.startTime.toLocal();
      _endDate =
          existing.endTime?.toLocal() ??
          _eventDate.add(const Duration(hours: 2));
      _rsvpDeadline =
          existing.rsvpDeadline?.toLocal() ??
          _eventDate.subtract(const Duration(hours: 6));
    } else {
      final tomorrow = DateTime.now().add(const Duration(days: 2));
      _eventDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 10, 0);
      _endDate = _eventDate.add(const Duration(hours: 2));
      _rsvpDeadline = _eventDate.subtract(const Duration(hours: 12));
    }
    _loadDepartments();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _venueCtrl.dispose();
    _capacityCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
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

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final first = DateTime.now().subtract(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? DateTime.now() : initial,
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) {
      return null;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) {
      return null;
    }

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  bool _validateSchedule() {
    if (_isEditing) {
      return true;
    }
    if (!_endDate.isAfter(_eventDate)) {
      setState(
        () => _scheduleError = 'End time must be after event start time.',
      );
      return false;
    }
    if (_rsvpDeadline.isAfter(_eventDate)) {
      setState(() {
        _scheduleError = 'RSVP deadline must be before or at event start time.';
      });
      return false;
    }
    setState(() => _scheduleError = null);
    return true;
  }

  Future<void> _submit() async {
    final formOk = _formKey.currentState!.validate();
    final scheduleOk = _validateSchedule();
    if (!formOk || !scheduleOk) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    try {
      final capText = _capacityCtrl.text.trim();
      final bannerText = _bannerCtrl.text.trim();

      if (_isEditing) {
        final patchPayload = <String, dynamic>{
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'venue': _venueCtrl.text.trim(),
          'status': _status,
          'max_capacity': capText.isEmpty ? null : int.parse(capText),
          'banner_url': bannerText.isEmpty ? null : bannerText,
        };
        await ApiService.dio.patch(
          '/events/${widget.existingEvent!.id}',
          data: patchPayload,
        );
      } else {
        final createPayload = <String, dynamic>{
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'category': _category,
          'department_id': _departmentId,
          'venue': _venueCtrl.text.trim(),
          'event_date': _eventDate.toUtc().toIso8601String(),
          'end_date': _endDate.toUtc().toIso8601String(),
          'rsvp_deadline': _rsvpDeadline.toUtc().toIso8601String(),
          'max_capacity': capText.isEmpty ? null : int.parse(capText),
          'banner_url': bannerText.isEmpty ? null : bannerText,
        };
        await ApiService.dio.post('/events', data: createPayload);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Event updated successfully!'
                  : 'Event published to CampusPulse Feed!',
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ApiService.extractError(e)),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('EEE, MMM d • h:mm a');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Event' : 'Publish New Event'),
      ),
      body: TactileBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: TactileCard(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TactileTextField(
                      controller: _titleCtrl,
                      label: 'Event Title',
                      hint: 'e.g., Flutter Mobile Architecture Workshop',
                      icon: Icons.title_rounded,
                      validator: (val) {
                        final v = (val ?? '').trim();
                        if (v.length < 4) {
                          return 'Title must be at least 4 characters.';
                        }
                        if (v.length > 150) {
                          return 'Title must be under 150 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TactileTextField(
                      controller: _descCtrl,
                      label: 'Description',
                      hint: 'Agenda, speakers, prerequisites...',
                      icon: Icons.description_outlined,
                      maxLines: 3,
                      validator: (val) {
                        final v = (val ?? '').trim();
                        if (v.length < 10) {
                          return 'Description must be at least 10 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    if (_isEditing) ...[
                      const Text(
                        'EVENT STATUS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppColors.deepSlate,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _status,
                        isExpanded: true,
                        decoration: _dropdownDecoration(),
                        items: _statuses
                            .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _status = val);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                    ] else ...[
                      const Text(
                        'CATEGORY',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppColors.deepSlate,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        isExpanded: true,
                        decoration: _dropdownDecoration(),
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _category = val);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'TARGET DEPARTMENT (OPTIONAL)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppColors.deepSlate,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String?>(
                        initialValue: _departmentId,
                        isExpanded: true,
                        decoration: _dropdownDecoration(),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Departments (Campus-Wide)'),
                          ),
                          ..._departments.map(
                            (d) => DropdownMenuItem<String?>(
                              value: d.id,
                              child: Text('${d.code} — ${d.name}'),
                            ),
                          ),
                        ],
                        onChanged: (val) => setState(() => _departmentId = val),
                      ),
                      const SizedBox(height: 14),
                    ],
                    TactileTextField(
                      controller: _venueCtrl,
                      label: 'Venue / Room',
                      hint: 'e.g., Main Auditorium, Block B',
                      icon: Icons.location_on_outlined,
                      validator: (val) {
                        final v = (val ?? '').trim();
                        if (v.length < 2) {
                          return 'Venue is required.';
                        }
                        return null;
                      },
                    ),
                    if (!_isEditing) ...[
                      const SizedBox(height: 16),
                      _DateTile(
                        label: 'EVENT START',
                        value: fmt.format(_eventDate),
                        onTap: () async {
                          final picked = await _pickDateTime(_eventDate);
                          if (picked != null) {
                            setState(() {
                              _eventDate = picked;
                              if (!_endDate.isAfter(_eventDate)) {
                                _endDate = _eventDate.add(
                                  const Duration(hours: 2),
                                );
                              }
                              if (_rsvpDeadline.isAfter(_eventDate)) {
                                _rsvpDeadline = _eventDate.subtract(
                                  const Duration(hours: 6),
                                );
                              }
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      _DateTile(
                        label: 'EVENT END',
                        value: fmt.format(_endDate),
                        onTap: () async {
                          final picked = await _pickDateTime(_endDate);
                          if (picked != null) {
                            setState(() => _endDate = picked);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      _DateTile(
                        label: 'RSVP DEADLINE',
                        value: fmt.format(_rsvpDeadline),
                        onTap: () async {
                          final picked = await _pickDateTime(_rsvpDeadline);
                          if (picked != null) {
                            setState(() => _rsvpDeadline = picked);
                          }
                        },
                      ),
                      if (_scheduleError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _scheduleError!,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 14),
                    TactileTextField(
                      controller: _capacityCtrl,
                      label: 'Max Seat Capacity (Optional)',
                      hint: 'e.g., 100 (leave blank for unlimited)',
                      icon: Icons.groups_outlined,
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        final v = (val ?? '').trim();
                        if (v.isEmpty) {
                          return null;
                        }
                        final n = int.tryParse(v);
                        if (n == null || n <= 0) {
                          return 'Enter a positive whole number.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TactileTextField(
                      controller: _bannerCtrl,
                      label: 'Banner Image URL (Optional)',
                      hint: 'https://...',
                      icon: Icons.image_outlined,
                      keyboardType: TextInputType.url,
                      validator: (val) {
                        final v = (val ?? '').trim();
                        if (v.isEmpty) {
                          return null;
                        }
                        final uri = Uri.tryParse(v);
                        if (uri == null ||
                            (!uri.isScheme('http') && !uri.isScheme('https')) ||
                            uri.host.isEmpty) {
                          return 'Enter a valid http:// or https:// URL.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    TactileButton(
                      label: _isEditing ? 'Save Changes' : 'Publish Event',
                      icon: _isEditing
                          ? Icons.save_outlined
                          : Icons.publish_rounded,
                      loading: _submitting,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF7FBFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.mistLight, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.sageTeal, width: 2),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF7FBFB),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.mistLight, width: 1.5),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_month_rounded,
              color: AppColors.sageTeal,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.deepSlate,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkSlate,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.edit_calendar_rounded,
              size: 18,
              color: AppColors.deepSlate,
            ),
          ],
        ),
      ),
    );
  }
}
