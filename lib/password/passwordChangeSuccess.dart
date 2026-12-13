import 'package:diar/Screent/sigin.dart';
import 'package:flutter/material.dart';
import 'sigin.dart';

class Passwordchangesuccess extends StatelessWidget {
  const Passwordchangesuccess({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 150,
                    color: Color(0xFF26000B),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'تم تغيير كلمة المرور بنجاح',
                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 24,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF26000B),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'يمكنك الآن تسجيل الدخول إلى حسابك \n'
                        'باستخدام كلمة المرور الجديدة',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      color: Colors.black54,
                      height: 1.8,
                    ),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: 280,
                    height: 55,

                    child: TextButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const Sigin()),
                              (route) => false,
                        );
                      },

                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFF26000B),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),

                      child: const Text(
                        'تسجيل الدخول',

                        style: TextStyle(
                          fontSize: 17,
                          fontFamily: 'Cairo',
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}