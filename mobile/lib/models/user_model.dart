class DepartmentModel {
  final String id;
  final String code;
  final String name;

  DepartmentModel({required this.id, required this.code, required this.name});

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['id'] ?? '',
      code: json['code'] ?? '',
      name: json['name'] ?? '',
    );
  }
}

class SocietyBrief {
  final String id;
  final String name;

  SocietyBrief({required this.id, required this.name});

  factory SocietyBrief.fromJson(Map<String, dynamic> json) {
    return SocietyBrief(id: json['id'] ?? '', name: json['name'] ?? '');
  }
}

class AppUser {
  final String id;
  final String firebaseUid;
  final String fullName;
  final String email;
  final String role; // STUDENT | COORDINATOR | ADMIN
  final String? rollNumber;
  final int? semester;
  final bool isActive;
  final DepartmentModel? department;
  final SocietyBrief? society;

  AppUser({
    required this.id,
    required this.firebaseUid,
    required this.fullName,
    required this.email,
    required this.role,
    this.rollNumber,
    this.semester,
    required this.isActive,
    this.department,
    this.society,
  });

  bool get isCoordinator => role == 'COORDINATOR';
  bool get isStudent => role == 'STUDENT';
  bool get needsOnboarding =>
      isStudent &&
      (rollNumber == null || rollNumber!.isEmpty || department == null);

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] ?? '',
      firebaseUid: json['firebaseUid'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'STUDENT',
      rollNumber: json['rollNumber'],
      semester: json['semester'],
      isActive: json['isActive'] ?? true,
      department: json['department'] != null
          ? DepartmentModel.fromJson(json['department'])
          : null,
      society: json['society'] != null
          ? SocietyBrief.fromJson(json['society'])
          : null,
    );
  }
}
