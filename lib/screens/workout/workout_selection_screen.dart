import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workout_app/core/data/exercise_repository.dart';
import 'package:workout_app/core/enums/training_focus.dart';
import 'package:workout_app/core/models/exercise_model.dart';
import 'package:workout_app/core/models/workout_routine_model.dart';
import 'package:workout_app/core/providers/user_provider.dart';
import 'package:workout_app/core/theme/app_colors.dart';
import 'package:workout_app/screens/workout/routine_execution_screen.dart';

extension TrainingFocusExtension on TrainingFocus {
  String get displayName {
    switch (this) {
      case TrainingFocus.strength:
        return 'Força';
      case TrainingFocus.hypertrophy:
        return 'Hipertrofia';
      case TrainingFocus.endurance:
        return 'Resistência';
      default:
        return 'Treino';
    }
  }
}

class WorkoutSelectionScreen extends StatefulWidget {
  const WorkoutSelectionScreen({super.key});

  @override
  State<WorkoutSelectionScreen> createState() => _WorkoutSelectionScreenState();
}

class _WorkoutSelectionScreenState extends State<WorkoutSelectionScreen> {
  TrainingFocus _selectedFocus = TrainingFocus.hypertrophy;
  String _selectedCategory = 'Todos';

  final List<String> _categories = [
    'Todos',
    'Peitoral',
    'Costas',
    'Ombros',
    'Braços',
    'Pernas',
    'Abdômen',
  ];

  void _confirmDeleteRoutine(BuildContext context, UserProvider userProvider, WorkoutRoutineModel routine) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Excluir Rotina', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          'Deseja realmente remover "${routine.name}" da sua Central de Treinos?',
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              userProvider.deleteRoutine(routine.id);
              Navigator.pop(dialogContext);
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _openRoutineEditorModal(BuildContext context, {WorkoutRoutineModel? existingRoutine}) {
    final isEditing = existingRoutine != null;
    final nameController = TextEditingController(text: existingRoutine?.name ?? '');
    final descController = TextEditingController(text: existingRoutine?.description ?? '');
    final customExNameController = TextEditingController();
    final setsController = TextEditingController(text: '3');
    final repsController = TextEditingController(text: '12');
    final weightController = TextEditingController(text: '20');

    final List<String> allMuscles = [
      'Peitoral',
      'Costas',
      'Ombros',
      'Bíceps',
      'Tríceps',
      'Pernas',
      'Glúteos',
      'Abdômen',
    ];

    final Set<String> selectedMuscles = existingRoutine != null && existingRoutine.targetMuscles.isNotEmpty
        ? existingRoutine.targetMuscles.toSet()
        : {'Peitoral'};

    String activeExerciseFilterMuscle = selectedMuscles.first;

    final List<RoutineExercise> addedExercises = existingRoutine != null
        ? List<RoutineExercise>.from(existingRoutine.exercises)
        : [];

    List<ExerciseModel> filteredPool = ExerciseRepository.getByMuscleGroup(activeExerciseFilterMuscle);
    ExerciseModel? selectedCatalogExercise = filteredPool.isNotEmpty ? filteredPool.first : null;
    EquipmentType selectedEquipment = EquipmentType.machine;
    bool useCustomExerciseName = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            filteredPool = ExerciseRepository.getByMuscleGroup(activeExerciseFilterMuscle);
            if (selectedCatalogExercise == null || !filteredPool.any((e) => e.id == selectedCatalogExercise!.id)) {
              selectedCatalogExercise = filteredPool.isNotEmpty ? filteredPool.first : null;
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEditing ? 'Editar Rotina' : 'Criar Nova Rotina',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white54),
                          onPressed: () => Navigator.pop(modalContext),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Nome do Treino (ex: Quinta - Ombros + Braços)',
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: descController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Observação (ex: RIR 1-2 · Descanso 90s-2min)',
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text(
                      'GRUPOS MUSCULARES DA FICHA',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: allMuscles.map((muscle) {
                        final isSelected = selectedMuscles.contains(muscle);
                        return FilterChip(
                          label: Text(muscle),
                          selected: isSelected,
                          selectedColor: AppColors.primaryOrange,
                          backgroundColor: const Color(0xFF0F172A),
                          checkmarkColor: Colors.white,
                          side: const BorderSide(color: Colors.white10),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (val) {
                            setModalState(() {
                              if (val) {
                                selectedMuscles.add(muscle);
                                activeExerciseFilterMuscle = muscle;
                              } else if (selectedMuscles.length > 1) {
                                selectedMuscles.remove(muscle);
                                if (!selectedMuscles.contains(activeExerciseFilterMuscle)) {
                                  activeExerciseFilterMuscle = selectedMuscles.first;
                                }
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // Bloco para adicionar exercícios filtrados por músculo
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'EXERCÍCIOS DE ${activeExerciseFilterMuscle.toUpperCase()}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryOrange,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setModalState(() {
                                    useCustomExerciseName = !useCustomExerciseName;
                                  });
                                },
                                child: Text(
                                  useCustomExerciseName ? 'Usar catálogo' : '+ Digitar nome livre',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF60A5FA),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Seletor rápido de músculo caso a ficha tenha mais de 1 grupo (ex: Peitoral + Tríceps)
                          if (selectedMuscles.length > 1) ...[
                            const SizedBox(height: 8),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: selectedMuscles.map((m) {
                                  final active = activeExerciseFilterMuscle == m;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: ChoiceChip(
                                      label: Text('Filtrar: $m'),
                                      selected: active,
                                      selectedColor: AppColors.primaryOrange.withOpacity(0.25),
                                      backgroundColor: const Color(0xFF1E293B),
                                      side: BorderSide(
                                        color: active ? AppColors.primaryOrange : Colors.white10,
                                      ),
                                      labelStyle: TextStyle(
                                        color: active ? AppColors.primaryOrange : Colors.white60,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      onSelected: (_) {
                                        setModalState(() => activeExerciseFilterMuscle = m);
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),

                          if (!useCustomExerciseName)
                            DropdownButtonFormField<ExerciseModel>(
                              value: selectedCatalogExercise,
                              isExpanded: true,
                              dropdownColor: const Color(0xFF1E293B),
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFF1E293B),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: filteredPool.map((ex) {
                                return DropdownMenuItem(
                                  value: ex,
                                  child: Text(
                                    '${ex.name} · ${ex.equipment.nameLabel}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setModalState(() => selectedCatalogExercise = val);
                              },
                            )
                          else
                            Column(
                              children: [
                                TextField(
                                  controller: customExNameController,
                                  style: const TextStyle(color: Colors.white, fontSize: 13),
                                  decoration: InputDecoration(
                                    hintText: 'Ex: Voador inclinado / Supino articulado',
                                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                                    filled: true,
                                    fillColor: const Color(0xFF1E293B),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<EquipmentType>(
                                  value: selectedEquipment,
                                  dropdownColor: const Color(0xFF1E293B),
                                  style: const TextStyle(color: Colors.white, fontSize: 13),
                                  decoration: InputDecoration(
                                    labelText: 'Equipamento',
                                    labelStyle: const TextStyle(color: Colors.white54, fontSize: 11),
                                    filled: true,
                                    fillColor: const Color(0xFF1E293B),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  items: EquipmentType.values.map((eq) {
                                    return DropdownMenuItem(
                                      value: eq,
                                      child: Text(eq.nameLabel),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setModalState(() => selectedEquipment = val);
                                    }
                                  },
                                ),
                              ],
                            ),
                          const SizedBox(height: 10),

                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: setsController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(color: Colors.white, fontSize: 13),
                                  decoration: InputDecoration(
                                    labelText: 'Séries',
                                    labelStyle: const TextStyle(color: Colors.white54, fontSize: 11),
                                    filled: true,
                                    fillColor: const Color(0xFF1E293B),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: repsController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(color: Colors.white, fontSize: 13),
                                  decoration: InputDecoration(
                                    labelText: 'Reps',
                                    labelStyle: const TextStyle(color: Colors.white54, fontSize: 11),
                                    filled: true,
                                    fillColor: const Color(0xFF1E293B),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: weightController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  style: const TextStyle(color: Colors.white, fontSize: 13),
                                  decoration: InputDecoration(
                                    labelText: 'Carga (kg)',
                                    labelStyle: const TextStyle(color: Colors.white54, fontSize: 11),
                                    filled: true,
                                    fillColor: const Color(0xFF1E293B),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primaryOrange,
                                side: const BorderSide(color: AppColors.primaryOrange),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text(
                                'INCLUIR EXERCÍCIO NA FICHA',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                              onPressed: () {
                                ExerciseModel? exerciseToAdd;
                                if (useCustomExerciseName) {
                                  final typedName = customExNameController.text.trim();
                                  if (typedName.isEmpty) return;
                                  exerciseToAdd = ExerciseModel(
                                    id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                                    name: typedName,
                                    primaryMuscle: activeExerciseFilterMuscle,
                                    secondaryMuscles: const [],
                                    equipment: selectedEquipment,
                                    executionTip: 'Controle excêntrico e RIR 1-2.',
                                    imageUrl: '',
                                  );
                                  customExNameController.clear();
                                } else {
                                  exerciseToAdd = selectedCatalogExercise;
                                }

                                if (exerciseToAdd == null) return;

                                final sets = int.tryParse(setsController.text.trim()) ?? 3;
                                final reps = int.tryParse(repsController.text.trim()) ?? 12;
                                final weight = double.tryParse(weightController.text.trim().replaceAll(',', '.')) ?? 0.0;

                                setModalState(() {
                                  addedExercises.add(
                                    RoutineExercise(
                                      exercise: exerciseToAdd!,
                                      defaultSets: sets,
                                      defaultReps: reps,
                                      defaultWeightKg: weight,
                                    ),
                                  );
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (addedExercises.isNotEmpty) ...[
                      Text(
                        'EXERCÍCIOS DA FICHA (${addedExercises.length})',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54),
                      ),
                      const SizedBox(height: 8),
                      ...addedExercises.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${idx + 1}. ${item.exercise.name}',
                                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      '${item.exercise.primaryMuscle} · ${item.defaultSets}x${item.defaultReps} · ${item.defaultWeightKg}kg',
                                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                                onPressed: () {
                                  setModalState(() => addedExercises.removeAt(idx));
                                },
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 12),
                    ],

                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          final routineName = nameController.text.trim();
                          if (routineName.isEmpty || addedExercises.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Informe o nome do treino e adicione pelo menos 1 exercício.'),
                              ),
                            );
                            return;
                          }

                          final provider = Provider.of<UserProvider>(context, listen: false);
                          final description = descController.text.trim().isEmpty
                              ? 'RIR 1-2 · Ficha personalizada'
                              : descController.text.trim();

                          if (isEditing) {
                            final updated = existingRoutine.copyWith(
                              name: routineName,
                              description: description,
                              targetMuscles: selectedMuscles.toList(),
                              exercises: addedExercises,
                            );
                            provider.updateRoutine(updated);
                          } else {
                            final newRoutine = WorkoutRoutineModel(
                              id: 'routine_${DateTime.now().millisecondsSinceEpoch}',
                              name: routineName,
                              description: description,
                              targetMuscles: selectedMuscles.toList(),
                              exercises: addedExercises,
                              isCustom: true,
                            );
                            provider.addCustomRoutine(newRoutine);
                          }

                          Navigator.pop(modalContext);
                        },
                        child: Text(
                          isEditing ? 'SALVAR ALTERAÇÕES' : 'SALVAR TREINO NA CENTRAL',
                          style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: const Text(
          'Central de Treinos',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primaryOrange.withOpacity(0.18),
                foregroundColor: AppColors.primaryOrange,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(
                'Criar Treino',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              onPressed: () => _openRoutineEditorModal(context),
            ),
          ),
        ],
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          final routines = userProvider.routines;

          final filteredRoutines = routines.where((r) {
            if (_selectedCategory == 'Todos') return true;
            if (_selectedCategory == 'Braços') {
              return r.targetMuscles.contains('Bíceps') ||
                  r.targetMuscles.contains('Tríceps') ||
                  r.targetMuscles.contains('Braços');
            }
            return r.targetMuscles.any((m) => m.toLowerCase().contains(_selectedCategory.toLowerCase()));
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AJUSTAR FOCO DO DIA',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54, letterSpacing: 0.9),
                ),
                const SizedBox(height: 10),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: TrainingFocus.values.map((focus) {
                      final isSelected = _selectedFocus == focus;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedFocus = focus),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryOrange : const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? AppColors.primaryOrange : Colors.white10,
                            ),
                            boxShadow: isSelected
                                ? [BoxShadow(color: AppColors.primaryOrange.withOpacity(0.35), blurRadius: 10)]
                                : [],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                focus == TrainingFocus.strength
                                    ? Icons.fitness_center_rounded
                                    : (focus == TrainingFocus.hypertrophy
                                        ? Icons.local_fire_department_rounded
                                        : Icons.bolt_rounded),
                                color: isSelected ? Colors.white : Colors.white54,
                                size: 22,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                focus.displayName,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isSelected ? Colors.white : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryOrange.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.primaryOrange, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Modo ${_selectedFocus.displayName}: Cargas e intervalos ajustados automaticamente.',
                          style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.87), fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: AppColors.primaryOrange,
                          backgroundColor: const Color(0xFF1E293B),
                          side: const BorderSide(color: Colors.white10),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          onSelected: (_) => setState(() => _selectedCategory = cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'ROTINAS DISPONÍVEIS',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54, letterSpacing: 0.9),
                    ),
                    Text(
                      '${filteredRoutines.length} Treinos',
                      style: const TextStyle(fontSize: 11, color: AppColors.primaryOrange, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (filteredRoutines.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30.0),
                      child: Text('Nenhuma rotina encontrada para esta categoria.', style: TextStyle(color: Colors.white54)),
                    ),
                  )
                else
                  ...filteredRoutines.map((routine) => _buildRoutineCard(context, userProvider, routine)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRoutineCard(BuildContext context, UserProvider userProvider, WorkoutRoutineModel routine) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  routine.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${routine.exercises.length} Exercícios',
                  style: const TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.bold, fontSize: 10),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _openRoutineEditorModal(context, existingRoutine: routine),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.edit_rounded, color: Colors.white70, size: 16),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _confirmDeleteRoutine(context, userProvider, routine),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            routine.description,
            style: const TextStyle(fontSize: 11, color: Colors.white54),
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: routine.targetMuscles.map((m) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(m, style: const TextStyle(fontSize: 10, color: Colors.white70, fontWeight: FontWeight.bold)),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryOrange,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
              label: const Text(
                'INICIAR TREINO',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white, letterSpacing: 0.8),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RoutineExecutionScreen(
                      routine: routine,
                      focus: _selectedFocus,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}