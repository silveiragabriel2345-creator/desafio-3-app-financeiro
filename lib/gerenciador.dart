import 'movimentacao.dart';

class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final double saldo;
  final Map<String, double> gastosPorCategoria;

  const ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.saldo,
    required this.gastosPorCategoria,
  });
}

class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  double get totalReceitas => _movimentacoes
      .where((m) => m.tipo == TipoMovimentacao.receita)
      .fold(0.0, (soma, m) => soma + m.valor);

  double get totalDespesas => _movimentacoes
      .where((m) => m.tipo == TipoMovimentacao.despesa)
      .fold(0.0, (soma, m) => soma + m.valor);

  double get saldo => totalReceitas - totalDespesas;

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

  List<Movimentacao> listar() => List.unmodifiable(_movimentacoes);

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final alvo = categoria.trim().toLowerCase();
    if (alvo.isEmpty) {
      throw ArgumentError('A categoria para filtro não pode ser vazia.');
    }
    return _movimentacoes
        .where((m) => m.categoria.trim().toLowerCase() == alvo)
        .toList();
  }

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

  Map<String, double> calcularGastosPorCategoria() {
    final nomesExibicao = <String, String>{};
    final acumulador = <String, double>{};

    for (final m in _movimentacoes) {
      if (m.tipo != TipoMovimentacao.despesa) {
        continue;
      }
      final limpa = m.categoria.trim();
      final chave = limpa.toLowerCase();
      nomesExibicao.putIfAbsent(chave, () => limpa);
      acumulador[chave] = (acumulador[chave] ?? 0.0) + m.valor;
    }

    return {
      for (final entry in acumulador.entries)
        nomesExibicao[entry.key]!: entry.value,
    };
  }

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
