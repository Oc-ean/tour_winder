import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:tour_winder/model/model.dart';

final userBox = Hive.box('userBox');

final userProvider = StateNotifierProvider<UserNotifier, UserModel?>((ref) {
  final savedUser = userBox.get('user');
  return UserNotifier(
      savedUser != null ? UserModel(userName: savedUser) : null);
});

class UserNotifier extends StateNotifier<UserModel?> {
  UserNotifier(super.user);

  void setUserName(String userName) {
    final user = UserModel(userName: userName);
    state = user;
    userBox.put('user', userName);
  }
}
