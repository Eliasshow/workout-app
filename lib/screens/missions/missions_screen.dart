import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workout_app/core/models/mission_model.dart';
import 'package:workout_app/core/providers/user_provider.dart';
import 'package:workout_app/core/theme/app_colors.dart';

class MissionsScreen extends StatefulWidget {
  const MissionsScreen({super.key});

  @override
  State<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<MissionsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _getTodayName() {
    final now = DateTime.now();
    switch (now.weekday) {
      case DateTime.monday:
        return 'SEGUNDA-FEIRA';
      case DateTime.tuesday:
        return 'TERÇA-FEIRA';
      case DateTime.wednesday:
        return 'QUARTA-FEIRA';
      case DateTime.thursday:
        return 'QUINTA-FEIRA';
      case DateTime.friday:
        return 'SEXTA-FEIRA';
      case DateTime.saturday:
        return 'SÁBADO';
      case DateTime.sunday:
      default:
        return 'DOMINGO';
    }
  }

  String _getLeagueName(int coins) {
    if (coins >= 1500) return 'LIGA ELITE ALFA';
    if (coins >= 900) return 'LIGA PLATINA I';
    if (coins >= 500) return 'LIGA OURO I';
    if (coins >= 300) return 'LIGA PRATA II';
    return 'LIGA BRONZE II';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayIndex = now.weekday == 7 ? 0 : now.weekday;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.workspace_premium_rounded, color: AppColors.primaryOrange, size: 24),
            SizedBox(width: 8),
            Text(
              'Passe de Elite & Missões',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
            ),
          ],
        ),
        actions: [
          Consumer<UserProvider>(
            builder: (context, userProvider, child) {
              return Container(
                margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD97706), Color(0xFFFBBF24)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFFFBBF24).withOpacity(0.35), blurRadius: 10),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.stars_rounded, color: Colors.black, size: 18),
                    const SizedBox(width: 5),
                    Text(
                      '${userProvider.coins}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 13),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryOrange,
          indicatorWeight: 3.5,
          labelColor: AppColors.primaryOrange,
          unselectedLabelColor: Colors.white54,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          tabs: [
            Consumer<UserProvider>(
              builder: (ctx, p, _) => Tab(text: 'Diárias (${p.dailyMissions.length})'),
            ),
            Consumer<UserProvider>(
              builder: (ctx, p, _) => Tab(text: 'Semanais (${p.weeklyMissions.length})'),
            ),
            const Tab(text: 'Conquistas (3)'),
          ],
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          final userLevel = (userProvider.coins / 30).floor() + 1;
          final nextLevelCoins = userLevel * 30;
          final currentLevelProgress = (userProvider.coins % 30) / 30.0;

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primaryOrange.withOpacity(0.4), width: 1.5),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFB45309), Color(0xFFF59E0B)],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(color: const Color(0xFFF59E0B).withOpacity(0.4), blurRadius: 10),
                                ],
                              ),
                              child: const Icon(Icons.shield_rounded, color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _getLeagueName(userProvider.coins),
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Colors.white, letterSpacing: 1.1),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'NÍVEL $userLevel · ${_getTodayName()}',
                                  style: const TextStyle(fontSize: 11, color: AppColors.primaryOrange, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFBBF24), size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${userProvider.streakDays} Dias Streak',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'].asMap().entries.map((entry) {
                        final dayIndex = entry.key;
                        final dayName = entry.value;

                        final isToday = dayIndex == todayIndex;
                        final isPast = dayIndex < todayIndex;

                        return Column(
                          children: [
                            Text(
                              dayName,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isToday ? AppColors.primaryOrange : (isPast ? Colors.white70 : Colors.white38),
                              ),
                            ),
                            const SizedBox(height: 6),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: isPast
                                    ? AppColors.primaryOrange
                                    : (isToday ? AppColors.primaryOrange.withOpacity(0.25) : const Color(0xFF0F172A)),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isToday
                                      ? AppColors.primaryOrange
                                      : (isPast ? AppColors.primaryOrange : Colors.white10),
                                  width: isToday ? 2.5 : 1,
                                ),
                                boxShadow: isToday || isPast
                                    ? [BoxShadow(color: AppColors.primaryOrange.withOpacity(0.4), blurRadius: 8)]
                                    : [],
                              ),
                              child: Center(
                                child: Icon(
                                  isPast
                                      ? Icons.check_rounded
                                      : (isToday ? Icons.local_fire_department_rounded : Icons.lock_outline_rounded),
                                  size: 18,
                                  color: isPast || isToday ? Colors.white : Colors.white24,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Progresso do Passe de Elite', style: TextStyle(fontSize: 10, color: Colors.white54, fontWeight: FontWeight.bold)),
                        Text('${userProvider.coins} / $nextLevelCoins XP', style: const TextStyle(fontSize: 10, color: AppColors.primaryOrange, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Stack(
                      children: [
                        Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: currentLevelProgress.clamp(0.05, 1.0),
                          child: Container(
                            height: 10,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFEA580C), Color(0xFFFBBF24)],
                              ),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFFFBBF24).withOpacity(0.5), blurRadius: 6),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMissionsList(userProvider.dailyMissions, userProvider, categoryTag: '⚡ HÁBITO DIÁRIO'),
                    _buildMissionsList(userProvider.weeklyMissions, userProvider, categoryTag: '🏆 DESAFIO DA SEMANA'),
                    _buildAchievementsList(userProvider),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMissionsList(List<MissionModel> missions, UserProvider userProvider, {required String categoryTag}) {
    if (missions.isEmpty) {
      return const Center(
        child: Text('Nenhuma missão ativa nesta categoria.', style: TextStyle(color: Colors.white54)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      itemCount: missions.length,
      itemBuilder: (context, index) {
        final mission = missions[index];
        final double progressRatio = (mission.currentProgress / mission.targetProgress).clamp(0.0, 1.0);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: mission.isCompleted ? const Color(0xFF10B981) : Colors.white10,
              width: mission.isCompleted ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: mission.isCompleted ? const Color(0xFF10B981).withOpacity(0.15) : Colors.black.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryOrange.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      categoryTag,
                      style: const TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.bold, fontSize: 9, letterSpacing: 0.8),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFD97706), Color(0xFFFBBF24)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFFFBBF24).withOpacity(0.3), blurRadius: 6),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.stars_rounded, color: Colors.black, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '+${mission.rewardCoins} Moedas',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: mission.isCompleted ? const Color(0xFF10B981).withOpacity(0.2) : const Color(0xFF0F172A),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: mission.isCompleted ? const Color(0xFF10B981) : Colors.white10,
                      ),
                    ),
                    child: Icon(
                      mission.isCompleted ? Icons.check_circle_rounded : Icons.emoji_events_rounded,
                      color: mission.isCompleted ? const Color(0xFF10B981) : AppColors.primaryOrange,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mission.title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          mission.description,
                          style: const TextStyle(fontSize: 12, color: Colors.white54, height: 1.2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progresso: ${mission.currentProgress}/${mission.targetProgress}',
                    style: const TextStyle(fontSize: 10, color: Colors.white38, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${(progressRatio * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: mission.isCompleted ? const Color(0xFF10B981) : AppColors.primaryOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progressRatio,
                  minHeight: 8,
                  backgroundColor: const Color(0xFF0F172A),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    mission.isCompleted ? const Color(0xFF10B981) : AppColors.primaryOrange,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mission.isClaimed
                        ? Colors.white10
                        : (mission.isCompleted ? const Color(0xFF10B981) : const Color(0xFF0F172A)),
                    elevation: mission.isCompleted && !mission.isClaimed ? 6 : 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: mission.isCompleted && !mission.isClaimed
                            ? const Color(0xFF34D399)
                            : Colors.white10,
                      ),
                    ),
                  ),
                  icon: Icon(
                    mission.isClaimed
                        ? Icons.check_circle_outline_rounded
                        : (mission.isCompleted ? Icons.card_giftcard_rounded : Icons.lock_clock_rounded),
                    size: 18,
                    color: mission.isClaimed
                        ? Colors.white38
                        : (mission.isCompleted ? Colors.white : Colors.white38),
                  ),
                  label: Text(
                    mission.isClaimed
                        ? 'RECOMPENSA COLETADA'
                        : (mission.isCompleted ? 'RESGATAR +${mission.rewardCoins} MOEDAS' : 'EM PROGRESSO'),
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 1.0,
                      color: mission.isClaimed
                          ? Colors.white38
                          : (mission.isCompleted ? Colors.white : Colors.white38),
                    ),
                  ),
                  onPressed: (mission.isCompleted && !mission.isClaimed)
                      ? () => userProvider.claimReward(mission.id)
                      : null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAchievementsList(UserProvider userProvider) {
    final completedDays = userProvider.completedDaysThisWeek;
    final goalDays = userProvider.weeklyGoalDays;
    final waterOk = userProvider.waterIntakeMl >= userProvider.waterGoalMl;
    final hasPrs = userProvider.personalRecords.isNotEmpty;

    final achievements = [
      {
        'title': 'Maromba de Ferro',
        'desc': 'Bata sua meta semanal de treinos ($goalDays sessões)',
        'icon': Icons.fitness_center_rounded,
        'progress': '$completedDays/$goalDays',
        'isUnlocked': completedDays >= goalDays,
      },
      {
        'title': 'Hidratação Nível Monstro',
        'desc': 'Atinja 100% da sua meta diária de água (${userProvider.waterGoalMl}ml)',
        'icon': Icons.water_drop_rounded,
        'progress': '${userProvider.waterIntakeMl}/${userProvider.waterGoalMl}',
        'isUnlocked': waterOk,
      },
      {
        'title': 'Tanque de Guerra',
        'desc': 'Registre Recordes Pessoais (PRs) nos exercícios',
        'icon': Icons.emoji_events_rounded,
        'progress': '${userProvider.personalRecords.length} PRs',
        'isUnlocked': hasPrs,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final item = achievements[index];
        final isUnlocked = item['isUnlocked'] == true;

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isUnlocked ? const Color(0xFFFBBF24) : Colors.white10),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isUnlocked ? const Color(0xFFFBBF24).withOpacity(0.2) : const Color(0xFF0F172A),
                  shape: BoxShape.circle,
                  border: Border.all(color: isUnlocked ? const Color(0xFFFBBF24) : Colors.white10),
                ),
                child: Icon(
                  item['icon'] as IconData,
                  color: isUnlocked ? const Color(0xFFFBBF24) : Colors.white38,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item['desc'] as String,
                      style: const TextStyle(fontSize: 11, color: Colors.white54),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isUnlocked ? Colors.green.withOpacity(0.2) : Colors.white10,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isUnlocked ? 'Desbloqueado' : item['progress'] as String,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    color: isUnlocked ? Colors.greenAccent : Colors.white54,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}