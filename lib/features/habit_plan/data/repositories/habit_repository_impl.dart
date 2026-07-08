import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/habit.dart';
import '../../domain/repositories/habit_repository.dart';
import '../datasources/habit_remote_data_source.dart';
import '../models/habit_model.dart';

/// Bridges [HabitRemoteDataSource] to [HabitRepository].
///
/// Catches [FirestoreException]s from the data source and converts them to
/// [FirestoreFailure]s before returning them through the Either monad.
@LazySingleton(as: HabitRepository)
class HabitRepositoryImpl implements HabitRepository {
  HabitRepositoryImpl(this._remoteDataSource);

  final HabitRemoteDataSource _remoteDataSource;

  @override
  Future<Either<FirestoreFailure, Habit>> createHabit({
    required String uid,
    required Habit habit,
  }) async {
    try {
      final model = await _remoteDataSource.createHabit(
        uid: uid,
        habit: HabitModel.fromEntity(habit),
      );
      return right(model);
    } on FirestoreException catch (e) {
      return left(FirestoreFailure(e.message));
    } catch (_) {
      return left(const FirestoreFailure('Could not create habit.'));
    }
  }

  @override
  Future<Either<FirestoreFailure, Habit?>> findHabitByName({
    required String uid,
    required String name,
  }) async {
    try {
      final model = await _remoteDataSource.findHabitByName(
        uid: uid,
        name: name,
      );
      return right(model);
    } on FirestoreException catch (e) {
      return left(FirestoreFailure(e.message));
    } catch (_) {
      return left(const FirestoreFailure('Could not search habits.'));
    }
  }

  @override
  Future<Either<FirestoreFailure, List<Habit>>> getActiveHabits(
    String uid,
  ) async {
    try {
      final models = await _remoteDataSource.getActiveHabits(uid);
      return right(models);
    } on FirestoreException catch (e) {
      return left(FirestoreFailure(e.message));
    } catch (_) {
      return left(const FirestoreFailure('Could not load habits.'));
    }
  }
}
