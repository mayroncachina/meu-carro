import '../entities/document.dart';

abstract class DocumentRepository {
  Future<List<Doc>> listByVehicle(String vehicleId);
  Future<void> add(Doc d);
}
