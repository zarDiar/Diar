import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:diar/Screent/welcome.dart';
import 'home.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/foundation.dart';

class Signupsearch extends StatefulWidget {
  const Signupsearch({super.key});

  @override
  State<Signupsearch> createState() => _SignupsearchState();
}

class _SignupsearchState extends State<Signupsearch> {
  String phoneNumber = '';
  String password = '';
  String confirmPassword = '';
  bool isPasswordHidden = true;
  bool isConfirmPasswordHidden = true;

  // إضافات الربط مع Supabase
  final supabase = Supabase.instance.client;
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  bool isLoading = false;

  void signInWithGoogle() async {
    try {
      await supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb
            ? 'http://localhost:3000/'
            : 'com.diar.app://login-callback/',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل تسجيل الدخول: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void signUp() async {
    final username = usernameController.text.trim();
    final email = emailController.text.trim();

    if (username.isEmpty || email.isEmpty || phoneNumber.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى تعبئة جميع الحقول')));
      return;
    }

    if (password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى إدخال كلمة المرور')));
      return;
    }

    if (password.length < 8) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('كلمة المرور قصيرة')));
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('كلمة المرور غير متطابقة')));
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'username': username,
          'phone': phoneNumber,
          'account_type': 'user',
        },
      );

      if (!mounted) return;

      if (response.user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إنشاء الحساب بنجاح'),
            backgroundColor: Colors.green,
          ),
        );

        // العودة إلى الصفحة الرئيسيه)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Home()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر إنشاء الحساب، حاول مرة أخرى')),
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في إنشاء الحساب: ${e.message}'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e'), backgroundColor: Colors.red),
      );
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
    return Scaffold(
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
              onPressed: () {
                Navigator.pop(context);
              },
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
                  padding: EdgeInsets.all(20),
                  width: 300,

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.black12),
                  ),

                  child: Column(
                    children: [
                      const SizedBox(width: 20),

                      TextField(
                        controller: usernameController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          labelText: "أسم المستخدم",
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

                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: IntlPhoneField(
                          initialCountryCode: 'YE',

                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 16,
                            color: Colors.black,
                          ),

                          dropdownTextStyle: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                            color: Colors.black,
                          ),

                          decoration: InputDecoration(
                            labelText: 'رقم الهاتف',

                            labelStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              color: Colors.black,
                            ),

                            hintText: 'أدخل رقم الهاتف',

                            hintStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                            ),

                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 18,
                            ),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),

                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey),
                            ),

                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.black),
                            ),
                          ),

                          onChanged: (phone) {
                            phoneNumber = phone.completeNumber;
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          labelText: "البريد الإلكتروني",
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
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                            labelText: "كلمة المرور",
                            labelStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              color: Colors.black,
                            ),
                            hintText: 'أدخل كلمة المرور ',
                            hintStyle: TextStyle(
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
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),

                            labelText: "تأكيد كلمة المرور",
                            labelStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              color: Colors.black,
                            ),
                            hintText: 'تأكيد كلمة المرور ',
                            hintStyle: TextStyle(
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

                      SizedBox(
                        width: 240,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : signUp,

                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF26000B),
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
                              : Text(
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
                      Row(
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
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: isLoading ? null : signInWithGoogle,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/google.jpg',
                                width: 24,
                                height: 24,
                              ),
                              const SizedBox(width: 12),

                              const Text(
                                'المتابعة بأستخدام'
                                'Google',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 20,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ],
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),

                            side: BorderSide(color: Color(0xFFDDDDDD)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(10),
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
    );
  }
}
