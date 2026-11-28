import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';

class ProfileRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Profile?> fetchProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (data == null) return null;
    return Profile.fromMap(data);
  }

  Future<Profile> createProfile({
    required String userId,
    String? displayName,
    String? avatarUrl,
  }) async {
    final data = await _client
        .from('profiles')
        .insert({
          'user_id': userId,
          'display_name': displayName,
          'avatar_url': avatarUrl,
        })
        .select()
        .single();
    return Profile.fromMap(data);
  }

  Future<Profile> updateProfile({
    required String userId,
    String? displayName,
    String? avatarUrl,
  }) async {
    final existing = await fetchProfile(userId);
    if (existing == null) {
      return createProfile(
        userId: userId,
        displayName: displayName,
        avatarUrl: avatarUrl,
      );
    }

    final updates = <String, dynamic>{};
    if (displayName != null) updates['display_name'] = displayName;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

    final data = await _client
        .from('profiles')
        .update(updates)
        .eq('user_id', userId)
        .select()
        .single();
    return Profile.fromMap(data);
  }

  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String fileExt,
  }) async {
    final path = '$userId/avatar.$fileExt';
    await _client.storage.from('image').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: 'image/$fileExt',
          ),
        );
    final publicUrl = _client.storage.from('image').getPublicUrl(path);
    // bust cache
    return '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
  }
}
