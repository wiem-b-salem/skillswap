import 'package:flutter/material.dart';

class SkillSwapApp extends StatelessWidget {
  const SkillSwapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'SkillSwap',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(child: Text('SkillSwap')),
      ),
    );
  }
}