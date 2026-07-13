import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main.dart';
import 'api_config.dart';

class MajstorRezervacijePage extends StatefulWidget {
  const MajstorRezervacijePage({super.key});
  @override
  State<MajstorRezervacijePage> createState() => _MajstorRezervacijePageState();
}

class _MajstorRezervacijePageState extends State<MajstorRezervacijePage> {
  List _rezervacije = [];
  List _filtriraneRezervacije = [];
  final TextEditingController _pretragaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ucitajRezervacije();
  }

  Future<void> _ucitajRezervacije() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/Rezervacije/korisnik/$ulogovaniKorisnikId'),
      );
      if (response.statusCode == 200) {
        setState(() {
          _rezervacije = json.decode(response.body);
          _filtriraneRezervacije = _rezervacije;
        });
      }
    } catch (e) {
      debugPrint("Greška u konekciji: $e");
    }
  }

  void _filtrirajRezervacije(String query) {
    setState(() {
      _filtriraneRezervacije = _rezervacije.where((rez) {
        final majstor = rez['majstor'] ?? {};
        final String ime = (majstor['ime'] ?? "").toString().toLowerCase();
        final String prezime = (majstor['prezime'] ?? "").toString().toLowerCase();
        final String usluga = (majstor['usluga'] ?? "").toString().toLowerCase();
        final String status = (rez['status'] ?? "").toString().toLowerCase();
        final String termin = (rez['termin'] ?? "").toString().toLowerCase();
        
        final String q = query.toLowerCase();

        return ime.contains(q) || 
               prezime.contains(q) || 
               usluga.contains(q) || 
               status.contains(q) || 
               termin.contains(q);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Moje rezervacije')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _pretragaController,
              onChanged: _filtrirajRezervacije,
              decoration: const InputDecoration(
                labelText: 'Pretraži (majstor, usluga, status, datum)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: _filtriraneRezervacije.isEmpty
                ? const Center(child: Text("Nema pronađenih rezervacija."))
                : ListView.builder(
                    itemCount: _filtriraneRezervacije.length,
                    itemBuilder: (context, i) {
                      final rez = _filtriraneRezervacije[i];
                      final majstor = rez['majstor'] ?? {};
                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          title: Text('${majstor['ime'] ?? ""} ${majstor['prezime'] ?? ""}'),
                          subtitle: Text(
                            'Usluga: ${majstor['usluga'] ?? "N/A"}\n'
                            'Datum: ${rez['termin'].toString().split('T')[0]}\n'
                            'Status: ${rez['status'] ?? "N/A"}',
                          ),
                          isThreeLine: true,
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