import '../Services//auth_service.dart';
class OwnerAuthService extends AuthService {
  // إنشاء حساب المالك
  Future<void> signUp({
    required String username,
    required String email,
    required String phone,
    required String password,
    required String identity,
    required String address,}) async {
    await register(email, password, {
      'username': username.trim(),
      'phone': phone.trim(),
      'identity_number': identity.trim(),
      'address': address.trim(),
      'user_type': 'owner',
    });}}