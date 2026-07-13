class Majstor {
  final int id;
  final String ime;
  final String prezime;
  final String email;
  final String usluga;
  final List<dynamic>? termini;
  final String? telefon;

  Majstor({
    required this.id,
    required this.ime,
    required this.prezime,
    required this.email,
    required this.usluga,
    this.telefon,
    this.termini,
  });

  factory Majstor.fromJson(Map<String, dynamic> json) {
    return Majstor(
      id: json['id'] ?? 0,
      ime: json['ime'] ?? '',
      prezime: json['prezime'] ?? '',
      email: json['email'] ?? '',
      usluga: json['usluga'] ?? '',
      telefon: json['telefon'] ?? 'Nije naveden',
      termini: json['termini'] != null
          ? List<dynamic>.from(json['termini'])
          : [],
    );
  }
}
