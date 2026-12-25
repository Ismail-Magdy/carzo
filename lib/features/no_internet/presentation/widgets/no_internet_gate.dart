import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../screens/no_internet_screen.dart';

/// Covers the whole app with [NoInternetScreen] while the device has no
/// network, and uncovers it by itself when the network is back.
///
/// The app stays underneath, so every screen keeps its state. It starts as
/// online and stays so if connectivity can't be read: a check that fails
/// must never lock users out.
class NoInternetGate extends StatefulWidget {
  const NoInternetGate({super.key, required this.child, this.connectivity});

  final Widget child;

  /// Defaults to [Connectivity]; replaceable in tests.
  final Connectivity? connectivity;

  /// No network at all: every reported connection is "none".
  static bool isOffline(List<ConnectivityResult> results) =>
      results.isNotEmpty &&
      results.every((result) => result == ConnectivityResult.none);

  @override
  State<NoInternetGate> createState() => _NoInternetGateState();
}

class _NoInternetGateState extends State<NoInternetGate> {
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    final connectivity = widget.connectivity ?? Connectivity();
    try {
      connectivity.checkConnectivity().then(_update, onError: (_) {});
      _subscription = connectivity.onConnectivityChanged.listen(
        _update,
        onError: (_) {},
      );
    } catch (_) {
      // No connectivity plugin (e.g. unsupported platform): stay online.
    }
  }

  void _update(List<ConnectivityResult> results) {
    final offline = NoInternetGate.isOffline(results);
    if (mounted && offline != _offline) setState(() => _offline = offline);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Hidden from taps and screen readers while the page covers it.
        ExcludeSemantics(
          excluding: _offline,
          child: IgnorePointer(ignoring: _offline, child: widget.child),
        ),
        if (_offline) const Positioned.fill(child: NoInternetScreen()),
      ],
    );
  }
}
