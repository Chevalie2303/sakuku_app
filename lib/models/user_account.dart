/// Model akun pengguna lokal pada tabel SQLite users.
class UserAccount {
  final int? id;
  final String nama;
  final String email;
  final String password;

  const UserAccount({
    this.id,
    required this.nama,
    required this.email,
    required this.password,
  });

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nama': nama.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      };

  factory UserAccount.fromMap(Map<String, Object?> map) => UserAccount(
        id: map['id'] as int?,
        nama: (map['nama'] as String?) ?? '',
        email: (map['email'] as String?) ?? '',
        password: (map['password'] as String?) ?? '',
      );
}
