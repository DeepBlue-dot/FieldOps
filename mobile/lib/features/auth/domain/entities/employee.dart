// Auth domain entities

class OrganizationEntity {
  const OrganizationEntity({
    required this.id,
    required this.code,
    required this.name,
    required this.timezone,
  });

  final String id;
  final String code;
  final String name;
  final String timezone;
}

class BranchEntity {
  const BranchEntity({
    required this.id,
    required this.code,
    required this.name,
    this.address,
  });

  final String id;
  final String code;
  final String name;
  final String? address;
}

class WorkScheduleEntity {
  const WorkScheduleEntity({
    required this.id,
    required this.name,
    this.activeVersion,
  });

  final String id;
  final String name;
  final WorkScheduleVersionEntity? activeVersion;
}

class WorkScheduleVersionEntity {
  const WorkScheduleVersionEntity({
    required this.id,
    required this.version,
    required this.lateGraceMinutes,
    required this.earlyLeaveGraceMinutes,
    required this.days,
  });

  final String id;
  final int version;
  final int lateGraceMinutes;
  final int earlyLeaveGraceMinutes;
  final List<WorkScheduleDayEntity> days;
}

class WorkScheduleDayEntity {
  const WorkScheduleDayEntity({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.isWorkingDay,
  });

  final int dayOfWeek; // 1=Mon..7=Sun
  final String startTime; // HH:mm
  final String endTime;   // HH:mm
  final bool isWorkingDay;
}

class EmployeeEntity {
  const EmployeeEntity({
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
  final OrganizationEntity organization;
  final BranchEntity branch;
  final WorkScheduleEntity workSchedule;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }
}

class AuthTokensEntity {
  const AuthTokensEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
}

class LoginResponseEntity {
  const LoginResponseEntity({
    required this.tokens,
    required this.employee,
  });

  final AuthTokensEntity tokens;
  final EmployeeEntity employee;
}
