/// Base types shared by the layers of the app.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Application-wide logger.
abstract final class AppLogger {
  static final Talker talker = TalkerFlutter.init();
}

/// Outcome of an operation that can fail.
sealed class ApiResult<T> {
  const ApiResult();
}

final class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);

  final T data;
}

final class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure(this.error, this.stackTrace);

  final Object error;
  final StackTrace stackTrace;
}

/// Runs [call] and turns anything it throws into an [ApiFailure].
Future<ApiResult<T>> safeApiCall<T>(Future<T> Function() call) async {
  try {
    return ApiSuccess<T>(await call());
  } catch (error, stackTrace) {
    AppLogger.talker.handle(error, stackTrace);
    return ApiFailure<T>(error, stackTrace);
  }
}

/// Marker for repository contracts.
abstract interface class BaseRepository {}

/// A single domain action.
abstract interface class UseCase<T, Params> {
  Future<ApiResult<T>> call(Params params);
}

/// Common parent for the app's cubits.
abstract class BaseCubit<S> extends Cubit<S> {
  BaseCubit(super.initialState);
}

/// Contract for plain key-value storage.
abstract interface class LocalStorage {
  String? getString(String key);
  Future<bool> setString(String key, String value);
  bool? getBool(String key);
  Future<bool> setBool(String key, bool value);
  int? getInt(String key);
  Future<bool> setInt(String key, int value);
  Future<bool> remove(String key);
  Future<bool> clear();
}

/// Contract for encrypted key-value storage.
abstract interface class SecureStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> deleteAll();
}
