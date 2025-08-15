import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:resilient_dart/exceptions.dart';
import 'package:resilient_dart/services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? data;
  ApiException? error;

  @override
  void initState() {
    load();
    super.initState();
  }

  void load() async {
    final apiService = ApiService();

    try {
      final result = await apiService.get('/fdsafdsf');

      setState(() {
        data = result;
      });
    } on ApiException catch (e) {
      setState(() {
        error = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Resilient Dart")),
      body: Center(
        child: Builder(
          builder: (context) {
            if (error != null) {
              return Text(error!.message, textAlign: TextAlign.center);
            }

            if (data == null) {
              return CircularProgressIndicator();
            }

            return Text(jsonEncode(data), textAlign: TextAlign.center);
          },
        ),
      ),
    );
  }
}
