import '../entities/refuel.dart';

abstract class RefuelRepository {
  Future<List<Refuel>> listByVehicle(String vehicleId);
  Future<void> add(Refuel r);
}
