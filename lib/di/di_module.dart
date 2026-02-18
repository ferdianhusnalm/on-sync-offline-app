import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@module
abstract class DiModule {
  @lazySingleton
  Dio dio() => Dio();

  @lazySingleton
  Connectivity connectivity() => Connectivity();
}
