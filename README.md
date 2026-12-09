# 💰 MY FINANCE PRO — Enterprise Premium Edition

> **Controle inteligente. Futuro financeiro melhor.**

Gerenciador financeiro pessoal em linha de comando (CLI) desenvolvido exclusivamente em **Dart**, criado para atender ao **Desafio 3 — Meu Gerenciador Financeiro** da **Trilha de Desenvolvimento de Sistemas** da instituição **Trilhas**.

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

O **MY FINANCE PRO** é uma aplicação CLI de padrão empresarial para controle financeiro pessoal em memória durante a execução. Além de cumprir integralmente os requisitos de cadastro, listagem, filtros, edição, exclusão, resumo assíncrono e relatórios por categoria, o sistema conta com:

- **Relógio Digital Animado (`MFP • ENTERPRISE`):** horário em tempo real (`HH:mm:ss`), dois-pontos piscando, dígitos grandes em azul-ciano, barra animada de segundos e data completa em português.
- **Dashboard Executivo (`VISÃO GERAL`):** Score de Saúde Financeira (0–100), contadores progressivos em `R$`, barra de economia e gráfico comparativo Receitas vs Despesas.
- **Assistente MY FINANCE AI:** motor de regras locais explicáveis que identifica concentração de gastos, crescimento mensal, despesas recorrentes e gastos fora do padrão histórico.
- **Metas Financeiras, Cofre de Economia & Radar Financeiro:** contribuições em metas, tetos por categoria, limite global de despesas e central de alertas.
- **Acessibilidade & Exportação:** detecção automática de ANSI, modo compacto, 3 temas visuais, modo apresentação e exportação de relatórios em `.txt`, `.csv` e `.pdf`.

---

## 🎯 Objetivos

- Oferecer controle financeiro pessoal simples, preciso e visualmente profissional diretamente no terminal.
- Aplicar **Programação Orientada a Objetos (POO)**, **Clean Code**, **programação assíncrona** e **validação rigorosa de dados** em Dart puro.
- Garantir precisão financeira utilizando armazenamento interno em centavos (`int`) para evitar erros de ponto flutuante.
- Assegurar confiabilidade por meio de análise estática e suíte completa de testes automatizados.

---

## ✨ Funcionalidades e Menu Principal

Ao executar o sistema, o menu empresarial é apresentado com as opções abaixo:

```text
1.  Dashboard executivo
2.  Cadastrar movimentação
3.  Listar movimentações
4.  Consultar por ID
5.  Filtrar movimentações
6.  Editar movimentação
7.  Excluir movimentação
8.  Resumo financeiro
9.  Relatórios avançados
10. MY FINANCE AI
11. Metas financeiras & Cofre
12. Radar financeiro
13. Histórico de atividades
14. Exportar relatórios
15. Configurações & Modo Apresentação
16. Carregar dados demonstrativos
17. Relógio digital em tempo real
0.  Encerrar sistema
```

### Destaques Técnicos

- **Precisão Financeira:** valores armazenados em centavos (`valorEmCentavos`) com apresentação padronizada em reais (`R$ 1.234,56`).
- **IDs Únicos:** identificadores incrementais que nunca são reutilizados após exclusão.
- **Animações Opcionais (`AnimacoesTerminal` & `RelogioAnimadoTerminal`):** inicialização cinematográfica, barras de progresso com `\r`, contadores animados e relógio oficial com opção de desativação para terminais sem suporte ANSI.
- **Segurança & Rastreabilidade:** confirmação antes de exclusões, bloqueio de valores `NaN`/infinitos/negativos e registro automático de atividades da sessão.

---

## 📸 Demonstração no Terminal

### 1. Inicialização Cinematográfica, Relógio Digital Animado e Menu Principal

> Logotipo `MFP`, barra de progresso `100%`, checklist de módulos carregados, painel oficial `MFP • ENTERPRISE` em tempo real e menu empresarial completo.

![Inicialização, Relógio Digital Animado e Menu Principal do MY FINANCE PRO](docs/screenshots/terminal-inicializacao-relogio.jpg)

### 2. Dashboard Executivo (`VISÃO GERAL`) e Assistente `MY FINANCE AI`

> Painel com Score de Saúde Financeira, totais formatados em `R$`, economia do período, gráfico comparativo Receitas vs Despesas e diagnóstico inteligente baseado em regras reais.

![Dashboard Executivo e Assistente MY FINANCE AI no Terminal](docs/screenshots/terminal-dashboard-ai.jpg)

---

## 🛠️ Tecnologias Utilizadas

- **Dart SDK** (`^3.14.1`)
- **dart:io** para entrada/saída no terminal, detecção ANSI e exportação de arquivos
- **package:path** para manipulação segura de caminhos na exportação
- **package:test** para testes automatizados
- **package:lints** para análise estática e padronização de código

---

## 📁 Estrutura de Pastas

```text
my_finance_pro/
├── bin/
│   └── my_finance_pro.dart              # Ponto de entrada da aplicação CLI e flags
├── lib/
│   ├── cli/
│   │   └── menu_cli.dart                # Menu interativo modular e fluxos CLI
│   ├── models/
│   │   ├── meta_financeira.dart         # Metas de economia e tetos por categoria
│   │   ├── movimentacao.dart            # Modelo Movimentacao e enum TipoMovimentacao
│   │   └── registro_operacao.dart       # Registro de auditoria/histórico da sessão
│   ├── reports/
│   │   ├── dashboard_executivo.dart     # Cards VISÃO GERAL, MY FINANCE AI, Radar e Cofre
│   │   └── relatorio_financeiro.dart    # Tabelas, resumo, barras e análise inteligente
│   ├── services/
│   │   ├── analisador_inteligente.dart  # Motor de regras MY FINANCE AI e comparação mensal
│   │   ├── exportador_relatorio.dart    # Exportação de relatórios em .TXT, .CSV e .PDF
│   │   ├── gerenciador_financeiro.dart  # Regras de negócio, metas, cofre e cálculos
│   │   └── radar_financeiro.dart        # Varredura de limites e central de notificações
│   └── utils/
│       ├── animacoes_terminal.dart      # Animações assíncronas reutilizáveis
│       ├── cores_terminal.dart          # Paleta ANSI, detecção de suporte, temas e modo compacto
│       ├── formatador_monetario.dart    # Formatação em R$, datas e percentuais
│       ├── relogio_animado_terminal.dart# Relógio digital animado e data completa em PT-BR
│       └── validadores.dart             # Validação de entradas e categorias sugeridas
├── test/
│   ├── enterprise_upgrade_test.dart     # Testes de metas, cofre, radar, AI, temas e exportação
│   ├── gerenciador_financeiro_test.dart # Testes obrigatórios de CRUD, filtros e cálculos
│   └── relogio_animado_test.dart        # Testes do relógio digital e formatação PT-BR
├── .gitignore
├── analysis_options.yaml
├── CHANGELOG.md
└── pubspec.yaml
```

---

## ⚙️ Requisitos para Instalação

- [Dart SDK](https://dart.dev/get-dart) versão `3.0` ou superior instalado e configurado no `PATH`.

---

## ▶️ Como Executar

No terminal, acesse a pasta `my_finance_pro` e execute:

```bash
cd my_finance_pro
dart pub get
dart run
```

### Flags Opcionais de Acessibilidade

```bash
dart run bin/my_finance_pro.dart --sem-animacoes --sem-cores --compacto
```

---

## 🧪 Como Executar os Testes e Análise Estática

Para formatar, validar com o analisador estático e rodar toda a suíte de testes:

```bash
cd my_finance_pro
dart format .
dart analyze
dart test
```

---

## 💡 Roteiro Rápido de Demonstração

1. Ao iniciar com `dart run`, observe a **inicialização cinematográfica** e o **Relógio Digital Animado (`MFP • ENTERPRISE`)**.
2. Escolha a opção **`16`** para carregar os **dados demonstrativos** (3 receitas e 5 despesas).
3. Acesse **`1`** para visualizar o **Dashboard Executivo** com contadores em `R$` e gráfico comparativo.
4. Acesse **`10`** para executar o diagnóstico do **MY FINANCE AI** e conferir as conquistas desbloqueadas.
5. Acesse **`11`** e **`12`** para testar **Metas, Cofre de Economia e Radar Financeiro**.
6. Acesse **`9`** (Relatórios Avançados) ou **`14`** (Exportar Relatórios) para gerar e exportar relatórios em `.txt`, `.csv` ou `.pdf`.

---

## 🧠 Conceitos de Dart Aplicados

- **Orientação a Objetos:** encapsulamento (`_id`, `_valorEmCentavos`, `_movimentacoes`), construtores com validação, getters, setters e enums aprimorados (`TipoMovimentacao`, `TipoMeta`, `TemaVisual`, `SeveridadeAlerta`).
- **Coleções:** `List<Movimentacao>` e `Map<String, double>` ordenado para agrupamento por categoria.
- **Programação Assíncrona:** `Future`, `async`, `await` e `Future.delayed` no resumo financeiro, animações e relógio em tempo real.
- **Tratamento de Erros:** `try/catch`, `FormatException`, `ArgumentError` e `StateError` protegendo contra valores `NaN`, infinitos, negativos, textos vazios e IDs inexistentes.

---

## 🤖 Uso de Inteligência Artificial e Adaptações

- **Como a IA auxiliou no desenvolvimento:** apoiou na arquitetura em camadas (`models`, `services`, `reports`, `utils`, `cli`), na criação das animações e do relógio digital em Dart puro, na construção do motor de regras `MY FINANCE AI` e na escrita dos testes automatizados.
- **O que foi adaptado pelos participantes:** `[Descreva aqui ajustes de textos, categorias, testes manuais ou personalizações realizadas pela equipe]`.
- **Como os resultados foram verificados:** execução de `dart format .`, `dart analyze` (`No issues found!`), `dart test` com **30 testes automatizados aprovados** e validação interativa via `dart run` no terminal.
