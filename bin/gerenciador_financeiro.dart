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

void main(List<String> arguments) {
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
          gerenciador.listar();
          print('Em breve');
        case '3':
          gerenciador.filtrar();
          print('Em breve');
        case '4':
          gerenciador.remover();
          print('Em breve');
        case '5':
          gerenciador.resumo();
          print('Em breve');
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
