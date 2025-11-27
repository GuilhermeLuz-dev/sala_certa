// Estrutura para modelar um único passo da rota
class RotaPasso {
  final String id;
  final String descricao;
  final String urlImagem;
  final int sequencia;

  RotaPasso({
    required this.id,
    required this.descricao,
    required this.urlImagem,
    required this.sequencia,
  });

  factory RotaPasso.fromJson(Map<String, dynamic> json) {
    return RotaPasso(
      id: json['id'] as String? ?? '',
      descricao: json['descricao'] as String? ?? 'Sem descrição',
      urlImagem: json['url_imagem'] as String? ?? '', // Usar string vazia se nulo
      sequencia: json['sequencia'] as int? ?? 0,
    );
  }
}