import 'movimentacao.dart';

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

  void resumo() {
    // Será implementado no próximo passo.
  }
}
