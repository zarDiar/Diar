import 'package:diar/Screent/home.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:diar/Screent/welcome.dart';
import 'package:video_player/video_player.dart';
import 'dart:async';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة الاتصال مع Supabase
  await Supabase.initialize(
    url: 'https://eqbzfosngawlpiralepf.supabase.co',
    publishableKey: 'sb_publishable_0m1khDCbBjfSzGBLvvZ9sw_SMuFDst2',
  );

  // تشغيل التطبيق بعد اكتمال الاتصال
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home:Welcome(),
    );
  }
}