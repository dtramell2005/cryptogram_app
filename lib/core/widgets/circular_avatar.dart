class Avatar {
  final String id;
  final String assetPath;
  final String gender; // Only 'male' or 'female' based on your requirements
  final int skinTone; // 1-5
  final bool isPremium;
  final DateTime? unlockedAt;
  final bool isCustom; // New field to track custom avatars

  Avatar({
    required this.id,
    required this.assetPath,
    required this.gender,
    required this.skinTone,
    this.isPremium = false,
    this.unlockedAt,
    this.isCustom = false, // Default to false
  });

  // Factory constructor for creating an Avatar from JSON
  factory Avatar.fromJson(Map<String, dynamic> json) {
    return Avatar(
      id: json['id'] as String,
      assetPath: json['assetPath'] as String,
      gender: json['gender'] as String,
      skinTone: json['skinTone'] as int,
      isPremium: json['isPremium'] as bool? ?? false,
      unlockedAt: json['unlockedAt'] != null 
          ? DateTime.parse(json['unlockedAt'] as String) 
          : null,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }

  // Convert an Avatar to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'assetPath': assetPath,
      'gender': gender,
      'skinTone': skinTone,
      'isPremium': isPremium,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'isCustom': isCustom,
    };
  }

  // Helper method to get the full asset path based on gender and skin tone
  static String buildAssetPath(String gender, String avatarType, int skinTone) {
    return 'assets/avatars/$gender/$avatarType/shade_$skinTone.svg';
  }

  // List of all available skin tones (1-5)
  static List<int> get availableSkinTones => List.generate(5, (index) => index + 1);

  // List of available genders (removed 'neutral' per requirements)
  static List<String> get availableGenders => ['male', 'female'];

  // List of default avatar types per gender
  static List<String> get defaultAvatarTypes => ['avatar_one', 'avatar_two'];

  // Default avatar (updated to use male as default)
  static Avatar get defaultAvatar {
    return Avatar(
      id: 'default_male',
      assetPath: buildAssetPath('male', 'avatar_one', 1),
      gender: 'male',
      skinTone: 1,
    );
  }

  // Creates a default avatar for a specific gender
  static Avatar defaultForGender(String gender) {
    final avatarType = gender == 'male' ? 'avatar_one' : 'avatar_two';
    return Avatar(
      id: 'default_$gender',
      assetPath: buildAssetPath(gender, avatarType, 1),
      gender: gender,
      skinTone: 1,
    );
  }

  // Creates a custom avatar
  static Avatar custom({
    required String id,
    required String assetPath,
    String gender = 'male', // Default gender for custom avatars
  }) {
    return Avatar(
      id: id,
      assetPath: assetPath,
      gender: gender,
      skinTone: 1, // Default skin tone for custom avatars
      isCustom: true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Avatar &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          isCustom == other.isCustom;

  @override
  int get hashCode => Object.hash(id, isCustom);

  // Copy with method for easy modifications
  Avatar copyWith({
    String? id,
    String? assetPath,
    String? gender,
    int? skinTone,
    bool? isPremium,
    DateTime? unlockedAt,
    bool? isCustom,
  }) {
    return Avatar(
      id: id ?? this.id,
      assetPath: assetPath ?? this.assetPath,
      gender: gender ?? this.gender,
      skinTone: skinTone ?? this.skinTone,
      isPremium: isPremium ?? this.isPremium,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  @override
  String toString() {
    return 'Avatar(id: $id, gender: $gender, skinTone: $skinTone, '
           'isCustom: $isCustom, path: $assetPath)';
  }
}