import 'dart:io';

import 'package:gerenciador_financeiro/gerenciador.dart';

void main(List<String> arguments) {
  final gerenciador = GerenciadorFinanceiro();

  print('==========================================');
  print('        MEU GERENCIADOR FINANCEIRO        ');
  print('==========================================');
  print('Bem-vindo(a) ao Meu Gerenciador Financeiro!');

  var executando = true;

  while (executando) {
    print('');
    print('--- Menu Principal ---');
    print('1 - Cadastrar movimentação');
    print('2 - Listar movimentações');
    print('3 - Filtrar movimentações');
    print('4 - Remover movimentação');
    print('5 - Resumo financeiro');
    print('0 - Sair');
    stdout.write('Escolha uma opção: ');

    final entrada = stdin.readLineSync()?.trim();

    if (entrada == null) {
      print('\nEncerrando o programa...');
      break;
    }

    switch (entrada) {
      case '1':
        gerenciador.cadastrar();
        print('Em breve — dia 2');
      case '2':
        gerenciador.listar();
        print('Em breve — dia 2');
      case '3':
        gerenciador.filtrar();
        print('Em breve — dia 2');
      case '4':
        gerenciador.remover();
        print('Em breve — dia 2');
      case '5':
        gerenciador.resumo();
        print('Em breve — dia 2');
      case '0':
        print('Saindo do Meu Gerenciador Financeiro. Até logo!');
        executando = false;
      default:
        print('Opção inválida. Escolha uma opção de 0 a 5.');
    }
  }
}
