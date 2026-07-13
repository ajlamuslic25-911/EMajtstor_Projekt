class Korisnik {
  final int id;
  final String ime;
  final String prezime;
  final String email;

  Korisnik({
    required this.id,
    required this.ime,
    required this.prezime,
    required this.email,
  });

  factory Korisnik.fromJson(Map<String, dynamic> json) {
    return Korisnik(
      // Ako je null, postavi 0
      id: (json['id'] ?? 0) as int,
      // Ako je null, postavi prazan string
      ime: (json['ime'] ?? "").toString(),
      prezime: (json['prezime'] ?? "").toString(),
      email: (json['email'] ?? "").toString(),
    );
  }
}