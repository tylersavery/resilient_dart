import 'package:resilient_dart/models/user.dart';
import 'package:resilient_dart/services/api_service.dart';

class UserService extends ApiService {
  Future<List<User>> getUsers() async {
    final data = await get("/users");
    final users = data['users'] as List;
    return users.map((u) => User.fromJson(u)).toList();
  }
}
