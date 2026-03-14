class AuthService {
  Future<void> login({required String email, required String password}) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  Future<void> signUp({required String email, required String password}) async {
    await Future.delayed(const Duration(seconds: 1));
  }
}
