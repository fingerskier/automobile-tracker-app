class Vehicle {
  final int? id;
  final String name;
  final String? vin;
  final String? make;
  final String? model;
  final int? year;
  final String? color;
  final String? licensePlate;
  final double? odometerKm;
  final String? notes;

  Vehicle({
    this.id,
    required this.name,
    this.vin,
    this.make,
    this.model,
    this.year,
    this.color,
    this.licensePlate,
    this.odometerKm,
    this.notes,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'],
      name: json['name'] ?? '',
      vin: json['vin'],
      make: json['make'],
      model: json['model'],
      year: json['year'],
      color: json['color'],
      licensePlate: json['license_plate'],
      odometerKm: json['odometer_km']?.toDouble(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() => {
    if (vin != null) 'vin': vin,
    'name': name,
    if (make != null) 'make': make,
    if (model != null) 'model': model,
    if (year != null) 'year': year,
    if (color != null) 'color': color,
    if (licensePlate != null) 'licensePlate': licensePlate,
    if (odometerKm != null) 'odometerKm': odometerKm,
    if (notes != null) 'notes': notes,
  };

  String get displayTitle {
    if (year != null && make != null && model != null) {
      return '$year $make $model';
    }
    return name;
  }
}
