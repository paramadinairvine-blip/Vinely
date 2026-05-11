import 'package:flutter/material.dart';

class VinelyApp extends StatelessWidget {
  const VinelyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vinely',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
      ),
      home: const HelloVinelyScreen(),
    );
  }
}

class HelloVinelyScreen extends StatelessWidget {
  const HelloVinelyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'Hello Vinely',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
