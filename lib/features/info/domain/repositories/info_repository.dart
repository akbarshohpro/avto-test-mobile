import 'package:avtotest/features/info/domain/entities/info_entities.dart';

abstract class InfoRepository {
  Future<List<TrafficSign>> getTrafficSigns();
  Future<List<Fine>> getFines();
}
