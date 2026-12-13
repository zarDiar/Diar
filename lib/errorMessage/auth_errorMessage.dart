import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:email_validator/email_validator.dart';

class AuthUtils {
  // التحقق من البريد الإلكتروني
  static bool validEmail(String email) {
    return EmailValidator.validate(email.trim());
  }

  // التحقق من رمز OTP
  static bool validCode(String code) {
    code = code.trim();
    if (code.length != 6) {
      return false;
    }
    for (int i = 0; i < code.length; i++) {
      if (!'0123456789'.contains(code[i])) {
        return false;
      }
    }
    return true;
  }

  // التحقق من كلمة المرور
  static String? validatePassword(String password, String confirmation) {
    if (password.isEmpty || confirmation.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }

    if (password.length < 8) {
      return 'يجب الا تقل كلمةالمرور عن 8 أحرف';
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
      return 'تم محاولات طلب الرمز كثيراً، يرجى المحاولة لاحقاً';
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

    if (error.message.toLowerCase().contains('error sending')) {
      return 'تعذر إرسال رمز التحقق إلى البريد الإلكتروني';
    }

    return error.message;
  }
}