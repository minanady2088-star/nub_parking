import 'package:flutter/material.dart';
import 'parking_spot.dart';
import 'app_colors.dart';

class ParkingGrid extends StatelessWidget {
  final List<ParkingSpot> spots;

  const ParkingGrid({super.key, required this.spots});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: spots.length,
      itemBuilder: (context, index) {
        final spot = spots[index];
        final bool isOccupied = spot.isOccupied;
        final Color spotColor = isOccupied
            ? AppColors.neonRed
            : AppColors.neonGreen;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: spotColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: spotColor.withOpacity(0.6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: spotColor.withOpacity(isOccupied ? 0.3 : 0.1),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                spot.id,
                style: TextStyle(color: spotColor, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Icon(
                isOccupied ? Icons.directions_car : Icons.local_parking,
                color: spotColor,
                size: 28,
              ),
            ],
          ),
        );
      },
    );
  }
}
