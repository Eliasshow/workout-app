import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workout_app/core/data/exercise_repository.dart';
import 'package:workout_app/core/providers/user_provider.dart';
import 'package:workout_app/core/theme/app_colors.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  String _resolveExerciseName(String id, UserProvider provider) {
    for (final ex in ExerciseRepository.defaultExercises) {
      if (ex.id == id) return ex.name;
    }
    for (final r in provider.routines) {
      for (final item in r.exercises) {
        if (item.exercise.id == id) return item.exercise.name;
      }
    }
    return id.replaceAll('_', ' ').toUpperCase();
  }

  String _resolveExerciseMuscle(String id, UserProvider provider) {
    for (final ex in ExerciseRepository.defaultExercises) {
      if (ex.id == id) return ex.primaryMuscle;
    }
    for (final r in provider.routines) {
      for (final item in r.exercises) {
        if (item.exercise.id == id) return item.exercise.primaryMuscle;
      }
    }
    return 'Geral';
  }

  String _formatWeight(double w) {
    return w % 1 == 0 ? '${w.toInt()} kg' : '${w.toStringAsFixed(1)} kg';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.analytics_rounded, color: AppColors.primaryOrange, size: 22),
            SizedBox(width: 8),
            Text(
              'Evolução & Performance',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
            ),
          ],
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          final prs = userProvider.personalRecords;
          final history = userProvider.workoutHistory;
          final totalVolumeInt = userProvider.totalVolumeKg.toInt();
          final muscleSets = userProvider.muscleSetsDistribution;

          final maxSets = muscleSets.values.fold<int>(1, (prev, el) => el > prev ? el : prev);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. KPIS REATIVOS
                Row(
                  children: [
                    _buildKpiCard(
                      title: 'VOLUME TOTAL',
                      value: '$totalVolumeInt kg',
                      subtitle: '${history.length} sessões',
                      icon: Icons.fitness_center_rounded,
                      color: AppColors.primaryOrange,
                    ),
                    const SizedBox(width: 12),
                    _buildKpiCard(
                      title: 'TREINOS',
                      value: '${userProvider.completedDaysThisWeek} / ${userProvider.weeklyGoalDays}',
                      subtitle: 'Meta Semanal',
                      icon: Icons.check_circle_rounded,
                      color: const Color(0xFF10B981),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildKpiCard(
                      title: 'OFENSIVA',
                      value: '${userProvider.streakDays} Dias',
                      subtitle: 'Sequência ativa',
                      icon: Icons.local_fire_department_rounded,
                      color: const Color(0xFFFBBF24),
                    ),
                    const SizedBox(width: 12),
                    _buildKpiCard(
                      title: 'RECORDES (PRs)',
                      value: '${prs.length} Marcas',
                      subtitle: 'Cargas máximas',
                      icon: Icons.emoji_events_rounded,
                      color: const Color(0xFF3B82F6),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 2. DISTRIBUIÇÃO MUSCULAR REATIVA DAS FICHAS
                const Text(
                  'VOLUME PLANEJADO POR GRUPO MUSCULAR',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70, letterSpacing: 1.1),
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    children: [
                      _buildMuscleBar(
                        'Pernas & Glúteos',
                        ((muscleSets['Pernas'] ?? 0) / maxSets).clamp(0.05, 1.0),
                        '${muscleSets['Pernas'] ?? 0} Séries',
                        const Color(0xFFEA580C),
                      ),
                      _buildMuscleBar(
                        'Peitoral',
                        ((muscleSets['Peitoral'] ?? 0) / maxSets).clamp(0.05, 1.0),
                        '${muscleSets['Peitoral'] ?? 0} Séries',
                        const Color(0xFF3B82F6),
                      ),
                      _buildMuscleBar(
                        'Dorsal & Costas',
                        ((muscleSets['Costas'] ?? 0) / maxSets).clamp(0.05, 1.0),
                        '${muscleSets['Costas'] ?? 0} Séries',
                        const Color(0xFF10B981),
                      ),
                      _buildMuscleBar(
                        'Braços (Bíceps & Tríceps)',
                        ((muscleSets['Braços'] ?? 0) / maxSets).clamp(0.05, 1.0),
                        '${muscleSets['Braços'] ?? 0} Séries',
                        const Color(0xFFF59E0B),
                      ),
                      _buildMuscleBar(
                        'Ombros & Deltoide',
                        ((muscleSets['Ombros'] ?? 0) / maxSets).clamp(0.05, 1.0),
                        '${muscleSets['Ombros'] ?? 0} Séries',
                        const Color(0xFFA855F7),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 3. MURAL DINÂMICO DE RECORDES (PRs)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'GALERIA DE RECORDES (PRs)',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70, letterSpacing: 1.1),
                    ),
                    Text(
                      '${prs.length} Registrados',
                      style: const TextStyle(fontSize: 11, color: AppColors.primaryOrange, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                GridView.builder(
                  itemCount: prs.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.55,
                  ),
                  itemBuilder: (context, index) {
                    final entry = prs.entries.elementAt(index);
                    final name = _resolveExerciseName(entry.key, userProvider);
                    final muscle = _resolveExerciseMuscle(entry.key, userProvider);
                    return _buildPrCard(
                      name,
                      _formatWeight(entry.value),
                      muscle,
                      Icons.fitness_center_rounded,
                    );
                  },
                ),
                const SizedBox(height: 24),

                // 4. HISTÓRICO DE SESSÕES REATIVO
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'SESSÕES RECENTES',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70, letterSpacing: 1.1),
                    ),
                    Text(
                      '${history.length} Concluídas',
                      style: const TextStyle(fontSize: 11, color: AppColors.primaryOrange, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (history.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text('Nenhum treino registrado ainda.', style: TextStyle(color: Colors.white54)),
                    ),
                  )
                else
                  ...history.map((item) {
                    final vol = (item['volumeKg'] as num? ?? 0).toInt();
                    return _buildWorkoutHistoryItem(
                      title: item['title']?.toString() ?? 'Treino',
                      date: item['date']?.toString() ?? 'Hoje',
                      duration: item['duration']?.toString() ?? '45 min',
                      volume: '$vol kg',
                      coins: '+${item['coins'] ?? 35}',
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white54, letterSpacing: 0.8),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMuscleBar(String muscle, double ratio, String setsText, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(muscle, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              Text(setsText, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: const Color(0xFF0F172A),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrCard(String exercise, String weight, String target, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFBBF24).withOpacity(0.3)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppColors.primaryOrange, size: 16),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD97706), Color(0xFFFBBF24)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events_rounded, color: Colors.black, size: 12),
                    const SizedBox(width: 3),
                    Text(
                      weight,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exercise,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12.5),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                target,
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutHistoryItem({
    required String title,
    required String date,
    required String duration,
    required String volume,
    required String coins,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryOrange.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_rounded, color: AppColors.primaryOrange, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(date, style: const TextStyle(fontSize: 11, color: Colors.white54)),
                    const Text(' · ', style: TextStyle(color: Colors.white38)),
                    Text(duration, style: const TextStyle(fontSize: 11, color: Colors.white54)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(volume, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.stars_rounded, color: AppColors.coinGold, size: 12),
                  const SizedBox(width: 2),
                  Text(
                    '$coins Moedas',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.coinGold),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}