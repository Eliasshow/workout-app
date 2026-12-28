import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workout_app/core/providers/user_provider.dart';
import 'package:workout_app/core/theme/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const List<Color> _skinColors = [
    Color(0xFFF1C27D),
    Color(0xFFE0AC69),
    Color(0xFFC68642),
    Color(0xFF8D5524),
    Color(0xFF3B2219),
  ];

  static const List<Color> _hairColors = [
    Color(0xFF1C1C1C),
    Color(0xFF4A3728),
    Color(0xFFB89778),
    Color(0xFFE5C158),
    Color(0xFFD93838),
    Color(0xFF3893D9),
  ];

  String _colorToHex(Color color) {
    return color.value.toRadixString(16).padLeft(8, '0').substring(2);
  }

  String _buildAvatarUrl(UserProvider userProvider) {
    final seed = Uri.encodeComponent(
      '${userProvider.userName}-${userProvider.selectedGender}-${userProvider.hairStyle}',
    );
    final skinHex = _colorToHex(userProvider.skinColor);
    final hairHex = _colorToHex(userProvider.hairColor);
    return 'https://api.dicebear.com/9.x/avataaars/png?seed=$seed&skinColor=$skinHex&hairColor=$hairHex&backgroundColor=1e293b';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Perfil do Atleta',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          final avatarUrl = _buildAvatarUrl(userProvider);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. IDENTIDADE DO ATLETA
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: userProvider.skinColor,
                          border: Border.all(color: AppColors.primaryOrange, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryOrange.withOpacity(0.35),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.network(
                            avatarUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.person_rounded,
                              size: 48,
                              color: userProvider.hairColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userProvider.userName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              userProvider.userTag,
                              style: const TextStyle(fontSize: 12, color: Colors.white54),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOrange.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.primaryOrange.withOpacity(0.4)),
                                  ),
                                  child: Text(
                                    userProvider.alphaCode,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                      color: AppColors.primaryOrange,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white10,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    userProvider.selectedGender,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 2. RESUMO DE ACOMPANHAMENTO FÍSICO
                const Text(
                  'RESUMO DE DESEMPENHO',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildStatCard(
                      icon: Icons.local_fire_department_rounded,
                      color: AppColors.primaryOrange,
                      value: '${userProvider.streakDays}d',
                      label: 'Ofensiva',
                    ),
                    const SizedBox(width: 10),
                    _buildStatCard(
                      icon: Icons.calendar_today_rounded,
                      color: const Color(0xFF10B981),
                      value: '${userProvider.completedDaysThisWeek}/${userProvider.weeklyGoalDays}',
                      label: 'Meta Semanal',
                    ),
                    const SizedBox(width: 10),
                    _buildStatCard(
                      icon: Icons.water_drop_rounded,
                      color: const Color(0xFF3B82F6),
                      value: '${userProvider.waterGoalMl}ml',
                      label: 'Meta Água',
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 3. PERSONALIZAÇÃO DO AVATAR DO PERFIL
                const Text(
                  'IDENTIDADE DO AVATAR',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
                    letterSpacing: 0.9,
                  ),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ESTILO',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _buildGenderOption(userProvider, 'Jogador'),
                          const SizedBox(width: 10),
                          _buildGenderOption(userProvider, 'Jogadora'),
                        ],
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'TOM DE PELE',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: _skinColors.map((color) {
                          final isSelected = userProvider.skinColor.value == color.value;
                          return GestureDetector(
                            onTap: () => userProvider.setSkinColor(color),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? AppColors.primaryOrange : Colors.white24,
                                  width: isSelected ? 3 : 1,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'COR DO CABELO',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: _hairColors.map((color) {
                          final isSelected = userProvider.hairColor.value == color.value;
                          return GestureDetector(
                            onTap: () => userProvider.setHairColor(color),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? AppColors.primaryOrange : Colors.white24,
                                  width: isSelected ? 3 : 1,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'VISUAL',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white54),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildHairChip(userProvider, 'short', 'Curto Tático'),
                          _buildHairChip(userProvider, 'medium', 'Despojado'),
                          _buildHairChip(userProvider, 'long', 'Longo'),
                          _buildHairChip(userProvider, 'buzz', 'Militar'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.white54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderOption(UserProvider userProvider, String gender) {
    final isSelected = userProvider.selectedGender == gender;
    return Expanded(
      child: GestureDetector(
        onTap: () => userProvider.setGender(gender),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryOrange.withOpacity(0.2) : const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isSelected ? AppColors.primaryOrange : Colors.white10),
          ),
          child: Center(
            child: Text(
              gender,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isSelected ? AppColors.primaryOrange : Colors.white70,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHairChip(UserProvider userProvider, String id, String label) {
    final isSelected = userProvider.hairStyle == id;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primaryOrange,
      backgroundColor: const Color(0xFF0F172A),
      side: const BorderSide(color: Colors.white10),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.white70,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
      onSelected: (_) => userProvider.setHairStyle(id),
    );
  }
}