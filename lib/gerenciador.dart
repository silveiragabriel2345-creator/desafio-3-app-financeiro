import 'movimentacao.dart';

class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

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

  void listar() {
    // Será implementado no próximo passo.
  }

  void filtrar() {
    // Será implementado no próximo passo.
  }

  void remover() {
    // Será implementado no próximo passo.
  }

  void resumo() {
    // Será implementado no próximo passo.
  }
}
