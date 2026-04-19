import 'package:event_management_app_using_flutter/admin/ticket_event.dart';
import 'package:event_management_app_using_flutter/admin/upload_event.dart';
import 'package:event_management_app_using_flutter/firebase_options.dart';
import 'package:event_management_app_using_flutter/pages/booking.dart';
import 'package:event_management_app_using_flutter/pages/bottomnav.dart';
import 'package:event_management_app_using_flutter/pages/detail_page.dart';
import 'package:event_management_app_using_flutter/pages/home.dart';
import 'package:event_management_app_using_flutter/pages/signup.dart';
import 'package:event_management_app_using_flutter/services/data.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: Signup(),
    );
  }
}

