import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../Services/owner_auth_service.dart';
import '../errorMessage//auth_errorMessage.dart';
import 'home.dart';
import 'verify_email_screen.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final service = OwnerAuthService();

  final usernameController = TextEditingController();
  final identityController = TextEditingController();
  final addressController = TextEditingController();
  final emailController = TextEditingController();

  String phoneNumber = '';
  String password = '';
  String confirmPassword = '';

  bool isPhoneValid = false;

  bool isPasswordHidden = true;
  bool isConfirmPasswordHidden = true;
  bool isLoading = false;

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
      MaterialPageRoute(builder: (_) => const Home()),
          (route) => false,
    );
  }

  // إنشاء حساب المالك
  Future<void> signUp() async {
    if (isLoading) return;

    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final identity = identityController.text.trim();
    final address = addressController.text.trim();

    // التحقق من الحقول
    if (username.isEmpty ||
        email.isEmpty ||
        identity.isEmpty ||
        address.isEmpty ||
        phoneNumber.isEmpty) {
      showMessage('يرجى تعبئة جميع الحقول');
      return;
    }

    // التحقق من رقم الهاتف
    if (!isPhoneValid) {
      showMessage('يرجى إدخال رقم هاتف صحيح');
      return;
    }

    // التحقق من البريد الإلكتروني
    if (!AuthUtils.validEmail(email)) {
      showMessage('يرجى إدخال بريد إلكتروني صحيح');
      return;
    }

    // التحقق من كلمة المرور
    final error = AuthUtils.validatePassword(password, confirmPassword);

    if (error != null) {
      showMessage(error);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // إرسال بيانات التسجيل إلى الخدمة
      await service.signUp(
        username: username,
        email: email,
        phone: phoneNumber,
        password: password,
        identity: identity,
        address: address,
      );

      if (!mounted) return;

      // الانتقال إلى صفحة التحقق
      final verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => VerifyEmailScreen(email: email)),
      );

      if (verified != true) return;

      // التحقق من الحساب بعد تأكيد البريد
      await service.completeRegistration(email);

      if (!mounted) {
        await service.rejectSession();
        return;
      }

      showMessage('تم تأكيد البريد الإلكتروني بنجاح', success: true);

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
    identityController.dispose();
    addressController.dispose();
    emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isLoading,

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
                onPressed: isLoading ? null : () => Navigator.pop(context),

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

                                borderSide: BorderSide(
                                  color: Colors.deepPurpleAccent.shade200,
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

                        // رقم الهوية
                        TextField(
                          controller: identityController,

                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],

                          decoration: const InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),

                            labelText: 'رقم الهوية',

                            labelStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              color: Colors.black,
                            ),

                            hintText: '000000000',

                            hintStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                            ),

                            suffixIcon: Icon(Icons.newspaper),
                          ),

                          keyboardType: TextInputType.number,
                        ),

                        const SizedBox(height: 20),

                        // العنوان
                        TextField(
                          controller: addressController,

                          decoration: const InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),

                            labelText: 'العنوان',

                            labelStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              color: Colors.black,
                            ),

                            hintText: 'أدخل العنوان',

                            hintStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                            ),

                            suffixIcon: Icon(Icons.place, color: Colors.blue),
                          ),

                          keyboardType: TextInputType.streetAddress,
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
                            onPressed: isLoading ? null : signUp,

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