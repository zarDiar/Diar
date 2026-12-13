import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:diar/Screent/typetall.dart';
import 'package:diar/Screent/home.dart';

import 'package:diar/Services/auth_service.dart';
import 'package:diar/Utils/auth_utils.dart';
import 'signupSearch.dart';

class Sigin extends StatefulWidget {
  const Sigin({super.key});

  @override
  State<Sigin> createState() => _SiginState();
}

class _SiginState extends State<Sigin> {

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  final service = AuthService();

  final supabase = Supabase.instance.client;

  bool isLoading = false;
  bool isGoogleLoading = false;

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> login() async {
    if (isLoading) return;

    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage(
        'يرجى إدخال البريد الإلكتروني وكلمة المرور',
      );
      return;
    }

    if (!AuthUtils.validEmail(email)) {
      showMessage(
        'يرجى إدخال بريد إلكتروني صحيح',
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await service.login(email, password);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const Home(),
        ),
      );

    } catch (e) {
      showMessage(AuthUtils.message(e));

    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> signInWithGoogle() async {
    if (isLoading || isGoogleLoading) return;

    setState(() {
      isGoogleLoading = true;
    });

    try {
      final opened = await supabase.auth.signInWithOAuth(
        OAuthProvider.google,

        redirectTo: kIsWeb
            ? null
            : 'com.diar.app://login-callback/',

        authScreenLaunchMode: kIsWeb
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,

        queryParams: {
          'prompt': 'select_account',
        },
      );

      if (!opened) {
        showMessage(
          'تعذر فتح تسجيل الدخول بجوجل',
        );
      }

    } catch (e) {
      showMessage(
        'فشل تسجيل الدخول بجوجل: $e',
      );

    } finally {
      if (mounted) {
        setState(() {
          isGoogleLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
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
                'تسجيل الدخول',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Cairo',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),

      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),

            child: Center(
              child: Container(
                margin: const EdgeInsets.only(top: 20),
                width: 330,


                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),

                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),

                child: Column(
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,

                      child: Container(
                        margin: const EdgeInsets.all(20),

                        child: Column(
                          children: [

                            TextField(
                              controller: emailController,

                              decoration: const InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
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

                                suffixIcon: Icon(
                                  Icons.alternate_email,
                                ),
                              ),

                              keyboardType:
                              TextInputType.emailAddress,
                            ),

                            const SizedBox(height: 20),

                            TextField(
                              controller: passwordController,

                              decoration: const InputDecoration(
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

                                hintText: 'أدخل كلمة المرور',

                                hintStyle: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 14,
                                ),

                                suffixIcon: Icon(
                                  Icons.visibility_off_outlined,
                                ),
                              ),

                              keyboardType:
                              TextInputType.visiblePassword,

                              obscureText: true,
                            ),

                            Align(
                              alignment: Alignment.centerLeft,

                              child: TextButton(
                                onPressed: () {},

                                child: Text(
                                  "هل نسيت كلمة المرور؟",

                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    color: Colors.red.shade800,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 40),

                            SizedBox(
                              width: 240,
                              height: 55,

                              child: ElevatedButton(
                                onPressed:
                                isLoading ? null : login,

                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                  const Color(0xFF26000B),

                                  foregroundColor: Colors.white,
                                  elevation: 3,

                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10),
                                  ),
                                ),

                                child: isLoading
                                    ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                                    : const Text(
                                  'تسجيل الدخول',

                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 16,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.end,

                              children: [
                                Text(
                                  "ليس لديك حساب؟",

                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red.shade700,
                                  ),
                                ),

                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,

                                      MaterialPageRoute(
                                        builder: (context) =>
                                            Typetall(),
                                      ),
                                    );
                                  },

                                  child: Text(
                                    "إنشاء حساب جديد",

                                    style: TextStyle(
                                      fontSize: 12,

                                      color: Colors.red.shade700,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            const Row(
                              children: [
                                Expanded(
                                  child: Divider(),
                                ),

                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),

                                  child: Text('or'),
                                ),

                                Expanded(
                                  child: Divider(),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            SizedBox(
                              width: double.infinity,
                              height: 52,

                              child: OutlinedButton(
                                onPressed:
                                isLoading || isGoogleLoading
                                    ? null
                                    : signInWithGoogle,

                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(
                                    double.infinity,
                                    50,
                                  ),

                                  side: const BorderSide(
                                    color: Color(0xFFDDDDDD),
                                  ),

                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10),
                                  ),
                                ),

                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,

                                  children: [
                                    Image.asset(
                                      'assets/google.jpg',
                                      width: 24,
                                      height: 24,
                                    ),

                                    const SizedBox(width: 12),

                                    const Text(
                                      'المتابعة بأستخدام Google',

                                      style: TextStyle(
                                        color: Colors.blueAccent,
                                        fontSize: 16,
                                        fontFamily: 'Cairo',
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
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}