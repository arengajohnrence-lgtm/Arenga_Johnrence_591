
import 'package:flutter/material.dart';
import 'package:modelhandling/screen/chat_screen.dart';
import 'package:modelhandling/screen/dashboard_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screen/login_screen.dart';
import 'screen/student_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://fchxlpvdjevreamywvsv.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZjaHhscHZkamV2cmVhbXl3dnN2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzE4ODMzNTQsImV4cCI6MjA4NzQ1OTM1NH0.jRvJ88DDTyFUDGS5Xk2rLFU41cbGChTM62l5d3Hvmj4',
  );
  runApp(const MyApp());
}

 
class MyApp extends StatelessWidget {

  const MyApp({super.key});

 

  @override

  Widget build(BuildContext context) {

    return MaterialApp(

      title: 'Student Info Manager',

      debugShowCheckedModeBanner: false,

      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),

        useMaterial3: true,

      ),

      home: ChatPage(username: 'John Doe'), 

    );

  }

}