class AppUser {
  final int? id;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String password;

  const AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    this.password = '',
  });

  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      'gender': gender,
      'password': password,
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as int?,
      name: (map['name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      gender: (map['gender'] ?? '') as String,
      password: (map['password'] ?? '') as String,
    );
  }

  AppUser copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? gender,
    String? password,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      password: password ?? this.password,
    );
  }
}

class UserStore {
  static const List<AppUser> users = [
    AppUser(
      id: 1,
      name: 'Rahul Trivedi',
      email: 'iamrahultrivedi@gmail.com',
      phone: '+91 5662187392',
      gender: 'male',
    ),
    AppUser(
      id: 2,
      name: 'Sunil Shah',
      email: 'sunil.shah@gmail.com',
      phone: '+91 3864187392',
      gender: 'male',
    ),
    AppUser(
      id: 3,
      name: 'Rohit Verma',
      email: 'rohit001@gmail.com',
      phone: '+91 8664187752',
      gender: 'male',
    ),
    AppUser(
      id: 4,
      name: 'Riya Bhatt',
      email: 'rbhatt01@gmail.com',
      phone: '+91 5864187392',
      gender: 'female',
    ),
    AppUser(
      id: 5,
      name: 'Rakhi Joshi',
      email: 'josharikhi01@gmail.com',
      phone: '+91 5682187392',
      gender: 'female',
    ),
    AppUser(
      id: 6,
      name: 'Sakshi Jha',
      email: 'myself.sakshi.jha@gmail.com',
      phone: '+91 5471857392',
      gender: 'female',
    ),
  ];
}
