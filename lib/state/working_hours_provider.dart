import 'package:flutter/foundation.dart';

import '../data/repositories/working_hours_repository.dart';
import '../models/day_exception.dart';
import '../models/day_template.dart';
import '../utils/date_utils.dart';

class WorkingHoursProvider extends ChangeNotifier {
  WorkingHoursProvider({WorkingHoursRepository? repository})
      : _repository = repository ?? WorkingHoursRepository();

  final WorkingHoursRepository _repository;

  Map<int, DayTemplate> weeklyTemplate = {};
  bool isLoading = false;

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    weeklyTemplate = await _repository.getWeeklyTemplate();
    isLoading = false;
    notifyListeners();
  }

  Future<void> updateDay(DayTemplate template) async {
    await _repository.updateDayTemplate(template);
    weeklyTemplate = {...weeklyTemplate, template.weekday: template};
    notifyListeners();
  }

  Future<DayException?> exceptionFor(DateTime date) {
    return _repository.getException(formatDateKey(date));
  }

  Future<void> saveException(DayException exception) async {
    await _repository.saveException(exception);
    notifyListeners();
  }

  Future<void> clearException(DateTime date) async {
    await _repository.clearException(formatDateKey(date));
    notifyListeners();
  }
}
