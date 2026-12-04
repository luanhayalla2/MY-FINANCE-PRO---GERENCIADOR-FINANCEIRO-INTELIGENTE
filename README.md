# 💰 MY FINANCE PRO — Meu Gerenciador Financeiro Inteligente

> **Controle inteligente. Futuro financeiro melhor.**

Projeto desenvolvido para atender ao **Desafio 3 — Meu Gerenciador Financeiro**, da **Trilha de Desenvolvimento de Sistemas** da instituição **Trilhas**.

---

## 👥 Integrantes

> *Preencha com os nomes reais dos participantes antes da entrega final:*

- `[Nome completo do(a) integrante 1]`
- `[Nome completo do(a) integrante 2]` *(remova se individual)*
- `[Nome completo do(a) integrante 3]` *(remova se não houver)*

**Instituição:** Trilhas  
**Trilha:** Desenvolvimento de Sistemas  
**Desafio:** Desafio 3 — Meu Gerenciador Financeiro

---

## 📖 Descrição do Sistema

O **MY FINANCE PRO** é um gerenciador financeiro pessoal em linha de comando (CLI) desenvolvido exclusivamente em **Dart**. Ele permite controlar receitas e despesas em memória durante a execução, oferecendo uma interface de terminal organizada com cores ANSI, formatação monetária em reais (`R$`), relatórios agrupados por categoria com barras proporcionais e uma análise financeira inteligente baseada nos registros cadastrados.

---

## 🎯 Objetivos

- Oferecer um controle financeiro pessoal simples, organizado e preciso diretamente no terminal.
- Aplicar boas práticas de **Programação Orientada a Objetos (POO)**, **Clean Code**, **programação assíncrona** e **validação de dados** em Dart.
- Garantir precisão financeira em cálculos monetários (armazenamento interno em centavos para evitar erros de arredondamento).
- Assegurar a confiabilidade das regras de negócio por meio de testes automatizados.

---

## ✨ Funcionalidades

1. **Cadastro de movimentações** (Receitas e Despesas) com tipo, descrição, valor, categoria sugerida/personalizada e confirmação.
2. **Listagem formatada** em tabela (`ID | DATA | DESCRIÇÃO | TIPO | CATEGORIA | VALOR`) com cores distintas para receitas (verde) e despesas (vermelho).
3. **Consulta por ID** com exibição detalhada do registro.
4. **Filtros avançados** por tipo (Receitas/Despesas), categoria e período (`dd/mm/aaaa`).
5. **Edição e exclusão** por ID com confirmação antes de excluir, bloqueio de IDs inexistentes, recálculo automático dos indicadores e não reutilização de IDs removidos.
6. **Resumo financeiro assíncrono** (`Future`, `async`, `await`, `Future.delayed`) com total de receitas, total de despesas, saldo disponível (incluindo negativo), quantidade de registros, média de despesas, maior despesa, maior receita e categoria com maior gasto.
7. **Relatório de gastos por categoria** usando `Map<String, double>` ordenado do maior para o menor gasto, com barras visuais proporcionais no terminal.
8. **Análise financeira inteligente** baseada exclusivamente nos dados cadastrados (comprometimento da receita, economia, saldo negativo e maior concentração de gastos).
9. **Carregamento de dados demonstrativos** com proteção contra duplicação acidental.

---

## 🛠️ Tecnologias Utilizadas

- **Dart SDK** (`^3.14.1`)
- **dart:io** para entrada e saída no terminal
- **package:test** para testes automatizados
- **package:lints** para análise estática e padronização de código

---

## 📁 Estrutura de Pastas

```text
my_finance_pro/
├── bin/
│   └── my_finance_pro.dart              # Ponto de entrada da aplicação CLI
├── lib/
│   ├── cli/
│   │   └── menu_cli.dart                # Menu interativo e fluxos de entrada/saída
│   ├── models/
│   │   └── movimentacao.dart            # Modelo Movimentacao e enum TipoMovimentacao
│   ├── reports/
│   │   └── relatorio_financeiro.dart    # Tabelas, resumo, barras e análise inteligente
│   ├── services/
│   │   └── gerenciador_financeiro.dart  # Regras de negócio, filtros e cálculos
│   └── utils/
│       ├── cores_terminal.dart          # Códigos ANSI para cores no terminal
│       ├── formatador_monetario.dart    # Formatação em R$, datas e percentuais
│       └── validadores.dart             # Validação de entradas e categorias
├── test/
│   └── gerenciador_financeiro_test.dart # Suíte de testes automatizados
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

---

## ⚙️ Requisitos para Instalação

- [Dart SDK](https://dart.dev/get-dart) versão `3.0` ou superior instalado e disponível no `PATH` do sistema.

---

## ▶️ Como Executar

No terminal, acesse a pasta do projeto e execute:

```bash
cd my_finance_pro
dart pub get
dart run
```

---

## 🧪 Como Executar os Testes e Análise Estática

Para validar o código com o analisador estático e executar todos os testes automatizados:

```bash
cd my_finance_pro
dart analyze
dart test
```

---

## 💡 Exemplos de Utilização

Ao iniciar com `dart run`:

- Escolha a opção `10` para carregar os **dados demonstrativos** (3 receitas e 5 despesas fictícias).
- Escolha a opção `2` para visualizar todas as movimentações em tabela colorida.
- Escolha a opção `7` para acompanhar o **Resumo Financeiro** assíncrono.
- Escolha a opção `8` para visualizar o **Relatório por Categoria** com barras proporcionais.
- Escolha a opção `9` para ler a **Análise Financeira Inteligente**.
- Escolha a opção `11` para abrir o **Dashboard Executivo** com contadores animados e gráfico comparativo.
- Escolha a opção `12` para consultar o **Assistente MY FINANCE AI & Conquistas**.
- Escolha a opção `13` para gerenciar **Metas Financeiras & Tetos por Categoria**.
- Escolha a opção `14` para visualizar a **Comparação Mensal**.
- Escolha a opção `15` para ver o **Histórico de Operações** ou **Exportar Relatórios (.TXT / .CSV)**.
- Escolha a opção `16` para alternar **Temas Visuais** ou **Ativar/Desativar Animações** (também disponível via `dart run -- --sem-animacoes`).

---

## 🚀 Recursos do Upgrade Enterprise

- **Identidade Visual & Animações (`AnimacoesTerminal`):** logotipo ASCII exclusivo `MFP`, tela de abertura e encerramento animadas, barra de progresso com `\r`, efeito de digitação, spinner de processamento e contadores animados de valores em `R$`.
- **Temas Visuais Configuráveis:** *Corporativo Azul*, *Esmeralda Executivo* e *Alto Contraste*.
- **Dashboard Executivo & Gráficos:** Score de Saúde Financeira (0–100), taxa de economia, gráfico Receitas vs Despesas e radar de alertas.
- **Assistente MY FINANCE AI:** motor de regras reais que avalia comprometimento, alertas de teto por categoria, recomendações e conquistas financeiras.
- **Metas, Histórico & Exportação:** metas de economia, limites por categoria, histórico de operações da sessão e exportação em `.txt` e `.csv`.

## 🧠 Conceitos de Dart Aplicados

- **Orientação a Objetos:** encapsulamento (`_id`, `_valorEmCentavos`, `_movimentacoes`), construtores com validação, getters, setters e enums aprimorados (`TipoMovimentacao`).
- **Coleções:** `List<Movimentacao>` e `Map<String, double>` ordenado para agrupamento por categoria.
- **Programação Assíncrona:** `Future<ResumoFinanceiro>`, `async`, `await` e `Future.delayed`.
- **Tratamento de Erros:** uso de `try/catch`, `FormatException`, `ArgumentError` e `StateError` para impedir valores `NaN`, infinitos, negativos, textos vazios e IDs inexistentes.

---

## 🤖 Uso de Inteligência Artificial e Adaptações

- **Como a IA auxiliou no desenvolvimento:** apoiou na estruturação arquitetural do projeto em camadas (`models`, `services`, `reports`, `utils`, `cli`), na escrita da suíte de testes automatizados, na padronização de validações e na formatação da interface CLI com códigos ANSI.
- **O que foi adaptado pelos participantes:** `[Descreva aqui ajustes de textos, categorias, testes manuais ou personalizações realizadas pela equipe]`.
- **Como os resultados foram verificados:** execução de `dart format .`, `dart analyze` (sem erros/avisos), execução de `dart test` com 23 testes automatizados aprovados e testes interativos via `dart run`.
