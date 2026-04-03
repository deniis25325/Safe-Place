import 'package:safe_place/features/home/domain/models/crime_zone.dart';

abstract class CrimeRepository {
  List<CrimeZone> getZones();
}
