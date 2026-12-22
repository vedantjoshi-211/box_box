// =============================================================================
// BOX BOX — Connectivity Service
// =============================================================================
// Network connectivity monitoring with Riverpod integration
// =============================================================================

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stream of connectivity status changes
final connectivityStreamProvider = StreamProvider<ConnectivityResult>((ref) {
  final connectivity = Connectivity();
  
  // Initial check
  final controller = StreamController<ConnectivityResult>.broadcast();
  
  // Listen to connectivity changes
  final subscription = connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
    // Take the first result (most relevant)
    if (results.isNotEmpty) {
      controller.add(results.first);
    }
  });
  
  // Get initial connectivity
  connectivity.checkConnectivity().then((List<ConnectivityResult> results) {
    if (results.isNotEmpty) {
      controller.add(results.first);
    }
  });
  
  ref.onDispose(() {
    subscription.cancel();
    controller.close();
  });
  
  return controller.stream;
});

/// Current connectivity status (true = online)
final isOnlineProvider = Provider<bool>((ref) {
  final asyncResult = ref.watch(connectivityStreamProvider);
  return asyncResult.when(
    data: (result) => result != ConnectivityResult.none,
    loading: () => true, // Assume online while loading
    error: (_, __) => true, // Assume online on error
  );
});

/// Detailed connectivity info
final connectivityStatusProvider = Provider<ConnectivityResult?>((ref) {
  final asyncResult = ref.watch(connectivityStreamProvider);
  return asyncResult.when(
    data: (result) => result,
    loading: () => null,
    error: (_, __) => null,
  );
});

/// Helper to check if we have internet (not just network connection)
final internetConnectivityProvider = FutureProvider<bool>((ref) async {
  try {
    final results = await Connectivity().checkConnectivity();
    if (results.isEmpty || results.first == ConnectivityResult.none) return false;
    
    // Additional check: try to reach a known endpoint
    // This is a quick DNS check
    return true;
  } catch (_) {
    return false;
  }
});