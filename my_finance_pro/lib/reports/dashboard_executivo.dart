import '../models/meta_financeira.dart';
import '../services/analisador_inteligente.dart';
import '../services/gerenciador_financeiro.dart';
import '../services/radar_financeiro.dart';
import '../utils/animacoes_terminal.dart';
import '../utils/cores_terminal.dart';
import '../utils/formatador_monetario.dart';
import '../utils/relogio_animado_terminal.dart';

/// Painel executivo com cards visuais, indicadores animados, gráficos,
/// metas, cofre, radar financeiro, comparação mensal e histórico.
class DashboardExecutivo {
  static const String _bordaDupla =
      '========================================================================';
  static const String _linhaSimples =
      '------------------------------------------------------------------------';

  /// Exibe o Dashboard Executivo com card VISÃO GERAL, contadores e gráficos.
  static Future<void> exibirDashboard(GerenciadorFinanceiro gerenciador) async {
    await AnimacoesTerminal.mostrarCarregamento<void>(
      'Sincronizando indicadores do Dashboard Executivo',
      duracaoMinima: const Duration(milliseconds: 280),
    );

    final diagnostico = AnalisadorInteligente.analisar(gerenciador);
    final alertasRadar = RadarFinanceiro.escanear(gerenciador);
    final corSaldo = gerenciador.saldoDisponivel >= 0
        ? CoresTerminal.verdeDestaque
        : CoresTerminal.vermelhoDestaque;
    final corScore = _corPorScore(diagnostico.scoreSaude);

    print('');
    await RelogioAnimadoTerminal.iniciarRelogio(ciclos: 4);
    print('');
    print(
      CoresTerminal.colorir(
        '┌────────────── VISÃO GERAL ──────────────┐',
        CoresTerminal.primaria,
      ),
    );
    print(
      '│  Score Saúde: '
      '${CoresTerminal.colorir('${diagnostico.scoreSaude}/100 (${diagnostico.classificacaoScore})', corScore)}',
    );
    print(
      '│  Movimentações: ${gerenciador.quantidadeMovimentacoes}  |  '
      'Comprometido: ${FormatadorMonetario.formatarPercentual(diagnostico.comprometimentoReceita)}',
    );
    print('│');

    await AnimacoesTerminal.animarContadorValor(
      '│  RECEITAS:          ',
      gerenciador.totalReceitas,
      cor: CoresTerminal.verdeDestaque,
    );
    await AnimacoesTerminal.animarContadorValor(
      '│  DESPESAS:          ',
      gerenciador.totalDespesas,
      cor: CoresTerminal.vermelhoDestaque,
    );
    await AnimacoesTerminal.animarContadorValor(
      '│  SALDO DISPONÍVEL:  ',
      gerenciador.saldoDisponivel,
      cor: corSaldo,
    );

    final economiaClamp = diagnostico.taxaEconomia.clamp(0.0, 100.0);
    final charCheio = CoresTerminal.modoCompacto ? '#' : '█';
    final charVazio = CoresTerminal.modoCompacto ? '-' : '░';
    final preenchidos = ((economiaClamp / 100.0) * 18).round().clamp(0, 18);
    final barraEco =
        '${charCheio * preenchidos}${charVazio * (18 - preenchidos)}';

    print('│');
    print('│  ECONOMIA DO PERÍODO');
    print(
      '│  ${CoresTerminal.colorir(barraEco, CoresTerminal.verdeDestaque)}  '
      '${FormatadorMonetario.formatarPercentual(diagnostico.taxaEconomia)}',
    );
    print('│');
    print(
      '│  Maior despesa:  '
      '${gerenciador.maiorDespesa != null ? FormatadorMonetario.formatarReais(gerenciador.maiorDespesa!.valor) : "Nenhuma"}',
    );
    print('│  Maior gasto:    ${gerenciador.categoriaMaiorGasto ?? "Nenhuma"}');
    print(
      '│  Cofre reserva:  '
      '${CoresTerminal.colorir(FormatadorMonetario.formatarReais(gerenciador.saldoCofre), CoresTerminal.info)}',
    );
    print(
      CoresTerminal.colorir(
        '└─────────────────────────────────────────┘',
        CoresTerminal.primaria,
      ),
    );

    if (!CoresTerminal.modoCompacto) {
      print('');
      _exibirGraficoReceitaVsDespesa(
        gerenciador.totalReceitas,
        gerenciador.totalDespesas,
      );
    }

    if (alertasRadar.isNotEmpty) {
      print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
      print(
        CoresTerminal.colorir(
          '  CENTRAL DE NOTIFICAÇÕES (${alertasRadar.length} alerta(s)):',
          CoresTerminal.amareloDestaque,
        ),
      );
      for (final item in alertasRadar.take(3)) {
        print(
          CoresTerminal.colorir(
            '  [${item.severidade.rotulo}] ${item.titulo}: ${item.mensagem}',
            _corSeveridade(item.severidade),
          ),
        );
      }
    }
  }

  /// Exibe o painel do assistente MY FINANCE AI no formato executivo.
  static Future<void> exibirMyFinanceAi(
    GerenciadorFinanceiro gerenciador,
  ) async {
    await AnimacoesTerminal.animarAnaliseFinanceira(
      totalRegistros: gerenciador.quantidadeMovimentacoes,
    );

    final diagnostico = AnalisadorInteligente.analisar(gerenciador);
    final corScore = _corPorScore(diagnostico.scoreSaude);

    print('');
    print(
      CoresTerminal.colorir(
        '┌──────────── MY FINANCE AI ─────────────┐',
        CoresTerminal.primaria,
      ),
    );
    print('│ Analisando comportamento real...');
    print('│');
    print(
      CoresTerminal.colorir('│ ✓ Receitas identificadas', CoresTerminal.verde),
    );
    print(CoresTerminal.colorir('│ ✓ Despesas agrupadas', CoresTerminal.verde));
    print(
      CoresTerminal.colorir('│ ✓ Categorias comparadas', CoresTerminal.verde),
    );
    print(
      CoresTerminal.colorir('│ ✓ Indicadores calculados', CoresTerminal.verde),
    );
    print('│');
    print(
      '│ Score de Saúde: '
      '${CoresTerminal.colorir('${diagnostico.scoreSaude}/100 — ${diagnostico.classificacaoScore}', corScore)}',
    );
    print('│');
    print(CoresTerminal.colorir('│ DIAGNÓSTICO:', CoresTerminal.cianoDestaque));
    for (final rec in diagnostico.recomendacoes) {
      print(CoresTerminal.colorir('│ • $rec', CoresTerminal.ciano));
    }
    if (diagnostico.alertas.isNotEmpty) {
      print('│');
      print(CoresTerminal.colorir('│ ALERTAS:', CoresTerminal.amareloDestaque));
      for (final alerta in diagnostico.alertas) {
        print(CoresTerminal.colorir('│ ! $alerta', CoresTerminal.amarelo));
      }
    }
    print(
      CoresTerminal.colorir(
        '└─────────────────────────────────────────┘',
        CoresTerminal.primaria,
      ),
    );

    print('');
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
  }

  /// Exibe as metas financeiras cadastradas e o saldo do Cofre de Economia.
  static void exibirMetas(GerenciadorFinanceiro gerenciador) {
    final categorias = gerenciador.agruparDespesasPorCategoria();

    print('');
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print(
      CoresTerminal.colorir(
        '             METAS FINANCEIRAS & COFRE DE ECONOMIA',
        CoresTerminal.destaque,
      ),
    );
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print(
      '  Cofre de Economia (Saldo Reservado): '
      '${CoresTerminal.colorir(FormatadorMonetario.formatarReais(gerenciador.saldoCofre), CoresTerminal.verdeDestaque)}',
    );
    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));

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

    final charCheio = CoresTerminal.modoCompacto ? '#' : '█';
    final charVazio = CoresTerminal.modoCompacto ? '-' : '░';

    for (final meta in gerenciador.metas) {
      double valorAtual = meta.valorAtual;
      if (meta.tipo == TipoMeta.limiteCategoria && meta.categoriaAlvo != null) {
        valorAtual = _buscarGastoCategoria(categorias, meta.categoriaAlvo!);
      }

      final perc = meta.calcularPercentual(valorAtual);
      final preenchidos = ((perc / 100.0) * 20).round().clamp(0, 20);
      final barra =
          '${charCheio * preenchidos}${charVazio * (20 - preenchidos)}';

      final corBarra = meta.tipo == TipoMeta.limiteCategoria
          ? (perc > 100
                ? CoresTerminal.vermelhoDestaque
                : (perc >= 80 ? CoresTerminal.amarelo : CoresTerminal.verde))
          : (meta.concluida
                ? CoresTerminal.verdeDestaque
                : CoresTerminal.ciano);

      final selo = meta.concluida
          ? CoresTerminal.colorir(' [CONCLUÍDA]', CoresTerminal.verdeDestaque)
          : '';
      print('  #${meta.id} ${meta.titulo} (${meta.tipo.rotulo})$selo');
      if (meta.categoriaAlvo != null) {
        print('     Categoria monitorada: ${meta.categoriaAlvo}');
      }
      print(
        '     Progresso: ${FormatadorMonetario.formatarReais(valorAtual)} / '
        '${FormatadorMonetario.formatarReais(meta.valorAlvo)} '
        '${CoresTerminal.colorir('[$barra]', corBarra)} '
        '${FormatadorMonetario.formatarPercentual(perc)}',
      );
      if (meta.tipo == TipoMeta.economia && !meta.concluida) {
        print(
          '     Falta: ${FormatadorMonetario.formatarReais(meta.valorFaltante)}',
        );
      }
      print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));
    }
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
  }

  /// Exibe a varredura completa do Radar Financeiro.
  static Future<void> exibirRadarFinanceiro(
    GerenciadorFinanceiro gerenciador,
  ) async {
    final notificacoes = await AnimacoesTerminal.mostrarCarregamento(
      'Escaneando limites, categorias e metas no Radar Financeiro',
      duracaoMinima: const Duration(milliseconds: 280),
      tarefa: () async => RadarFinanceiro.escanear(gerenciador),
    );

    print('');
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print(
      CoresTerminal.colorir(
        '              RADAR FINANCEIRO & CENTRAL DE ALERTAS',
        CoresTerminal.destaque,
      ),
    );
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
    print(
      '  Limite global de despesas: '
      '${gerenciador.limiteDespesasGlobal != null ? FormatadorMonetario.formatarReais(gerenciador.limiteDespesasGlobal!) : "Não configurado"}',
    );
    print(CoresTerminal.colorir(_linhaSimples, CoresTerminal.fraco));

    if (notificacoes.isEmpty) {
      print(
        CoresTerminal.colorir(
          '  ✓ Nenhum alerta ativo no Radar Financeiro.',
          CoresTerminal.verdeDestaque,
        ),
      );
    } else {
      for (final notif in notificacoes) {
        print(
          CoresTerminal.colorir(
            '  [${notif.severidade.rotulo}] ${notif.titulo}',
            _corSeveridade(notif.severidade),
          ),
        );
        print('     ${notif.mensagem}');
      }
    }
    print(CoresTerminal.colorir(_bordaDupla, CoresTerminal.primaria));
  }

  /// Exibe a comparação mensal com base nas datas das movimentações reais.
  static Future<void> exibirComparacaoMensal(
    GerenciadorFinanceiro gerenciador,
  ) async {
    await AnimacoesTerminal.mostrarCarregamento<void>(
      'Agrupando movimentações por mês',
      duracaoMinima: const Duration(milliseconds: 260),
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
        '                   HISTÓRICO DE ATIVIDADES (SESSÃO)',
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
        '${CoresTerminal.colorir(reg.acao.padRight(16), CoresTerminal.info)} '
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
    final charBarra = CoresTerminal.modoCompacto ? '#' : '█';

    print(
      CoresTerminal.colorir(
        '  COMPARATIVO RECEITAS vs DESPESAS:',
        CoresTerminal.info,
      ),
    );
    print(
      '  Receitas  ${CoresTerminal.colorir(charBarra * barRec, CoresTerminal.verde)} '
      '${FormatadorMonetario.formatarReais(receitas)}',
    );
    print(
      '  Despesas  ${CoresTerminal.colorir(charBarra * barDesp, CoresTerminal.vermelho)} '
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

  static String _corSeveridade(SeveridadeAlerta severidade) {
    switch (severidade) {
      case SeveridadeAlerta.critico:
        return CoresTerminal.vermelhoDestaque;
      case SeveridadeAlerta.atencao:
        return CoresTerminal.amareloDestaque;
      case SeveridadeAlerta.info:
        return CoresTerminal.cianoDestaque;
    }
  }
}
