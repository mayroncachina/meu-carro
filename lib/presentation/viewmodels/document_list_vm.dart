import 'package:flutter/foundation.dart';
import '../../domain/entities/document.dart';
import '../../domain/repositories/document_repository.dart';

class DocumentListVM extends ChangeNotifier {
  final DocumentRepository repo;
  final String vehicleId;
  DocumentListVM(this.repo, this.vehicleId);

  List<Doc> items = [];
  bool loading = false;
  String? error;

  Future<void> fetch() async {
    try {
      loading = true;
      error = null;
      notifyListeners();
      items = await repo.listByVehicle(vehicleId);
    } catch (_) {
      error = 'Falha ao carregar documentos';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
