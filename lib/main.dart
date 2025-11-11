import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TEST API POKEMON',
      theme: ThemeData(
        
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'TEST API POKEMON'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  
  String _pokemonName = '';
  String _pokemonImage = '';
  String _pokemonRarity = '';
  String _pokemonAbility = '';
  List<Map<String, String>> _pokemonAttacks = [];

    Future<void> _fetchPokemonCard() async{
      final randomPage = Random().nextInt(100);
      final url = Uri.parse('https://api.pokemontcg.io/v2/cards?page=$randomPage&pageSize=1');

      try{
        final response = await http.get(url, headers: {
          'X-api-key': '7b0b9f66-8426-4122-bfba-86918909abfe',
        });

        if(response.statusCode == 200){
          print('conexion exitosa');
          final data =json.decode(response.body);
          final card = data['data'][0];

          final attacks = (card['attacks'] as List?)
            ?.map((a) => {
                'name': a['name']?.toString() ?? 'sin nombre',
                'text': a['text']?.toString() ?? 'sin descripcion'
              })
              .cast<Map<String, String>>()
              .toList() ??
            [];

          setState(() {
            _pokemonName = card['name'] ?? 'Desconocido';
            _pokemonRarity = card['rarity'] ?? 'Desconocido';
            _pokemonImage = card['images']?['large'] ?? '';
            _pokemonAbility = card['abilities'] != null
              ? card['abilities'][0]['name']
              : 'Sin habilidad';
            _pokemonAttacks = attacks;
          });

          print('carta aleatoria: $_pokemonName');
        }else{
          print('Error: codigo ${response.statusCode}');
        }
      }catch(e){
        print('error de conexion: $e');
      }
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'preciona el boton para obtener una carta aleatoria:',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20,),

              if(_pokemonName.isNotEmpty) ...[
                Text(
                  'nombre: $_pokemonName',
                  style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8,),
                Text(
                  'rareza: $_pokemonRarity',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8,),
                Text(
                  'habilidad: $_pokemonAbility',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 16,),
                if(_pokemonAttacks.isNotEmpty) ...[
                  const Text(
                    'ataques:',
                    style: 
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  for(var attack in _pokemonAttacks) ...[
                    Text(
                      '* ${attack['name']}',
                      style: const TextStyle(fontSize: 18),
                    ),
                    if(attack['text']!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          attack['text']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ]
                ],
                const SizedBox(height: 16,),
                Image.network(
                  _pokemonImage,
                  height: 300,
                  errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.error, size: 100),
                ),
              ],
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchPokemonCard,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
