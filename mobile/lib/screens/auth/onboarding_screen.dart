import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_service.dart';
import '../../core/app_theme.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/tactile_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _rollCtrl = TextEditingController();

  List<DepartmentModel> _departments = [];
  String? _selectedDeptId;
  int _selectedSemester = 1;
  bool _loadingDepts = true;

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    try {
      final res = await ApiService.dio.get('/auth/departments');
      final list = (res.data['departments'] as List)
          .map((e) => DepartmentModel.fromJson(e))
          .toList();
      if (mounted) {
        setState(() {
          _departments = list;
          _loadingDepts = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingDepts = false);
    }
  }

  @override
  void dispose() {
    _rollCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    await context.read<AppAuthProvider>().completeOnboarding(
      rollNumber: _rollCtrl.text,
      departmentId: _selectedDeptId!,
      semester: _selectedSemester,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    return Scaffold(
      body: TactileBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: TactileCard(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Academic Profile Setup',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkSlate,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Personalize your campus noticeboard and department events.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.deepSlate,
                        ),
                      ),
                      const SizedBox(height: 22),
                      TactileTextField(
                        controller: _rollCtrl,
                        label: 'University Roll Number',
                        hint: 'e.g., FA23-BSE-020',
                        icon: Icons.badge_outlined,
                        validator: (val) {
                          final v = (val ?? '').trim();
                          if (v.length < 4) {
                            return 'Enter a valid university roll number.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'DEPARTMENT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppColors.deepSlate,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _loadingDepts
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: LinearProgressIndicator(
                                color: AppColors.sageTeal,
                              ),
                            )
                          : DropdownButtonFormField<String>(
                              initialValue: _selectedDeptId,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFFF7FBFB),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(13),
                                  borderSide: const BorderSide(
                                    color: AppColors.mistLight,
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(13),
                                  borderSide: const BorderSide(
                                    color: AppColors.sageTeal,
                                    width: 2,
                                  ),
                                ),
                              ),
                              hint: const Text('Select your department'),
                              items: _departments
                                  .map(
                                    (d) => DropdownMenuItem(
                                      value: d.id,
                                      child: Text('${d.code} — ${d.name}'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) =>
                                  setState(() => _selectedDeptId = val),
                              validator: (val) => val == null
                                  ? 'Please select your department.'
                                  : null,
                            ),
                      const SizedBox(height: 16),
                      const Text(
                        'CURRENT SEMESTER',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppColors.deepSlate,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<int>(
                        initialValue: _selectedSemester,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF7FBFB),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: const BorderSide(
                              color: AppColors.mistLight,
                              width: 1.5,
                            ),
                          ),
                        ),
                        items: List.generate(
                          8,
                          (i) => DropdownMenuItem(
                            value: i + 1,
                            child: Text('Semester ${i + 1}'),
                          ),
                        ),
                        onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedSemester = val);
                            }
                          },
                      ),
                      const SizedBox(height: 24),
                      TactileButton(
                        label: 'Complete Setup',
                        icon: Icons.check_circle_outline_rounded,
                        loading: auth.busy,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
