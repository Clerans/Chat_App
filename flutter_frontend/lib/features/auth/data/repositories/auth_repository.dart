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
    final Map<String, dynamic> payload = {};
    if (name != null && name.isNotEmpty) payload['name'] = name;
    if (phoneNumber != null && phoneNumber.isNotEmpty) payload['phoneNumber'] = phoneNumber;
    if (email != null && email.isNotEmpty) payload['email'] = email;
    if (profileImage != null && profileImage.isNotEmpty) payload['profileImage'] = profileImage;

    final response = await _apiClient.dio.post(
      ApiConstants.syncUser,
      data: payload,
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
    final Map<String, dynamic> payload = {};
    if (name != null && name.isNotEmpty) {
      payload['name'] = name;
    }

    dynamic data;
    if (imagePath != null && imagePath.isNotEmpty) {
      final fileName = imagePath.split('/').last;
      payload['profile_image'] = await MultipartFile.fromFile(imagePath, filename: fileName);
      data = FormData.fromMap(payload);
    } else {
      data = payload;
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
