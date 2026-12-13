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
    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricao.trim(),
      valor: valor,
      tipo: tipo,
      categoria: categoria.trim(),
    );
    _movimentacoes.add(movimentacao);
    return movimentacao;
  }

  List<Movimentacao> listar() => List.unmodifiable(_movimentacoes);

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final alvo = categoria.trim().toLowerCase();
    return _movimentacoes
        .where((m) => m.categoria.trim().toLowerCase() == alvo)
        .toList();
  }

  Movimentacao? remover(int id) {
    final indice = _movimentacoes.indexWhere((m) => m.id == id);
    if (indice == -1) {
      return null;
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
