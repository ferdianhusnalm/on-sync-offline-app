import 'package:flutter/material.dart';
import 'package:labamuapp/di/injection.dart';

Future<void> configure() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
}
