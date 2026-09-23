import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../listings/data/listing_repository.dart';

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);
final ownerProfileProvider = FutureProvider<OwnerProfile?>(
  (ref) => ref.watch(authRepositoryProvider).profile(),
);

class OwnerProfile {
  const OwnerProfile({required this.name, required this.phone});
  final String name;
  final String phone;
}

class AuthRepository {
  AuthRepository(this._dio);
  final Dio _dio;
  Future<void> authenticate({
    required String name,
    required String phone,
    required String password,
    required bool register,
  }) async {
    final response = await _dio.post(
      register ? '/auth/register' : '/auth/login',
      data: {
        if (register) 'name': name,
        'phone': phone.replaceAll(' ', ''),
        'password': password,
      },
    );
    final token = response.data['token'] as String;
    _dio.options.headers['Authorization'] = 'Bearer $token';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt', token);
    await prefs.setString(
      'owner_name',
      (response.data['name'] as String?) ?? name,
    );
    await prefs.setString(
      'owner_phone',
      (response.data['phone'] as String?) ?? phone,
    );
  }

  Future<bool> restore() async {
    final token = (await SharedPreferences.getInstance()).getString('jwt');
    if (token == null) return false;
    _dio.options.headers['Authorization'] = 'Bearer $token';
    return true;
  }

  Future<void> logout() async {
    _dio.options.headers.remove('Authorization');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt');
  }

  Future<OwnerProfile?> profile() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('owner_phone');
    if (phone == null) return null;
    return OwnerProfile(
      name: prefs.getString('owner_name') ?? 'Propriétaire',
      phone: phone,
    );
  }
}
