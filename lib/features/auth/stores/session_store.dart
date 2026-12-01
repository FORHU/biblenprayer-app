import 'package:flutter/foundation.dart';

class CurrentUser {
  const CurrentUser({
    required this.name,
    required this.initials,
    required this.church,
    required this.city,
    required this.country,
  });

  final String name;
  final String initials;
  final String church;
  final String city;
  final String country;

  String get place => '$city, $country';
}

/// The example signed-in reader, until real sign-up exists.
const mockCurrentUser = CurrentUser(
  name: 'Joel D.',
  initials: 'JD',
  church: 'Davao Victory Church',
  city: 'Davao',
  country: 'Philippines',
);

/// Who is signed in. Every welcome-screen button signs in as [mockCurrentUser] for now.
class SessionStore extends ChangeNotifier {
  CurrentUser? _user;

  bool get signedIn => _user != null;
  CurrentUser get user => _user ?? mockCurrentUser;

  void signIn() {
    _user = mockCurrentUser;
    notifyListeners();
  }

  void signOut() {
    _user = null;
    notifyListeners();
  }
}
