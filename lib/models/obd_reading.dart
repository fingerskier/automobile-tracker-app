class ObdReading {
  final int? id;
  final int? vehicleId;
  final int? tripId;
  final DateTime recordedAt;

  // Engine
  final double? rpm;
  final double? engineLoad;
  final double? coolantTemp;
  final double? intakeTemp;
  final double? throttlePos;

  // Speed & fuel
  final double? speedKmh;
  final double? mafFlow;
  final double? fuelPressure;
  final double? fuelLevel;
  final double? fuelRate;

  // Voltage & timing
  final double? batteryVoltage;
  final double? timingAdvance;

  // Location
  final double? latitude;
  final double? longitude;
  final double? altitude;

  ObdReading({
    this.id,
    this.vehicleId,
    this.tripId,
    required this.recordedAt,
    this.rpm,
    this.engineLoad,
    this.coolantTemp,
    this.intakeTemp,
    this.throttlePos,
    this.speedKmh,
    this.mafFlow,
    this.fuelPressure,
    this.fuelLevel,
    this.fuelRate,
    this.batteryVoltage,
    this.timingAdvance,
    this.latitude,
    this.longitude,
    this.altitude,
  });

  factory ObdReading.fromJson(Map<String, dynamic> json) {
    return ObdReading(
      id: json['id'],
      vehicleId: json['vehicle_id'],
      tripId: json['trip_id'],
      recordedAt: DateTime.parse(json['recorded_at']),
      rpm: json['rpm']?.toDouble(),
      engineLoad: json['engine_load']?.toDouble(),
      coolantTemp: json['coolant_temp']?.toDouble(),
      intakeTemp: json['intake_temp']?.toDouble(),
      throttlePos: json['throttle_pos']?.toDouble(),
      speedKmh: json['speed_kmh']?.toDouble(),
      mafFlow: json['maf_flow']?.toDouble(),
      fuelPressure: json['fuel_pressure']?.toDouble(),
      fuelLevel: json['fuel_level']?.toDouble(),
      fuelRate: json['fuel_rate']?.toDouble(),
      batteryVoltage: json['battery_voltage']?.toDouble(),
      timingAdvance: json['timing_advance']?.toDouble(),
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      altitude: json['altitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (tripId != null) 'tripId': tripId,
    'recordedAt': recordedAt.toIso8601String(),
    if (rpm != null) 'rpm': rpm,
    if (engineLoad != null) 'engineLoad': engineLoad,
    if (coolantTemp != null) 'coolantTemp': coolantTemp,
    if (intakeTemp != null) 'intakeTemp': intakeTemp,
    if (throttlePos != null) 'throttlePos': throttlePos,
    if (speedKmh != null) 'speedKmh': speedKmh,
    if (mafFlow != null) 'mafFlow': mafFlow,
    if (fuelPressure != null) 'fuelPressure': fuelPressure,
    if (fuelLevel != null) 'fuelLevel': fuelLevel,
    if (fuelRate != null) 'fuelRate': fuelRate,
    if (batteryVoltage != null) 'batteryVoltage': batteryVoltage,
    if (timingAdvance != null) 'timingAdvance': timingAdvance,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    if (altitude != null) 'altitude': altitude,
  };
}
