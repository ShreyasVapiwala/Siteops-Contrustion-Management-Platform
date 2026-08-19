import 'dart:async';
import 'package:workmanager/workmanager.dart';
import 'connectivity_service.dart';
import 'sync_service.dart';

// Background task callback
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await SyncService.instance.syncAll();
      return true;
    } catch (e) {
      print('Background sync failed: $e');
      return false;
    }
  });
}

class SyncScheduler {
  static final SyncScheduler instance = SyncScheduler._init();
  final ConnectivityService _connectivity = ConnectivityService.instance;
  final SyncService _syncService = SyncService.instance;
  
  StreamSubscription? _connectivitySubscription;
  Timer? _periodicSyncTimer;

  SyncScheduler._init();

  Future<void> initialize() async {
    // Initialize WorkManager for background tasks
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );

    // Register periodic sync task (every 15 minutes)
    await Workmanager().registerPeriodicTask(
      'periodic-sync',
      'syncTask',
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );

    // Listen for connectivity changes and sync when connected
    _connectivitySubscription = _connectivity.connectionStatus.listen((isConnected) {
      if (isConnected) {
        print('Internet connected, triggering sync...');
        _syncService.syncAll();
      }
    });

    // Also run periodic sync in foreground (as backup)
    _startPeriodicSync();
  }

  void _startPeriodicSync() {
    _periodicSyncTimer?.cancel();
    _periodicSyncTimer = Timer.periodic(const Duration(minutes: 15), (timer) async {
      final isConnected = await _connectivity.isConnected();
      if (isConnected) {
        print('Periodic sync triggered');
        await _syncService.syncAll();
      }
    });
  }

  Future<void> triggerManualSync() async {
    print('Manual sync triggered');
    await _syncService.syncAll();
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _periodicSyncTimer?.cancel();
  }

  Future<void> cancelAllTasks() async {
    await Workmanager().cancelAll();
  }
}
