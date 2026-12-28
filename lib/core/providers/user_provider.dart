import 'package:flutter/material.dart';
import 'package:workout_app/core/data/exercise_repository.dart';
import 'package:workout_app/core/enums/training_focus.dart';
import 'package:workout_app/core/models/mission_model.dart';
import 'package:workout_app/core/models/workout_routine_model.dart';
import 'package:workout_app/core/services/supabase_service.dart';

typedef WorkoutRecord = Map<String, dynamic>;

class UserProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();

  int _coins = 327;
  int _weeklyGoalDays = 4;
  int _completedDaysThisWeek = 3;
  int _streakDays = 3;
  bool _isLoading = false;

  // PERFIL E AVATAR
  String _userName = 'GM';
  String _userTag = '@victorbrian';
  String _alphaCode = 'ALFA-HSNY6';
  String _selectedGender = 'Jogador';
  String _hairStyle = 'short';
  String _avatarStyle = 'avataaars';
  Color _skinColor = const Color(0xFFD08D58);
  Color _hairColor = const Color(0xFF1C1C1C);

  // HÁBITOS DIÁRIOS
  int _waterIntakeMl = 2500;
  int _waterGoalMl = 2500;
  double _sleepHours = 8.0;
  final List<bool> _meals = [true, true, true, false];

  // HISTÓRICO DE TREINOS DINÂMICO
  final List<WorkoutRecord> _workoutHistory = [
    {
      'title': 'Legs (Pernas + Glúteos)',
      'date': 'Ontem, 18:20',
      'duration': '55 min',
      'volumeKg': 5200.0,
      'coins': 45,
    },
    {
      'title': 'Costas + Bíceps',
      'date': 'Segunda-feira',
      'duration': '42 min',
      'volumeKg': 2800.0,
      'coins': 35,
    },
  ];

  final Map<String, double> _personalRecords = {
    'chest_bench_press': 50.0,
    'chest_incline_dumbbell': 24.0,
    'chest_vertical_machine': 70.0,
    'chest_pec_deck': 54.0,
    'back_pulldown': 54.0,
    'back_seated_cable_row': 75.0,
    'shoulder_lateral_raise_machine': 24.0,
    'biceps_scott_machine': 50.0,
    'leg_squat': 80.0,
    'leg_press_45': 210.0,
    'leg_extension': 105.0,
  };

  // GETTERS
  int get coins => _coins;
  int get weeklyGoalDays => _weeklyGoalDays;
  int get completedDaysThisWeek => _completedDaysThisWeek;
  int get streakDays => _streakDays;
  bool get isLoading => _isLoading;

  String get userName => _userName;
  String get userTag => _userTag;
  String get alphaCode => _alphaCode;
  String get selectedGender => _selectedGender;
  String get hairStyle => _hairStyle;
  String get avatarStyle => _avatarStyle;
  Color get skinColor => _skinColor;
  Color get hairColor => _hairColor;

  int get waterIntakeMl => _waterIntakeMl;
  int get waterGoalMl => _waterGoalMl;
  double get sleepHours => _sleepHours;
  List<bool> get meals => _meals;
  Map<String, double> get personalRecords => _personalRecords;
  List<WorkoutRecord> get workoutHistory => _workoutHistory;

  double get totalVolumeKg {
    double sum = 0;
    for (var w in _workoutHistory) {
      sum += (w['volumeKg'] as num? ?? 0).toDouble();
    }
    return sum;
  }

  Map<String, int> get muscleSetsDistribution {
    final Map<String, int> distribution = {
      'Peitoral': 0,
      'Costas': 0,
      'Pernas': 0,
      'Ombros': 0,
      'Braços': 0,
    };

    for (final routine in _routines) {
      for (final item in routine.exercises) {
        final muscle = item.exercise.primaryMuscle;
        if (muscle == 'Bíceps' || muscle == 'Tríceps') {
          distribution['Braços'] = (distribution['Braços'] ?? 0) + item.defaultSets;
        } else if (muscle == 'Glúteos') {
          distribution['Pernas'] = (distribution['Pernas'] ?? 0) + item.defaultSets;
        } else if (distribution.containsKey(muscle)) {
          distribution[muscle] = (distribution[muscle] ?? 0) + item.defaultSets;
        }
      }
    }
    return distribution;
  }

  List<WorkoutRoutineModel> _routines = [];
  List<WorkoutRoutineModel> get routines => _routines;

  // MISSÕES DIÁRIAS
  final List<MissionModel> _dailyMissions = [
    const MissionModel(
      id: 'daily_water',
      title: 'Hidratação de Campeão',
      description: 'Beba 2.5L de água ao longo do dia',
      rewardCoins: 15,
      currentProgress: 1,
      targetProgress: 1,
      isCompleted: true,
      isClaimed: false,
      type: MissionType.daily,
    ),
    const MissionModel(
      id: 'daily_workout',
      title: 'Esmagando a Meta',
      description: 'Complete 1 treino com qualquer foco',
      rewardCoins: 30,
      currentProgress: 0,
      targetProgress: 1,
      isCompleted: false,
      isClaimed: false,
      type: MissionType.daily,
    ),
    const MissionModel(
      id: 'daily_rpe',
      title: 'Intensidade Máxima',
      description: 'Conclua pelo menos 1 série no RPE 9 ou Falha',
      rewardCoins: 20,
      currentProgress: 0,
      targetProgress: 1,
      isCompleted: false,
      isClaimed: false,
      type: MissionType.daily,
    ),
    const MissionModel(
      id: 'daily_nutrition',
      title: 'Check-in Nutricional',
      description: 'Registre 3 refeições no seu painel diário',
      rewardCoins: 15,
      currentProgress: 3,
      targetProgress: 3,
      isCompleted: true,
      isClaimed: false,
      type: MissionType.daily,
    ),
    const MissionModel(
      id: 'daily_sleep',
      title: 'Sono Anabólico',
      description: 'Durma pelo menos 7.5 horas para recuperação',
      rewardCoins: 20,
      currentProgress: 1,
      targetProgress: 1,
      isCompleted: true,
      isClaimed: false,
      type: MissionType.daily,
    ),
    const MissionModel(
      id: 'daily_volume',
      title: 'Monstro do Volume',
      description: 'Erga mais de 1.500 kg de volume total no treino',
      rewardCoins: 35,
      currentProgress: 0,
      targetProgress: 1,
      isCompleted: false,
      isClaimed: false,
      type: MissionType.daily,
    ),
  ];

  // DESAFIOS SEMANAIS
  final List<MissionModel> _weeklyMissions = [
    const MissionModel(
      id: 'weekly_workouts',
      title: 'Disciplina Implacável',
      description: 'Bata a sua meta semanal de 4 treinos',
      rewardCoins: 80,
      currentProgress: 3,
      targetProgress: 4,
      isCompleted: false,
      isClaimed: false,
      type: MissionType.weekly,
    ),
    const MissionModel(
      id: 'weekly_volume',
      title: 'Tonelada de Carga',
      description: 'Acumule 10.000 kg de volume levantado na semana',
      rewardCoins: 120,
      currentProgress: 8000,
      targetProgress: 10000,
      isCompleted: false,
      isClaimed: false,
      type: MissionType.weekly,
    ),
    const MissionModel(
      id: 'weekly_hydration',
      title: 'Tsunami de Hidratação',
      description: 'Bata a meta de água por 5 dias na semana',
      rewardCoins: 60,
      currentProgress: 3,
      targetProgress: 5,
      isCompleted: false,
      isClaimed: false,
      type: MissionType.weekly,
    ),
    const MissionModel(
      id: 'weekly_pr',
      title: 'Quebrador de Recordes',
      description: 'Supere 1 Recorde Pessoal (PR) de carga',
      rewardCoins: 100,
      currentProgress: 0,
      targetProgress: 1,
      isCompleted: false,
      isClaimed: false,
      type: MissionType.weekly,
    ),
  ];

  List<MissionModel> get dailyMissions => _dailyMissions;
  List<MissionModel> get weeklyMissions => _weeklyMissions;

  UserProvider() {
    _initDefaultRoutines();
    _initUser();
  }

  void _initDefaultRoutines() {
    final repo = ExerciseRepository.defaultExercises;

    _routines = [
      WorkoutRoutineModel(
        id: 'routine_push',
        name: 'Peito + Tríceps',
        description: 'RIR 1-2 · Peitoral Superior, Médio e Tríceps',
        targetMuscles: ['Peitoral', 'Tríceps'],
        exercises: [
          RoutineExercise(exercise: repo[1], defaultSets: 3, defaultReps: 10, defaultWeightKg: 22.0),
          RoutineExercise(exercise: repo[2], defaultSets: 3, defaultReps: 10, defaultWeightKg: 60.0),
          RoutineExercise(exercise: repo[3], defaultSets: 3, defaultReps: 12, defaultWeightKg: 50.0),
          RoutineExercise(exercise: repo[8], defaultSets: 3, defaultReps: 12, defaultWeightKg: 45.0),
        ],
      ),
      WorkoutRoutineModel(
        id: 'routine_legs',
        name: 'Legs (Pernas + Glúteos)',
        description: 'RIR 1-2 · Quadríceps, Posterior e Panturrilhas',
        targetMuscles: ['Pernas', 'Glúteos'],
        exercises: [
          RoutineExercise(exercise: repo[6], defaultSets: 3, defaultReps: 12, defaultWeightKg: 180.0),
          RoutineExercise(exercise: repo[7], defaultSets: 3, defaultReps: 12, defaultWeightKg: 90.0),
          RoutineExercise(exercise: repo[5], defaultSets: 3, defaultReps: 10, defaultWeightKg: 80.0),
        ],
      ),
    ];
  }

  Future<void> _initUser() async {
    _isLoading = true;
    notifyListeners();

    await _supabaseService.ensureAuthenticated();
    final cloudCoins = await _supabaseService.getUserCoins();
    if (cloudCoins != null) {
      _coins = cloudCoins;
    }

    final cloudRoutines = await _supabaseService.getUserRoutines();
    if (cloudRoutines != null && cloudRoutines.isNotEmpty) {
      _routines = cloudRoutines.map((r) => WorkoutRoutineModel.fromJson(r)).toList();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _syncRoutinesToCloud() async {
    final jsonList = _routines.map((r) => r.toJson()).toList();
    await _supabaseService.saveUserRoutines(jsonList);
  }

  void setWeeklyGoalDays(int days) {
    _weeklyGoalDays = days;
    notifyListeners();
  }

  void toggleMeal(int index) {
    if (index >= 0 && index < _meals.length) {
      _meals[index] = !_meals[index];
      final checkedCount = _meals.where((m) => m).length;

      for (int i = 0; i < _dailyMissions.length; i++) {
        if (_dailyMissions[i].id == 'daily_nutrition' && !_dailyMissions[i].isClaimed) {
          _dailyMissions[i] = _dailyMissions[i].copyWith(
            currentProgress: checkedCount.clamp(0, _dailyMissions[i].targetProgress),
            isCompleted: checkedCount >= _dailyMissions[i].targetProgress,
          );
        }
      }
      notifyListeners();
    }
  }

  void addWater(int amountMl) {
    _waterIntakeMl = (_waterIntakeMl + amountMl).clamp(0, 10000);

    for (int i = 0; i < _dailyMissions.length; i++) {
      if (_dailyMissions[i].id == 'daily_water' && !_dailyMissions[i].isClaimed) {
        final reached = _waterIntakeMl >= _waterGoalMl;
        _dailyMissions[i] = _dailyMissions[i].copyWith(
          currentProgress: reached ? 1 : 0,
          isCompleted: reached,
        );
      }
    }
    notifyListeners();
  }

  Future<void> addCustomRoutine(WorkoutRoutineModel routine) async {
    _routines.add(routine);
    notifyListeners();
    await _syncRoutinesToCloud();
  }

  Future<void> updateRoutine(WorkoutRoutineModel updated) async {
    final index = _routines.indexWhere((r) => r.id == updated.id);
    if (index != -1) {
      _routines[index] = updated;
      notifyListeners();
      await _syncRoutinesToCloud();
    }
  }

  Future<void> deleteRoutine(String id) async {
    _routines.removeWhere((r) => r.id == id);
    notifyListeners();
    await _syncRoutinesToCloud();
  }

  bool updatePersonalRecord(String exerciseId, double weightKg) {
    final currentPr = _personalRecords[exerciseId] ?? 0.0;
    if (weightKg > currentPr) {
      _personalRecords[exerciseId] = weightKg;
      for (int i = 0; i < _weeklyMissions.length; i++) {
        if (_weeklyMissions[i].id == 'weekly_pr') {
          _weeklyMissions[i] = _weeklyMissions[i].copyWith(
            currentProgress: 1,
            isCompleted: true,
          );
        }
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  void setGender(String gender) {
    _selectedGender = gender;
    notifyListeners();
  }

  void setHairStyle(String style) {
    _hairStyle = style;
    notifyListeners();
  }

  void setHairColor(Color color) {
    _hairColor = color;
    notifyListeners();
  }

  void setSkinColor(Color color) {
    _skinColor = color;
    notifyListeners();
  }

  Future<void> addCoinsFromWorkout({
    required int baseCoins,
    required TrainingFocus focus,
    required String workoutName,
    required int completedSets,
    required int totalSets,
    double totalVolumeKg = 0,
    bool hitHighRpe = false,
  }) async {
    final int earnedCoins = (baseCoins * focus.coinMultiplier).round();
    _coins += earnedCoins;
    _completedDaysThisWeek++;
    _streakDays++;

    final effectiveVolume = totalVolumeKg > 0 ? totalVolumeKg : 3200.0;
    final now = TimeOfDay.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    _workoutHistory.insert(0, {
      'title': workoutName,
      'date': 'Hoje, $timeStr',
      'duration': '45 min',
      'volumeKg': effectiveVolume,
      'coins': earnedCoins,
    });

    for (int i = 0; i < _dailyMissions.length; i++) {
      if (_dailyMissions[i].id == 'daily_workout') {
        _dailyMissions[i] = _dailyMissions[i].copyWith(
          currentProgress: 1,
          isCompleted: true,
        );
      } else if (_dailyMissions[i].id == 'daily_volume' && effectiveVolume >= 1500) {
        _dailyMissions[i] = _dailyMissions[i].copyWith(
          currentProgress: 1,
          isCompleted: true,
        );
      } else if (_dailyMissions[i].id == 'daily_rpe' && hitHighRpe) {
        _dailyMissions[i] = _dailyMissions[i].copyWith(
          currentProgress: 1,
          isCompleted: true,
        );
      }
    }

    for (int i = 0; i < _weeklyMissions.length; i++) {
      if (_weeklyMissions[i].id == 'weekly_workouts') {
        final newProg = _weeklyMissions[i].currentProgress + 1;
        _weeklyMissions[i] = _weeklyMissions[i].copyWith(
          currentProgress: newProg,
          isCompleted: newProg >= _weeklyMissions[i].targetProgress,
        );
      } else if (_weeklyMissions[i].id == 'weekly_volume') {
        final newVol = _weeklyMissions[i].currentProgress + effectiveVolume.round();
        _weeklyMissions[i] = _weeklyMissions[i].copyWith(
          currentProgress: newVol,
          isCompleted: newVol >= _weeklyMissions[i].targetProgress,
        );
      }
    }

    notifyListeners();

    await _supabaseService.updateUserCoins(_coins);
    await _supabaseService.logWorkout(
      workoutName: workoutName,
      completedSets: completedSets,
      totalSets: totalSets,
      coinsEarned: earnedCoins,
    );
  }

  Future<void> claimReward(String missionId) async {
    for (int i = 0; i < _dailyMissions.length; i++) {
      if (_dailyMissions[i].id == missionId && _dailyMissions[i].isCompleted && !_dailyMissions[i].isClaimed) {
        _dailyMissions[i] = _dailyMissions[i].copyWith(isClaimed: true);
        _coins += _dailyMissions[i].rewardCoins;
        notifyListeners();
        await _supabaseService.updateUserCoins(_coins);
        return;
      }
    }

    for (int i = 0; i < _weeklyMissions.length; i++) {
      if (_weeklyMissions[i].id == missionId && _weeklyMissions[i].isCompleted && !_weeklyMissions[i].isClaimed) {
        _weeklyMissions[i] = _weeklyMissions[i].copyWith(isClaimed: true);
        _coins += _weeklyMissions[i].rewardCoins;
        notifyListeners();
        await _supabaseService.updateUserCoins(_coins);
        return;
      }
    }
  }
}