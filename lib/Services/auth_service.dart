import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
AuthService({SupabaseClient? client})
    : client = client ?? Supabase.instance.client;

final SupabaseClient client;

// إلغاء الجلسة غير الصالحة لأسباب أمنية
Future<void> rejectSession() async {
await client.auth.signOut(
scope: SignOutScope.local,
);
}

// إنشاء الحساب وإرسال رمز التحقق
Future<void> register(
String email,
String password,
Map<String, dynamic> data,
) async {
final result = await client.auth.signUp(
email: email.trim(),
password: password,
data: data,
);

if (result.session != null) {
await rejectSession();

throw AuthException(
'يجب تفعيل تأكيد البريد الإلكتروني في النظام',
);
}

if (result.user == null) {
throw AuthException('تعذر إنشاء الحساب');
}

if (result.user?.identities?.isEmpty == true) {
throw AuthException(
'تعذر التسجيل بهذا البريد، يرجى تسجيل الدخول أو إعادة إرسال الرمز',
);
}
}

// التحقق من رمز OTP
Future<void> verify(
String email,
String code,
) async {
final result = await client.auth.verifyOTP(
email: email.trim(),
token: code.trim(),
type: OtpType.email,
);

if (result.session == null ||
result.user?.emailConfirmedAt == null ||
result.user?.email?.toLowerCase() !=
email.trim().toLowerCase()) {
if (result.session != null) {
await rejectSession();
}

throw AuthException(
'تعذر تأكيد البريد الإلكتروني',
);
}
}

// إكمال التسجيل بعد تأكيد البريد
Future<void> completeRegistration(
String email, {
int? roleId,
}) async {
try {
await checkAccount(
email: email,
roleId: roleId,
);
} catch (_) {
await rejectSession();
rethrow;
}
}

// إعادة إرسال رمز التحقق
Future<void> resend(String email) async {
await client.auth.resend(
type: OtpType.signup,
email: email.trim(),
);
}

// التحقق من الحساب والصلاحيات
Future<Map<String, dynamic>> checkAccount({
int? roleId,
String? email,
}) async {
final user = client.auth.currentUser;

if (user == null ||
client.auth.currentSession == null ||
user.emailConfirmedAt == null ||
(email != null &&
user.email?.toLowerCase() !=
email.trim().toLowerCase())) {
throw AuthException(
'لم يتم تأكيد البريد أو تسجيل الدخول',
);
}

final profile = await client
    .from('users')
    .select('role_id, is_active')
    .eq('auth_id', user.id)
    .maybeSingle();

if (profile == null ||
profile['is_active'] != true) {
throw AuthException(
'الحساب غير موجود أو غير نشط',
);
}

if (roleId != null &&
profile['role_id'] != roleId) {
throw AuthException(
'نوع الحساب غير مطابق',
);
}

return profile;
}

// تسجيل الدخول
Future<Map<String, dynamic>> login(
String email,
String password, {
int? roleId,
}) async {
final result =
await client.auth.signInWithPassword(
email: email.trim(),
password: password,
);

try {
if (result.session == null) {
throw AuthException(
'تعذر بدء الجلسة',
);
}

return await checkAccount(
roleId: roleId,
email: email,
);
} catch (_) {
if (result.session != null) {
await rejectSession();
}

rethrow;
}
}
}