import 'dart:io';

import 'package:gerenciador_financeiro/gerenciador.dart';
import 'package:gerenciador_financeiro/movimentacao.dart';

/// Exceção interna disparada quando `stdin.readLineSync()` retorna `null` (EOF),
/// permitindo encerrar o programa de forma limpa sem loop infinito.
class _EntradaEncerradaException implements Exception {}

/// Exibe [prompt] no terminal, lê uma linha da entrada padrão e remove espaços
/// nas pontas. Dispara [_EntradaEncerradaException] se a entrada terminar.
String _lerLinha(String prompt) {
  stdout.write(prompt);
  final entrada = stdin.readLineSync();
  if (entrada == null) {
    throw _EntradaEncerradaException();
  }
  return entrada.trim();
}

/// Lê um campo textual obrigatório e rejeita entradas vazias.
String _lerTextoObrigatorio(String prompt, String nomeCampo) {
  final texto = _lerLinha(prompt);
  if (texto.isEmpty) {
    throw FormatException('$nomeCampo não pode ser vazia.');
  }
  return texto;
}

/// Lê e valida um valor monetário positivo e finito, aceitando vírgula ou ponto.
double _lerValorPositivo(String prompt) {
  final entrada = _lerLinha(prompt);
  // Normaliza vírgula decimal para ponto antes da conversão numérica.
  final normalizado = entrada.replaceAll(',', '.');

  final double valor;
  try {
    valor = double.parse(normalizado);
  } on FormatException {
    throw const FormatException(
      'Valor inválido. Informe apenas números (ex.: 10,50 ou 10.50).',
    );
  }

  if (!valor.isFinite || valor <= 0) {
    throw const FormatException(
      'O valor deve ser um número positivo e finito.',
    );
  }

  return valor;
}

/// Converte o texto digitado (sem diferenciar caixa) para [TipoMovimentacao].
TipoMovimentacao _lerTipo(String prompt) {
  final entrada = _lerLinha(prompt).toLowerCase();
  switch (entrada) {
    case 'receita':
      return TipoMovimentacao.receita;
    case 'despesa':
      return TipoMovimentacao.despesa;
    default:
      throw const FormatException(
        'Tipo inválido. Informe "receita" ou "despesa".',
      );
  }
}

/// Lê e valida um identificador numérico inteiro e positivo.
int _lerIdPositivo(String prompt) {
  final entrada = _lerLinha(prompt);

  final int id;
  try {
    id = int.parse(entrada);
  } on FormatException {
    throw const FormatException(
      'ID inválido. Informe um número inteiro positivo.',
    );
  }

  if (id <= 0) {
    throw const FormatException(
      'ID inválido. Informe um número inteiro positivo.',
    );
  }

  return id;
}

/// Formata valores numéricos em reais (R$) com exatamente duas casas decimais.
String _formatarValor(double valor) => 'R\$ ${valor.toStringAsFixed(2)}';

/// Imprime uma lista de movimentações com seus respectivos identificadores.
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

/// Fluxo interativo de cadastro de uma nova movimentação financeira.
void _cadastrarMovimentacao(GerenciadorFinanceiro gerenciador) {
  print('\n--- Cadastrar Movimentação ---');
  try {
    final descricao = _lerTextoObrigatorio('Descrição: ', 'A descrição');
    final valor = _lerValorPositivo('Valor (ex.: 150,50): ');
    final tipo = _lerTipo('Tipo (receita/despesa): ');
    final categoria = _lerTextoObrigatorio('Categoria: ', 'A categoria');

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
  } on FormatException catch (e) {
    print('Erro: ${e.message} Cadastro cancelado.');
  } on ArgumentError catch (e) {
    print('Erro: ${e.message} Cadastro cancelado.');
  }
}

/// Fluxo de exibição de todas as movimentações cadastradas.
void _listarMovimentacoes(GerenciadorFinanceiro gerenciador) {
  print('\n--- Lista de Movimentações ---');
  _exibirMovimentacoes(gerenciador.listar());
}

/// Fluxo interativo de filtragem por tipo ou por categoria.
void _filtrarMovimentacoes(GerenciadorFinanceiro gerenciador) {
  print('\n--- Filtrar Movimentações ---');
  print('1 - Filtrar por tipo (receita/despesa)');
  print('2 - Filtrar por categoria');

  try {
    final opcao = _lerLinha('Escolha o filtro: ');

    switch (opcao) {
      case '1':
        final tipo = _lerTipo('Informe o tipo (receita/despesa): ');
        print('\n--- Movimentações do tipo ${tipo.name} ---');
        _exibirMovimentacoes(
          gerenciador.filtrarPorTipo(tipo),
          mensagemVazia:
              'Nenhuma movimentação encontrada para o tipo "${tipo.name}".',
        );
      case '2':
        final categoria = _lerTextoObrigatorio(
          'Informe a categoria: ',
          'A categoria',
        );
        print('\n--- Movimentações da categoria "$categoria" ---');
        _exibirMovimentacoes(
          gerenciador.filtrarPorCategoria(categoria),
          mensagemVazia:
              'Nenhuma movimentação encontrada para a categoria "$categoria".',
        );
      default:
        print('Opção de filtro inválida.');
    }
  } on FormatException catch (e) {
    print('Erro: ${e.message}');
  } on ArgumentError catch (e) {
    print('Erro: ${e.message}');
  }
}

/// Fluxo interativo de remoção por ID com exibição dos totais atualizados.
void _removerMovimentacao(GerenciadorFinanceiro gerenciador) {
  print('\n--- Remover Movimentação ---');
  final movimentacoes = gerenciador.listar();
  if (movimentacoes.isEmpty) {
    print('Nenhuma movimentação cadastrada para remover.');
    return;
  }

  _exibirMovimentacoes(movimentacoes);

  try {
    final id = _lerIdPositivo('Informe o ID da movimentação a remover: ');
    final removida = gerenciador.remover(id);

    print(
      'Movimentação #${removida.id} (${removida.descricao}) '
      'removida com sucesso!',
    );
    print(
      'Totais atualizados — '
      'Receitas: ${_formatarValor(gerenciador.totalReceitas)} | '
      'Despesas: ${_formatarValor(gerenciador.totalDespesas)} | '
      'Saldo: ${_formatarValor(gerenciador.saldo)}',
    );
  } on FormatException catch (e) {
    print('Erro: ${e.message}');
  } on ArgumentError catch (e) {
    print('Erro: ${e.message}');
  } on StateError catch (e) {
    print('Erro: ${e.message}');
  }
}

/// Exibe a mensagem de carregamento, aguarda o cálculo assíncrono do resumo
/// e imprime totais, saldo e gastos agrupados por categoria.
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

/// Ponto de entrada da aplicação CLI "Meu Gerenciador Financeiro".
Future<void> main(List<String> arguments) async {
  final gerenciador = GerenciadorFinanceiro();

  print('==========================================');
  print('        MEU GERENCIADOR FINANCEIRO        ');
  print('==========================================');
  print('Bem-vindo(a) ao Meu Gerenciador Financeiro!');

  var executando = true;

  // Loop principal do menu; encerra ao escolher "0" ou quando a entrada acabar.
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
