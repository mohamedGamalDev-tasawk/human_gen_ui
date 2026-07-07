import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/onboarding/domain/usecases/get_onboarding_profile.dart';
import 'package:nabda/features/onboarding/domain/usecases/update_onboarding_fields.dart';
import 'package:nabda/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:nabda/features/onboarding/data/datasources/onboarding_ai_data_source.dart';

class MockGetOnboardingProfile extends Mock implements GetOnboardingProfile {}
class MockUpdateOnboardingFields extends Mock implements UpdateOnboardingFields {}
class MockCompleteOnboarding extends Mock implements CompleteOnboarding {}
class MockOnboardingAiDataSource extends Mock implements OnboardingAiDataSource {}
