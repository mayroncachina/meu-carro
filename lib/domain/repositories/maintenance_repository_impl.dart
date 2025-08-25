import 'dart:async';
import '../../domain/entities/maintenance.dart';
import '../../domain/repositories/maintenance_repository.dart';

class MaintenanceRepositoryImpl implements MaintenanceRepository {
  final List<Maintenance> _db = [];

  @override
  Future<void> add(Maintenance m) async {
    await Future.delayed(const Duration(milliseconds: 120));
    _db.add(m);
  }

  @override
  Future<List<Maintenance>> listByVehicle(String vehicleId) async {
    await Future.delayed(const Duration(milliseconds: 120));
    return _db.where((m) => m.vehicleId == vehicleId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}
