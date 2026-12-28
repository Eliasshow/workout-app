import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:workout_app/core/data/exercise_repository.dart';
import 'package:workout_app/core/enums/training_focus.dart';
import 'package:workout_app/core/models/workout_routine_model.dart';
import 'package:workout_app/core/providers/user_provider.dart';
import 'package:workout_app/core/theme/app_colors.dart';

typedef ExecutionExerciseItem = Map<String, dynamic>;

class RoutineExecutionScreen extends StatefulWidget {
  final WorkoutRoutineModel routine;
  final TrainingFocus focus;

  const RoutineExecutionScreen({
    super.key,
    required this.routine,
    this.focus = TrainingFocus.hypertrophy,
  });

  @override
  State<RoutineExecutionScreen> createState() => _RoutineExecutionScreenState();
}

class _RoutineExecutionScreenState extends State<RoutineExecutionScreen> {
  int _currentExerciseIndex = 0;
  int _currentSetIndex = 0;

  late Stopwatch _stopwatch;
  Timer? _timer;

  late List<ExecutionExerciseItem> _workoutData;
  int? _selectedRpe;

  Timer? _restTimer;
  int _restSecondsRemaining = 0;
  int _restInitialSeconds = 60;
  bool _isResting = false;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });

    _workoutData = widget.routine.exercises.map((ex) {
      return {
        'exercise': ex.exercise,
        'sets': List.generate(ex.defaultSets, (i) {
          return {
            'setNum': i + 1,
            'weightKg': ex.defaultWeightKg > 0 ? ex.defaultWeightKg : 20.0,
            'reps': ex.defaultReps > 0 ? ex.defaultReps : 10,
            'rpe': 8,
            'isCompleted': false,
          };
        }),
      };
    }).toList();
  }

  @override
  void dispose() {
    _stopwatch.stop();
    _timer?.cancel();
    _restTimer?.cancel();
    super.dispose();
  }

  String _formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String m = twoDigits(duration.inMinutes.remainder(60));
    String s = twoDigits(duration.inSeconds.remainder(60));
    return "$m:$s";
  }

  String _formatWeight(double w) {
    return w % 1 == 0 ? w.toInt().toString() : w.toStringAsFixed(1);
  }

  String _getFocusLabel(TrainingFocus focus) {
    final name = focus.name.toLowerCase();
    if (name.contains('hypertrophy') || name.contains('hipertrofia')) {
      return 'Hipertrofia';
    } else if (name.contains('strength') || name.contains('forca')) {
      return 'Força';
    } else if (name.contains('endurance') || name.contains('resistencia')) {
      return 'Resistência';
    }
    return 'Geral';
  }

  void _openVariationsSheet(ExerciseModel currentExercise) {
    final variations = ExerciseRepository.getVariationsFor(currentExercise);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Variações para ${currentExercise.primaryMuscle}',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Substituir "${currentExercise.name}" mantendo o grupo muscular',
                          style: const TextStyle(fontSize: 11, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white54),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (variations.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'Nenhuma variação adicional cadastrada para este músculo.',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: variations.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final variant = variations[index];
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          setState(() {
                            _workoutData[_currentExerciseIndex]['exercise'] = variant;
                          });
                          Navigator.pop(sheetContext);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryOrange.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(variant.equipment.icon, color: AppColors.primaryOrange, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      variant.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${variant.equipment.nameLabel} · ${variant.executionTip}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Trocar',
                                style: TextStyle(
                                  color: AppColors.primaryOrange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _startRest(int seconds) {
    _restTimer?.cancel();
    setState(() {
      _restInitialSeconds = seconds;
      _restSecondsRemaining = seconds;
      _isResting = true;
    });

    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_restSecondsRemaining > 1) {
        if (mounted) setState(() => _restSecondsRemaining--);
      } else {
        timer.cancel();
        if (mounted) setState(() => _isResting = false);
      }
    });
  }

  void _completeCurrentSet() {
    final currentExercise = _workoutData[_currentExerciseIndex];
    final exercise = currentExercise['exercise'] as ExerciseModel;
    final sets = currentExercise['sets'] as List;
    final currentSet = sets[_currentSetIndex];

    final rpeUsed = _selectedRpe ?? 8;
    final liftedWeight = currentSet['weightKg'] as double;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final isNewPr = userProvider.updatePersonalRecord(exercise.id, liftedWeight);

    setState(() {
      currentSet['isCompleted'] = true;
      currentSet['rpe'] = rpeUsed;
    });

    if (isNewPr && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFD97706),
          content: Text('🏆 Novo Recorde Pessoal em ${exercise.name}: ${_formatWeight(liftedWeight)} kg!'),
          duration: const Duration(seconds: 2),
        ),
      );
    }

    // Compostos descansam 120s, isoladores 75s
    final restSeconds = exercise.secondaryMuscles.isNotEmpty ? 120 : 75;
    _startRest(restSeconds);

    if (_currentSetIndex < sets.length - 1) {
      setState(() {
        _currentSetIndex++;
      });
    } else if (_currentExerciseIndex < _workoutData.length - 1) {
      setState(() {
        _currentExerciseIndex++;
        _currentSetIndex = 0;
      });
    } else {
      _finishWorkout();
    }
  }

  String _buildFormattedWorkoutReport() {
    final buffer = StringBuffer();
    buffer.writeln('${widget.routine.name}');
    for (final ex in _workoutData) {
      final exercise = ex['exercise'] as ExerciseModel;
      final sets = (ex['sets'] as List).where((s) => s['isCompleted'] == true).toList();
      if (sets.isEmpty) continue;

      buffer.writeln('\n${exercise.name}');
      for (final s in sets) {
        final w = _formatWeight(s['weightKg'] as double);
        final r = s['reps'];
        buffer.writeln('${w}kg - $r');
      }
    }
    return buffer.toString().trim();
  }

  void _finishWorkout() {
    int completedSets = 0;
    int totalSets = 0;
    double totalVolume = 0;
    bool hitHighRpe = false;

    for (var ex in _workoutData) {
      for (var s in (ex['sets'] as List)) {
        totalSets++;
        if (s['isCompleted'] == true) {
          completedSets++;
          totalVolume += (s['weightKg'] as double) * (s['reps'] as int);
          if ((s['rpe'] as int? ?? 8) >= 9) {
            hitHighRpe = true;
          }
        }
      }
    }

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.addCoinsFromWorkout(
      baseCoins: 35,
      focus: widget.focus,
      workoutName: widget.routine.name,
      completedSets: completedSets,
      totalSets: totalSets,
      totalVolumeKg: totalVolume,
      hitHighRpe: hitHighRpe,
    );

    final formattedReport = _buildFormattedWorkoutReport();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _buildVictoryDialog(completedSets, totalSets, totalVolume, formattedReport),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentExerciseMap = _workoutData[_currentExerciseIndex];
    final exercise = currentExerciseMap['exercise'] as ExerciseModel;
    final sets = currentExerciseMap['sets'] as List;
    final currentSet = sets[_currentSetIndex];

    final userProvider = Provider.of<UserProvider>(context);
    final prWeight = userProvider.personalRecords[exercise.id] ?? (currentSet['weightKg'] as double);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.routine.name} (${_currentExerciseIndex + 1}/${_workoutData.length})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
            ),
            const SizedBox(height: 2),
            Text(
              'Tempo: ${_formatTime(_stopwatch.elapsed)}',
              style: const TextStyle(fontSize: 11, color: AppColors.primaryOrange, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Finalizar Treino',
            icon: const Icon(Icons.check_circle_outline_rounded, color: AppColors.primaryOrange),
            onPressed: _finishWorkout,
          )
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. CARD PRINCIPAL DO EXERCÍCIO + BOTÃO DE VARIAÇÕES
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white10),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 14, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exercise.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryOrange.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${exercise.primaryMuscle} · ${exercise.equipment.nameLabel}',
                                        style: const TextStyle(
                                          color: AppColors.primaryOrange,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => _openVariationsSheet(exercise),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF2563EB).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: const Color(0xFF60A5FA).withOpacity(0.4)),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.swap_horiz_rounded, color: Color(0xFF60A5FA), size: 14),
                                            SizedBox(width: 4),
                                            Text(
                                              'Variações',
                                              style: TextStyle(
                                                color: Color(0xFF60A5FA),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFD97706), Color(0xFFFBBF24)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFFFBBF24).withOpacity(0.3), blurRadius: 8),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.emoji_events_rounded, color: Colors.black, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  'PR: ${_formatWeight(prWeight)}kg',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.06)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primaryOrange, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                exercise.executionTip,
                                style: const TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.35),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 2. NAVEGADOR DE SÉRIES (+ / - SÉRIE DINÂMICA)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SÉRIE ${_currentSetIndex + 1} DE ${sets.length}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70, letterSpacing: 1.1),
                    ),
                    Row(
                      children: [
                        Text(
                          'Foco: ${_getFocusLabel(widget.focus)}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryOrange),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () {
                            if (sets.length > 1) {
                              setState(() {
                                sets.removeLast();
                                if (_currentSetIndex >= sets.length) {
                                  _currentSetIndex = sets.length - 1;
                                }
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('- Série', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            final lastSet = sets.last;
                            setState(() {
                              sets.add({
                                'setNum': sets.length + 1,
                                'weightKg': lastSet['weightKg'],
                                'reps': lastSet['reps'],
                                'rpe': 8,
                                'isCompleted': false,
                              });
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primaryOrange.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('+ Série', style: TextStyle(color: AppColors.primaryOrange, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: List.generate(sets.length, (index) {
                    final isSelected = index == _currentSetIndex;
                    final isDone = sets[index]['isCompleted'] == true;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _currentSetIndex = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryOrange
                                : (isDone ? Colors.green.withOpacity(0.2) : const Color(0xFF1E293B)),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryOrange
                                  : (isDone ? Colors.green : Colors.white10),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'S${index + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: isSelected ? Colors.white : (isDone ? Colors.greenAccent : Colors.white54),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 18),

                // 3. CONSOLE DE CARGA (COM AJUSTE DE 2.5 KG) E REPETIÇÕES
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('CARGA (KG)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white54)),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0F172A),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildStepBtn('-2.5', () {
                                        setState(() {
                                          if (currentSet['weightKg'] >= 2.5) currentSet['weightKg'] -= 2.5;
                                        });
                                      }),
                                      Text(
                                        _formatWeight(currentSet['weightKg'] as double),
                                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                                      ),
                                      _buildStepBtn('+2.5', () {
                                        setState(() {
                                          currentSet['weightKg'] += 2.5;
                                        });
                                      }),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('REPETIÇÕES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white54)),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0F172A),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildStepBtn('-', () {
                                        setState(() {
                                          if (currentSet['reps'] > 1) currentSet['reps'] -= 1;
                                        });
                                      }),
                                      Text(
                                        '${currentSet['reps']}',
                                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                                      ),
                                      _buildStepBtn('+', () {
                                        setState(() {
                                          currentSet['reps'] += 1;
                                        });
                                      }),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('ESFORÇO PERCEBIDO (RIR / RPE):', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white54)),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          _buildRpeChip(7, 'RPE 7', const Color(0xFF10B981)),
                          _buildRpeChip(8, 'RPE 8', const Color(0xFF2563EB)),
                          _buildRpeChip(9, 'RPE 9', const Color(0xFFF59E0B)),
                          _buildRpeChip(10, '🔥 Falha', const Color(0xFFEF4444)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (_isResting)
            Positioned(
              left: 16,
              right: 16,
              bottom: 80,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primaryOrange, width: 2),
                  boxShadow: [
                    BoxShadow(color: AppColors.primaryOrange.withOpacity(0.35), blurRadius: 16),
                  ],
                ),
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 42,
                          height: 42,
                          child: CircularProgressIndicator(
                            value: _restSecondsRemaining / _restInitialSeconds,
                            backgroundColor: Colors.white10,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryOrange),
                            strokeWidth: 3.5,
                          ),
                        ),
                        Text(
                          '${_restSecondsRemaining}s',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Intervalo de Descanso', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
                          Text('Recupere os estoques de ATP e respire', style: TextStyle(color: Colors.white54, fontSize: 10)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _isResting = false),
                      child: const Text('Pular', style: TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              color: const Color(0xFF0F172A),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryOrange,
                    elevation: 6,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
                  label: Text(
                    'CONCLUIR SÉRIE (${_currentSetIndex + 1}/${sets.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white, letterSpacing: 1.1),
                  ),
                  onPressed: _completeCurrentSet,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ),
    );
  }

  Widget _buildRpeChip(int value, String label, Color color) {
    final isSelected = (_selectedRpe ?? 8) == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRpe = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? color : color.withOpacity(0.3)),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11,
                color: isSelected ? Colors.white : color,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVictoryDialog(int completedSets, int totalSets, double totalVolume, String formattedReport) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Column(
        children: [
          Icon(Icons.stars_rounded, color: AppColors.coinGold, size: 56),
          SizedBox(height: 10),
          Text('Treino Concluído!', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 22)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Excelente trabalho! Seu registro foi salvo e formatado no seu padrão.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatCol('Séries', '$completedSets / $totalSets'),
              _buildStatCol('Volume', '${totalVolume.toInt()} kg'),
              _buildStatCol('Moedas', '+35 🪙'),
            ],
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF60A5FA),
              side: const BorderSide(color: Color(0xFF60A5FA)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Copiar Resumo p/ Mestre IA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: formattedReport));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Resumo copiado! Cole no Chat AI para análise.')),
              );
            },
          ),
        ],
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('RESGATAR & VOLTAR', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCol(String label, String val) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        const SizedBox(height: 2),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
      ],
    );
  }
}