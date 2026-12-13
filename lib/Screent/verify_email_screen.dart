import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../Services/auth_service.dart';
import '../errorMessage//auth_errorMessage.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email;

  const VerifyEmailScreen({super.key, required this.email});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final service = AuthService();
  final codeController = TextEditingController();

  bool isLoading = false;
  bool isResending = false;

  Timer? timer;
  int remainingSeconds = 60;

  bool get isBusy => isLoading || isResending;

  bool get canResend => !isBusy && remainingSeconds == 0;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  // تشغيل المؤقت
  void startTimer() {
    timer?.cancel();

    setState(() {
      remainingSeconds = 60;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (currentTimer) {
      if (!mounted) {
        currentTimer.cancel();
        return;
      }

      setState(() {
        remainingSeconds--;
      });

      if (remainingSeconds == 0) {
        currentTimer.cancel();
      }
    });
  }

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

  // التحقق من رمز البريد الإلكتروني
  Future<void> verifyCode() async {
    if (isBusy) return;

    final code = codeController.text.trim();

    if (!AuthUtils.validCode(code)) {
      showMessage('أدخلي رمز التحقق المكون من 6 أرقام');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await service.verify(widget.email, code);

      if (!mounted) {
        await service.rejectSession();
        return;
      }

      Navigator.pop(context, true);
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

  // إعادة إرسال رمز التحقق
  Future<void> resendCode() async {
    if (!canResend) return;

    setState(() {
      isResending = true;
    });

    try {
      await service.resend(widget.email);

      if (!mounted) return;

      codeController.clear();
      startTimer();

      showMessage(
        'تم طلب إعادة إرسال رمز التحقق إلى بريدك الإلكتروني',
        success: true,
      );
    } catch (e) {
      showMessage(AuthUtils.message(e));
    } finally {
      if (mounted) {
        setState(() {
          isResending = false;
        });
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    codeController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const burgundy = Color(0xFF26000B);

    return PopScope(
      canPop: !isBusy,

      child: Scaffold(
        backgroundColor: Colors.white,

        appBar: AppBar(
          backgroundColor: burgundy,
          foregroundColor: Colors.white,

          title: const Text(
            'التحقق من البريد الإلكتروني',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 16),
          ),
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              children: [
                const SizedBox(height: 45),

                const Icon(
                  Icons.mark_email_read_outlined,
                  size: 90,
                  color: burgundy,
                ),

                const SizedBox(height: 25),

                const Text(
                  'تأكيد البريد الإلكتروني',

                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'أرسلنا رمز التحقق إلى بريدك الإلكتروني',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 12),

                Directionality(
                  textDirection: TextDirection.ltr,

                  child: Text(
                    widget.email,

                    textAlign: TextAlign.center,

                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: burgundy,
                    ),
                  ),
                ),

                const SizedBox(height: 35),

                // حقل رمز التحقق
                TextField(
                  controller: codeController,

                  readOnly: isBusy,

                  keyboardType: TextInputType.number,

                  textAlign: TextAlign.center,

                  maxLength: 6,

                  autofillHints: const [AutofillHints.oneTimeCode],

                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],

                  style: const TextStyle(
                    fontSize: 25,
                    letterSpacing: 12,
                    fontWeight: FontWeight.bold,
                  ),

                  decoration: InputDecoration(
                    counterText: '',

                    hintText: '------',

                    hintStyle: const TextStyle(
                      letterSpacing: 8,
                      color: Colors.grey,
                    ),

                    labelText: 'رمز التحقق',

                    labelStyle: const TextStyle(fontFamily: 'Cairo'),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),

                      borderSide: const BorderSide(color: burgundy, width: 2),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // زر التحقق
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(
                    onPressed: isBusy ? null : verifyCode,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: burgundy,
                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                      'تحقق من الرمز',

                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // زر إعادة الإرسال
                TextButton(
                  onPressed: canResend ? resendCode : null,

                  child: Text(
                    isResending
                        ? 'جارٍ إعادة الإرسال...'
                        : remainingSeconds > 0
                        ? 'إعادة الإرسال بعد $remainingSeconds ثانية'
                        : 'لم يصلك الرمز؟ إعادة الإرسال',

                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: burgundy,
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