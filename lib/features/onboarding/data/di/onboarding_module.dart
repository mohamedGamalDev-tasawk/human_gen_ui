import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import '../../../../ai/genui_adapter.dart';
import '../../../../ai/prompt/system_prompt_loader.dart';
import '../../../../core/di/injection.dart';
import '../datasources/onboarding_remote_data_source.dart';
import '../datasources/onboarding_ai_data_source.dart';

@module
abstract class OnboardingModule {
  @lazySingleton
  OnboardingRemoteDataSource get onboardingRemoteDataSource =>
      OnboardingRemoteDataSourceImpl(
        firestore: getIt<FirebaseFirestore>(),
      );

  @lazySingleton
  OnboardingAiDataSource get onboardingAiDataSource =>
      OnboardingAiDataSourceImpl(
        adapter: getIt<GenuiAdapter>(),
        promptLoader: SystemPromptLoader(),
      );
}
