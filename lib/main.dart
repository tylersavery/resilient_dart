import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resilient_dart/repositories/user_repository.dart';
import 'package:resilient_dart/screens/home_screen.dart';
import 'package:resilient_dart/screens/users_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => UserRepository()..loadUsers(),
      child: const MyApp(),
    ),
  );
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
      home: const HomeScreen(),
      // home: const UsersScreen(),
    );
  }
}
