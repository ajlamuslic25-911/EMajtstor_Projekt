import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'api_config.dart'; // Uvezeno za baseUrl

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _imeController = TextEditingController();
  final _prezimeController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonController = TextEditingController();
  final _passwordController = TextEditingController();
  final TextEditingController _uslugaController = TextEditingController();

  String _odabranaUloga = 'Korisnik';

  Future<void> _registrujSe() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/Korisnici/register'), // Ovdje je promjena
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "ime": _imeController.text,
          "prezime": _prezimeController.text,
          "email": _emailController.text,
          "telefon": _telefonController.text,
          "password": _passwordController.text,
          "role": _odabranaUloga,
          "usluga": _uslugaController.text,
        }),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Uspješna registracija!")),
        );
        Navigator.pop(context);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Greška: ${response.body}")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Greška pri konekciji: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registracija")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _imeController,
                decoration: const InputDecoration(labelText: "Ime"),
              ),
              TextFormField(
                controller: _prezimeController,
                decoration: const InputDecoration(labelText: "Prezime"),
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              TextFormField(
                controller: _telefonController,
                decoration: const InputDecoration(labelText: "Telefon"),
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: "Lozinka"),
                obscureText: true,
              ),

              Visibility(
                visible: _odabranaUloga == 'Majstor',
                child: TextFormField(
                  controller: _uslugaController,
                  decoration: const InputDecoration(
                    labelText: 'Usluga (npr. Stolar)',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _odabranaUloga,
                items: ['Korisnik', 'Majstor'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _odabranaUloga = newValue!;
                  });
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _registrujSe,
                child: const Text("Registruj se"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}