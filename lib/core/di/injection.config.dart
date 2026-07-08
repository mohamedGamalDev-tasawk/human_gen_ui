// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:google_generative_ai/google_generative_ai.dart' as _i656;
import 'package:google_sign_in/google_sign_in.dart' as _i116;
import 'package:injectable/injectable.dart' as _i526;
import 'package:logger/logger.dart' as _i974;
import 'package:nabda/ai/di/ai_module.dart' as _i239;
import 'package:nabda/ai/genui_adapter.dart' as _i181;
import 'package:nabda/features/auth/data/datasources/auth_remote_data_source.dart'
    as _i793;
import 'package:nabda/features/auth/data/di/auth_module.dart' as _i1064;
import 'package:nabda/features/auth/data/repositories/auth_repository_impl.dart'
    as _i773;
import 'package:nabda/features/auth/domain/repositories/auth_repository.dart'
    as _i31;
import 'package:nabda/features/auth/domain/usecases/get_auth_state_changes.dart'
    as _i358;
import 'package:nabda/features/auth/domain/usecases/send_password_reset_email.dart'
    as _i425;
import 'package:nabda/features/auth/domain/usecases/sign_in_with_apple.dart'
    as _i350;
import 'package:nabda/features/auth/domain/usecases/sign_in_with_email.dart'
    as _i331;
import 'package:nabda/features/auth/domain/usecases/sign_in_with_google.dart'
    as _i354;
import 'package:nabda/features/auth/domain/usecases/sign_out.dart' as _i356;
import 'package:nabda/features/auth/domain/usecases/sign_up_with_email.dart'
    as _i603;
import 'package:nabda/features/auth/presentation/bloc/auth_bloc.dart' as _i140;
import 'package:nabda/features/habit_plan/data/datasources/habit_remote_data_source.dart'
    as _i145;
import 'package:nabda/features/habit_plan/data/di/habit_plan_module.dart'
    as _i104;
import 'package:nabda/features/habit_plan/data/repositories/habit_repository_impl.dart'
    as _i251;
import 'package:nabda/features/habit_plan/domain/repositories/habit_repository.dart'
    as _i455;
import 'package:nabda/features/habit_plan/domain/usecases/accept_habit_plan.dart'
    as _i842;
import 'package:nabda/features/habit_plan/domain/usecases/generate_habit_plans.dart'
    as _i97;
import 'package:nabda/features/habit_plan/domain/usecases/get_active_habits.dart'
    as _i230;
import 'package:nabda/features/habit_plan/presentation/bloc/habit_plan_bloc.dart'
    as _i128;
import 'package:nabda/features/onboarding/data/datasources/onboarding_ai_data_source.dart'
    as _i529;
import 'package:nabda/features/onboarding/data/datasources/onboarding_remote_data_source.dart'
    as _i498;
import 'package:nabda/features/onboarding/data/di/onboarding_module.dart'
    as _i801;
import 'package:nabda/features/onboarding/data/repositories/onboarding_repository_impl.dart'
    as _i469;
import 'package:nabda/features/onboarding/domain/repositories/onboarding_repository.dart'
    as _i737;
import 'package:nabda/features/onboarding/domain/usecases/complete_onboarding.dart'
    as _i484;
import 'package:nabda/features/onboarding/domain/usecases/get_onboarding_profile.dart'
    as _i425;
import 'package:nabda/features/onboarding/domain/usecases/save_onboarding_profile.dart'
    as _i315;
import 'package:nabda/features/onboarding/domain/usecases/update_onboarding_fields.dart'
    as _i946;
import 'package:nabda/features/onboarding/presentation/bloc/onboarding_bloc.dart'
    as _i313;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final authModule = _$AuthModule();
    final onboardingModule = _$OnboardingModule();
    final aiModule = _$AiModule();
    final habitPlanModule = _$HabitPlanModule();
    gh.lazySingleton<_i59.FirebaseAuth>(() => authModule.firebaseAuth);
    gh.lazySingleton<_i116.GoogleSignIn>(() => authModule.googleSignIn);
    gh.lazySingleton<_i974.FirebaseFirestore>(() => authModule.firestore);
    gh.lazySingleton<_i793.AuthRemoteDataSource>(
      () => authModule.authRemoteDataSource,
    );
    gh.lazySingleton<_i498.OnboardingRemoteDataSource>(
      () => onboardingModule.onboardingRemoteDataSource,
    );
    gh.lazySingleton<_i529.OnboardingAiDataSource>(
      () => onboardingModule.onboardingAiDataSource,
    );
    gh.lazySingleton<_i656.GenerativeModel>(() => aiModule.generativeModel);
    gh.lazySingleton<_i974.Logger>(() => aiModule.logger);
    gh.lazySingleton<_i145.HabitRemoteDataSource>(
      () => habitPlanModule.habitRemoteDataSource,
    );
    gh.lazySingleton<_i97.HabitPlanAiDataSource>(
      () => habitPlanModule.habitPlanAiDataSource,
    );
    gh.lazySingleton<_i31.AuthRepository>(
      () => _i773.AuthRepositoryImpl(gh<_i793.AuthRemoteDataSource>()),
    );
    gh.factory<_i181.GenuiAdapter>(
      () => _i181.GenuiAdapter(
        model: gh<_i656.GenerativeModel>(),
        logger: gh<_i974.Logger>(),
      ),
    );
    gh.lazySingleton<_i455.HabitRepository>(
      () => _i251.HabitRepositoryImpl(gh<_i145.HabitRemoteDataSource>()),
    );
    gh.lazySingleton<_i230.GetActiveHabits>(
      () => _i230.GetActiveHabits(gh<_i455.HabitRepository>()),
    );
    gh.lazySingleton<_i842.AcceptHabitPlan>(
      () => _i842.AcceptHabitPlan(gh<_i455.HabitRepository>()),
    );
    gh.lazySingleton<_i737.OnboardingRepository>(
      () => _i469.OnboardingRepositoryImpl(
        gh<_i498.OnboardingRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i97.GenerateHabitPlans>(
      () => _i97.GenerateHabitPlans(gh<_i97.HabitPlanAiDataSource>()),
    );
    gh.lazySingleton<_i425.GetOnboardingProfile>(
      () => _i425.GetOnboardingProfile(gh<_i737.OnboardingRepository>()),
    );
    gh.lazySingleton<_i315.SaveOnboardingProfile>(
      () => _i315.SaveOnboardingProfile(gh<_i737.OnboardingRepository>()),
    );
    gh.lazySingleton<_i484.CompleteOnboarding>(
      () => _i484.CompleteOnboarding(gh<_i737.OnboardingRepository>()),
    );
    gh.lazySingleton<_i946.UpdateOnboardingFields>(
      () => _i946.UpdateOnboardingFields(gh<_i737.OnboardingRepository>()),
    );
    gh.lazySingleton<_i356.SignOut>(
      () => _i356.SignOut(gh<_i31.AuthRepository>()),
    );
    gh.lazySingleton<_i354.SignInWithGoogle>(
      () => _i354.SignInWithGoogle(gh<_i31.AuthRepository>()),
    );
    gh.lazySingleton<_i425.SendPasswordResetEmail>(
      () => _i425.SendPasswordResetEmail(gh<_i31.AuthRepository>()),
    );
    gh.lazySingleton<_i350.SignInWithApple>(
      () => _i350.SignInWithApple(gh<_i31.AuthRepository>()),
    );
    gh.lazySingleton<_i331.SignInWithEmail>(
      () => _i331.SignInWithEmail(gh<_i31.AuthRepository>()),
    );
    gh.lazySingleton<_i603.SignUpWithEmail>(
      () => _i603.SignUpWithEmail(gh<_i31.AuthRepository>()),
    );
    gh.lazySingleton<_i358.GetAuthStateChanges>(
      () => _i358.GetAuthStateChanges(gh<_i31.AuthRepository>()),
    );
    gh.factory<_i128.HabitPlanBloc>(
      () => _i128.HabitPlanBloc(
        generateHabitPlans: gh<_i97.GenerateHabitPlans>(),
        acceptHabitPlan: gh<_i842.AcceptHabitPlan>(),
        getOnboardingProfile: gh<_i425.GetOnboardingProfile>(),
      ),
    );
    gh.factory<_i313.OnboardingBloc>(
      () => _i313.OnboardingBloc(
        getOnboardingProfile: gh<_i425.GetOnboardingProfile>(),
        updateOnboardingFields: gh<_i946.UpdateOnboardingFields>(),
        completeOnboarding: gh<_i484.CompleteOnboarding>(),
        aiDataSource: gh<_i529.OnboardingAiDataSource>(),
      ),
    );
    gh.factory<_i140.AuthBloc>(
      () => _i140.AuthBloc(
        getAuthStateChanges: gh<_i358.GetAuthStateChanges>(),
        signInWithEmail: gh<_i331.SignInWithEmail>(),
        signUpWithEmail: gh<_i603.SignUpWithEmail>(),
        signInWithGoogle: gh<_i354.SignInWithGoogle>(),
        signInWithApple: gh<_i350.SignInWithApple>(),
        sendPasswordResetEmail: gh<_i425.SendPasswordResetEmail>(),
        signOut: gh<_i356.SignOut>(),
      ),
    );
    return this;
  }
}

class _$AuthModule extends _i1064.AuthModule {}

class _$OnboardingModule extends _i801.OnboardingModule {}

class _$AiModule extends _i239.AiModule {}

class _$HabitPlanModule extends _i104.HabitPlanModule {}
