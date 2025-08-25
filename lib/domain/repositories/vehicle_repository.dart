import '../entities/vehicle.dart';

abstract class VehicleRepository {
  Future<List<Vehicle>> list();
  Future<Vehicle?> getById(String id);
  Future<void> add(Vehicle v);
  Future<void> update(Vehicle v);
  Future<void> delete(String id);

  // NOVO:
  Future<void> updateKm(String id, int km);
}
