import 'package:flutter/material.dart';
import 'screens/home_screen.dart'; // Yeh line zaroori hai taake HomeScreen mil sakay

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartTracker',
      debugShowCheckedModeBanner: false, // Debug ka banner hatane ke liye
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: HomeScreen(), // Yeh wo screen hai jo humne banayi thi
    );
  }
}