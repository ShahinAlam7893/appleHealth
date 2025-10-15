import 'package:health/health.dart';
import '../model/health_data_model.dart';

class HealthService {
  final Health _health = Health();

  Future<List<HealthDataModel>> fetchHealthData() async {
    final types = [
      HealthDataType.STEPS,
      HealthDataType.WEIGHT,
      HealthDataType.BLOOD_GLUCOSE,
    ];

    final permissions = types.map((e) => HealthDataAccess.READ).toList();
    bool authorized = await _health.requestAuthorization(types, permissions: permissions);
    if (!authorized) return [];

    DateTime endTime = DateTime.now();
    DateTime startTime = endTime.subtract(const Duration(days: 1));

    List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
      startTime: startTime,
      endTime: endTime,
      types: types,
    );

    healthData = Health().removeDuplicates(healthData);

    return healthData.map((e) {
      return HealthDataModel(
        type: e.typeString,
        value: (e.value is num) ? (e.value as num).toDouble() : 0.0,
        date: e.dateFrom,
      );
    }).toList();
  }
}
