import 'package:applehealth/repository/health_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const A1cBoostApp());
}

class A1cBoostApp extends StatelessWidget {
  const A1cBoostApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HealthViewModel()),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HealthScreen(),
      ),
    );
  }
}

/// ViewModel (state management for health data)
class HealthViewModel extends ChangeNotifier {
  final HealthService _service = HealthService();

  bool isLoading = false;
  List<dynamic> healthData = [];

  Future<void> loadHealthData() async {
    isLoading = true;
    notifyListeners();

    healthData = await _service.fetchHealthData();

    isLoading = false;
    notifyListeners();
  }
}

/// Simple UI screen
class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HealthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text("Apple Health Data")),
      body: Center(
        child: viewModel.isLoading
            ? const CircularProgressIndicator()
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => viewModel.loadHealthData(),
              child: const Text("Fetch Health Data"),
            ),
            const SizedBox(height: 20),
            if (viewModel.healthData.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: viewModel.healthData.length,
                  itemBuilder: (context, index) {
                    final item = viewModel.healthData[index];
                    return ListTile(
                      title: Text(item.type),
                      subtitle: Text(
                          "Value: ${item.value}, Date: ${item.date.toLocal()}"),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
