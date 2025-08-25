import '../entities/maintenance.dart';

abstract class MaintenanceRepository {
  Future<List<Maintenance>> listByVehicle(String vehicleId);
  Future<void> add(Maintenance m);
}
