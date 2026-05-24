import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nub_barking/app_colors.dart';
import 'package:nub_barking/home_screen.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _radarController;
  bool _isLoading = true;
  String _locationStatus = "Scanning for satellites...";
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // التحقق من تشغيل الـ GPS
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locationStatus = "GPS is disabled. Please enable it.";
        _isLoading = false;
      });
      return;
    }

    // طلب صلاحية الموقع
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationStatus = "Location permissions denied.";
          _isLoading = false;
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locationStatus = "Permissions permanently denied.";
        _isLoading = false;
      });
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 5));
      setState(() {
        _currentPosition = position;
        _locationStatus =
            "Location Secured\nLat: ${position.latitude.toStringAsFixed(4)}\nLng: ${position.longitude.toStringAsFixed(4)}";
        _isLoading = false;
      });
      _radarController.stop();
    } catch (e) {
      setState(() {
        _locationStatus =
            "Location search timed out.\nYou can proceed offline.";
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // أنيميشن الرادار (Radar Animation)
            Stack(
              alignment: Alignment.center,
              children: [
                if (_isLoading)
                  FadeTransition(
                    opacity: _radarController,
                    child: ScaleTransition(
                      scale: _radarController,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.neonBlue.withOpacity(0.5),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: _isLoading
                            ? AppColors.neonBlue.withOpacity(0.4)
                            : AppColors.neonGreen.withOpacity(0.4),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isLoading ? Icons.satellite_alt : Icons.my_location,
                    size: 40,
                    color: _isLoading
                        ? AppColors.neonBlue
                        : AppColors.neonGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              _locationStatus,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 50),
            // زر الدخول للوحة التحكم يظهر بعد الانتهاء من التحميل
            if (!_isLoading)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
                icon: const Icon(Icons.dashboard),
                label: const Text("Enter Dashboard"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonGreen.withOpacity(0.2),
                  foregroundColor: AppColors.neonGreen,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.neonGreen),
                  ),
                ),
              ),

            // زر لتخطي البحث عن الموقع والدخول مباشرة
            if (_isLoading)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                    );
                  },
                  child: const Text(
                    "Skip for now",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
