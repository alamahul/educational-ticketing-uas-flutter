import 'package:tiketing_app/core/api_client.dart';
import 'package:tiketing_app/models/user.dart';
import 'package:tiketing_app/providers/auth_provider.dart';

class FakeAuthProvider extends AuthProvider {
  final User? _user;
  final bool _isLoading;
  final String? _error;

  FakeAuthProvider({User? user, bool isLoading = false, String? error})
      : _user = user,
        _isLoading = isLoading,
        _error = error,
        super(ApiClient());

  @override
  User? get user => _user;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get error => _error;

  @override
  Future<bool> login(String email, String password) async => true;

  @override
  Future<bool> register(String name, String email, String password) async => true;

  @override
  Future<void> logout() async {}
}
