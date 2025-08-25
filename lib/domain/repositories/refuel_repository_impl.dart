import 'dart:async';
import '../../domain/entities/refuel.dart';
import '../../domain/repositories/refuel_repository.dart';

class RefuelRepositoryImpl implements RefuelRepository {
  final List<Refuel> _db = [];

  @override
  Future<void> add(Refuel r) async {
    await Future.delayed(const Duration(milliseconds: 120));
    _db.add(r);
  }

  @override
  Future<List<Refuel>> listByVehicle(String vehicleId) async {
    await Future.delayed(const Duration(milliseconds: 120));
    return _db.where((r) => r.vehicleId == vehicleId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}
