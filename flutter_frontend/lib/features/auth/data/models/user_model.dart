import '../../../../core/constants/api_constants.dart';

class UserModel {
  final int id;
  final String name;
  final String email;
  final String? profileImage;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profileImage: json['profile_image'] ?? json['profileImage'] ?? json['avatar'],
      createdAt: json['created_at'] ?? json['createdAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profile_image': profileImage,
      'created_at': createdAt,
    };
  }

  String get avatarUrl {
    if (profileImage != null && profileImage!.isNotEmpty) {
      return ApiConstants.formatMediaUrl(profileImage);
    }
    return 'https://i.pravatar.cc/300?u=$email';
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? profileImage,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
