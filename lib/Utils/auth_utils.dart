import 'package:supabase_flutter/supabase_flutter.dart';

class AuthUtils {
  // التحقق من البريد الإلكتروني
  static bool validEmail(String email) {
    return RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email.trim());
  }

  // التحقق من رمز OTP
  static bool validCode(String code) {
    return RegExp(
      r'^[0-9]{6}$',
    ).hasMatch(code.trim());
  }

  // التحقق من كلمة المرور
  static String? validatePassword(
      String password,
      String confirmation,
      ) {
    if (password.isEmpty ||
        confirmation.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }

    if (password.length < 8) {
      return 'كلمة المرور قصيرة';
    }

    if (password != confirmation) {
      return 'كلمة المرور غير متطابقة';
    }

    return null;
  }

  // معالجة أخطاء Supabase
  static String message(Object error) {
    if (error is! AuthException) {
      return 'حدث خطأ غير متوقع، يرجى المحاولة لاحقاً';
    }

    if (error.statusCode == '429' ||
        error.code == 'over_email_send_rate_limit' ||
        error.code == 'over_request_rate_limit') {
      return 'محاولات كثيرة، يرجى المحاولة لاحقاً';
    }

    switch (error.code) {
      case 'otp_expired':
        return 'رمز التحقق غير صحيح أو منتهي الصلاحية';

      case 'invalid_credentials':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

      case 'email_not_confirmed':
        return 'يرجى تأكيد البريد الإلكتروني أولاً';

      case 'user_already_exists':
      case 'email_exists':
        return 'البريد الإلكتروني مسجل مسبقاً';

      case 'user_not_found':
        return 'تعذر العثور على الحساب';
    }

    if (error.message
        .toLowerCase()
        .contains('error sending')) {
      return 'تعذر إرسال رمز التحقق إلى البريد الإلكتروني';
    }

    return error.message;
  }
}