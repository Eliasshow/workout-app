import 'package:flutter/material.dart';

enum TrainingFocus {
  strength,
  hypertrophy,
  endurance,
  light,
}

extension TrainingFocusExtension on TrainingFocus {
  String get title {
    switch (this) {
      case TrainingFocus.strength:
        return 'Força';
      case TrainingFocus.hypertrophy:
        return 'Hipertrofia';
      case TrainingFocus.endurance:
        return 'Resistência';
      case TrainingFocus.light:
        return 'Leve / Ativo';
    }
  }

  String get description {
    switch (this) {
      case TrainingFocus.strength:
        return 'Cargas elevadas · 3 a 5 reps · Descanso longo (2-3 min)';
      case TrainingFocus.hypertrophy:
        return 'Carga moderada/alta · 8 a 12 reps · Foco em volume';
      case TrainingFocus.endurance:
        return 'Carga leve/moderada · 15+ reps · Descanso curto (30-45s)';
      case TrainingFocus.light:
        return 'Mobilidade e regeneração · Tensão controlada';
    }
  }

  IconData get icon {
    switch (this) {
      case TrainingFocus.strength:
        return Icons.fitness_center_rounded;
      case TrainingFocus.hypertrophy:
        return Icons.local_fire_department_rounded;
      case TrainingFocus.endurance:
        return Icons.bolt_rounded;
      case TrainingFocus.light:
        return Icons.spa_rounded;
    }
  }

  Color get color {
    switch (this) {
      case TrainingFocus.strength:
        return const Color(0xFFD32F2F); // Vermelho Intenso
      case TrainingFocus.hypertrophy:
        return const Color(0xFFE65100); // Laranja Fogo
      case TrainingFocus.endurance:
        return const Color(0xFF0288D1); // Azul Elétrico
      case TrainingFocus.light:
        return const Color(0xFF388E3C); // Verde Regenerativo
    }
  }

  int get defaultRestSeconds {
    switch (this) {
      case TrainingFocus.strength:
        return 150; // 2 min e 30 seg
      case TrainingFocus.hypertrophy:
        return 90;  // 1 min e 30 seg
      case TrainingFocus.endurance:
        return 45;  // 45 seg
      case TrainingFocus.light:
        return 30;  // 30 seg
    }
  }

  double get coinMultiplier {
    switch (this) {
      case TrainingFocus.strength:
        return 1.3;
      case TrainingFocus.hypertrophy:
        return 1.2;
      case TrainingFocus.endurance:
        return 1.1;
      case TrainingFocus.light:
        return 1.0;
    }
  }
}