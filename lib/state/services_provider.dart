import 'package:flutter/foundation.dart';

import '../data/repositories/service_repository.dart';
import '../models/service.dart';

class ServicesProvider extends ChangeNotifier {
  ServicesProvider({ServiceRepository? repository})
      : _repository = repository ?? ServiceRepository();

  final ServiceRepository _repository;

  List<Service> services = [];
  bool isLoading = false;

  List<Service> get activeServices =>
      services.where((s) => s.isActive).toList();

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    services = await _repository.getAll();
    isLoading = false;
    notifyListeners();
  }

  Future<void> create(Service service) async {
    await _repository.create(service);
    await load();
  }

  Future<void> update(Service service) async {
    await _repository.update(service);
    await load();
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    await load();
  }
}
