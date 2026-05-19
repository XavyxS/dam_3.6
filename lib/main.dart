import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PokeApiApp());
}

class PokeApiApp extends StatelessWidget {
  const PokeApiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PokéAPI Demo',
      debugShowCheckedModeBanner: false,
      home: const PokemonHomePage(),
    );
  }
}

class PokemonHomePage extends StatefulWidget {
  const PokemonHomePage({super.key});

  @override
  State<PokemonHomePage> createState() => _PokemonHomePageState();
}

class _PokemonHomePageState extends State<PokemonHomePage> {
  final TextEditingController _controller = TextEditingController();

  bool _cargando = false;
  String? _error;
  Map<String, dynamic>? _pokemon;

  Future<void> buscarPokemon() async {
    final busqueda = _controller.text.trim().toLowerCase();

    if (busqueda.isEmpty) {
      setState(() {
        _error = 'Escribe el nombre o número de un Pokémon.';
        _pokemon = null;
      });
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
      _pokemon = null;
    });

    final url = Uri.parse('https://pokeapi.co/api/v2/pokemon/$busqueda');

    try {
      final respuesta = await http.get(url);

      if (respuesta.statusCode == 200) {
        final datos = jsonDecode(respuesta.body);

        setState(() {
          _pokemon = datos;
        });
      } else {
        setState(() {
          _error = 'No se encontró el Pokémon.';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ocurrió un error al consultar la API.';
      });
    } finally {
      setState(() {
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nombre = _pokemon?['name'];
    final imagen = _pokemon?['sprites']?['front_default'];
    final altura = _pokemon?['height'];
    final peso = _pokemon?['weight'];
    final tipos = _pokemon?['types'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta PokéAPI'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Busca un Pokémon',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Nombre o número',
                hintText: 'Ejemplo: pikachu o 25',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: buscarPokemon,
              child: const Text('Buscar'),
            ),

            const SizedBox(height: 30),

            if (_cargando) const CircularProgressIndicator(),

            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red, fontSize: 18),
              ),

            if (_pokemon != null)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        nombre.toString().toUpperCase(),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      if (imagen != null)
                        Image.network(imagen, width: 120, height: 120),

                      const SizedBox(height: 10),

                      Text('Altura: $altura'),
                      Text('Peso: $peso'),

                      const SizedBox(height: 10),

                      const Text(
                        'Tipos:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      Wrap(
                        spacing: 8,
                        children: [
                          for (var tipo in tipos)
                            Chip(label: Text(tipo['type']['name'])),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
