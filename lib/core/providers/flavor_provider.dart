import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppFlavor { user, admin }

final appFlavorProvider = Provider<AppFlavor>((ref) {
  // This will be overridden in main.dart
  throw UnimplementedError();
});
