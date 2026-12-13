import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import '../Services/password_reset_service.dart';
import '../errorMessage//auth_errorMessage.dart';
import 'passwordChangeSuccess.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final service = PasswordResetService();

  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final newPasswordController = TextEditingController();

  int currentStep = 1;

  bool isPasswordVisible = false;
  bool isConPasswordVisible = false;
  bool isLoading = false;
  bool isPasswordUpdated = false;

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

  // المرحلة الأولى: إرسال رمز التحقق
  Future<void> sendOtp() async {
    if (isLoading) return;

    final email = emailController.text.trim();

    if (!AuthUtils.validEmail(email)) {
      showMessage('يرجى إدخال بريد إلكتروني صحيح');
      return;
    }

    setState(() => isLoading = true);

    try {
      await service.sendOtp(email);

      if (!mounted) return;

      otpController.clear();

      setState(() {
        currentStep = 2;
      });

      showMessage(
        'إذا كان البريد مسجلاً فسيتم إرسال رمز التحقق إليه',
        success: true,
      );
    } catch (e) {
      showMessage(AuthUtils.message(e));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // المرحلة الثانية: التحقق من الرمز
  Future<void> verifyCode() async {
    if (isLoading) return;

    final email = emailController.text.trim();
    final code = otpController.text.trim();

    if (!AuthUtils.validCode(code)) {
      showMessage('أدخل رمز التحقق المكون من 6 أرقام');
      return;
    }

    setState(() => isLoading = true);

    try {
      await service.verifyResetCode(email, code);

      if (!mounted) {
        await service.cancelRecovery();
        return;
      }

      setState(() {
        currentStep = 3;
      });
    } catch (e) {
      showMessage(AuthUtils.message(e));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // المرحلة الثالثة: تغيير كلمة المرور
  Future<void> resetPassword() async {
    if (isLoading) return;

    final password = passwordController.text;
    final confirmation = newPasswordController.text;

    if (!isPasswordUpdated) {
      final error = AuthUtils.validatePassword(password, confirmation);

      if (error != null) {
        showMessage(error);
        return;
      }
    }

    setState(() => isLoading = true);

    try {
      // تحديث كلمة المرور مرة واحدة
      if (!isPasswordUpdated) {
        await service.resetPassword(password);

        isPasswordUpdated = true;
      }

      // إنهاء جلسة الاستعادة
      await service.finishRecovery();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Passwordchangesuccess()),
      );
    } catch (e) {
      if (isPasswordUpdated) {
        showMessage(
          'تم تغيير كلمة المرور، لكن تعذر إنهاء الجلسة. '
              'يرجى إعادة المحاولة',
        );
      } else {
        showMessage(AuthUtils.message(e));
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // الرجوع إلى المرحلة السابقة
  Future<void> previousStep() async {
    if (isLoading) return;

    if (isPasswordUpdated) {
      await resetPassword();
      return;
    }

    if (currentStep == 1) {
      Navigator.pop(context);
      return;
    }

    if (currentStep == 2) {
      otpController.clear();

      setState(() {
        currentStep = 1;
      });

      return;
    }

    setState(() => isLoading = true);

    try {
      await service.cancelRecovery();

      if (!mounted) return;

      otpController.clear();
      passwordController.clear();
      newPasswordController.clear();

      setState(() {
        currentStep = 1;
        isPasswordVisible = false;
        isConPasswordVisible = false;
      });

      showMessage('يرجى طلب رمز تحقق جديد');
    } catch (e) {
      showMessage(AuthUtils.message(e));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    otpController.dispose();
    passwordController.dispose();
    newPasswordController.dispose();

    super.dispose();
  }

  // واجهة إدخال البريد الإلكتروني
  Widget emailStep() {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 15),

          child: Text(
            'نسيان كلمة المرور؟ ',
            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 20,
              color: Color(0xFF26000B),
              height: 1.6,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const Padding(
          padding: EdgeInsets.only(top: 15),

          child: Text(
            'أدخل بريدك الإلكتروني المرتبط بحسابك \n'
                'لنرسل لك رمز التحقق',

            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF26000B),
              height: 1.6,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),

          child: TextFormField(
            controller: emailController,

            readOnly: isLoading,

            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,

            keyboardType: TextInputType.emailAddress,

            decoration: InputDecoration(
              hintText: 'البريد الإلكتروني',

              suffixIcon: const Icon(
                Icons.email_outlined,
                color: Colors.black54,
                size: 30,
              ),

              prefixIconConstraints: const BoxConstraints(maxWidth: 55),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),

                borderSide: const BorderSide(color: Colors.black12, width: 1.2),
              ),
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),

          child: SizedBox(
            width: double.infinity,
            height: 55,

            child: ElevatedButton(
              onPressed: isLoading ? null : sendOtp,

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26000B),

                foregroundColor: Colors.white,
                elevation: 2,
              ),

              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('إرسال رمز التحقق'),
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.only(top: 20),

          child: TextButton(
            onPressed: isLoading ? null : previousStep,

            child: const Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                Text(
                  'العودة إلى تسجيل الدخول',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF690018),
                    height: 1.6,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(width: 7),

                Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFF690018),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // واجهة التحقق من الرمز
  Widget otStep() {
    return Column(
      children: [
        const SizedBox(height: 10),

        const Text(
          'التحقق من البريد الإلكتروني',

          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            color: Color(0xFF26000B),
          ),
        ),

        const SizedBox(height: 15),

        const Text(
          'أدخل رمز التحقق الذي تم إرساله '
              'إلى بريدك الإلكتروني',

          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Cairo',
            color: Color(0xFF26000B),
          ),
        ),

        const SizedBox(height: 30),

        Pinput(
          controller: otpController,

          length: 6,
          enabled: !isLoading,

          keyboardType: TextInputType.number,
          closeKeyboardWhenCompleted: false,

          inputFormatters: [FilteringTextInputFormatter.digitsOnly],

          defaultPinTheme: PinTheme(
            width: 48,
            height: 55,

            textStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
              color: Color(0xFF26000B),
            ),

            decoration: BoxDecoration(
              border: Border.all(color: Colors.black38, width: 1.3),

              borderRadius: BorderRadius.circular(12),

              color: Colors.white,
            ),
          ),

          focusedPinTheme: PinTheme(
            width: 48,
            height: 55,

            textStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
              color: Color(0xFF26000B),
            ),

            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF690018), width: 2),

              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: 280,
          height: 55,

          child: ElevatedButton(
            onPressed: isLoading ? null : verifyCode,

            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF26000B),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),

            child: isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
              'التحقق من الرمز',

              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // واجهة إنشاء كلمة مرور جديدة
  Widget newPasswordStep() {
    return Column(
      children: [
        const SizedBox(height: 20),

        const Text(
          'إنشاء كلمة مرور جديدة',

          style: TextStyle(
            fontSize: 23,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),

        const SizedBox(height: 20),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),

          child: TextFormField(
            controller: passwordController,

            readOnly: isLoading || isPasswordUpdated,

            obscureText: !isPasswordVisible,

            textDirection: TextDirection.rtl,

            decoration: InputDecoration(
              hintText: 'كلمة المرور الجديدة',

              prefixIcon: IconButton(
                icon: Icon(
                  isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                ),

                onPressed: () {
                  setState(() {
                    isPasswordVisible = !isPasswordVisible;
                  });
                },
              ),

              suffixIcon: const Icon(Icons.lock_outline, color: Colors.black38),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),

                borderSide: const BorderSide(
                  color: Color(0xFF26000B),
                  width: 2,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),

          child: TextFormField(
            controller: newPasswordController,

            readOnly: isLoading || isPasswordUpdated,

            obscureText: !isConPasswordVisible,

            textDirection: TextDirection.rtl,

            decoration: InputDecoration(
              hintText: 'تأكيد كلمة المرور ',

              suffixIcon: const Icon(Icons.lock_outline, color: Colors.black38),

              prefixIcon: IconButton(
                icon: Icon(
                  isConPasswordVisible
                      ? Icons.visibility
                      : Icons.visibility_off,
                ),

                onPressed: () {
                  setState(() {
                    isConPasswordVisible = !isConPasswordVisible;
                  });
                },
              ),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),

                borderSide: const BorderSide(
                  color: Color(0xFF26000B),
                  width: 2,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: 280,
          height: 55,

          child: ElevatedButton(
            onPressed: isLoading ? null : resetPassword,

            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF26000B),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),

            child: isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
              isPasswordUpdated ? 'إنهاء الجلسة' : 'تغيير كلمة المرور',

              style: const TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isLoading && currentStep == 1,

      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !isLoading) {
          previousStep();
        }
      },

      child: Scaffold(
        backgroundColor: Colors.white,

        appBar: AppBar(
          backgroundColor: const Color(0xFF3B0012),

          centerTitle: true,

          title: Text(
            currentStep == 1
                ? 'استعادة كلمة المرور'
                : currentStep == 2
                ? 'التحقق من البريد الإلكتروني'
                : 'إنشاء كلمة مرور جديدة',

            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),

          leading: currentStep == 1
              ? const SizedBox.shrink()
              : BackButton(
            color: Colors.white,

            onPressed: isLoading ? null : previousStep,
          ),
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            child: SizedBox(
              width: double.infinity,

              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 10),

                    child: Image.asset(
                      'assets/الشعار.png',
                      height: 170,
                      fit: BoxFit.contain,
                    ),
                  ),

                  if (currentStep == 1)
                    emailStep()
                  else if (currentStep == 2)
                    otStep()
                  else
                    newPasswordStep(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}