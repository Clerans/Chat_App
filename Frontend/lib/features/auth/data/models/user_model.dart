import '../../../../core/constants/api_constants.dart';

class UserModel {
  final int id;
  final String? firebaseUid;
  final String? phoneNumber;
  final String name;
  final String email;
  final String? profileImage;
  final DateTime? lastSeen;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    this.firebaseUid,
    this.phoneNumber,
    required this.name,
    this.email = '',
    this.profileImage,
    this.lastSeen,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      firebaseUid: json['firebase_uid']?.toString(),
      phoneNumber: json['phone_number']?.toString(),
      name: json['name']?.toString() ?? 'User',
      email: json['email']?.toString() ?? '',
      profileImage: json['profile_image']?.toString(),
      lastSeen: json['last_seen'] != null ? DateTime.tryParse(json['last_seen'].toString()) : null,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firebase_uid': firebaseUid,
      'phone_number': phoneNumber,
      'name': name,
      'email': email,
      'profile_image': profileImage,
      'last_seen': lastSeen?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
    };
  }

  UserModel copyWith({
    int? id,
    String? firebaseUid,
    String? phoneNumber,
    String? name,
    String? email,
    String? profileImage,
    DateTime? lastSeen,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      lastSeen: lastSeen ?? this.lastSeen,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get avatarUrl {
    if (profileImage != null && profileImage!.isNotEmpty) {
      return ApiConstants.formatMediaUrl(profileImage);
    }
    // Fallback UI Avatars placeholder
    return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=2AABEE&color=fff&size=200';
  }
}
