import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Importado para o MVC
import 'package:projeto_guia_de_alunos/controllers/home_controller.dart';
import 'package:projeto_guia_de_alunos/screens/results_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Lista de rotas de busca rápida
  final List<Map<String, String>> _quickSearchButtons = [
    {'label': 'Atendimento ao Cliente', 'term': 'Atendimento'},
    {'label': 'Banheiros', 'term': 'Banheiro'},
    {'label': 'Reitoria', 'term': 'Reitoria'},
  ];

  // Função que chama o Controller
  Future<void> _handleSearch(BuildContext context, String query) async {
    final controller = Provider.of<HomeController>(context, listen: false);

    try {
      final results = await controller.performSearch(query.trim());

      // Navega para a tela de resultados com os dados
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ResultsScreen(
              searchTerm: query.trim(),
              results: results,
            ),
          ),
        );
      }
    } catch (e) {
      // Em caso de erro, exibe um diálogo simples (A responsabilidade da View)
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Erro de Busca'),
            content: Text('Não foi possível buscar as rotas: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Escuta o Controller para o estado de carregamento
    final controller = context.watch<HomeController>();
    final isSearching = controller.isSearching;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sala Certa'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Título de boas-vindas
            const Text(
              'Onde você quer ir?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Campo de Busca
            TextField(
              controller: _searchController,
              enabled: !isSearching,
              decoration: InputDecoration(
                hintText: 'Digite o número da sala ou ambiente (ex: A201)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: isSearching
                    ? const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _handleSearch(context, _searchController.text),
                ),
              ),
              onSubmitted: (value) => _handleSearch(context, value),
            ),
            const SizedBox(height: 30),

            // Botões de Busca Rápida
            const Text(
              'Buscas Rápidas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _quickSearchButtons.map((button) {
                return ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                    foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onPressed: isSearching ? null : () => _handleSearch(context, button['term']!),
                  icon: const Icon(Icons.location_on_outlined, size: 18),
                  label: Text(button['label']!),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}