import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../Services/user_auth_service.dart';
import '../errorMessage//auth_errorMessage.dart';
import 'verify_email_screen.dart';
import 'home.dart';
import 'sigin.dart';

class Signupsearch extends StatefulWidget {
  const Signupsearch({super.key});

  @override
  State<Signupsearch> createState() => _SignupsearchState();
}

class _SignupsearchState extends State<Signupsearch> {
  final service = SearcherAuthService();

  final usernameController = TextEditingController();
  final emailController = TextEditingController();

  String phoneNumber = '';
  String password = '';
  String confirmPassword = '';

  bool isPhoneValid = false;

  bool isPasswordHidden = true;
  bool isConfirmPasswordHidden = true;

  bool isLoading = false;
  bool isGoogleLoading = false;

  bool get isBusy => isLoading || isGoogleLoading;

  // عرض الرسائل
  void showMessage(String message, {bool success = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // الانتقال إلى الصفحة الرئيسية
  void goToHome() {
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const Home()),
          (route) => false,
    );
  }

  // تسجيل الدخول باستخدام Google
  Future<void> signInWithGoogle() async {
    if (isBusy) return;

    setState(() {
      isGoogleLoading = true;
    });

    try {
      await service.signInWithGoogle();

      if (!mounted) return;

      showMessage('تم تسجيل الدخول باستخدام Google بنجاح', success: true);

      goToHome();
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        showMessage('تعذر تسجيل الدخول باستخدام Google');
      }
    } catch (e) {
      showMessage(AuthUtils.message(e));
    } finally {
      if (mounted) {
        setState(() {
          isGoogleLoading = false;
        });
      }
    }
  }

  // إنشاء حساب الباحث
  Future<void> signUp() async {
    if (isBusy) return;

    final username = usernameController.text.trim();
    final email = emailController.text.trim();

    if (username.isEmpty || email.isEmpty || phoneNumber.isEmpty) {
      showMessage('يرجى تعبئة جميع الحقول');
      return;
    }

    if (!isPhoneValid) {
      showMessage('يرجى إدخال رقم هاتف صحيح');
      return;
    }

    if (!AuthUtils.validEmail(email)) {
      showMessage('يرجى إدخال بريد إلكتروني صحيح');
      return;
    }

    final error = AuthUtils.validatePassword(password, confirmPassword);

    if (error != null) {
      showMessage(error);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await service.signUp(
        username: username,
        email: email,
        phone: phoneNumber,
        password: password,
      );

      if (!mounted) return;

      final verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => VerifyEmailScreen(email: email)),
      );

      if (verified != true) return;

      await service.completeRegistration(
        email,
        roleId: SearcherAuthService.roleId,
      );

      if (!mounted) {
        await service.rejectSession();
        return;
      }

      showMessage('تم إنشاء الحساب بنجاح', success: true);

      goToHome();
    } catch (e) {
      showMessage(AuthUtils.message(e));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isBusy,

      child: Scaffold(
        backgroundColor: Colors.white,

        appBar: AppBar(
          backgroundColor: const Color(0xFF26000B),
          automaticallyImplyLeading: false,
          toolbarHeight: 75,

          title: Row(
            textDirection: TextDirection.rtl,
            children: [
              const Expanded(
                child: Text(
                  'إنشاء الحساب',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              IconButton(
                onPressed: isBusy ? null : () => Navigator.pop(context),

                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ],
          ),
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Directionality(
                  textDirection: TextDirection.rtl,

                  child: Container(
                    padding: const EdgeInsets.all(20),
                    width: 300,

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.black12),
                    ),

                    child: Column(
                      children: [
                        const SizedBox(width: 20),

                        // اسم المستخدم
                        TextField(
                          controller: usernameController,

                          decoration: const InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),

                            labelText: 'أسم المستخدم',

                            labelStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              color: Colors.black,
                            ),

                            hintText: 'أدخل أسم المستخدم ',

                            hintStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                            ),

                            suffixIcon: Icon(Icons.person),
                          ),

                          keyboardType: TextInputType.name,
                        ),

                        const SizedBox(height: 20),

                        // رقم الهاتف
                        Directionality(
                          textDirection: TextDirection.ltr,

                          child: IntlPhoneField(
                            initialCountryCode: 'YE',

                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              color: Colors.black,
                            ),

                            dropdownTextStyle: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              color: Colors.black,
                            ),

                            decoration: InputDecoration(
                              labelText: 'رقم الهاتف',

                              labelStyle: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                color: Colors.black,
                              ),

                              hintText: 'أدخل رقم الهاتف',

                              hintStyle: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                              ),

                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 18,
                              ),

                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),

                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.grey,
                                ),
                              ),

                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.black,
                                ),
                              ),
                            ),

                            onChanged: (phone) {
                              phoneNumber = phone.number.trim().isEmpty
                                  ? ''
                                  : phone.completeNumber;

                              try {
                                isPhoneValid = phone.isValidNumber();
                              } catch (_) {
                                isPhoneValid = false;
                              }
                            },

                            onCountryChanged: (country) {
                              phoneNumber = '';
                              isPhoneValid = false;
                            },
                          ),
                        ),

                        const SizedBox(height: 20),

                        // البريد الإلكتروني
                        TextField(
                          controller: emailController,

                          decoration: const InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),

                            labelText: 'البريد الإلكتروني',

                            labelStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              color: Colors.black,
                            ),

                            hintText: 'أدخل البريد الإلكتروني',

                            hintStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                            ),

                            suffixIcon: Icon(Icons.alternate_email),
                          ),

                          keyboardType: TextInputType.emailAddress,
                        ),

                        const SizedBox(height: 20),

                        // كلمة المرور
                        Focus(
                          onFocusChange: (hasFocus) {
                            if (!hasFocus) {
                              setState(() {
                                isPasswordHidden = true;
                              });
                            }
                          },

                          child: TextField(
                            onChanged: (value) {
                              password = value;
                            },

                            decoration: InputDecoration(
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                              ),

                              labelText: 'كلمة المرور',

                              labelStyle: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                color: Colors.black,
                              ),

                              hintText: 'أدخل كلمة المرور ',

                              hintStyle: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                              ),

                              suffixIcon: IconButton(
                                icon: Icon(
                                  isPasswordHidden
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),

                                onPressed: () {
                                  setState(() {
                                    isPasswordHidden = !isPasswordHidden;
                                  });
                                },
                              ),
                            ),

                            keyboardType: TextInputType.visiblePassword,

                            obscureText: isPasswordHidden,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // تأكيد كلمة المرور
                        Focus(
                          onFocusChange: (hasFocus) {
                            if (!hasFocus) {
                              setState(() {
                                isConfirmPasswordHidden = true;
                              });
                            }
                          },

                          child: TextField(
                            onChanged: (value) {
                              confirmPassword = value;
                            },

                            decoration: InputDecoration(
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                              ),

                              labelText: 'تأكيد كلمة المرور',

                              labelStyle: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                color: Colors.black,
                              ),

                              hintText: 'تأكيد كلمة المرور ',

                              hintStyle: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                              ),

                              suffixIcon: IconButton(
                                icon: Icon(
                                  isConfirmPasswordHidden
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),

                                onPressed: () {
                                  setState(() {
                                    isConfirmPasswordHidden =
                                    !isConfirmPasswordHidden;
                                  });
                                },
                              ),
                            ),

                            keyboardType: TextInputType.visiblePassword,

                            obscureText: isConfirmPasswordHidden,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // زر إنشاء الحساب
                        SizedBox(
                          width: 240,
                          height: 55,

                          child: ElevatedButton(
                            onPressed: isBusy ? null : signUp,

                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF26000B),

                              foregroundColor: Colors.white,
                              elevation: 3,

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),

                            child: isLoading
                                ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                                : const Text(
                              'إنشاء الحساب',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // الفاصل
                        const Row(
                          children: [
                            Expanded(child: Divider()),

                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('or'),
                            ),

                            Expanded(child: Divider()),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // زر Google
                        SizedBox(
                          width: double.infinity,
                          height: 52,

                          child: OutlinedButton(
                            onPressed: isBusy ? null : signInWithGoogle,

                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),

                              side: const BorderSide(color: Color(0xFFDDDDDD)),

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),

                            child: isGoogleLoading
                                ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Color(0xFF26000B),
                                strokeWidth: 2,
                              ),
                            )
                                : Row(
                              mainAxisAlignment: MainAxisAlignment.center,

                              children: [
                                Image.asset(
                                  'assets/google.jpg',
                                  width: 24,
                                  height: 24,
                                ),

                                const SizedBox(width: 12),

                                const Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,

                                    child: Text(
                                      'المتابعة باستخدام Google',

                                      style: TextStyle(
                                        color: Colors.black87,
                                        fontSize: 20,
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // الانتقال إلى تسجيل الدخول
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,

                          children: [
                            const Text(
                              'لديك حساب بالفعل؟',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),

                            TextButton(
                              onPressed: isBusy
                                  ? null
                                  : () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => Sigin(),
                                  ),
                                );
                              },

                              child: const Text(
                                'تسجيل الدخول',

                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 14,
                                  color: Color(0xFF26000B),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}