import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home_app/di/data_module.dart';
import 'package:smart_home_app/di/logic_module.dart';

// Єдиний DI-контейнер застосунку.
final GetIt sl = GetIt.instance;

// Викликається один раз у main(). Тести замість registerDataModule
// реєструють фейкові реалізації тих самих інтерфейсів.
Future<void> initDependencies() async {
  sl.registerSingleton(await SharedPreferences.getInstance());
  registerDataModule(sl);
  registerLogicModule(sl);
}
