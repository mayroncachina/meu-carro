class Refuel {
  final String id;
  final String vehicleId;
  final DateTime date;
  final int km;
  final double liters;
  final double total;
  final String fuel;
  final String station;
  final String notes;

  const Refuel({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.km,
    required this.liters,
    required this.total,
    this.fuel = 'Gasolina',
    this.station = '',
    this.notes = '',
  });

  double get pricePerLiter => liters == 0 ? 0 : total / liters;
}
