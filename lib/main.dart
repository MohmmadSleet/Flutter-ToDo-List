import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ui_data/Login.dart';
import 'ui_data/HomePage.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskController(),
      child: MaterialApp(
        home: Login(),
      ),
    ),
  );
}