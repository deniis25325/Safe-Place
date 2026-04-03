import 'package:safe_place/features/home/domain/models/crime_zone.dart';
import 'package:safe_place/features/home/domain/repositories/crime_repository.dart';

class MockCrimeRepository implements CrimeRepository {
  @override
  List<CrimeZone> getZones() {
    return const [
      CrimeZone(
        id: 'santiago-centro',
        title: 'Santiago Centro',
        district: 'Zona civica',
        riskLevel: RiskLevel.high,
        activeReports: 27,
        resolutionRate: 42,
        trendLabel: '+12% ultima semana',
        summary: 'Alta densidad de reportes nocturnos y hurtos en horas punta.',
        latitude: -33.4489,
        longitude: -70.6693,
        mapX: 0.48,
        mapY: 0.42,
      ),
      CrimeZone(
        id: 'estacion-central',
        title: 'Estacion Central',
        district: 'Entorno terminal',
        riskLevel: RiskLevel.high,
        activeReports: 21,
        resolutionRate: 39,
        trendLabel: '+8% ultima semana',
        summary: 'Concentracion de reportes en zonas de alto flujo peatonal.',
        latitude: -33.4528,
        longitude: -70.7005,
        mapX: 0.27,
        mapY: 0.47,
      ),
      CrimeZone(
        id: 'providencia',
        title: 'Providencia',
        district: 'Bellavista y ejes comerciales',
        riskLevel: RiskLevel.medium,
        activeReports: 14,
        resolutionRate: 61,
        trendLabel: '-3% ultima semana',
        summary:
            'Variacion moderada con focos en corredores comerciales y ocio.',
        latitude: -33.4310,
        longitude: -70.6167,
        mapX: 0.66,
        mapY: 0.34,
      ),
      CrimeZone(
        id: 'nunoa',
        title: 'Nunoa',
        district: 'Area residencial',
        riskLevel: RiskLevel.medium,
        activeReports: 11,
        resolutionRate: 67,
        trendLabel: '-1% ultima semana',
        summary:
            'Riesgo controlado con algunos puntos sensibles en horarios de salida.',
        latitude: -33.4569,
        longitude: -70.5979,
        mapX: 0.74,
        mapY: 0.52,
      ),
      CrimeZone(
        id: 'las-condes',
        title: 'Las Condes',
        district: 'Sector financiero',
        riskLevel: RiskLevel.low,
        activeReports: 6,
        resolutionRate: 78,
        trendLabel: '-11% ultima semana',
        summary: 'Menor volumen de incidentes y mejor capacidad de respuesta.',
        latitude: -33.4080,
        longitude: -70.5670,
        mapX: 0.83,
        mapY: 0.29,
      ),
    ];
  }
}
