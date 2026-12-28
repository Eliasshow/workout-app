import 'package:flutter/material.dart';
import 'package:workout_app/core/theme/app_colors.dart';

class UserAvatarWidget extends StatelessWidget {
  final Color skinColor;
  final Color hairColor;
  final String hairStyle;
  final String gender;
  final String outfitId;
  final String avatarStyle;
  final bool isHeadshotOnly;
  final double size;

  const UserAvatarWidget({
    super.key,
    required this.skinColor,
    required this.hairColor,
    required this.hairStyle,
    required this.gender,
    required this.outfitId,
    this.avatarStyle = 'avataaars',
    this.isHeadshotOnly = false,
    this.size = 120,
  });

  String _colorToHex(Color color) {
    return color.value.toRadixString(16).substring(2);
  }

  String _mapHairTop(String style, String gender) {
    if (gender == 'Jogadora') {
      switch (style) {
        case 'ponytail':
          return 'straightAndStrand';
        case 'bob':
          return 'bob';
        case 'long_waves':
          return 'curvy';
        case 'afro':
          return 'bigHair';
        default:
          return 'straight01';
      }
    } else {
      switch (style) {
        case 'short':
          return 'shortFlat';
        case 'undercut':
          return 'shavedSides';
        case 'afro':
          return 'fro';
        default:
          return 'shortRound';
      }
    }
  }

  String _mapClothing(String outfitId) {
    switch (outfitId) {
      case 'outfit_pro':
        return 'graphicShirt';
      case 'outfit_gold':
        return 'hoodie';
      case 'accessory_strap':
        return 'collarAndSweater';
      case 'outfit_default':
      default:
        return 'shirtCrewNeck';
    }
  }

  String _mapClothesColor(String outfitId) {
    switch (outfitId) {
      case 'outfit_pro':
        return '2563eb';
      case 'outfit_gold':
        return 'd97706';
      case 'accessory_strap':
        return '16a34a';
      case 'outfit_default':
      default:
        return 'e05627';
    }
  }

  String _buildAvatarUrl() {
    final skinHex = _colorToHex(skinColor);
    final hairHex = _colorToHex(hairColor);
    final topStyle = _mapHairTop(hairStyle, gender);
    final clothingStyle = _mapClothing(outfitId);
    final clothesColorHex = _mapClothesColor(outfitId);

    if (avatarStyle == 'personas') {
      return 'https://api.dicebear.com/9.x/personas/png?skinColor=$skinHex&hairColor=$hairHex&clothingColor=$clothesColorHex&size=512';
    } else if (avatarStyle == 'adventurer') {
      return 'https://api.dicebear.com/9.x/adventurer/png?skinColor=$skinHex&hairColor=$hairHex&size=512';
    } else if (avatarStyle == 'bottts') {
      return 'https://api.dicebear.com/9.x/bottts/png?baseColor=$clothesColorHex&size=512';
    }

    // Default: Avataaars Pro (Vetor Ilustrado)
    return 'https://api.dicebear.com/9.x/avataaars/png?'
        'skinColor=$skinHex'
        '&hairColor=$hairHex'
        '&top=$topStyle'
        '&clothing=$clothingStyle'
        '&clothesColor=$clothesColorHex'
        '&eyebrows=defaultNatural'
        '&eyes=default'
        '&mouth=smile'
        '&size=512';
  }

  @override
  Widget build(BuildContext context) {
    final avatarUrl = _buildAvatarUrl();

    if (isHeadshotOnly) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF384252), Color(0xFF1E232E)],
          ),
          border: Border.all(color: AppColors.primaryOrange, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryOrange.withOpacity(0.35),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipOval(
          child: Image.network(
            avatarUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryOrange),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) => _buildFallbackHeadshot(),
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size * 1.35,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          center: Alignment(0, -0.3),
          radius: 0.95,
          colors: [
            Color(0xFF2D3748),
            Color(0xFF1A202C),
            Color(0xFF0F172A),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryOrange, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                avatarUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primaryOrange),
                  );
                },
                errorBuilder: (context, error, stackTrace) => _buildFallbackFullBody(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackHeadshot() {
    return Container(
      color: skinColor,
      child: Center(
        child: Icon(
          gender == 'Jogadora' ? Icons.face_3_rounded : Icons.face_rounded,
          size: size * 0.6,
          color: hairColor,
        ),
      ),
    );
  }

  Widget _buildFallbackFullBody() {
    return Container(
      decoration: BoxDecoration(
        color: skinColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              gender == 'Jogadora' ? Icons.face_3_rounded : Icons.face_rounded,
              size: 50,
              color: skinColor,
            ),
            const SizedBox(height: 8),
            Text(
              'Atleta $gender',
              style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}