import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:diar/Screent/welcome.dart';
import 'package:diar/Screent/home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // الاتصال مع Supabase
  await Supabase.initialize(
    url: 'https://eqbzfosngawlpiralepf.supabase.co',
    publishableKey: 'sb_publishable_0m1khDCbBjfSzGBLvvZ9sw_SMuFDst2',
  );

  // التأكد من وجود جلسة محفوظة
  debugPrint(
    'Session exists: ${Supabase.instance.client.auth.currentSession != null}',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      home: StreamBuilder<AuthState>(
        stream: supabase.auth.onAuthStateChange,

        builder: (context, snapshot) {
          final session = supabase.auth.currentSession;

          if (session != null) {
            return const Home();
          } else {
            return Welcome();
          }
        },
      ),
    );
  }
}