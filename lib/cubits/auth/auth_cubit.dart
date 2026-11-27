import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  static const String _validEmail = 'student@narxoz.kz';
  static const String _validPassword = '123456';

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());

    await Future.delayed(const Duration(seconds: 2));

    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail == _validEmail && password == _validPassword) {
      emit(AuthSuccess(
        username: _usernameFromEmail(normalizedEmail),
        email: normalizedEmail,
      ));
    } else {
      emit(const AuthError('Invalid email or password. Please try again.'));
    }
  }

  void logout() => emit(const AuthInitial());

  String _usernameFromEmail(String email) {
    final name = email.split('@').first;
    if (name.isEmpty) return 'User';
    return name[0].toUpperCase() + name.substring(1);
  }
}
