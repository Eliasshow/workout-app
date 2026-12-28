enum MissionType { daily, weekly, unique }

class MissionModel {
  final String id;
  final String title;
  final String description;
  final int rewardCoins;
  final int currentProgress;
  final int targetProgress;
  final bool isCompleted;
  final bool isClaimed;
  final MissionType type;

  const MissionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardCoins,
    required this.currentProgress,
    required this.targetProgress,
    this.isCompleted = false,
    this.isClaimed = false,
    this.type = MissionType.daily,
  });

  MissionModel copyWith({
    int? currentProgress,
    bool? isCompleted,
    bool? isClaimed,
  }) {
    return MissionModel(
      id: id,
      title: title,
      description: description,
      rewardCoins: rewardCoins,
      currentProgress: currentProgress ?? this.currentProgress,
      targetProgress: targetProgress,
      isCompleted: isCompleted ?? this.isCompleted,
      isClaimed: isClaimed ?? this.isClaimed,
      type: type,
    );
  }
}