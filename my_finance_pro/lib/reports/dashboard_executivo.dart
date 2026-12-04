import '../models/meta_financeira.dart';
import '../services/analisador_inteligente.dart';
import '../services/gerenciador_financeiro.dart';
import '../utils/animacoes_terminal.dart';
import '../utils/cores_terminal.dart';
import '../utils/formatador_monetario.dart';

/// Painel executivo com indicadores animados, gráficos comparativos,
/// metas, conquistas, comparação mensal e histórico de operações.
class DashboardExecutivo {
  static const String _bordaDupla =
      '========================================================================';
  static const String _linhaSimples =
      '------------------------------------------------------------------------';

  /// Exibe o Dashboard Executivo completo com contadores animados e gráficos.
  static Future<void> exibirDashboard(GerenciadorFinanceiro gerenciador) async {
    await AnimacoesTerminal.mostrarCarregamento<void>(
      'Sincronizando indicadores do Dashboard Executivo',
      duracaoMinima: const Duration(milliseconds: 350),
    );

    final diagnostico = AnalisadorInteligente.analisar(gerenciador);
    final corSaldo = gerenciador.saldoDisponivel >= 0
        ? CoresTerminal.verdeDestaque
        : CoresTerminal.vermelhoDestaque;
    final corScore = _corPorScore(diagnostico.scoreSaude);

    print('');
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print(
      CoresTerminal.colorir(
        '             MY FINANCE PRO — DASHBOARD EXECUTIVO',
        CoresTerminal.destaque,
      ),
    );
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print('');
    print(
      '  Score de Saúde Financeira: '
      '${CoresTerminal.colorir('${diagnostico.scoreSaude}/100 (${diagnostico.classificacaoScore})', corScore)}',
    );
    print(
      '  Movimentações: ${gerenciador.quantidadeMovimentacoes}  |  '
      'Metas ativas: ${gerenciador.metas.length}  |  '
      'Taxa de economia: ${FormatadorMonetario.formatarPercentual(diagnostico.taxaEconomia)}',
    );
    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));

    await AnimacoesTerminal.animarContadorValor(
      '  [+] Total de Receitas:  ',
      gerenciador.totalReceitas,
      cor: CoresTerminal.verdeDestaque,
    );
    await AnimacoesTerminal.animarContadorValor(
      '  [-] Total de Despesas:  ',
      gerenciador.totalDespesas,
      cor: CoresTerminal.vermelhoDestaque,
    );
    await AnimacoesTerminal.animarContadorValor(
      '  [=] Saldo Disponível:   ',
      gerenciador.saldoDisponivel,
      cor: corSaldo,
    );

    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
    _exibirGraficoReceitaVsDespesa(
      gerenciador.totalReceitas,
      gerenciador.totalDespesas,
    );

    if (diagnostico.alertas.isNotEmpty) {
      print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
      print(
        CoresTerminal.colorir(
          '  RADAR DE ALERTAS (${diagnostico.alertas.length}):',
          CoresTerminal.amareloDestaque,
        ),
      );
      for (final alerta in diagnostico.alertas.take(3)) {
        print(CoresTerminal.colorir('  ! $alerta', CoresTerminal.amarelo));
      }
    }

    final desbloqueadas = diagnostico.conquistas
        .where((c) => c.desbloqueada)
        .length;
    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
    print(
      CoresTerminal.colorir(
        '  Conquistas desbloqueadas: $desbloqueadas/${diagnostico.conquistas.length}',
        CoresTerminal.info,
      ),
    );
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
  }

  /// Exibe o painel completo do assistente MY FINANCE AI e conquistas.
  static Future<void> exibirMyFinanceAi(
    GerenciadorFinanceiro gerenciador,
  ) async {
    await AnimacoesTerminal.animarAnaliseFinanceira(
      totalRegistros: gerenciador.quantidadeMovimentacoes,
    );

    final diagnostico = AnalisadorInteligente.analisar(gerenciador);
    final corScore = _corPorScore(diagnostico.scoreSaude);

    print('');
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print(
      CoresTerminal.colorir(
        '            ASSISTENTE MY FINANCE AI — DIAGNÓSTICO REAL',
        CoresTerminal.destaque,
      ),
    );
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print(
      '  Score de Saúde: '
      '${CoresTerminal.colorir('${diagnostico.scoreSaude}/100 — ${diagnostico.classificacaoScore}', corScore)}',
    );
    print(
      '  Comprometimento da receita: '
      '${FormatadorMonetario.formatarPercentual(diagnostico.comprometimentoReceita)}',
    );
    print(
      '  Taxa de economia:           '
      '${FormatadorMonetario.formatarPercentual(diagnostico.taxaEconomia)}',
    );

    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
    print(
      CoresTerminal.colorir(
        '  ALERTAS IDENTIFICADOS:',
        CoresTerminal.amareloDestaque,
      ),
    );
    if (diagnostico.alertas.isEmpty) {
      print(
        CoresTerminal.colorir(
          '  [OK] Nenhum alerta crítico detectado nos seus registros.',
          CoresTerminal.verde,
        ),
      );
    } else {
      for (final alerta in diagnostico.alertas) {
        print(CoresTerminal.colorir('  ! $alerta', CoresTerminal.amarelo));
      }
    }

    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
    print(
      CoresTerminal.colorir('  RECOMENDAÇÕES:', CoresTerminal.cianoDestaque),
    );
    for (final rec in diagnostico.recomendacoes) {
      print(CoresTerminal.colorir('  > $rec', CoresTerminal.ciano));
    }

    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
    print(
      CoresTerminal.colorir(
        '  CONQUISTAS FINANCEIRAS:',
        CoresTerminal.destaque,
      ),
    );
    for (final conquista in diagnostico.conquistas) {
      final status = conquista.desbloqueada
          ? CoresTerminal.colorir('[DESBLOQUEADA]', CoresTerminal.verdeDestaque)
          : CoresTerminal.colorir('[BLOQUEADA]   ', CoresTerminal.fraco);
      print('  $status ${conquista.titulo} — ${conquista.descricao}');
    }
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
  }

  /// Exibe as metas financeiras cadastradas e o progresso real de cada uma.
  static void exibirMetas(GerenciadorFinanceiro gerenciador) {
    final categorias = gerenciador.agruparDespesasPorCategoria();

    print('');
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print(
      CoresTerminal.colorir(
        '              METAS FINANCEIRAS & RADAR DE GASTOS',
        CoresTerminal.destaque,
      ),
    );
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));

    if (gerenciador.metas.isEmpty) {
      print(
        CoresTerminal.colorir(
          '  Nenhuma meta cadastrada. Crie uma meta de economia ou teto de categoria.',
          CoresTerminal.amarelo,
        ),
      );
      print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
      return;
    }

    for (final meta in gerenciador.metas) {
      double valorAtual = meta.valorAtual;
      if (meta.tipo == TipoMeta.limiteCategoria && meta.categoriaAlvo != null) {
        valorAtual = _buscarGastoCategoria(categorias, meta.categoriaAlvo!);
      }

      final perc = meta.calcularPercentual(valorAtual);
      final preenchidos = ((perc / 100.0) * 20).round().clamp(0, 20);
      final barra = '${'█' * preenchidos}${'░' * (20 - preenchidos)}';

      final corBarra = meta.tipo == TipoMeta.limiteCategoria
          ? (perc > 100
                ? CoresTerminal.vermelhoDestaque
                : (perc >= 80 ? CoresTerminal.amarelo : CoresTerminal.verde))
          : (perc >= 100 ? CoresTerminal.verdeDestaque : CoresTerminal.ciano);

      print('  #${meta.id} ${meta.titulo} (${meta.tipo.rotulo})');
      if (meta.categoriaAlvo != null) {
        print('     Categoria monitorada: ${meta.categoriaAlvo}');
      }
      print(
        '     Progresso: ${FormatadorMonetario.formatarReais(valorAtual)} / '
        '${FormatadorMonetario.formatarReais(meta.valorAlvo)} '
        '${CoresTerminal.colorir('[$barra]', corBarra)} '
        '${FormatadorMonetario.formatarPercentual(perc)}',
      );
      print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
    }
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
  }

  /// Exibe a comparação mensal com base nas datas das movimentações reais.
  static Future<void> exibirComparacaoMensal(
    GerenciadorFinanceiro gerenciador,
  ) async {
    await AnimacoesTerminal.mostrarCarregamento<void>(
      'Agrupando movimentações por mês',
      duracaoMinima: const Duration(milliseconds: 300),
    );

    final meses = AnalisadorInteligente.calcularComparacaoMensal(
      gerenciador.movimentacoes,
    );

    print('');
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print(
      CoresTerminal.colorir(
        '                     COMPARAÇÃO MENSAL REAL',
        CoresTerminal.destaque,
      ),
    );
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));

    if (meses.isEmpty) {
      print(
        CoresTerminal.colorir(
          '  Nenhuma movimentação encontrada para comparação mensal.',
          CoresTerminal.amarelo,
        ),
      );
      print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
      return;
    }

    print(
      CoresTerminal.colorir(
        '  MÊS/ANO  |    RECEITAS    |    DESPESAS    |      SALDO',
        CoresTerminal.info,
      ),
    );
    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));

    for (final mes in meses) {
      final corSaldo = mes.saldo >= 0
          ? CoresTerminal.verde
          : CoresTerminal.vermelho;
      print(
        '  ${mes.rotulo.padRight(8)} | '
        '${CoresTerminal.colorir(FormatadorMonetario.formatarReais(mes.receitas).padLeft(14), CoresTerminal.verde)} | '
        '${CoresTerminal.colorir(FormatadorMonetario.formatarReais(mes.despesas).padLeft(14), CoresTerminal.vermelho)} | '
        '${CoresTerminal.colorir(FormatadorMonetario.formatarReais(mes.saldo).padLeft(14), corSaldo)}',
      );
    }

    if (meses.length >= 2) {
      final anterior = meses[meses.length - 2];
      final atual = meses.last;
      final variacaoSaldo = atual.saldo - anterior.saldo;
      final corVar = variacaoSaldo >= 0
          ? CoresTerminal.verdeDestaque
          : CoresTerminal.vermelhoDestaque;
      print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
      print(
        '  Variação de saldo (${anterior.rotulo} -> ${atual.rotulo}): '
        '${CoresTerminal.colorir(FormatadorMonetario.formatarReais(variacaoSaldo), corVar)}',
      );
    }

    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
  }

  /// Exibe o histórico de operações realizadas na sessão.
  static void exibirHistoricoOperacoes(GerenciadorFinanceiro gerenciador) {
    final historico = gerenciador.historicoOperacoes;

    print('');
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print(
      CoresTerminal.colorir(
        '                   HISTÓRICO DE OPERAÇÕES (SESSÃO)',
        CoresTerminal.destaque,
      ),
    );
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));

    if (historico.isEmpty) {
      print(
        CoresTerminal.colorir(
          '  Nenhuma operação registrada nesta sessão ainda.',
          CoresTerminal.amarelo,
        ),
      );
      print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
      return;
    }

    for (final reg in historico.reversed.take(20)) {
      final hora =
          '${reg.dataHora.hour.toString().padLeft(2, '0')}:'
          '${reg.dataHora.minute.toString().padLeft(2, '0')}:'
          '${reg.dataHora.second.toString().padLeft(2, '0')}';
      print(
        '  ${CoresTerminal.colorir('[$hora]', CoresTerminal.fraco)} '
        '${CoresTerminal.colorir(reg.acao.padRight(14), CoresTerminal.info)} '
        '${reg.detalhes}',
      );
    }
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
  }

  static void _exibirGraficoReceitaVsDespesa(double receitas, double despesas) {
    final maximo = receitas > despesas ? receitas : despesas;
    const largura = 28;
    final barRec = maximo > 0 ? ((receitas / maximo) * largura).round() : 0;
    final barDesp = maximo > 0 ? ((despesas / maximo) * largura).round() : 0;

    print(
      CoresTerminal.colorir(
        '  COMPARATIVO RECEITAS vs DESPESAS:',
        CoresTerminal.info,
      ),
    );
    print(
      '  Receitas  ${CoresTerminal.colorir('█' * barRec, CoresTerminal.verde)} '
      '${FormatadorMonetario.formatarReais(receitas)}',
    );
    print(
      '  Despesas  ${CoresTerminal.colorir('█' * barDesp, CoresTerminal.vermelho)} '
      '${FormatadorMonetario.formatarReais(despesas)}',
    );
  }

  static double _buscarGastoCategoria(
    Map<String, double> categorias,
    String alvo,
  ) {
    final norm = alvo.trim().toLowerCase();
    for (final entry in categorias.entries) {
      if (entry.key.toLowerCase() == norm) return entry.value;
    }
    return 0.0;
  }

  static String _corPorScore(int score) {
    if (score >= 80) return CoresTerminal.verdeDestaque;
    if (score >= 60) return CoresTerminal.cianoDestaque;
    if (score >= 40) return CoresTerminal.amareloDestaque;
    return CoresTerminal.vermelhoDestaque;
  }
}
