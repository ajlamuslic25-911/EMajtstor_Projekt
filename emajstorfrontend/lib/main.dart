import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'majstor.dart';
import 'majstor_details.dart';
import 'majstor_rezervacije_page.dart';
import 'login_page.dart';
import 'majstor_profil_page.dart';
import 'api_config.dart'; // Uvezeno za baseUrl


void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1A237E),
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF1A237E),
          secondary: Colors.orangeAccent,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A237E),
          foregroundColor: Colors.white,
        ),
      ),
      home: LoginPage(),
    ),
  );
}

class HomeWrapper extends StatelessWidget {
  const HomeWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    if (ulogovanaUloga == "Korisnik") {
      return const EMajstorApp();
    } else {
      return const MajstorProfilPage();
    }
  }
}

class EMajstorApp extends StatefulWidget {
  const EMajstorApp({super.key});

  @override
  State<EMajstorApp> createState() => _EMajstorAppState();
}

class _EMajstorAppState extends State<EMajstorApp> {
  List<Majstor> majstori = [];
  List<Majstor> filtriraniMajstori = [];
  TextEditingController kontrolerPretrage = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchMajstori();
  }

  Future<void> fetchMajstori() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/Majstori'), // Ovdje je promjena
      );
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        setState(() {
          majstori = jsonResponse
              .map((data) => Majstor.fromJson(data))
              .toList();
          filtriraniMajstori = majstori;
        });
      }
    } catch (e) {
      debugPrint('Greška pri dohvaćanju: $e');
    }
  }

  // ... ostatak koda (filtrirajMajstore i build) ostaje isti ...
  void filtrirajMajstore(String upit) {
    setState(() {
      filtriraniMajstori = majstori
          .where(
            (m) =>
                m.ime.toLowerCase().contains(upit.toLowerCase()) ||
                m.prezime.toLowerCase().contains(upit.toLowerCase()) ||
                m.usluga.toLowerCase().contains(upit.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista Majstora'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt),
            tooltip: 'Moje rezervacije',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MajstorRezervacijePage(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Odjava',
            onPressed: () {
              ulogovaniKorisnikId = 0;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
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
              controller: kontrolerPretrage,
              onChanged: filtrirajMajstore,
              decoration: const InputDecoration(
                labelText: 'Pretraži majstore',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filtriraniMajstori.length,
              itemBuilder: (context, index) => ListTile(
                leading: const Icon(Icons.person),
                title: Text(
                  '${filtriraniMajstori[index].ime} ${filtriraniMajstori[index].prezime}',
                ),
                subtitle: Text(filtriraniMajstori[index].usluga),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        MajstorDetailsPage(majstor: filtriraniMajstori[index]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}