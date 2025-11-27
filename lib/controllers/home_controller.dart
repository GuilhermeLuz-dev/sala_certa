import 'package:flutter/material.dart';
import 'package:projeto_guia_de_alunos/services/supabase_service.dart';

class HomeController extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  bool _isSearching = false;

  bool get isSearching => _isSearching;

  // Realiza a busca e retorna os resultados brutos
  Future<List<Map<String, dynamic>>> performSearch(String query) async {
    if (query.isEmpty) return [];

    _isSearching = true;
    notifyListeners();

    try {
      final results = await _supabaseService.searchRotas(query);
      return results;
    } catch (e) {
      // Re-lança o erro para ser capturado pela View e exibido em um AlertDialog
      rethrow;
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }
}