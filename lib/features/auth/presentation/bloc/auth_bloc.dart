import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;

  AuthBloc(this._repository) : super(AuthInitial()) {
    on<LoginEvent>(_onLogin);
    on<RegisterEvent>(_onRegister);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _repository.login(
        email: event.email,
        password: event.password,
      );
      emit(AuthSuccess(user: user));
    } catch (error) {
      emit(AuthFailure(message: formatAuthError(error, isLogin: true)));
    }
  }

  Future<void> _onRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _repository.registerWithCode(
        email: event.email,
        password: event.password,
        name: event.name,
        grantToken: event.grantToken,
      );
      emit(AuthSuccess(user: user));
    } catch (error) {
      emit(AuthFailure(message: formatAuthError(error, isLogin: false)));
    }
  }

  static String formatAuthError(Object error, {required bool isLogin}) {
    if (error is ClientException) {
      if (error.statusCode == 0) {
        return 'Не удалось подключиться к PocketBase (${PbClient.baseUrl}). Проверьте, что сервер запущен.';
      }
      final message = error.response['message']?.toString() ?? '';
      final lower = message.toLowerCase();
      if (isLogin &&
          (lower.contains('failed to authenticate') ||
              error.statusCode == 400)) {
        return 'Неправильно указан логин или пароль.';
      }
      if (lower.contains('неверный код') ||
          lower.contains('подтверждени') ||
          lower.contains('уже существует')) {
        return message;
      }
      if (error.statusCode >= 500) {
        return 'PocketBase временно недоступен. Попробуйте ещё раз.';
      }
      if (message.isNotEmpty) return message;
      return isLogin
          ? 'Не удалось выполнить вход. Проверьте данные.'
          : 'Не удалось создать аккаунт. Проверьте данные.';
    }
    return isLogin
        ? 'Не удалось выполнить вход: $error'
        : 'Не удалось создать аккаунт: $error';
  }
}
