import 'dart:io';

import 'package:gerenciador_financeiro/gerenciador.dart';
import 'package:gerenciador_financeiro/movimentacao.dart';

class _EntradaEncerradaException implements Exception {}

String _lerLinha(String prompt) {
  stdout.write(prompt);
  final entrada = stdin.readLineSync();
  if (entrada == null) {
    throw _EntradaEncerradaException();
  }
  return entrada.trim();
}

String _formatarValor(double valor) => 'R\$ ${valor.toStringAsFixed(2)}';

TipoMovimentacao? _converterTipo(String entrada) {
  switch (entrada.trim().toLowerCase()) {
    case 'receita':
      return TipoMovimentacao.receita;
    case 'despesa':
      return TipoMovimentacao.despesa;
    default:
      return null;
  }
}

void _exibirMovimentacoes(
  List<Movimentacao> movimentacoes, {
  String mensagemVazia = 'Nenhuma movimentação cadastrada.',
}) {
  if (movimentacoes.isEmpty) {
    print(mensagemVazia);
    return;
  }

  for (final m in movimentacoes) {
    final tipo = m.tipo.name.toUpperCase().padRight(7);
    print(
      '#${m.id} | $tipo | ${_formatarValor(m.valor)} | '
      '${m.categoria} | ${m.descricao}',
    );
  }
}

void _cadastrarMovimentacao(GerenciadorFinanceiro gerenciador) {
  print('\n--- Cadastrar Movimentação ---');
  final descricao = _lerLinha('Descrição: ');

  final valorTexto = _lerLinha('Valor (ex.: 150,50): ').replaceAll(',', '.');
  final valor = double.tryParse(valorTexto);
  if (valor == null) {
    print('Valor inválido. Cadastro cancelado.');
    return;
  }

  final tipoTexto = _lerLinha('Tipo (receita/despesa): ');
  final tipo = _converterTipo(tipoTexto);
  if (tipo == null) {
    print('Tipo inválido. Informe "receita" ou "despesa". Cadastro cancelado.');
    return;
  }

  final categoria = _lerLinha('Categoria: ');

  final movimentacao = gerenciador.cadastrar(
    descricao: descricao,
    valor: valor,
    tipo: tipo,
    categoria: categoria,
  );

  print(
    'Movimentação #${movimentacao.id} cadastrada com sucesso: '
    '${movimentacao.descricao} (${movimentacao.tipo.name}) - '
    '${_formatarValor(movimentacao.valor)} [${movimentacao.categoria}]',
  );
}

void _listarMovimentacoes(GerenciadorFinanceiro gerenciador) {
  print('\n--- Lista de Movimentações ---');
  _exibirMovimentacoes(gerenciador.listar());
}

void _filtrarMovimentacoes(GerenciadorFinanceiro gerenciador) {
  print('\n--- Filtrar Movimentações ---');
  print('1 - Filtrar por tipo (receita/despesa)');
  print('2 - Filtrar por categoria');

  final opcao = _lerLinha('Escolha o filtro: ');

  switch (opcao) {
    case '1':
      final tipoTexto = _lerLinha('Informe o tipo (receita/despesa): ');
      final tipo = _converterTipo(tipoTexto);
      if (tipo == null) {
        print('Tipo inválido. Informe "receita" ou "despesa".');
        return;
      }
      print('\n--- Movimentações do tipo ${tipo.name} ---');
      _exibirMovimentacoes(
        gerenciador.filtrarPorTipo(tipo),
        mensagemVazia: 'Nenhuma movimentação encontrada para o tipo "${tipo.name}".',
      );
    case '2':
      final categoria = _lerLinha('Informe a categoria: ');
      print('\n--- Movimentações da categoria "$categoria" ---');
      _exibirMovimentacoes(
        gerenciador.filtrarPorCategoria(categoria),
        mensagemVazia:
            'Nenhuma movimentação encontrada para a categoria "$categoria".',
      );
    default:
      print('Opção de filtro inválida.');
  }
}

void _removerMovimentacao(GerenciadorFinanceiro gerenciador) {
  print('\n--- Remover Movimentação ---');
  final movimentacoes = gerenciador.listar();
  if (movimentacoes.isEmpty) {
    print('Nenhuma movimentação cadastrada para remover.');
    return;
  }

  _exibirMovimentacoes(movimentacoes);
  final idTexto = _lerLinha('Informe o ID da movimentação a remover: ');
  final id = int.tryParse(idTexto);
  if (id == null) {
    print('ID inválido.');
    return;
  }

  final removida = gerenciador.remover(id);
  if (removida == null) {
    print('Nenhuma movimentação encontrada com o ID #$id.');
    return;
  }

  print(
    'Movimentação #${removida.id} (${removida.descricao}) removida com sucesso!',
  );
  print(
    'Totais atualizados — Receitas: ${_formatarValor(gerenciador.totalReceitas)} | '
    'Despesas: ${_formatarValor(gerenciador.totalDespesas)} | '
    'Saldo: ${_formatarValor(gerenciador.saldo)}',
  );
}

Future<void> _exibirResumo(GerenciadorFinanceiro gerenciador) async {
  print('\nCarregando resumo financeiro...');
  final dados = await gerenciador.resumo();

  print('\n--- Resumo Financeiro ---');
  print('Total de receitas: ${_formatarValor(dados.totalReceitas)}');
  print('Total de despesas: ${_formatarValor(dados.totalDespesas)}');
  print('Saldo atual:       ${_formatarValor(dados.saldo)}');
  print('');
  print('Gastos por categoria:');
  if (dados.gastosPorCategoria.isEmpty) {
    print('  Nenhuma despesa registrada.');
  } else {
    dados.gastosPorCategoria.forEach((categoria, total) {
      print('  - $categoria: ${_formatarValor(total)}');
    });
  }
}

Future<void> main(List<String> arguments) async {
  final gerenciador = GerenciadorFinanceiro();

  print('==========================================');
  print('        MEU GERENCIADOR FINANCEIRO        ');
  print('==========================================');
  print('Bem-vindo(a) ao Meu Gerenciador Financeiro!');

  var executando = true;

  try {
    while (executando) {
      print('');
      print('--- Menu Principal ---');
      print('1 - Cadastrar movimentação');
      print('2 - Listar movimentações');
      print('3 - Filtrar movimentações');
      print('4 - Remover movimentação');
      print('5 - Resumo financeiro');
      print('0 - Sair');

      final entrada = _lerLinha('Escolha uma opção: ');

      switch (entrada) {
        case '1':
          _cadastrarMovimentacao(gerenciador);
        case '2':
          _listarMovimentacoes(gerenciador);
        case '3':
          _filtrarMovimentacoes(gerenciador);
        case '4':
          _removerMovimentacao(gerenciador);
        case '5':
          await _exibirResumo(gerenciador);
        case '0':
          print('Saindo do Meu Gerenciador Financeiro. Até logo!');
          executando = false;
        default:
          print('Opção inválida. Escolha uma opção de 0 a 5.');
      }
    }
  } on _EntradaEncerradaException {
    print('\nEntrada do terminal encerrada. Finalizando o programa.');
  }
}
