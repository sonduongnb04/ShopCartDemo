import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/providers/isar_provider.dart';
import 'data/models/isar_cart_item.dart';

void main() async {
  // Ensure Flutter bindings are initialized before async operations
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Isar database
  // This must happen before runApp to ensure data is loaded before first build
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [IsarCartItemSchema],
    directory: dir.path,
  );
  
  debugPrint('[main] Isar database initialized at: ${dir.path}');

  runApp(
    // ProviderScope: Enables Riverpod for the entire app
    ProviderScope(
      overrides: [
        // Override isarProvider with the actual Isar instance
        // This allows CartNotifier to access the database
        isarProvider.overrideWithValue(isar),
      ],
      child: const MyApp(),
    ),
  );
}
