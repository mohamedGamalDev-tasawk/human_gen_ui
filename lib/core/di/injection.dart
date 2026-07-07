import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

/// Global service locator instance.
///
/// Access registered services via `getIt<MyService>()`.
/// Never call constructors directly in Blocs or UI — always go through [getIt].
final GetIt getIt = GetIt.instance;

/// Initialises all injectable dependencies.
///
/// Called once in [main] before [runApp]. Each feature registers its own
/// dependencies using `@injectable` / `@lazySingleton` / `@singleton`
/// annotations; `build_runner` generates [injection.config.dart].
@InjectableInit()
Future<void> configureDependencies() async => getIt.init();
