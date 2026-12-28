import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class MascotCard extends StatelessWidget {
  final int completedDays;
  final int goalDays;
  final int totalMinutes;
  final int totalReps;
  final String speechText;

  const MascotCard({
    super.key,
    this.completedDays = 0,
    this.goalDays = 4,
    this.totalMinutes = 0,
    this.totalReps = 0,
    this.speechText = 'Orgulho de você!',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF3B1E19),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Meta da semana',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, color: Colors.white70, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    '$completedDays/$goalDays dias',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(goalDays, (index) {
                  final isDone = index < completedDays;
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white54, width: 2),
                      color: isDone ? AppColors.primaryOrange : Colors.transparent,
                    ),
                    child: isDone ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
                  );
                }),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tempo', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text('${totalMinutes}min', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(width: 32),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Repetições', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text('$totalReps', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 0,
            bottom: 0,
            top: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Text(speechText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                const SizedBox(height: 8),
                const Icon(Icons.pets_rounded, size: 48, color: AppColors.coinGold),
              ],
            ),
          ),
        ],
      ),
    );
  }
}