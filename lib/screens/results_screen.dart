import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:projeto_guia_de_alunos/screens/guide_screen.dart';
import 'package:projeto_guia_de_alunos/controllers/guide_controller.dart';

class ResultsScreen extends StatelessWidget {
  final String searchTerm;
  final List<dynamic> results;

  const ResultsScreen({
    super.key,
    required this.searchTerm,
    required this.results,
  });

  // Função para lidar com o toque na rota
  void _startGuide(BuildContext context, Map<String, dynamic> rota) {
    final guideController = Provider.of<GuideController>(context, listen: false);

    // Inicia o carregamento dos passos no controller antes de navegar
    guideController.loadPassos(rota['id'] as String).then((_) {
      // Navega para a tela do guia
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => GuideScreen(rotaTitle: rota['nome_rota']),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultados da Busca'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        // Botão para voltar à tela principal
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: results.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.sentiment_dissatisfied, size: 60, color: Colors.grey),
              const SizedBox(height: 20),
              const Text(
                'Nenhum resultado encontrado.',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Não encontramos rotas para "$searchTerm". Tente outro termo ou número de sala.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: results.length,
        itemBuilder: (context, index) {
          final rota = results[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.near_me, color: Colors.blue),
              title: Text(rota['nome_rota'] ?? 'Rota Desconhecida'),
              subtitle: Text(
                  'Destino: ${rota['ponto_final'] ?? 'Não especificado'}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _startGuide(context, rota),
            ),
          );
        },
      ),
    );
  }
}