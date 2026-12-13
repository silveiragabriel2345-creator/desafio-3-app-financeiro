/// Tipos possíveis de uma movimentação financeira.
enum TipoMovimentacao {
  /// Entrada de dinheiro (ex.: salário, freelance, vendas).
  receita,

  /// Saída de dinheiro (ex.: mercado, transporte, moradia).
  despesa,
}

/// Representa uma movimentação financeira registrada em memória.
class Movimentacao {
  /// Identificador único incremental gerado pelo gerenciador.
  final int id;

  /// Descrição curta da movimentação.
  final String descricao;

  /// Valor monetário positivo e finito da movimentação.
  final double valor;

  /// Classificação da movimentação como receita ou despesa.
  final TipoMovimentacao tipo;

  /// Categoria usada para organização, filtro e agrupamento de gastos.
  final String categoria;

  /// Cria uma nova instância imutável de [Movimentacao].
  const Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
  });
}
