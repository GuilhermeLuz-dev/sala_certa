import 'package:flutter/material.dart';
import 'package:projeto_guia_de_alunos/models/rota_passo.dart';
import 'package:projeto_guia_de_alunos/services/supabase_service.dart';

class GuideController extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  List<RotaPasso> _passos = [];
  int _currentStepIndex = 0;
  bool _isLoading = true;
  String? _error;

  // Getters para a View
  List<RotaPasso> get passos => _passos;
  int get currentStepIndex => _currentStepIndex;
  bool get isLoading => _isLoading;
  String? get error => _error;

  RotaPasso get currentStep => _passos[_currentStepIndex];
  int get totalSteps => _passos.length;
  double get progress => (_currentStepIndex + 1) / totalSteps;
  bool get isAtEnd => _currentStepIndex == totalSteps - 1;
  bool get isAtStart => _currentStepIndex == 0;
  bool get hasPassos => _passos.isNotEmpty;


  Future<void> loadPassos(String rotaId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _passos = await _supabaseService.fetchPassosRota(rotaId);
      _currentStepIndex = 0;
    } catch (e) {
      _error = 'Erro ao carregar os passos: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void nextStep() {
    if (_currentStepIndex < _passos.length - 1) {
      _currentStepIndex++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStepIndex > 0) {
      _currentStepIndex--;
      notifyListeners();
    }
  }
}