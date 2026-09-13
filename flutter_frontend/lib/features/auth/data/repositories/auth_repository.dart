import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _apiClient.dio.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    final data = response.data;
    final token = data['token'] as String;
    final user = UserModel.fromJson(data['user']);
    return {'token': token, 'user': user};
  }

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final response = await _apiClient.dio.post(
      ApiConstants.register,
      data: {'name': name, 'email': email, 'password': password},
    );
    final data = response.data;
    final token = data['token'] as String;
    final user = UserModel.fromJson(data['user']);
    return {'token': token, 'user': user};
  }

  Future<Map<String, dynamic>> sendOtp(String email) async {
    final response = await _apiClient.dio.post(
      ApiConstants.sendOtp,
      data: {'email': email},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<bool> verifyOtp(String email, String code) async {
    final response = await _apiClient.dio.post(
      ApiConstants.verifyOtp,
      data: {'email': email, 'code': code},
    );
    final data = response.data;
    return data['valid'] == true;
  }

  Future<List<UserModel>> getUsers() async {
    final response = await _apiClient.dio.get(ApiConstants.users);
    final List list = response.data is List ? response.data : [];
    return list.map((json) => UserModel.fromJson(json)).toList();
  }

  Future<UserModel> updateProfile({String? name, String? imagePath}) async {
    final Map<String, dynamic> formMap = {};
    if (name != null && name.isNotEmpty) {
      formMap['name'] = name;
    }
    if (imagePath != null && imagePath.isNotEmpty) {
      final fileName = imagePath.split(Platform.pathSeparator).last;
      formMap['profile_image'] = await MultipartFile.fromFile(
        imagePath,
        filename: fileName,
      );
    }

    final formData = FormData.fromMap(formMap);
    final response = await _apiClient.dio.put(
      ApiConstants.profile,
      data: formData,
      options: Options(
        headers: {'Content-Type': 'multipart/form-data'},
      ),
    );

    return UserModel.fromJson(response.data);
  }
}
