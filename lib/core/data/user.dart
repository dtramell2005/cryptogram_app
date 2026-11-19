import 'dart:math';
import 'package:flutter/material.dart';

class User {
  final int? id;
  final String name;
  final String email;
  final int skinTone;
  final String gender;
  final DateTime createdAt;
  final String avatar;
  final Color avatarColor;
  final int hintCoins;

  const User({
    this.id,
    required this.name,
    required this.email,
    required this.skinTone,
    required this.gender,
    required this.createdAt,
    required this.avatar,
    required this.avatarColor,
    this.hintCoins = 20, // Default value
  });

  // Convert User to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'skin_tone': skinTone,
      'gender': gender,
      'created_at': createdAt.toIso8601String(),
      'avatar': avatar,
      // ignore: deprecated_member_use
      'avatar_color': avatarColor.value, // Using value instead of toARGB32()
      'hint_coins': hintCoins,
    };
  }

  // Create User from Map (database result)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      skinTone: map['skin_tone'] as int,
      gender: map['gender'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      avatar: map['avatar'] as String,
      avatarColor: Color(map['avatar_color'] as int),
      hintCoins: (map['hint_coins'] ?? 20) as int,
    );
  }

  // Create a copy of User with updated fields
  User copyWith({
    int? id,
    String? name,
    String? email,
    int? skinTone,
    String? gender,
    DateTime? createdAt,
    String? avatar,
    Color? avatarColor,
    int? hintCoins,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      skinTone: skinTone ?? this.skinTone,
      gender: gender ?? this.gender,
      createdAt: createdAt ?? this.createdAt,
      avatar: avatar ?? this.avatar,
      avatarColor: avatarColor ?? this.avatarColor,
      hintCoins: hintCoins ?? this.hintCoins,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.skinTone == skinTone &&
        other.gender == gender &&
        other.createdAt == createdAt &&
        other.avatar == avatar &&
        other.avatarColor == avatarColor &&
        other.hintCoins == hintCoins;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      email,
      skinTone,
      gender,
      createdAt,
      avatar,
      avatarColor,
      hintCoins,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, name: $name, email: $email, skinTone: $skinTone, '
        'gender: $gender, createdAt: $createdAt, avatar: $avatar, '
        'avatarColor: $avatarColor, hintCoins: $hintCoins)';
  }

  // Factory method to create a new user with default values
  factory User.createNew({
    required String name,
    required String email,
    int skinTone = 1,
    String gender = 'Other',
    String? avatar,
    Color? avatarColor,
  }) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    return User(
      name: name,
      email: email,
      skinTone: skinTone,
      gender: gender,
      createdAt: DateTime.now(),
      avatar: avatar ?? 'Initial:$initial',
      avatarColor: avatarColor ?? Colors.primaries[Random().nextInt(Colors.primaries.length)],
      hintCoins: 20,
    );
  }

  static User empty() {
  return User(
    id: null,
    name: '',
    email: '',
    skinTone: 1,
    gender: 'Other',
    createdAt: DateTime.now(),
    avatar: 'Initial:U',
    avatarColor: Colors.grey,
    hintCoins: 20,
  );
  }
}
