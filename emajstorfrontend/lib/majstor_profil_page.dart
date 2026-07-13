import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'main.dart';
import 'login_page.dart';
import 'api_config.dart';

class MajstorProfilPage extends StatefulWidget {
  const MajstorProfilPage({super.key});

  @override
  State<MajstorProfilPage> createState() => _MajstorProfilPageState();
}

class _MajstorProfilPageState extends State<MajstorProfilPage> {
  List _rezervacije = [];
  List _filtriraneRezervacije = [];
  final TextEditingController _pretragaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchRezervacije();
  }

  // Dohvaćanje rezervacija sa servera
  Future<void> _fetchRezervacije() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/Rezervacije/majstor/$ulogovaniKorisnikId'),
      );
      if (response.statusCode == 200) {
        setState(() {
          _rezervacije = json.decode(response.body);
          _filtriraneRezervacije = _rezervacije;
        });
      }
    } catch (e) {
      debugPrint("Greška pri dohvaćanju: $e");
    }
  }

  // Funkcija za ažuriranje statusa (PUT zahtjev)
  Future<void> _azurirajStatus(int rezervacijaId, String noviStatus) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/Rezervacije/$rezervacijaId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': noviStatus}),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Ažuriramo lokalno stanje za trenutni prikaz
        setState(() {
          for (var rez in _rezervacije) {
            if (rez['id'] == rezervacijaId) {
              rez['status'] = noviStatus;
            }
          }
          _filtrirajRezervacije(_pretragaController.text);
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Status promijenjen u: $noviStatus')),
          );
        }
      } else {
        debugPrint("Server vratio grešku: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Greška u konekciji: $e");
    }
  }

  void _odobriRezervaciju(dynamic rez) => _azurirajStatus(rez['id'], "Odobreno");
  void _odbijRezervaciju(dynamic rez) => _azurirajStatus(rez['id'], "Odbijeno");

  Future<void> _pozoviBroj(String? broj) async {
    if (broj != null && broj.isNotEmpty) {
      final Uri launchUri = Uri(scheme: 'tel', path: broj);
      await launchUrl(launchUri);
    }
  }

  void _filtrirajRezervacije(String query) {
    setState(() {
      _filtriraneRezervacije = _rezervacije.where((rez) {
        final korisnik = rez['korisnik'] ?? {};
        final String ime = (korisnik['ime'] ?? "").toString().toLowerCase();
        final String prezime = (korisnik['prezime'] ?? "").toString().toLowerCase();
        final String status = (rez['status'] ?? "").toString().toLowerCase();
        final String termin = (rez['termin'] ?? "").toString().toLowerCase();
        
        final String q = query.toLowerCase();

        return ime.contains(q) || prezime.contains(q) || status.contains(q) || termin.contains(q);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moji zahtjevi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) =>  LoginPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _pretragaController,
              onChanged: _filtrirajRezervacije,
              decoration: const InputDecoration(
                labelText: 'Pretraži (korisnik, status, datum)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filtriraneRezervacije.length,
              itemBuilder: (context, i) {
                final rez = _filtriraneRezervacije[i];
                final korisnik = rez['korisnik'] ?? {};
                
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text('${korisnik['ime'] ?? ""} ${korisnik['prezime'] ?? ""}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Datum: ${rez['termin'].toString().split('T')[0]}'),
                        Text('Status: ${rez['status'] ?? "N/A"}'),
                        Text('Tel: ${korisnik['telefon'] ?? "Nema broja"}'),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.phone, color: Colors.green),
                          onPressed: () => _pozoviBroj(korisnik['telefon']),
                        ),
                        if (rez['status'] == "Na čekanju") ...[
                          IconButton(
                            icon: const Icon(Icons.check_circle, color: Colors.blue),
                            onPressed: () => _odobriRezervaciju(rez),
                          ),
                          IconButton(
                            icon: const Icon(Icons.cancel, color: Colors.red),
                            onPressed: () => _odbijRezervaciju(rez),
                          ),
                        ] else ...[
                          Icon(
                            rez['status'] == "Odobreno" ? Icons.check_circle : Icons.close,
                            color: rez['status'] == "Odobreno" ? Colors.green : Colors.red,
                          ),
                        ]
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}