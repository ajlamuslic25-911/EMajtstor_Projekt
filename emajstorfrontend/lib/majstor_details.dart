import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'majstor.dart';
import 'main.dart';
import 'api_config.dart'; // Uvezeno za baseUrl

class MajstorDetailsPage extends StatefulWidget {
  final Majstor majstor;
  const MajstorDetailsPage({super.key, required this.majstor});

  @override
  State<MajstorDetailsPage> createState() => _MajstorDetailsPageState();
}

class _MajstorDetailsPageState extends State<MajstorDetailsPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<DateTime> zauzetiDatumi = [];

  List<dynamic> _recenzije = [];
  double _prosjecnaOcjena = 0.0;

  final TextEditingController _komentarController = TextEditingController();
  int _ocjena = 5;

  @override
  void initState() {
    super.initState();
    _fetchZauzetiTermini();
    _fetchRecenzije();
  }

  Future<void> _fetchZauzetiTermini() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/Rezervacije/zauzeti-termini/${widget.majstor.id}'),
      );
      if (response.statusCode == 200) {
        List<dynamic> datumiJson = json.decode(response.body);
        setState(() {
          zauzetiDatumi = datumiJson.map((d) => DateTime.parse(d)).toList();
        });
      }
    } catch (e) {
      debugPrint("Greška pri dohvaćanju zauzetih: $e");
    }
  }

  Future<void> _fetchRecenzije() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/Recenzije/Majstor/${widget.majstor.id}'));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        setState(() {
          _recenzije = data;
          _prosjecnaOcjena = 0.0;
          if (_recenzije.isNotEmpty) {
            double suma = 0.0;
            for (var item in _recenzije) {
              suma += (item['ocjena'] ?? 0).toDouble();
            }
            _prosjecnaOcjena = suma / _recenzije.length;
          }
        });
      }
    } catch (e) {
      debugPrint("Greška u _fetchRecenzije: $e");
    }
  }

  Future<void> _posaljiRezervaciju(DateTime datum) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/Rezervacije'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "termin": datum.toIso8601String(),
          "majstorId": widget.majstor.id,
          "korisnikId": ulogovaniKorisnikId,
          "status": "Na čekanju",
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rezervacija uspješno poslana!')),
        );
        _fetchZauzetiTermini();
      }
    } catch (e) {
      debugPrint("Greška pri konekciji: $e");
    }
  }

  Future<void> _posaljiRecenziju() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/Recenzije'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "majstorId": widget.majstor.id,
          "korisnikId": ulogovaniKorisnikId,
          "ocjena": _ocjena,
          "komentar": _komentarController.text,
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recenzija uspješno objavljena!')),
        );
        _komentarController.clear();
        _fetchRecenzije();
      }
    } catch (e) {
      debugPrint("Greška pri slanju recenzije: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.majstor.ime} ${widget.majstor.prezime}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Usluga: ${widget.majstor.usluga}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Email: ${widget.majstor.email}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text('Prosječna ocjena: ${_prosjecnaOcjena.toStringAsFixed(1)} ⭐', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange)),
                  ],
                ),
              ),
            ),
            TableCalendar(
              firstDay: DateTime.now(),
              lastDay: DateTime.utc(2027, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              enabledDayPredicate: (day) {

                final sada = DateTime.now();
                final pocetakDana = DateTime.utc(sada.year, sada.month, sada.day);

  
                if (day.isBefore(pocetakDana)) {
                  return false; 
                }

  
                bool jeZauzet = zauzetiDatumi.any((zauzet) => isSameDay(zauzet, day));

  
                return !jeZauzet;
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Potvrda'),
                    content: Text('Rezervisati datum: ${selectedDay.toString().split(' ')[0]}?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Odustani')),
                      ElevatedButton(onPressed: () { _posaljiRezervaciju(selectedDay); Navigator.pop(context); }, child: const Text('Potvrdi')),
                    ],
                  ),
                );
              },
            ),
            const Divider(height: 40),
            const Text("Recenzije:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _recenzije.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(_recenzije[index]['komentar'] ?? ""),
                subtitle: Text('Ocjena: ${_recenzije[index]['ocjena']}'),
              ),
            ),
            const Divider(),
            const Text("Ostavite recenziju:", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<int>(
              value: _ocjena,
              items: [1, 2, 3, 4, 5].map((val) => DropdownMenuItem(value: val, child: Text(val.toString()))).toList(),
              onChanged: (val) => setState(() => _ocjena = val!),
            ),
            TextField(controller: _komentarController, decoration: const InputDecoration(hintText: "Unesite komentar...")),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _posaljiRecenziju, child: const Text("Objavi recenziju")),
          ],
        ),
      ),
    );
  }
}