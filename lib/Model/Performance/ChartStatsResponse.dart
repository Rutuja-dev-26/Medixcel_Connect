class ChartStatsResponse {
  int sCode;
  String sMessage;
  SData sData;

  ChartStatsResponse({
    required this.sCode,
    required this.sMessage,
    required this.sData,
  });

  factory ChartStatsResponse.fromJson(Map<String, dynamic> json) {
    return ChartStatsResponse(
      sCode: json['sCode'] ?? 0,
      sMessage: json['sMessage'] ?? '',
      sData: SData.fromJson(json['sData'] ?? {}),
    );
  }
}

class SData {
  ChartStats chartStats;

  SData({
    required this.chartStats,
  });

  factory SData.fromJson(Map<String, dynamic> json) {
    return SData(
      chartStats: ChartStats.fromJson(json['chart_stats'] ?? {}),
    );
  }
}

class ChartStats {
  double averagePatientLoad;
  double averagePatientLoadMonthly;
  double averagePatientLoadToDate;
  int averageStaffLoad;
  int averageStaffLoadMonthly;
  int averageStaffLoadToDate;
  int noOfLogins;
  int noOfLoginsMonthly;
  int noOfLoginsToDate;
  String timeSpend;
  String timeSpendMonthly;
  String timeSpendToDate;
  List<AppointmentType> appointmentType;
  AbdmStats abdmStats;

  ChartStats({
    required this.averagePatientLoad,
    required this.averagePatientLoadMonthly,
    required this.averagePatientLoadToDate,
    required this.averageStaffLoad,
    required this.averageStaffLoadMonthly,
    required this.averageStaffLoadToDate,
    required this.noOfLogins,
    required this.noOfLoginsMonthly,
    required this.noOfLoginsToDate,
    required this.timeSpend,
    required this.timeSpendMonthly,
    required this.timeSpendToDate,
    required this.appointmentType,
    required this.abdmStats,
  });

  factory ChartStats.fromJson(Map<String, dynamic> json) {
    String parseTime(dynamic value) {
      if (value == null) return "0";
      if (value is num) return value.toString(); // handles 0 or 1.23
      if (value is String) return value;
      return value.toString();
    }

    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return ChartStats(
      averagePatientLoad: parseDouble(json['average_patient_load']),
      averagePatientLoadMonthly: parseDouble(json['average_patient_load_monthly']),
      averagePatientLoadToDate: parseDouble(json['average_patient_load_to_date']),
      averageStaffLoad: (json['average_staff_load'] ?? 0).toInt(),
      averageStaffLoadMonthly: (json['average_staff_load_monthly'] ?? 0).toInt(),
      averageStaffLoadToDate: (json['average_staff_load_to_date'] ?? 0).toInt(),
      noOfLogins: (json['no_of_logins'] ?? 0).toInt(),
      noOfLoginsMonthly: (json['no_of_logins_monthly'] ?? 0).toInt(),
      noOfLoginsToDate: (json['no_of_logins_to_date'] ?? 0).toInt(),
      timeSpend: parseTime(json['time_spend']),
      timeSpendMonthly: parseTime(json['time_spend_monthly']),
      timeSpendToDate: parseTime(json['time_spend_to_date']),
      appointmentType: (json['appointment_type'] as List?)
          ?.map((e) => AppointmentType.fromJson(e))
          .toList() ??
          [],
      abdmStats: AbdmStats.fromJson(json['abdm_stats'] ?? {}),
    );
  }
}

class AbdmStats {
  int hfrRegistrationStatus;
  String hfrId;
  int hprRegistrationStatus;
  String abdmHprId;
  String totalDoctors;
  String totalHprRegisteredDoctors;

  AbdmStats({
    required this.hfrRegistrationStatus,
    required this.hfrId,
    required this.hprRegistrationStatus,
    required this.abdmHprId,
    required this.totalDoctors,
    required this.totalHprRegisteredDoctors,
  });

  factory AbdmStats.fromJson(Map<String, dynamic> json) {
    return AbdmStats(
      hfrRegistrationStatus: json['hfr_registration_status'] ?? 0,
      hfrId: json['hfr_id'] ?? '',
      hprRegistrationStatus: json['hpr_registration_status'] ?? 0,
      abdmHprId: json['abdm_hpr_id'] ?? '',
      totalDoctors: json['total_doctors']?.toString() ?? '0',
      totalHprRegisteredDoctors:
      json['total_hpr_registered_doctors']?.toString() ?? '0',
    );
  }
}

class AppointmentType {
  int iCount;
  int teleconsultationType;
  double percentage;

  AppointmentType({
    required this.iCount,
    required this.teleconsultationType,
    required this.percentage,
  });

  factory AppointmentType.fromJson(Map<String, dynamic> json) {
    return AppointmentType(
      iCount: json['iCount'] ?? 0,
      teleconsultationType: json['teleconsultation_type'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
    );
  }
}
