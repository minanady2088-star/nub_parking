import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:nub_barking/app_colors.dart';

class ParkingStatusCard extends StatelessWidget {
  final int total;
  final int occupied;
  final int available;

  const ParkingStatusCard({
    super.key,
    required this.total,
    required this.occupied,
    required this.available,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFull = available == 0;
    final Color glowColor = isFull ? AppColors.neonRed : AppColors.neonGreen;
    final String statusText = isFull ? "Parking Full" : "Parking Available";

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: glowColor.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
              // Subtle gradient overlay for extra premium feel
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.02),
                ],
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isFull
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_outline,
                      color: glowColor,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: glowColor,
                        shadows: [Shadow(color: glowColor, blurRadius: 10)],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      "Total",
                      total.toString(),
                      AppColors.textPrimary,
                    ),
                    _buildStatItem(
                      "Occupied",
                      occupied.toString(),
                      AppColors.neonRed,
                    ),
                    _buildStatItem(
                      "Available",
                      available.toString(),
                      AppColors.neonGreen,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
