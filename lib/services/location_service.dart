import 'package:geolocator/geolocator.dart';

/// จุดตำแหน่งหนึ่งจุดจาก GPS
class LocationFix {
  final double latitude;
  final double longitude;

  /// ความคลาดเคลื่อนแนวราบ (เมตร) — ยิ่งน้อยยิ่งแม่น
  final double accuracy;
  final DateTime timestamp;

  /// อุปกรณ์รายงานว่าตำแหน่งนี้มาจากแอปจำลองตำแหน่ง (Android)
  final bool isMocked;

  const LocationFix({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.timestamp,
    this.isMocked = false,
  });
}

enum LocationAccess { granted, serviceOff, denied, deniedForever }

/// แหล่งตำแหน่ง — แยกเป็น interface เพื่อให้ทดสอบ GameStore ได้โดยไม่ต้องมี GPS จริง
abstract class LocationSource {
  /// ตรวจว่าเปิด GPS และได้รับสิทธิ์หรือยัง (ขอสิทธิ์ถ้ายังไม่เคยขอ)
  Future<LocationAccess> prepare();

  Stream<LocationFix> fixes();
}

class GeolocatorSource implements LocationSource {
  const GeolocatorSource();

  @override
  Future<LocationAccess> prepare() async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocationAccess.serviceOff;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return switch (permission) {
      LocationPermission.denied => LocationAccess.denied,
      LocationPermission.deniedForever => LocationAccess.deniedForever,
      _ => LocationAccess.granted,
    };
  }

  @override
  Stream<LocationFix> fixes() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 3,
      ),
    ).map(
      (p) => LocationFix(
        latitude: p.latitude,
        longitude: p.longitude,
        accuracy: p.accuracy,
        timestamp: p.timestamp,
        isMocked: p.isMocked,
      ),
    );
  }
}
