import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiClient _apiClient = ApiClient();

  Future<UserModel> syncUserWithBackend({
    String? name,
    String? phoneNumber,
    String? email,
    String? profileImage,
  }) async {
    final response = await _apiClient.dio.post(
      ApiConstants.syncUser,
      data: {
        if (name != null && name.isNotEmpty) 'name': name,
        if (phoneNumber != null && phoneNumber.isNotEmpty) 'phoneNumber': phoneNumber,
        if (email != null && email.isNotEmpty) 'email': email,
        if (profileImage != null && profileImage.isNotEmpty) 'profileImage': profileImage,
      },
    );

    if (response.data != null && response.data['user'] != null) {
      return UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
    }
    throw Exception('Failed to parse user profile from sync response');
  }

  Future<UserModel> getCurrentUser() async {
    final response = await _apiClient.dio.get(ApiConstants.me);
    if (response.data != null && response.data['user'] != null) {
      return UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
    }
    throw Exception('Failed to load current user');
  }

  Future<List<UserModel>> getUsers() async {
    final response = await _apiClient.dio.get(ApiConstants.users);
    if (response.data != null && response.data['users'] is List) {
      return (response.data['users'] as List)
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<UserModel> updateProfile({String? name, String? imagePath}) async {
    dynamic data;
    if (imagePath != null && imagePath.isNotEmpty) {
      final fileName = imagePath.split('/').last;
      data = FormData.fromMap({
        if (name != null) 'name': name,
        'profile_image': await MultipartFile.fromFile(imagePath, filename: fileName),
      });
    } else {
      data = {
        if (name != null) 'name': name,
      };
    }

    final response = await _apiClient.dio.put(
      ApiConstants.profile,
      data: data,
    );

    if (response.data != null && response.data['user'] != null) {
      return UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
    }
    throw Exception('Failed to update profile');
  }
}
