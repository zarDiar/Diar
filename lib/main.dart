import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:diar/Screent/welcome.dart';
import 'package:diar/Screent/home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://eqbzfosngawlpiralepf.supabase.co',
    publishableKey:
    'sb_publishable_0m1khDCbBjfSzGBLvvZ9sw_SMuFDst2',
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final supabase = Supabase.instance.client;

  final navigatorKey = GlobalKey<NavigatorState>();

  final messengerKey = GlobalKey<ScaffoldMessengerState>();

  StreamSubscription<AuthState>? authSubscription;

  late final Widget initialPage;

  String? displayedUserId;

  @override
  void initState() {
    super.initState();

    displayedUserId =
        supabase.auth.currentSession?.user.id;

    initialPage = displayedUserId == null
        ? const  Welcome()
        : const Home();

    authSubscription =
        supabase.auth.onAuthStateChange.listen(
              (data) {
            if (data.event != AuthChangeEvent.initialSession &&
                data.event != AuthChangeEvent.signedIn &&
                data.event != AuthChangeEvent.signedOut &&
                data.event != AuthChangeEvent.tokenRefreshed) {
              return;
            }

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;

              final userId =
                  supabase.auth.currentSession?.user.id;

              if (userId == displayedUserId) return;

              final navigator = navigatorKey.currentState;

              if (navigator == null) return;

              displayedUserId = userId;

              navigator.pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => userId == null
                      ? const Welcome()
                      : const Home(),
                ),
                    (route) => false,
              );
            });

            WidgetsBinding.instance.ensureVisualUpdate();
          },
          onError: (Object error) {
            if (!mounted) return;

            final message = error is AuthException
                ? error.message
                : error.toString();

            final googleRestricted =
            message.toLowerCase().contains(
              'google login is allowed for property seekers only'
            );

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;

              messengerKey.currentState?.showSnackBar(
                SnackBar(
                  content: Text(
                    googleRestricted
                        ? 'تسجيل الدخول باستخدام Google متاح للباحث فقط'
                        : 'تعذر إكمال المصادقة: $message',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            });

            WidgetsBinding.instance.ensureVisualUpdate();
          },
        );
  }

  @override
  void dispose() {
    authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      home: initialPage,
    );
  }
}