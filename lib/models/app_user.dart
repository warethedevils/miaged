import 'package:cloud_firestore/cloud_firestore.dart';

/// Origine du compte.
abstract final class AuthProviders {
  static const String password = 'password';
  static const String google = 'google';
  static const String apple = 'apple';
}

/// Utilisateur de l'application, stocké dans la collection Firestore `users`.
///
/// L'identifiant du document correspond au login (ex : `users/user1`),
/// comme dans le modèle proposé par l'énoncé.
class AppUser {
  const AppUser({
    required this.id,
    required this.login,
    required this.password,
    this.birthday = '',
    this.address = '',
    this.postalCode = '',
    this.city = '',
    this.displayName = '',
    this.provider = AuthProviders.password,
  });

  /// Identifiant du document Firestore.
  final String id;
  final String login;
  final String password;

  /// Date d'anniversaire au format `jj/mm/aaaa`.
  final String birthday;
  final String address;
  final String postalCode;
  final String city;

  /// Nom affiché (fourni par Google / Apple, sinon le login).
  final String displayName;

  /// Mode de connexion : voir [AuthProviders].
  final String provider;

  String get greetingName =>
      displayName.isNotEmpty ? displayName.split(' ').first : login;

  /// Adresse postale complète sur une ligne.
  String get fullAddress => [
    address,
    '$postalCode $city'.trim(),
  ].where((part) => part.isNotEmpty).join(', ');

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      login: (data['login'] as String?) ?? id,
      password: (data['password'] as String?) ?? '',
      birthday: (data['birthday'] as String?) ?? '',
      address: (data['address'] as String?) ?? '',
      postalCode: (data['postalCode'] as String?) ?? '',
      city: (data['city'] as String?) ?? '',
      displayName: (data['displayName'] as String?) ?? '',
      provider: (data['provider'] as String?) ?? AuthProviders.password,
    );
  }

  factory AppUser.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) =>
      AppUser.fromMap(doc.id, doc.data() ?? const {});

  Map<String, dynamic> toMap() => {
    'login': login,
    'password': password,
    'birthday': birthday,
    'address': address,
    'postalCode': postalCode,
    'city': city,
    if (displayName.isNotEmpty) 'displayName': displayName,
    'provider': provider,
  };

  AppUser copyWith({
    String? password,
    String? birthday,
    String? address,
    String? postalCode,
    String? city,
  }) {
    return AppUser(
      id: id,
      login: login,
      password: password ?? this.password,
      birthday: birthday ?? this.birthday,
      address: address ?? this.address,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
      displayName: displayName,
      provider: provider,
    );
  }
}
