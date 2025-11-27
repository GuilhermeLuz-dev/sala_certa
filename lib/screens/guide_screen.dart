import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Importado para o MVC
import 'package:projeto_guia_de_alunos/controllers/guide_controller.dart';

class GuideScreen extends StatelessWidget {
  final String rotaTitle;

  const GuideScreen({
    super.key,
    required this.rotaTitle,
  });

  @override
  Widget build(BuildContext context) {
    // A View escuta as mudanças do Controller
    final controller = context.watch<GuideController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(rotaTitle),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        // Botão de Cancelar
        leading: IconButton(
          icon: const Icon(Icons.close),
          // Volta duas telas (Guia -> Resultados -> Home)
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: _buildBody(context, controller),
    );
  }

  Widget _buildBody(BuildContext context, GuideController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.error != null) {
      return Center(child: Text(controller.error!));
    }

    if (!controller.hasPassos) {
      return const Center(child: Text('Nenhum passo de guia disponível.'));
    }

    return _buildGuideContent(context, controller);
  }

  Widget _buildGuideContent(BuildContext context, GuideController controller) {
    final currentStep = controller.currentStep;

    return Column(
      children: [
        // 1. Título da Rota e Status de Progresso
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Passo ${controller.currentStepIndex + 1} de ${controller.totalSteps}',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              LinearProgressIndicator(
                value: controller.progress,
                backgroundColor: Colors.grey[300],
                color: Colors.green,
              ),
            ],
          ),
        ),

        // 2. Imagem (Slider Content)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: currentStep.urlImagem.isNotEmpty
                    ? Image.network(
                  currentStep.urlImagem,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.image_not_supported, size: 50)),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                )
                    : const Center(
                  child: Text('Sem imagem para este passo'),
                ),
              ),
            ),
          ),
        ),

        // 3. Descrição do Passo
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            currentStep.descricao,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ),

        // 4. Controles (Avançar/Voltar)
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.isAtStart ? null : controller.previousStep,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Voltar'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.isAtEnd ? null : controller.nextStep,
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(controller.isAtEnd ? 'Chegada!' : 'Avançar'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}