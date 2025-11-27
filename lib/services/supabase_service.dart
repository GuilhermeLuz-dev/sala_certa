import 'package:projeto_guia_de_alunos/main.dart'; // Importa a instância global do Supabase client
import 'package:projeto_guia_de_alunos/models/rota_passo.dart';

class SupabaseService {
  // Faz a busca na tabela 'rotas' com um termo de busca.
  Future<List<Map<String, dynamic>>> searchRotas(String query) async {
    // Faz a busca na tabela 'rotas' onde o 'ponto_final' ou 'nome_rota'
    // contenham o termo de busca (usando 'ilike' para case-insensitive).
    final data = await supabase
        .from('rotas')
        .select('id, nome_rota, ponto_inicial, ponto_final') // Seleciona apenas os campos necessários
        .or('ponto_final.ilike.%$query%,nome_rota.ilike.%$query%');

    // O Supabase retorna List<Map<String, dynamic>>, que é o que precisamos.
    return data.cast<Map<String, dynamic>>();
  }

  // Busca os passos específicos para uma determinada rota.
  Future<List<RotaPasso>> fetchPassosRota(String rotaId) async {
    final data = await supabase
        .from('passos_rota')
        .select()
        .eq('rota_id', rotaId)
        .order('sequencia', ascending: true);

    // Mapeia os dados brutos do Supabase para a classe RotaPasso
    return data
        .map((json) => RotaPasso.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}