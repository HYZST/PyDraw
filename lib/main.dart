import 'package:flutter/material.dart';
import 'views/code_sandbox/code_sandbox_page.dart';

void main() {
  runApp(const PyDrawApp());
}

class PyDrawApp extends StatelessWidget {
  const PyDrawApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PyDraw',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0d1117),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF58A6FF),
          surface: Color(0xFF161b22),
        ),
      ),
      home: const CodeSandboxPage(),
    );
  }
}
