import 'package:flutter/material.dart';

enum EquipmentType {
  barbell,   // Barra
  dumbbell,  // Halteres
  cable,     // Polia / Cabo
  machine,   // Máquina
  bodyweight // Peso Corporal
}

extension EquipmentExtension on EquipmentType {
  String get nameLabel {
    switch (this) {
      case EquipmentType.barbell:
        return 'Barra';
      case EquipmentType.dumbbell:
        return 'Halteres';
      case EquipmentType.cable:
        return 'Polia';
      case EquipmentType.machine:
        return 'Máquina';
      case EquipmentType.bodyweight:
        return 'Peso Corporal';
    }
  }

  IconData get icon {
    switch (this) {
      case EquipmentType.barbell:
        return Icons.fitness_center;
      case EquipmentType.dumbbell:
        return Icons.fitness_center_outlined;
      case EquipmentType.cable:
        return Icons.alt_route_rounded;
      case EquipmentType.machine:
        return Icons.precision_manufacturing_rounded;
      case EquipmentType.bodyweight:
        return Icons.accessibility_new_rounded;
    }
  }
}

class ExerciseModel {
  final String id;
  final String name;
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final EquipmentType equipment;
  final String executionTip;
  final String imageUrl;

  const ExerciseModel({
    required this.id,
    required this.name,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.equipment,
    required this.executionTip,
    required this.imageUrl,
  });
}