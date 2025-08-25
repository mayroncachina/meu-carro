class Expense {
  final String id;
  final String vehicleId;
  final String category; // IPVA/Seguro/Multa/Outros
  final DateTime date;
  final double value;
  final String status; // Pago | Em aberto
  final String notes;

  const Expense({
    required this.id,
    required this.vehicleId,
    required this.category,
    required this.date,
    required this.value,
    this.status = 'Pago',
    this.notes = '',
  });
}
