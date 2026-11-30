import '../../domain/entities/employee.dart';

class EmployeeModel {
  const EmployeeModel({
    required this.id,
    required this.employeeNumber,
    required this.fullName,
    required this.status,
    required this.organization,
    required this.branch,
    required this.workSchedule,
  });

  final String id;
  final String employeeNumber;
  final String fullName;
  final String status;
  final Map<String, dynamic> organization;
  final Map<String, dynamic> branch;
  final Map<String, dynamic> workSchedule;

  factory EmployeeModel.fromJson(Map<String, dynamic> json) => EmployeeModel(
    id: json['id'] as String,
    employeeNumber: json['employeeNumber'] as String,
    fullName: json['fullName'] as String,
    status: json['status'] as String,
    organization: json['organization'] as Map<String, dynamic>,
    branch: json['branch'] as Map<String, dynamic>,
    workSchedule: json['workSchedule'] as Map<String, dynamic>,
  );

  EmployeeEntity toEntity() {
    final org = OrganizationEntity(
      id: organization['id'] as String,
      code: organization['code'] as String,
      name: organization['name'] as String,
      timezone: organization['timezone'] as String? ?? 'Africa/Addis_Ababa',
    );

    final br = BranchEntity(
      id: branch['id'] as String,
      code: branch['code'] as String,
      name: branch['name'] as String,
      address: branch['address'] as String?,
    );

    final schedMap = workSchedule;
    final activeVersionMap = schedMap['activeVersion'] as Map<String, dynamic>?;
    WorkScheduleVersionEntity? activeVersion;
    if (activeVersionMap != null) {
      final daysList = (activeVersionMap['days'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      activeVersion = WorkScheduleVersionEntity(
        id: activeVersionMap['id'] as String,
        version: activeVersionMap['version'] as int,
        lateGraceMinutes: activeVersionMap['lateGraceMinutes'] as int,
        earlyLeaveGraceMinutes: activeVersionMap['earlyLeaveGraceMinutes'] as int,
        days: daysList.map((d) => WorkScheduleDayEntity(
          dayOfWeek: d['dayOfWeek'] as int,
          startTime: d['startTime'] as String,
          endTime: d['endTime'] as String,
          isWorkingDay: d['isWorkingDay'] as bool,
        )).toList(),
      );
    }

    return EmployeeEntity(
      id: id,
      employeeNumber: employeeNumber,
      fullName: fullName,
      status: status,
      organization: org,
      branch: br,
      workSchedule: WorkScheduleEntity(
        id: schedMap['id'] as String,
        name: schedMap['name'] as String,
        activeVersion: activeVersion,
      ),
    );
  }
}

class LoginResponseModel {
  const LoginResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.employee,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final EmployeeModel employee;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) => LoginResponseModel(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    expiresIn: json['expiresIn'] as int,
    employee: EmployeeModel.fromJson(json['employee'] as Map<String, dynamic>),
  );
}
