import 'package:clean_arch_kit/clean_arch_kit.dart';
import 'package:flutter_clean_coded/features/auth/data/datasources/auth_remote_source.dart';
import 'package:flutter_clean_coded/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_clean_coded/features/auth/domain/usecases/login_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRemoteSource implements AuthRemoteSource {
  _FakeRemoteSource({this.fail = false});

  final bool fail;

  @override
  Future<String> login(String email, String password) async {
    if (fail) throw Exception('rejected');
    return 'token';
  }
}

void main() {
  const params = LoginParams(email: 'user@example.com', password: 'not-real');

  LoginUseCase useCase({bool fail = false}) =>
      LoginUseCase(AuthRepositoryImpl(_FakeRemoteSource(fail: fail)));

  test('login returns ApiSuccess with the token', () async {
    final result = await useCase().call(params);

    expect(result, isA<ApiSuccess<String>>());
    expect((result as ApiSuccess<String>).data, 'token');
  });

  test('login returns ApiFailure when the data source throws', () async {
    final result = await useCase(fail: true).call(params);

    expect(result, isA<ApiFailure<String>>());
  });
}
