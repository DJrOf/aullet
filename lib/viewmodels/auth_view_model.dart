import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool isLoggedIn = false;
  bool isLoading = false;
  String? errorMessage;

  AuthViewModel() {
    checkCurrentUser();
  }

  void checkCurrentUser() {
    isLoggedIn = _authService.currentSession != null;
    notifyListeners();
  }

  Future<bool> register(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final response = await _authService.register(email, password);
      if (response.session != null) {
        isLoggedIn = true;
        return true;
      }
      if (response.user != null) {
        // Nessuna sessione: spesso serve conferma email oppure login immediato
        try {
          final loginResponse = await _authService.login(email, password);
          isLoggedIn = loginResponse.session != null;
          if (!isLoggedIn) {
            errorMessage =
                'Account creato. Conferma l\'email oppure riprova ad accedere.';
          }
          return isLoggedIn;
        } catch (e) {
          errorMessage =
              'Account creato, ma serve accedere: ${e.toString()}';
          isLoggedIn = false;
          return false;
        }
      }
      errorMessage = 'Registrazione non riuscita. Riprova.';
      isLoggedIn = false;
      return false;
    } catch (e) {
      errorMessage = e.toString();
      isLoggedIn = false;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final response = await _authService.login(email, password);
      isLoggedIn = response.session != null;
      return isLoggedIn;
    } catch (e) {
      errorMessage = e.toString();
      isLoggedIn = false;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    isLoading = true;
    notifyListeners();
    try {
      await _authService.logout();
      isLoggedIn = false;
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
