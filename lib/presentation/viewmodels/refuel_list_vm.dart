import 'package:flutter/foundation.dart';
import '../../domain/entities/refuel.dart';
import '../../domain/repositories/refuel_repository.dart';

class RefuelListVM extends ChangeNotifier {
  final RefuelRepository repo;
  final String vehicleId;
  RefuelListVM(this.repo, this.vehicleId);

  List<Refuel> items = [];
  bool loading = false;
  String? error;

  Future<void> fetch() async {
    try {
      loading = true;
      error = null;
      notifyListeners();
      items = await repo.listByVehicle(vehicleId);
    } catch (_) {
      error = 'Falha ao carregar abastecimentos';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
