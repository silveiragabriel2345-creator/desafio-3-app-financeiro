# Meu Gerenciador Financeiro

Aplicação de gerenciamento financeiro pessoal executada no terminal, desenvolvida em **Dart** puro — sem Flutter, sem banco de dados e sem APIs externas — mantendo as movimentações em memória durante a execução.

- **Trilha:** Trilha Mobile — Mais Robotic (Desafio 3)
- **Integrantes:**
  - Diogo Brasil da Silva
  - Gabriel Silveira Pereira

## Descrição

O **Meu Gerenciador Financeiro** permite registrar e acompanhar receitas e despesas diretamente pelo terminal por meio de um menu interativo em loop. O projeto exercita os fundamentos da linguagem Dart, incluindo orientação a objetos, coleções (`List` e `Map`), programação assíncrona (`Future`, `async`, `await` e `Future.delayed`) e tratamento de erros com `try/catch`.

## Funcionalidades

- **Cadastro de movimentações:** leitura de descrição, valor (com suporte a vírgula ou ponto decimal), tipo (`receita` ou `despesa`, sem diferenciar maiúsculas/minúsculas) e categoria, com geração automática de identificador único incremental.
- **Listagem:** exibição de todas as movimentações cadastradas com identificador, tipo, valor formatado em `R$` com duas casas decimais, categoria e descrição.
- **Filtros:** filtragem por tipo (`receita`/`despesa`) ou por categoria, tratando diferenças de caixa e espaços nas pontas como a mesma categoria (ex.: `"Mercado"`, `"mercado"` e `" mercado "`).
- **Remoção por identificador:** exclusão de uma movimentação pelo seu ID com atualização imediata dos totais.
- **Resumo financeiro assíncrono:** exibição de mensagem de carregamento seguida de `Future.delayed`, apresentando total de receitas, total de despesas, saldo (incluindo saldo negativo) e gastos por categoria agrupados em um `Map<String, double>`.
- **Validações com `try/catch`:** bloqueio de valores não numéricos, nulos, negativos ou infinitos, campos obrigatórios vazios, tipos inválidos, opções inválidas e IDs inexistentes sem encerrar o programa; encerramento limpo caso a entrada do terminal termine (`EOF`).

## Estrutura de Pastas

```text
gerenciador_financeiro/
├── bin/
│   └── gerenciador_financeiro.dart       # Ponto de entrada, menu CLI e interações no terminal
├── lib/
│   ├── gerenciador.dart                  # Serviço GerenciadorFinanceiro e classe ResumoFinanceiro
│   ├── gerenciador_financeiro.dart       # Exportação principal da biblioteca
│   └── movimentacao.dart                 # Modelo Movimentacao e enum TipoMovimentacao
├── test/
│   └── gerenciador_financeiro_test.dart  # Bateria de testes unitários e ponta a ponta no terminal
├── analysis_options.yaml                 # Regras de análise estática (package:lints)
├── CHANGELOG.md
├── pubspec.yaml                          # Metadados e dependências do projeto
└── README.md
```

## Instruções de Execução

### Pré-requisitos

- **Dart SDK 3.x** instalado e disponível no `PATH` (verifique com `dart --version`).

### Como rodar a aplicação

1. Clone o repositório e acesse a pasta do projeto:

   ```bash
   git clone https://github.com/silveiragabriel2345-creator/desafio-3-app-financeiro.git
   cd desafio-3-app-financeiro
   ```

2. Instale as dependências (se ainda não estiverem resolvidas):

   ```bash
   dart pub get
   ```

3. Execute o gerenciador financeiro no terminal:

   ```bash
   dart run
   ```

### Testes, análise e formatação

```bash
dart test
dart analyze
dart format .
```

## Uso de IA

Usamos um assistente de IA como apoio na estruturação do projeto e em sugestões de código. O planejamento, as decisões de implementação e os testes foram feitos por nós.
