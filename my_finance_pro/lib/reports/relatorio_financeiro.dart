import '../models/movimentacao.dart';
import '../services/gerenciador_financeiro.dart';
import '../utils/cores_terminal.dart';
import '../utils/formatador_monetario.dart';

/// Responsável por formatar e exibir listagens, resumos, gráficos em texto
/// e análises financeiras inteligentes no terminal.
class RelatorioFinanceiro {
  static const String _linhaDupla =
      '================================================================================';
  static const String _linhaSimples =
      '--------------------------------------------------------------------------------';

  /// Exibe uma tabela formatada com as [movimentacoes] informadas.
  static void exibirTabelaMovimentacoes(
    List<Movimentacao> movimentacoes, {
    String titulo = 'LISTAGEM DE MOVIMENTAÇÕES',
  }) {
    print('');
    print(CoresTerminal.colorir(_linhaDupla, CoresTerminal.azulPrincipal));
    print(CoresTerminal.colorir('  $titulo', CoresTerminal.azulDestaque));
    print(CoresTerminal.colorir(_linhaDupla, CoresTerminal.azulPrincipal));

    if (movimentacoes.isEmpty) {
      print(
        CoresTerminal.colorir(
          '  Nenhuma movimentação encontrada para os critérios informados.',
          CoresTerminal.amarelo,
        ),
      );
      print(CoresTerminal.colorir(_linhaDupla, CoresTerminal.azulPrincipal));
      return;
    }

    final cabecalho =
        '${'ID'.padRight(4)} | ${'DATA'.padRight(10)} | ${'DESCRIÇÃO'.padRight(24)} | '
        '${'TIPO'.padRight(8)} | ${'CATEGORIA'.padRight(14)} | ${'VALOR'.padLeft(13)}';
    print(CoresTerminal.colorir(cabecalho, CoresTerminal.cianoDestaque));
    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));

    for (final mov in movimentacoes) {
      final corLinha = mov.tipo == TipoMovimentacao.receita
          ? CoresTerminal.verde
          : CoresTerminal.vermelho;

      final idTexto = mov.id.toString().padRight(4);
      final dataTexto = FormatadorMonetario.formatarData(mov.data).padRight(10);
      final descTexto = _truncar(mov.descricao, 24).padRight(24);
      final tipoTexto = mov.tipo.rotulo.padRight(8);
      final catTexto = _truncar(mov.categoria, 14).padRight(14);
      final valorTexto = FormatadorMonetario.formatarReais(mov.valor)
          .padLeft(13);

      final linha =
          '$idTexto | $dataTexto | $descTexto | $tipoTexto | $catTexto | $valorTexto';
      print(CoresTerminal.colorir(linha, corLinha));
    }

    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
    print(
      CoresTerminal.colorir(
        '  Total exibido: ${movimentacoes.length} registro(s)',
        CoresTerminal.ciano,
      ),
    );
    print(CoresTerminal.colorir(_linhaDupla, CoresTerminal.azulPrincipal));
  }

  /// Exibe os detalhes completos de uma única [movimentacao].
  static void exibirDetalhesMovimentacao(Movimentacao mov) {
    final corTipo = mov.tipo == TipoMovimentacao.receita
        ? CoresTerminal.verdeDestaque
        : CoresTerminal.vermelhoDestaque;

    print('');
    print(
      CoresTerminal.colorir(
        '========================================',
        CoresTerminal.azulPrincipal,
      ),
    );
    print(
      CoresTerminal.colorir(
        '       DETALHES DA MOVIMENTAÇÃO',
        CoresTerminal.azulDestaque,
      ),
    );
    print(
      CoresTerminal.colorir(
        '========================================',
        CoresTerminal.azulPrincipal,
      ),
    );
    print('  ID:        #${mov.id}');
    print('  Tipo:      ${CoresTerminal.colorir(mov.tipo.rotulo, corTipo)}');
    print('  Descrição: ${mov.descricao}');
    print('  Categoria: ${mov.categoria}');
    print('  Data:      ${FormatadorMonetario.formatarData(mov.data)}');
    print(
      '  Valor:     ${CoresTerminal.colorir(FormatadorMonetario.formatarReais(mov.valor), corTipo)}',
    );
    print(
      CoresTerminal.colorir(
        '========================================',
        CoresTerminal.azulPrincipal,
      ),
    );
  }

  /// Exibe o painel de Resumo Financeiro a partir de um [ResumoFinanceiro].
  static void exibirResumoFinanceiro(ResumoFinanceiro resumo) {
    final corSaldo = resumo.saldoDisponivel >= 0
        ? CoresTerminal.verdeDestaque
        : CoresTerminal.vermelhoDestaque;

    print('');
    print(
      CoresTerminal.colorir(
        '========================================',
        CoresTerminal.azulPrincipal,
      ),
    );
    print(
      CoresTerminal.colorir(
        '          RESUMO FINANCEIRO',
        CoresTerminal.azulDestaque,
      ),
    );
    print(
      CoresTerminal.colorir(
        '========================================',
        CoresTerminal.azulPrincipal,
      ),
    );
    print('');
    print(
      'Total de receitas:       '
      '${CoresTerminal.colorir(FormatadorMonetario.formatarReais(resumo.totalReceitas), CoresTerminal.verde)}',
    );
    print(
      'Total de despesas:       '
      '${CoresTerminal.colorir(FormatadorMonetario.formatarReais(resumo.totalDespesas), CoresTerminal.vermelho)}',
    );
    print(
      CoresTerminal.colorir(
        '----------------------------------------',
        CoresTerminal.fraco,
      ),
    );
    print(
      'SALDO DISPONÍVEL:        '
      '${CoresTerminal.colorir(FormatadorMonetario.formatarReais(resumo.saldoDisponivel), corSaldo)}',
    );
    print(
      CoresTerminal.colorir(
        '----------------------------------------',
        CoresTerminal.fraco,
      ),
    );
    print('');
    print('Quantidade de registros: ${resumo.quantidadeMovimentacoes}');
    print(
      'Média de despesas:       '
      '${FormatadorMonetario.formatarReais(resumo.mediaDespesas)}',
    );

    final textoMaiorDespesa = resumo.maiorDespesa != null
        ? '${FormatadorMonetario.formatarReais(resumo.maiorDespesa!.valor)} (${resumo.maiorDespesa!.descricao})'
        : 'Nenhuma despesa';
    final textoMaiorReceita = resumo.maiorReceita != null
        ? '${FormatadorMonetario.formatarReais(resumo.maiorReceita!.valor)} (${resumo.maiorReceita!.descricao})'
        : 'Nenhuma receita';

    print('Maior despesa:           $textoMaiorDespesa');
    print('Maior receita:           $textoMaiorReceita');
    print(
      'Maior gasto (categoria): ${resumo.categoriaMaiorGasto ?? 'Nenhuma despesa'}',
    );
    print('');
    print(
      CoresTerminal.colorir(
        '========================================',
        CoresTerminal.azulPrincipal,
      ),
    );
  }

  /// Exibe o relatório de gastos agrupados por categoria com barras proporcionais.
  static void exibirRelatorioCategorias(GerenciadorFinanceiro gerenciador) {
    final despesasPorCategoria = gerenciador.agruparDespesasPorCategoria();
    final totalDespesas = gerenciador.totalDespesas;

    print('');
    print(
      CoresTerminal.colorir(
        '========================================================================',
        CoresTerminal.azulPrincipal,
      ),
    );
    print(
      CoresTerminal.colorir(
        '                   RELATÓRIO DE GASTOS POR CATEGORIA',
        CoresTerminal.azulDestaque,
      ),
    );
    print(
      CoresTerminal.colorir(
        '========================================================================',
        CoresTerminal.azulPrincipal,
      ),
    );

    if (despesasPorCategoria.isEmpty) {
      print(
        CoresTerminal.colorir(
          '  Nenhuma despesa cadastrada para gerar o relatório por categoria.',
          CoresTerminal.amarelo,
        ),
      );
      print(
        CoresTerminal.colorir(
          '========================================================================',
          CoresTerminal.azulPrincipal,
        ),
      );
      return;
    }

    const larguraBarra = 22;
    for (final entrada in despesasPorCategoria.entries) {
      final categoria = entrada.key.toUpperCase().padRight(15);
      final valor = FormatadorMonetario.formatarReais(entrada.value)
          .padLeft(13);
      final percentual = totalDespesas > 0
          ? (entrada.value / totalDespesas) * 100
          : 0.0;
      final percTexto = FormatadorMonetario.formatarPercentual(percentual)
          .padLeft(6);

      final preenchidos = totalDespesas > 0
          ? ((entrada.value / totalDespesas) * larguraBarra).round().clamp(
              1,
              larguraBarra,
            )
          : 0;
      final vazios = larguraBarra - preenchidos;
      final barra = '${'█' * preenchidos}${'░' * vazios}';

      print(
        '$categoria $valor  ${CoresTerminal.colorir(barra, CoresTerminal.vermelho)}  '
        '${CoresTerminal.colorir(percTexto, CoresTerminal.ciano)}',
      );
    }

    print(
      CoresTerminal.colorir(
        '------------------------------------------------------------------------',
        CoresTerminal.fraco,
      ),
    );
    print(
      '${'TOTAL'.padRight(15)} '
      '${CoresTerminal.colorir(FormatadorMonetario.formatarReais(totalDespesas).padLeft(13), CoresTerminal.vermelhoDestaque)}',
    );
    print(
      CoresTerminal.colorir(
        '========================================================================',
        CoresTerminal.azulPrincipal,
      ),
    );
  }

  /// Gera e exibe a análise financeira inteligente baseada exclusivamente nos dados atuais.
  static void exibirAnaliseInteligente(GerenciadorFinanceiro gerenciador) {
    print('');
    print(
      CoresTerminal.colorir(
        '================================================================',
        CoresTerminal.azulPrincipal,
      ),
    );
    print(
      CoresTerminal.colorir(
        '                ANÁLISE FINANCEIRA INTELIGENTE',
        CoresTerminal.azulDestaque,
      ),
    );
    print(
      CoresTerminal.colorir(
        '================================================================',
        CoresTerminal.azulPrincipal,
      ),
    );

    if (gerenciador.quantidadeMovimentacoes == 0) {
      print(
        CoresTerminal.colorir(
          '  ℹ Ainda não há movimentações cadastradas para análise.',
          CoresTerminal.amarelo,
        ),
      );
      print(
        CoresTerminal.colorir(
          '  Cadastre receitas e despesas ou carregue os dados demonstrativos.',
          CoresTerminal.ciano,
        ),
      );
      print(
        CoresTerminal.colorir(
          '================================================================',
          CoresTerminal.azulPrincipal,
        ),
      );
      return;
    }

    final receitas = gerenciador.totalReceitas;
    final despesas = gerenciador.totalDespesas;
    final saldo = gerenciador.saldoDisponivel;
    final categoriaTop = gerenciador.categoriaMaiorGasto;
    final agrupado = gerenciador.agruparDespesasPorCategoria();

    // 1. Situação entre receitas, despesas e saldo
    if (receitas == 0 && despesas > 0) {
      print(
        CoresTerminal.colorir(
          '  ⚠ Alerta! Há despesas registradas (${FormatadorMonetario.formatarReais(despesas)}), '
          'mas nenhuma receita cadastrada até o momento.',
          CoresTerminal.vermelhoDestaque,
        ),
      );
    } else if (despesas > receitas) {
      final excesso = despesas - receitas;
      print(
        CoresTerminal.colorir(
          '  ✖ Alerta! Suas despesas ultrapassaram suas receitas em '
          '${FormatadorMonetario.formatarReais(excesso)}.',
          CoresTerminal.vermelhoDestaque,
        ),
      );
    } else if (receitas > 0) {
      final comprometimento = (despesas / receitas) * 100;
      if (comprometimento >= 85) {
        print(
          CoresTerminal.colorir(
            '  ⚠ Atenção! Seus gastos estão próximos do total das receitas '
            '(${FormatadorMonetario.formatarPercentual(comprometimento)} comprometido).',
            CoresTerminal.amareloDestaque,
          ),
        );
      } else {
        print(
          CoresTerminal.colorir(
            '  ✔ Parabéns! Suas receitas estão acima das despesas.',
            CoresTerminal.verdeDestaque,
          ),
        );
      }
    }

    // 2. Comprometimento da receita e economia
    if (receitas > 0) {
      final comprometimento = (despesas / receitas) * 100;
      print(
        CoresTerminal.colorir(
          '  • Comprometimento da receita: ${FormatadorMonetario.formatarPercentual(comprometimento)} '
          'das suas receitas foram destinados a despesas.',
          CoresTerminal.ciano,
        ),
      );

      if (saldo > 0) {
        final taxaEconomia = (saldo / receitas) * 100;
        print(
          CoresTerminal.colorir(
            '  • Economia atual: você está conseguindo economizar '
            '${FormatadorMonetario.formatarReais(saldo)} '
            '(${FormatadorMonetario.formatarPercentual(taxaEconomia)} das receitas).',
            CoresTerminal.verde,
          ),
        );
      } else if (saldo == 0) {
        print(
          CoresTerminal.colorir(
            '  • Saldo zerado: todas as receitas cadastradas foram consumidas pelas despesas.',
            CoresTerminal.amarelo,
          ),
        );
      }
    }

    // 3. Saldo negativo
    if (saldo < 0) {
      print(
        CoresTerminal.colorir(
          '  • Saldo negativo detectado: ${FormatadorMonetario.formatarReais(saldo)}. '
          'Revise os gastos para equilibrar o orçamento.',
          CoresTerminal.vermelho,
        ),
      );
    }

    // 4. Categoria com maior concentração de gastos
    if (categoriaTop != null && despesas > 0) {
      final valorCategoria = agrupado[categoriaTop] ?? 0.0;
      final percentualCat = (valorCategoria / despesas) * 100;
      print(
        CoresTerminal.colorir(
          '  • Sua maior concentração de gastos está na categoria $categoriaTop '
          '(${FormatadorMonetario.formatarReais(valorCategoria)} — '
          '${FormatadorMonetario.formatarPercentual(percentualCat)} das despesas).',
          CoresTerminal.ciano,
        ),
      );
    }

    print(
      CoresTerminal.colorir(
        '================================================================',
        CoresTerminal.azulPrincipal,
      ),
    );
  }

  static String _truncar(String texto, int limite) {
    if (texto.length <= limite) return texto;
    return '${texto.substring(0, limite - 3)}...';
  }
}
