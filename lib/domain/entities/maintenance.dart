class Maintenance {
  final String id;
  final String vehicleId;
  final String type;
  final DateTime date;
  final int km;
  final double cost;
  final String shop;
  final String notes;

  const Maintenance({
    required this.id,
    required this.vehicleId,
    required this.type,
    required this.date,
    required this.km,
    required this.cost,
    this.shop = '',
    this.notes = '',
  });
}
