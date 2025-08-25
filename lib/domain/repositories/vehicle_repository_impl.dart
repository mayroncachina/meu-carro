import 'dart:async';
import 'package:collection/collection.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  final List<Vehicle> _db = [
    const Vehicle(
      id: '1',
      name: 'Civic',
      brand: 'Honda',
      model: 'EX',
      year: 2015,
      plate: 'QWE-1234',
      currentKm: 120000,
    ),
    const Vehicle(
      id: '2',
      name: 'Uno',
      brand: 'Fiat',
      model: 'Way',
      year: 2012,
      plate: 'ABC-9876',
      currentKm: 89000,
    ),
  ];

  @override
  Future<List<Vehicle>> list() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_db);
  }

  @override
  Future<Vehicle?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _db.firstWhereOrNull((v) => v.id == id);
  }

  @override
  Future<void> add(Vehicle v) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _db.add(v);
  }

  @override
  Future<void> update(Vehicle v) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _db.indexWhere((x) => x.id == v.id);
    if (idx >= 0) _db[idx] = v;
  }

  @override
  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _db.removeWhere((x) => x.id == id);
  }

  @override
  Future<void> updateKm(String id, int km) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final idx = _db.indexWhere((x) => x.id == id);
    if (idx >= 0) {
      final cur = _db[idx];
      _db[idx] = cur.copyWith(currentKm: km);
    }
  }
}
