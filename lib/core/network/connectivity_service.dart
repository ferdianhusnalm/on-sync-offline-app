import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class ConnectivityService {
  final Connectivity _connectivity;
  ConnectivityService(this._connectivity);

  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  Stream<bool> get onConnectionChanged => _controller.stream;

  Future<bool> get isOnline async {
    final res = await _connectivity.checkConnectivity();
    return res != ConnectivityResult.none;
  }

  void start() {
    _connectivity.onConnectivityChanged.listen((res) {
      _controller.add(res != ConnectivityResult.none);
    });
  }

  void dispose() {
    _controller.close();
  }
}
