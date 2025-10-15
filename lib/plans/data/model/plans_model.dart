class PlanMod {
  int? id;
  String? studentId;
  String? studentName; // للعرض فقط
  String? schoolId;
  String? planType;
  String? fromSura;
  String? fromAyah;
  String? toSura;
  String? toAyah;
  String? startDate;
  String? endDate;
  String? notes;
  String? memorizationAmount;
  String? createdAt;
  String? startSurahName; // للعرض فقط
  String? endSurahName; // للعرض فقط
  int? statePlan;
  int? isSynced; // خاص باللوكل

  PlanMod({
    this.id,
    this.studentId,
    this.studentName,
    this.schoolId,
    this.planType,
    this.fromSura,
    this.fromAyah,
    this.toSura,
    this.toAyah,
    this.startDate,
    this.endDate,
    this.notes,
    this.memorizationAmount,
    this.createdAt,
    this.startSurahName,
    this.endSurahName,
    this.statePlan,
    this.isSynced,
  });

  factory PlanMod.fromJson(Map<dynamic, dynamic> json) {
    return PlanMod(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      studentId: json['student_id']?.toString(),
      studentName: json['student_name']?.toString(), // اختياري
      schoolId: json['school_id']?.toString(),
      planType: json['plan_type']?.toString(),
      fromSura: json['from_sura']?.toString(),
      fromAyah: json['from_ayah']?.toString(),
      toSura: json['to_sura']?.toString(),
      toAyah: json['to_ayah']?.toString(),
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      notes: json['notes']?.toString(),
      memorizationAmount: json['memorization_amount']?.toString(),
      createdAt: json['created_at']?.toString(),
      startSurahName: json['start_surah_name']?.toString(), // اختياري للعرض فقط
      endSurahName: json['end_surah_name']?.toString(), // اختياري للعرض فقط
      statePlan: json['state_plan'] is int
          ? json['state_plan']
          : int.tryParse(json['state_plan']?.toString() ?? '0'),
      isSynced: json['is_synced'] is int
          ? json['is_synced']
          : int.tryParse(json['is_synced']?.toString() ?? '0'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'school_id': schoolId,
      'plan_type': planType,
      'from_sura': fromSura,
      'from_ayah': fromAyah,
      'to_sura': toSura,
      'to_ayah': toAyah,
      'start_date': startDate,
      'end_date': endDate,
      'notes': notes,
      // 'memorization_amount': memorizationAmount,
      'created_at': createdAt,
      'state_plan': statePlan ?? 0,
      'is_synced': isSynced ?? 0,
    };
  }
}
