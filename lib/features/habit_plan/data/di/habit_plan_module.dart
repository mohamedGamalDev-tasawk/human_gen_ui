import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../../../ai/genui_adapter.dart';
import '../../../../ai/prompt/system_prompt_loader.dart';
import '../../../../core/di/injection.dart';
import '../../domain/usecases/generate_habit_plans.dart';
import '../datasources/habit_plan_ai_data_source.dart';
import '../datasources/habit_remote_data_source.dart';

/// Injectable `@module` that provides the habit plan feature's data-layer
/// singletons.
///
/// This follows the same pattern as [OnboardingModule] and [AiModule].
/// The domain-layer classes ([HabitRepositoryImpl], use cases) are registered
/// via their own `@injectable` / `@LazySingleton` annotations so `build_runner`
/// picks them up automatically — no manual registration needed here.
@module
abstract class HabitPlanModule {
  @lazySingleton
  HabitRemoteDataSource get habitRemoteDataSource =>
      HabitRemoteDataSourceImpl(
        firestore: getIt<FirebaseFirestore>(),
      );

  @lazySingleton
  HabitPlanAiDataSource get habitPlanAiDataSource =>
      HabitPlanAiDataSourceImpl(
        adapter: getIt<GenuiAdapter>(),
        promptLoader: SystemPromptLoader(),
      );
}
