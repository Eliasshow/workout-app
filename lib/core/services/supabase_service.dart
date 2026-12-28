import 'package:supabase_flutter/supabase_flutter.dart';

typedef SupabaseJson = Map<String, dynamic>;

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<void> ensureAuthenticated() async {
    try {
      if (_client.auth.currentSession == null) {
        await _client.auth.signInAnonymously();
      }
    } catch (_) {}
  }

  Future<int?> getUserCoins() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return null;

      final response = await _client
          .from('user_profiles')
          .select('coins')
          .eq('id', userId)
          .maybeSingle();

      if (response != null && response['coins'] != null) {
        return response['coins'] as int;
      }
    } catch (_) {}
    return null;
  }

  Future<void> updateUserCoins(int coins) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      await _client.from('user_profiles').upsert({
        'id': userId,
        'coins': coins,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  Future<List<SupabaseJson>?> getUserRoutines() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return null;

      final response = await _client
          .from('user_profiles')
          .select('routines_json')
          .eq('id', userId)
          .maybeSingle();

      if (response != null && response['routines_json'] != null) {
        final list = response['routines_json'] as List;
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {}
    return null;
  }

  Future<void> saveUserRoutines(List<SupabaseJson> routinesJson) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      await _client.from('user_profiles').upsert({
        'id': userId,
        'routines_json': routinesJson,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  Future<void> logWorkout({
    required String workoutName,
    required int completedSets,
    required int totalSets,
    required int coinsEarned,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      await _client.from('workout_logs').insert({
        'user_id': userId,
        'workout_name': workoutName,
        'completed_sets': completedSets,
        'total_sets': totalSets,
        'coins_earned': coinsEarned,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }
}