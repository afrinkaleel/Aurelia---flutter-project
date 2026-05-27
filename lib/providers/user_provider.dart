import 'package:flutter/material.dart';
import '../models/user_profile.dart';

class UserProvider extends ChangeNotifier {
  UserProfile _user = const UserProfile(
    name: 'User',
    email: '',
    phone: '',
    dob: '',
  );

  UserProfile get user => _user;

  void updateProfile(UserProfile updatedUser) {
    _user = updatedUser;
    notifyListeners();
  }
}
