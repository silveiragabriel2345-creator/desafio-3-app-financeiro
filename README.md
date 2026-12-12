# Meu Gerenciador Financeiro

Aplicação de gerenciamento financeiro pessoal executada no terminal, desenvolvida em **Dart** puro (sem Flutter, sem banco de dados e sem APIs externas — dados mantidos em memória durante a execução).

Projeto desenvolvido para o **Desafio 3 da Trilha Mobile (Mais Robotic)**.

## Integrantes

- Diogo Brasil
- Gabriel Silveira Pereira

## Estrutura do Projeto

```text
gerenciador_financeiro/
├── bin/
│   └── gerenciador_financeiro.dart   # Ponto de entrada e menu interativo no terminal
├── lib/
│   ├── gerenciador.dart              # Serviço GerenciadorFinanceiro (esqueleto)
│   ├── gerenciador_financeiro.dart   # Biblioteca gerada pelo template oficial
│   └── movimentacao.dart             # Modelo Movimentacao e enum TipoMovimentacao
├── test/
│   └── gerenciador_financeiro_test.dart
├── analysis_options.yaml
├── CHANGELOG.md
├── pubspec.yaml
└── README.md
```

## Como Executar

Pré-requisito: **Dart SDK 3.x** instalado.

```bash
dart run
```

Para análise estática e formatação:

```bash
dart analyze
dart format .
```

## Status do Desenvolvimento

- **Dia 1 (concluído):** criação da estrutura oficial com `dart create`, modelagem inicial (`Movimentacao` e esqueleto do `GerenciadorFinanceiro`), menu esqueleto no terminal e configuração inicial do repositório.
- **Dia 2 (em breve):** implementação da lógica financeira (cadastrar, listar, filtrar, remover e resumo).
- **Dia 3 (em breve):** refinamentos, validações finais e entrega.
