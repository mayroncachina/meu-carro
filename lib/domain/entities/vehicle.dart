class Vehicle {
  final String id;
  final String name; // apelido
  final String brand; // marca
  final String model; // modelo
  final int year; // ano
  final String plate; // placa
  final int currentKm; // KM atual

  const Vehicle({
    required this.id,
    required this.name,
    required this.brand,
    required this.model,
    required this.year,
    required this.plate,
    required this.currentKm,
  });

  Vehicle copyWith({
    String? id,
    String? name,
    String? brand,
    String? model,
    int? year,
    String? plate,
    int? currentKm,
  }) {
    return Vehicle(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      plate: plate ?? this.plate,
      currentKm: currentKm ?? this.currentKm,
    );
  }
}
