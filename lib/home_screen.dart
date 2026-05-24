import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:nub_barking/app_colors.dart';
import 'package:nub_barking/login_screen.dart';
import 'package:nub_barking/parking_spot.dart';
import 'package:nub_barking/parking_status_card.dart';
import 'package:nub_barking/live_status_indicator.dart';
import 'package:nub_barking/parking_grid.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<ParkingSpot> _spots;
  late DatabaseReference _dbRef;
  StreamSubscription? _dbSubscription;
  int _selectedIndex = 0;
  String _lastUpdate = "Just now";

  @override
  void initState() {
    super.initState();
    // إعداد الأماكن بشكل افتراضي (16 مكان)
    _spots = List.generate(
      3,
      (index) => ParkingSpot(id: 'A${index + 1}', isOccupied: false),
    );

    // ربط التطبيق بقاعدة بيانات Firebase Realtime Database لقراءة العداد (count)
    _dbRef = FirebaseDatabase.instance.ref('occupied_count');
    _dbSubscription = _dbRef.onValue.listen((event) {
      if (event.snapshot.value != null) {
        int count = 0;
        if (event.snapshot.value is int) {
          count = event.snapshot.value as int;
        } else {
          count = int.tryParse(event.snapshot.value.toString()) ?? 0;
        }

        setState(() {
          // تحديد حالة الأماكن بناءً على عدد السيارات بالداخل
          for (int i = 0; i < _spots.length; i++) {
            // إذا كان ترتيب المكان أقل من العداد، نعتبره مشغولاً
            _spots[i].isOccupied = (i < count);
          }
          final now = DateTime.now();
          _lastUpdate =
              "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
        });
      }
    });
  }

  @override
  void dispose() {
    _dbSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _spots.length;
    final occupied = _spots.where((s) => s.isOccupied).length;
    final available = total - occupied;

    return Scaffold(
      appBar: AppBar(
        leading: const Icon(
          Icons.local_parking,
          color: AppColors.neonBlue,
          size: 28,
        ),
        title: const Text(
          "NUB Parking",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.neonRed),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16.0, left: 8.0),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.surface,
              child: Icon(
                Icons.person_outline,
                size: 20,
                color: AppColors.neonBlue,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(top: 20.0, bottom: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Status Card
              ParkingStatusCard(
                total: total,
                occupied: occupied,
                available: available,
              ),

              const SizedBox(height: 32),

              // Visualization Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LiveStatusIndicator(lastUpdate: _lastUpdate),
                    const SizedBox(height: 24),
                    ParkingGrid(spots: _spots),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // Modern Bottom Navigation
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.neonBlue.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BottomNavigationBar(
            backgroundColor: AppColors.surface,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.neonBlue,
            unselectedItemColor: AppColors.textSecondary,
            showSelectedLabels: true,
            showUnselectedLabels: false,
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart_rounded),
                label: 'Statistics',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history_rounded),
                label: 'History',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
