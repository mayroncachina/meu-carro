class Doc {
  final String id;
  final String vehicleId;
  final String type; // CRLV, Apólice, Nota...
  final String number;
  final DateTime validity;
  final String file; // path/URL (placeholder)

  const Doc({
    required this.id,
    required this.vehicleId,
    required this.type,
    required this.number,
    required this.validity,
    this.file = '',
  });

  bool get isExpired => DateTime.now().isAfter(validity);
}
