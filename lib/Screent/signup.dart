import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:diar/Screent/home.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final supabase = Supabase.instance.client;

  final usernameController = TextEditingController();
  final identityController = TextEditingController();
  final addressController = TextEditingController();
  final emailController = TextEditingController();

  String phoneNumber = '';
  String password = '';
  String confirmPassword = '';

  bool isPasswordHidden = true;
  bool isConfirmPasswordHidden = true;
  bool isLoading = false;

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
      ),
    );
  }

  Future<void> signUp() async {
    if (usernameController.text.trim().isEmpty ||
        phoneNumber.isEmpty ||
        identityController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      showMessage('يرجى تعبئة جميع الحقول');
      return;
    }

    if (password.isEmpty || confirmPassword.isEmpty) {
      showMessage('يرجى إدخال كلمة المرور');
      return;
    } else if (password.length < 8) {
      showMessage('كلمة المرور قصيرة');
      return;
    } else if (password != confirmPassword) {
      showMessage('كلمة المرور غير متطابقة');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await supabase.auth.signUp(
        email: emailController.text.trim(),
        password: password,
        data: {
          'username': usernameController.text.trim(),
          'phone': phoneNumber,
          'identity_number': identityController.text.trim(),
          'address': addressController.text.trim(),
        },
      );

      if (!mounted) return;


      if (response.user != null) {
        if (response.session == null) {
          showMessage(
            'تم إرسال رسالة لتأكيد البريد الإلكتروني',
          );
        } else {
          showMessage('تم إنشاء الحساب بنجاح');
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute
            (builder: (context)=>const Home(),),
              (route)=>false,);
        }
      } else {
        showMessage('لم يتم إنشاء الحساب');
      }
    } on AuthException catch (e) {
      showMessage('خطأ في إنشاء الحساب: ${e.message}');
    } catch (e) {
      showMessage('حدث خطأ غير متوقع: $e');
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
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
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

                      TextField(
                        controller: usernameController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(10),
                            ),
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
                            contentPadding:
                            const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 18,
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Colors.grey,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors
                                    .deepPurpleAccent.shade200,
                              ),
                            ),
                          ),
                          onChanged: (phone) {
                            phoneNumber = phone.completeNumber;
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextField(
                        controller: identityController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(10),
                            ),
                          ),
                          labelText: "رقم الهوية",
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

                      TextField(
                        controller: addressController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(10),
                            ),
                          ),
                          labelText: "العنوان",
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
                          suffixIcon: Icon(
                            Icons.place,
                            color: Colors.blue,
                          ),
                        ),
                        keyboardType:
                        TextInputType.streetAddress,
                      ),

                      const SizedBox(height: 20),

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
                          suffixIcon:
                          Icon(Icons.alternate_email),
                        ),
                        keyboardType:
                        TextInputType.emailAddress,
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
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                            labelText: "كلمة المرور",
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
                                  isPasswordHidden =
                                  !isPasswordHidden;
                                });
                              },
                            ),
                          ),
                          keyboardType:
                          TextInputType.visiblePassword,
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
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                            labelText: "تأكيد كلمة المرور",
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
                          keyboardType:
                          TextInputType.visiblePassword,
                          obscureText:
                          isConfirmPasswordHidden,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: 240,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : signUp,


                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                            const Color(0xFF26000B),
                            foregroundColor: Colors.white,
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(30),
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
    );
  }
}