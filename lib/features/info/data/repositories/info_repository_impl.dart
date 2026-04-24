import 'package:avtotest/features/info/domain/entities/info_entities.dart';
import 'package:avtotest/features/info/domain/repositories/info_repository.dart';
import 'package:easy_localization/easy_localization.dart';

class InfoRepositoryImpl implements InfoRepository {
  @override
  Future<List<TrafficSign>> getTrafficSigns() async {
    return [
      const TrafficSign(name: 'traffic_signs.sign_3_1', imagePath: 'assets/images/3.1.png'),
      const TrafficSign(name: 'traffic_signs.sign_3_2', imagePath: 'assets/images/3.2.png'),
      const TrafficSign(name: 'traffic_signs.sign_2_1', imagePath: 'assets/images/2.1.png'),
      const TrafficSign(name: 'traffic_signs.sign_2_4', imagePath: 'assets/images/2.4.png'),
      const TrafficSign(name: 'traffic_signs.sign_3_27', imagePath: 'assets/images/3.27.png'),
      const TrafficSign(name: 'traffic_signs.sign_2_5', imagePath: 'assets/images/2.5.png'),
    ];
  }

  @override
  Future<List<Fine>> getFines() async {
    return [
      const Fine(violation: 'fines.violation_1', amountKey: 'fines.amount_fmt', amountArgs: ['187,500', '0.5']),
      const Fine(violation: 'fines.violation_2', amountKey: 'fines.amount_fmt', amountArgs: ['375,000', '1']),
      const Fine(violation: 'fines.violation_3', amountKey: 'fines.amount_fmt', amountArgs: ['750,000', '2']),
      const Fine(violation: 'fines.violation_4', amountKey: 'fines.amount_fmt', amountArgs: ['9,375,000', '25']),
      const Fine(violation: 'fines.violation_5', amountKey: 'fines.amount_fmt', amountArgs: ['1,125,000', '3']),
      const Fine(violation: 'fines.violation_6', amountKey: 'fines.amount_fmt', amountArgs: ['750,000', '2']),
    ];
  }
}
