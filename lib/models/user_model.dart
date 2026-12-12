/// Niveau d'études d'un étudiant (choisi par RadioListTile à l'inscription).
enum StudyLevel {
  l1('L1', '1re année Licence'),
  l2('L2', '2e année Licence'),
  l3('L3', '3e année Licence'),
  m1('M1', '1re année Master');

  const StudyLevel(this.code, this.label);

  final String code;
  final String label;

  static StudyLevel fromCode(String code) => StudyLevel.values.firstWhere(
    (level) => level.code == code,
    orElse: () => StudyLevel.l1,
  );
}

/// Compte étudiant stocké localement.
///
/// Le mot de passe n'est jamais conservé en clair : seule son empreinte
/// SHA-256 ([passwordHash]) est enregistrée.
class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String program; // Filière, ex. « Informatique de Gestion »
  final StudyLevel level;
  final String passwordHash;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.program,
    required this.level,
    required this.passwordHash,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';

  /// Initiales affichées dans l'avatar (ex. « MC »).
  String get initials {
    final String first = firstName.isNotEmpty ? firstName[0] : '';
    final String last = lastName.isNotEmpty ? lastName[0] : '';
    return (first + last).toUpperCase();
  }

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? program,
    StudyLevel? level,
    String? passwordHash,
  }) {
    return UserModel(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email,
      program: program ?? this.program,
      level: level ?? this.level,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'program': program,
    'level': level.code,
    'passwordHash': passwordHash,
    'createdAt': createdAt.toIso8601String(),
  };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    id: map['id'] as String,
    firstName: map['firstName'] as String,
    lastName: map['lastName'] as String,
    email: map['email'] as String,
    program: map['program'] as String,
    level: StudyLevel.fromCode(map['level'] as String),
    passwordHash: map['passwordHash'] as String,
    createdAt: DateTime.parse(map['createdAt'] as String),
  );
}
