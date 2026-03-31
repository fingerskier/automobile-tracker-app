class Dtc {
  final int? id;
  final int? vehicleId;
  final String code;
  final String? description;
  final String severity;
  final DateTime detectedAt;
  final DateTime? clearedAt;

  Dtc({
    this.id,
    this.vehicleId,
    required this.code,
    this.description,
    this.severity = 'confirmed',
    required this.detectedAt,
    this.clearedAt,
  });

  bool get isActive => clearedAt == null;

  factory Dtc.fromJson(Map<String, dynamic> json) {
    return Dtc(
      id: json['id'],
      vehicleId: json['vehicle_id'],
      code: json['code'],
      description: json['description'],
      severity: json['severity'] ?? 'confirmed',
      detectedAt: DateTime.parse(json['detected_at']),
      clearedAt: json['cleared_at'] != null ? DateTime.parse(json['cleared_at']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    if (description != null) 'description': description,
    'severity': severity,
    'detectedAt': detectedAt.toIso8601String(),
  };

  /// Decode the DTC code prefix to a human-readable system name
  String get systemName {
    if (code.isEmpty) return 'Unknown';
    switch (code[0]) {
      case 'P': return 'Powertrain';
      case 'C': return 'Chassis';
      case 'B': return 'Body';
      case 'U': return 'Network';
      default: return 'Unknown';
    }
  }
}
