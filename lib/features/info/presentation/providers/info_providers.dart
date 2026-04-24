import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:avtotest/features/info/data/repositories/info_repository_impl.dart';
import 'package:avtotest/features/info/domain/entities/info_entities.dart';
import 'package:avtotest/features/info/domain/repositories/info_repository.dart';

final infoRepositoryProvider = Provider<InfoRepository>((ref) {
  return InfoRepositoryImpl();
});

final trafficSignsProvider = FutureProvider<List<TrafficSign>>((ref) async {
  final repository = ref.watch(infoRepositoryProvider);
  return repository.getTrafficSigns();
});

final finesProvider = FutureProvider<List<Fine>>((ref) async {
  final repository = ref.watch(infoRepositoryProvider);
  return repository.getFines();
});
