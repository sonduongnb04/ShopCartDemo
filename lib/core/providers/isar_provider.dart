import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

/// Isar database provider for dependency injection
///
/// This provider is overridden in main.dart with the actual Isar instance.
/// All notifiers access the database through this provider.
///
/// INITIALIZATION FLOW:
/// 1. main.dart calls: Isar.open([IsarCartItemSchema])
/// 2. Wraps app in ProviderScope with override
/// 3. CartNotifier reads this provider in build()
/// 4. All subsequent operations use the same Isar instance
///
/// BENEFITS:
/// - Dependency injection: Easy to swap with mock for testing
/// - Single instance: No duplicate database handles
/// - Thread-safe: Isar handles concurrent access internally
/// - Lifecycle management: Database closes when app terminates
final isarProvider = Provider<Isar>((ref) {
  throw UnimplementedError(
    'isarProvider must be overridden in ProviderScope with actual Isar instance. '
    'Did you forget to set it up in main.dart?'
  );
});
