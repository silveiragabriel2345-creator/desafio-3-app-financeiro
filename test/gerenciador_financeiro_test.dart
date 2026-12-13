import 'dart:convert';
import 'dart:io';

import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:test/test.dart';

Future<({int exitCode, String stdout, String stderr})> _executarCli(
  List<String> entradas,
) async {
  final processo = await Process.start(Platform.resolvedExecutable, [
    'bin/gerenciador_financeiro.dart',
  ]);

  final saidaFuture = processo.stdout.transform(utf8.decoder).join();
  final erroFuture = processo.stderr.transform(utf8.decoder).join();

  for (final linha in entradas) {
    processo.stdin.writeln(linha);
  }
  await processo.stdin.close();

  final exitCode = await processo.exitCode;
  final saida = await saidaFuture;
  final erro = await erroFuture;

  return (exitCode: exitCode, stdout: saida, stderr: erro);
}

void main() {
  group('GerenciadorFinanceiro - Cadastro e listagem', () {
    test('cadastra receitas e despesas com IDs incrementais e trim', () {
      final gerenciador = GerenciadorFinanceiro();

      final m1 = gerenciador.cadastrar(
        descricao: '  Salário mensal  ',
        valor: 3000.0,
        tipo: TipoMovimentacao.receita,
        categoria: '  Trabalho  ',
      );
      final m2 = gerenciador.cadastrar(
        descricao: 'Supermercado',
        valor: 250.75,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Mercado',
      );

      expect(m1.id, 1);
      expect(m1.descricao, 'Salário mensal');
      expect(m1.categoria, 'Trabalho');
      expect(m2.id, 2);

      final lista = gerenciador.listar();
      expect(lista, hasLength(2));
      expect(lista[0].id, 1);
      expect(lista[1].id, 2);
      expect(() => lista.add(m1), throwsUnsupportedError);
    });
  });

  group('GerenciadorFinanceiro - Filtros', () {
    test('filtra por tipo e por categoria ignorando caixa e espaços', () {
      final gerenciador = GerenciadorFinanceiro();

      gerenciador.cadastrar(
        descricao: 'Freela',
        valor: 500.0,
        tipo: TipoMovimentacao.receita,
        categoria: 'Trabalho',
      );
      gerenciador.cadastrar(
        descricao: 'Feira',
        valor: 120.5,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Mercado',
      );
      gerenciador.cadastrar(
        descricao: 'Padaria',
        valor: 35.25,
        tipo: TipoMovimentacao.despesa,
        categoria: ' mercado ',
      );
      gerenciador.cadastrar(
        descricao: 'Uber',
        valor: 42.0,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Transporte',
      );

      final receitas = gerenciador.filtrarPorTipo(TipoMovimentacao.receita);
      final despesas = gerenciador.filtrarPorTipo(TipoMovimentacao.despesa);
      expect(receitas, hasLength(1));
      expect(despesas, hasLength(3));

      final mercado = gerenciador.filtrarPorCategoria('  MERCADO  ');
      expect(mercado, hasLength(2));
      expect(mercado.map((m) => m.descricao), ['Feira', 'Padaria']);

      final inexistente = gerenciador.filtrarPorCategoria('Lazer');
      expect(inexistente, isEmpty);
    });
  });

  group('GerenciadorFinanceiro - Remoção e resumo', () {
    test(
      'calcula saldo positivo, negativo e gastos agrupados por categoria',
      () async {
        final gerenciador = GerenciadorFinanceiro();

        gerenciador.cadastrar(
          descricao: 'Freela',
          valor: 100.0,
          tipo: TipoMovimentacao.receita,
          categoria: 'Trabalho',
        );
        gerenciador.cadastrar(
          descricao: 'Feira',
          valor: 150.5,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Mercado',
        );
        gerenciador.cadastrar(
          descricao: 'Padaria',
          valor: 49.5,
          tipo: TipoMovimentacao.despesa,
          categoria: ' mercado ',
        );
        gerenciador.cadastrar(
          descricao: 'Uber',
          valor: 35.25,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Transporte',
        );

        final resumoAntes = await gerenciador.resumo(atraso: Duration.zero);
        expect(resumoAntes.totalReceitas, closeTo(100.0, 0.001));
        expect(resumoAntes.totalDespesas, closeTo(235.25, 0.001));
        expect(resumoAntes.saldo, closeTo(-135.25, 0.001));
        expect(resumoAntes.gastosPorCategoria, {
          'Mercado': closeTo(200.0, 0.001),
          'Transporte': closeTo(35.25, 0.001),
        });

        final removida = gerenciador.remover(4);
        expect(removida.descricao, 'Uber');

        final resumoDepois = await gerenciador.resumo(atraso: Duration.zero);
        expect(resumoDepois.totalReceitas, closeTo(100.0, 0.001));
        expect(resumoDepois.totalDespesas, closeTo(200.0, 0.001));
        expect(resumoDepois.saldo, closeTo(-100.0, 0.001));
        expect(resumoDepois.gastosPorCategoria, {
          'Mercado': closeTo(200.0, 0.001),
        });

        final nova = gerenciador.cadastrar(
          descricao: 'Bônus',
          valor: 400.0,
          tipo: TipoMovimentacao.receita,
          categoria: 'Trabalho',
        );
        expect(nova.id, 5);

        final resumoPositivo = await gerenciador.resumo(atraso: Duration.zero);
        expect(resumoPositivo.saldo, closeTo(300.0, 0.001));
      },
    );

    test(
      'aguarda o atraso assíncrono configurado antes de retornar o resumo',
      () async {
        final gerenciador = GerenciadorFinanceiro();
        final cronometro = Stopwatch()..start();

        final dados = await gerenciador.resumo(
          atraso: const Duration(milliseconds: 120),
        );

        cronometro.stop();
        expect(cronometro.elapsedMilliseconds, greaterThanOrEqualTo(100));
        expect(dados.totalReceitas, 0.0);
        expect(dados.totalDespesas, 0.0);
        expect(dados.saldo, 0.0);
        expect(dados.gastosPorCategoria, isEmpty);
      },
    );
  });

  group('GerenciadorFinanceiro - Validações de domínio', () {
    test(
      'rejeita valores inválidos, campos vazios e IDs inválidos/inexistentes',
      () {
        final gerenciador = GerenciadorFinanceiro();

        expect(
          () => gerenciador.cadastrar(
            descricao: '   ',
            valor: 10.0,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Mercado',
          ),
          throwsArgumentError,
        );
        expect(
          () => gerenciador.cadastrar(
            descricao: 'Item',
            valor: 10.0,
            tipo: TipoMovimentacao.despesa,
            categoria: '',
          ),
          throwsArgumentError,
        );
        for (final valorInvalido in [
          0.0,
          -15.5,
          double.nan,
          double.infinity,
          double.negativeInfinity,
        ]) {
          expect(
            () => gerenciador.cadastrar(
              descricao: 'Item',
              valor: valorInvalido,
              tipo: TipoMovimentacao.despesa,
              categoria: 'Mercado',
            ),
            throwsArgumentError,
          );
        }

        expect(gerenciador.listar(), isEmpty);
        expect(
          () => gerenciador.filtrarPorCategoria('   '),
          throwsArgumentError,
        );
        expect(() => gerenciador.remover(0), throwsArgumentError);
        expect(() => gerenciador.remover(-3), throwsArgumentError);
        expect(() => gerenciador.remover(99), throwsStateError);
      },
    );
  });

  group('CLI - Bateria de testes ponta a ponta no terminal', () {
    test('executa cadastro, listagem, filtros, remoção, resumo assíncrono e validações sem travar', () async {
      final resultado = await _executarCli([
        '9', // opção inválida no menu
        '1', '   ', // descrição vazia
        '1', 'Texto invalido', 'abc', // valor não numérico
        '1', 'Zero', '0', // valor zero
        '1', 'Negativo', '-20,50', // valor negativo com vírgula
        '1', 'Infinito', 'Infinity', // valor infinito
        '1', 'Tipo errado', '50', 'pix', // tipo inválido
        '1', 'Sem categoria', '50', 'despesa', '   ', // categoria vazia
        '1', 'Freela', '100,00', 'RECEITA', 'Trabalho',
        '1', 'Feira', '150,50', 'despesa', 'Mercado',
        '1', 'Padaria', '49.50', 'Despesa', ' mercado ',
        '1', 'Uber', '35,25', 'despesa', 'Transporte',
        '2', // listar todos
        '3', '9', // filtro inválido
        '3', '1', 'DESPESA', // filtrar por tipo
        '3', '2', 'MERCADO', // filtrar por categoria
        '4', 'abc', // ID não numérico
        '4', '99', // ID inexistente
        '4', '4', // remover #4 (Uber)
        '5', // resumo assíncrono
        '0', // sair
      ]);

      expect(resultado.exitCode, 0);
      expect(resultado.stderr, isEmpty);

      final saida = resultado.stdout;
      expect(saida, contains('Opção inválida. Escolha uma opção de 0 a 5.'));
      expect(saida, contains('A descrição não pode ser vazia.'));
      expect(saida, contains('Valor inválido. Informe apenas números'));
      expect(saida, contains('O valor deve ser um número positivo e finito.'));
      expect(saida, contains('Tipo inválido. Informe "receita" ou "despesa".'));
      expect(saida, contains('A categoria não pode ser vazia.'));
      expect(saida, contains('#1 | RECEITA | R\$ 100.00 | Trabalho | Freela'));
      expect(saida, contains('#2 | DESPESA | R\$ 150.50 | Mercado | Feira'));
      expect(saida, contains('#3 | DESPESA | R\$ 49.50 | mercado | Padaria'));
      expect(saida, contains('#4 | DESPESA | R\$ 35.25 | Transporte | Uber'));
      expect(
        saida,
        contains('ID inválido. Informe um número inteiro positivo.'),
      );
      expect(saida, contains('Nenhuma movimentação encontrada com o ID #99.'));
      expect(saida, contains('Movimentação #4 (Uber) removida com sucesso!'));

      final posCarregando = saida.indexOf('Carregando resumo financeiro...');
      final posResumo = saida.indexOf('--- Resumo Financeiro ---');
      expect(posCarregando, isNonNegative);
      expect(posResumo, greaterThan(posCarregando));

      expect(saida, contains('Total de receitas: R\$ 100.00'));
      expect(saida, contains('Total de despesas: R\$ 200.00'));
      expect(saida, contains('Saldo atual:       R\$ -100.00'));
      expect(saida, contains('- Mercado: R\$ 200.00'));
      expect(saida, isNot(contains('- Transporte:')));
      expect(
        saida,
        contains('Saindo do Meu Gerenciador Financeiro. Até logo!'),
      );
    });

    test(
      'encerra sem travar e sem exceção quando a entrada termina (EOF)',
      () async {
        final resultado = await _executarCli(['1', 'Interrompido']);

        expect(resultado.exitCode, 0);
        expect(resultado.stderr, isEmpty);
        expect(
          resultado.stdout,
          contains('Entrada do terminal encerrada. Finalizando o programa.'),
        );
      },
    );
  });
}
