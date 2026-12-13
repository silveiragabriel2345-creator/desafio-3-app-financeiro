import 'movimentacao.dart';

/// Estrutura com os totais consolidados e os gastos agrupados por categoria.
class ResumoFinanceiro {
  /// Soma de todas as movimentações do tipo receita.
  final double totalReceitas;

  /// Soma de todas as movimentações do tipo despesa.
  final double totalDespesas;

  /// Diferença entre receitas e despesas (pode ser negativa).
  final double saldo;

  /// Mapa com o total gasto em cada categoria de despesa.
  final Map<String, double> gastosPorCategoria;

  /// Cria um resumo financeiro imutável com os dados calculados.
  const ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.saldo,
    required this.gastosPorCategoria,
  });
}

/// Serviço responsável por gerenciar movimentações financeiras em memória.
class GerenciadorFinanceiro {
  // Lista interna que armazena todas as movimentações durante a execução.
  final List<Movimentacao> _movimentacoes = [];

  // Contador incremental usado para garantir IDs únicos mesmo após remoções.
  int _proximoId = 1;

  /// Soma atual de todas as receitas cadastradas.
  double get totalReceitas => _movimentacoes
      .where((m) => m.tipo == TipoMovimentacao.receita)
      .fold(0.0, (soma, m) => soma + m.valor);

  /// Soma atual de todas as despesas cadastradas.
  double get totalDespesas => _movimentacoes
      .where((m) => m.tipo == TipoMovimentacao.despesa)
      .fold(0.0, (soma, m) => soma + m.valor);

  /// Saldo atual calculado como receitas menos despesas.
  double get saldo => totalReceitas - totalDespesas;

  /// Valida os dados e cadastra uma nova movimentação com ID incremental.
  Movimentacao cadastrar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    final descricaoLimpa = descricao.trim();
    if (descricaoLimpa.isEmpty) {
      throw ArgumentError('A descrição não pode ser vazia.');
    }

    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError('O valor deve ser numérico, positivo e finito.');
    }

    final categoriaLimpa = categoria.trim();
    if (categoriaLimpa.isEmpty) {
      throw ArgumentError('A categoria não pode ser vazia.');
    }

    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricaoLimpa,
      valor: valor,
      tipo: tipo,
      categoria: categoriaLimpa,
    );
    _movimentacoes.add(movimentacao);
    return movimentacao;
  }

  /// Retorna uma visão imutável de todas as movimentações cadastradas.
  List<Movimentacao> listar() => List.unmodifiable(_movimentacoes);

  /// Filtra as movimentações pelo [tipo] informado (receita ou despesa).
  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  /// Filtra as movimentações por [categoria], ignorando caixa e espaços extras.
  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final alvo = categoria.trim().toLowerCase();
    if (alvo.isEmpty) {
      throw ArgumentError('A categoria para filtro não pode ser vazia.');
    }
    return _movimentacoes
        .where((m) => m.categoria.trim().toLowerCase() == alvo)
        .toList();
  }

  /// Remove e retorna a movimentação com o [id] informado.
  ///
  /// Lança [ArgumentError] para IDs não positivos e [StateError] se o ID
  /// não existir na lista.
  Movimentacao remover(int id) {
    if (id <= 0) {
      throw ArgumentError(
        'O identificador deve ser um número inteiro positivo.',
      );
    }
    final indice = _movimentacoes.indexWhere((m) => m.id == id);
    if (indice == -1) {
      throw StateError('Nenhuma movimentação encontrada com o ID #$id.');
    }
    return _movimentacoes.removeAt(indice);
  }

  /// Agrupa os gastos (somente despesas) por categoria em um `Map<String, double>`.
  ///
  /// Categorias com diferença apenas de maiúsculas/minúsculas ou espaços nas
  /// pontas são somadas na mesma chave de exibição.
  Map<String, double> calcularGastosPorCategoria() {
    final nomesExibicao = <String, String>{};
    final acumulador = <String, double>{};

    for (final m in _movimentacoes) {
      if (m.tipo != TipoMovimentacao.despesa) {
        continue;
      }
      final limpa = m.categoria.trim();
      final chave = limpa.toLowerCase();
      // Preserva o primeiro formato escrito como rótulo de exibição da categoria.
      nomesExibicao.putIfAbsent(chave, () => limpa);
      acumulador[chave] = (acumulador[chave] ?? 0.0) + m.valor;
    }

    return {
      for (final entry in acumulador.entries)
        nomesExibicao[entry.key]!: entry.value,
    };
  }

  /// Gera o resumo financeiro de forma assíncrona após aguardar [atraso].
  Future<ResumoFinanceiro> resumo({
    Duration atraso = const Duration(seconds: 1),
  }) async {
    await Future<void>.delayed(atraso);
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      saldo: saldo,
      gastosPorCategoria: Map.unmodifiable(calcularGastosPorCategoria()),
    );
  }
}
