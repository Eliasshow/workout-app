export 'exercise_model.dart';
import 'exercise_model.dart';

typedef JsonMap = Map<String, dynamic>;

class RoutineExercise {
  final ExerciseModel exercise;
  final int defaultSets;
  final int defaultReps;
  final double defaultWeightKg;

  const RoutineExercise({
    required this.exercise,
    this.defaultSets = 3,
    this.defaultReps = 10,
    this.defaultWeightKg = 20.0,
  });

  RoutineExercise copyWith({
    ExerciseModel? exercise,
    int? defaultSets,
    int? defaultReps,
    double? defaultWeightKg,
  }) {
    return RoutineExercise(
      exercise: exercise ?? this.exercise,
      defaultSets: defaultSets ?? this.defaultSets,
      defaultReps: defaultReps ?? this.defaultReps,
      defaultWeightKg: defaultWeightKg ?? this.defaultWeightKg,
    );
  }

  JsonMap toJson() {
    return {
      'exercise': {
        'id': exercise.id,
        'name': exercise.name,
        'primaryMuscle': exercise.primaryMuscle,
        'secondaryMuscles': exercise.secondaryMuscles,
        'equipment': exercise.equipment.name,
        'executionTip': exercise.executionTip,
        'imageUrl': exercise.imageUrl,
      },
      'defaultSets': defaultSets,
      'defaultReps': defaultReps,
      'defaultWeightKg': defaultWeightKg,
    };
  }

  factory RoutineExercise.fromJson(JsonMap json) {
    final exMap = json['exercise'] as JsonMap? ?? {};
    final eqName = exMap['equipment']?.toString() ?? 'machine';
    final equipment = EquipmentType.values.firstWhere(
      (e) => e.name == eqName,
      orElse: () => EquipmentType.machine,
    );

    return RoutineExercise(
      exercise: ExerciseModel(
        id: exMap['id']?.toString() ?? 'custom_ex',
        name: exMap['name']?.toString() ?? 'Exercício',
        primaryMuscle: exMap['primaryMuscle']?.toString() ?? 'Geral',
        secondaryMuscles: List<String>.from(exMap['secondaryMuscles'] ?? []),
        equipment: equipment,
        executionTip: exMap['executionTip']?.toString() ?? 'Controle excêntrico e RIR 1-2.',
        imageUrl: exMap['imageUrl']?.toString() ?? '',
      ),
      defaultSets: (json['defaultSets'] as num?)?.toInt() ?? 3,
      defaultReps: (json['defaultReps'] as num?)?.toInt() ?? 10,
      defaultWeightKg: (json['defaultWeightKg'] as num?)?.toDouble() ?? 20.0,
    );
  }
}

class WorkoutRoutineModel {
  final String id;
  final String name;
  final String description;
  final List<String> targetMuscles;
  final List<RoutineExercise> exercises;
  final bool isCustom;

  const WorkoutRoutineModel({
    required this.id,
    required this.name,
    required this.description,
    required this.targetMuscles,
    required this.exercises,
    this.isCustom = false,
  });

  WorkoutRoutineModel copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? targetMuscles,
    List<RoutineExercise>? exercises,
    bool? isCustom,
  }) {
    return WorkoutRoutineModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      targetMuscles: targetMuscles ?? this.targetMuscles,
      exercises: exercises ?? this.exercises,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  JsonMap toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'targetMuscles': targetMuscles,
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'isCustom': isCustom,
    };
  }

  factory WorkoutRoutineModel.fromJson(JsonMap json) {
    final rawExercises = json['exercises'] as List? ?? [];
    return WorkoutRoutineModel(
      id: json['id']?.toString() ?? 'routine_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name']?.toString() ?? 'Treino',
      description: json['description']?.toString() ?? '',
      targetMuscles: List<String>.from(json['targetMuscles'] ?? []),
      exercises: rawExercises
          .map((e) => RoutineExercise.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      isCustom: json['isCustom'] == true,
    );
  }
}