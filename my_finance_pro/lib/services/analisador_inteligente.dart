import '../models/meta_financeira.dart';
import '../models/movimentacao.dart';
import '../utils/formatador_monetario.dart';
import 'gerenciador_financeiro.dart';

/// Resumo financeiro consolidado de um determinado mês/ano.
class ResumoMensal {
  final int ano;
  final int mes;
  final double receitas;
  final double despesas;

  const ResumoMensal({
    required this.ano,
    required this.mes,
    required this.receitas,
    required this.despesas,
  });

  double get saldo => receitas - despesas;

  String get rotulo => '${mes.toString().padLeft(2, '0')}/$ano';
}

/// Representa uma conquista financeira avaliada a partir dos dados reais.
class ConquistaFinanceira {
  final String titulo;
  final String descricao;
  final bool desbloqueada;

  const ConquistaFinanceira({
    required this.titulo,
    required this.descricao,
    required this.desbloqueada,
  });
}

/// Resultado completo do motor de regras MY FINANCE AI.
class DiagnosticoFinanceiro {
  final int scoreSaude;
  final String classificacaoScore;
  final double taxaEconomia;
  final double comprometimentoReceita;
  final List<String> alertas;
  final List<String> recomendacoes;
  final List<ConquistaFinanceira> conquistas;
  final List<ResumoMensal> comparacaoMensal;

  const DiagnosticoFinanceiro({
    required this.scoreSaude,
    required this.classificacaoScore,
    required this.taxaEconomia,
    required this.comprometimentoReceita,
    required this.alertas,
    required this.recomendacoes,
    required this.conquistas,
    required this.comparacaoMensal,
  });
}

/// Motor de análise MY FINANCE AI baseado exclusivamente em regras e cálculos reais.
class AnalisadorInteligente {
  /// Executa a análise completa sobre os dados atuais de [gerenciador].
  static DiagnosticoFinanceiro analisar(GerenciadorFinanceiro gerenciador) {
    final receitas = gerenciador.totalReceitas;
    final despesas = gerenciador.totalDespesas;
    final saldo = gerenciador.saldoDisponivel;
    final categorias = gerenciador.agruparDespesasPorCategoria();
    final mensal = calcularComparacaoMensal(gerenciador.movimentacoes);

    final comprometimento = receitas > 0 ? (despesas / receitas) * 100.0 : 0.0;
    final taxaEconomia = receitas > 0 ? (saldo / receitas) * 100.0 : 0.0;

    final alertas = <String>[];
    final recomendacoes = <String>[];

    // Regras de alertas de gastos e saldo
    if (gerenciador.quantidadeMovimentacoes == 0) {
      alertas.add('Nenhuma movimentação cadastrada até o momento.');
      recomendacoes.add(
        'Cadastre suas receitas e despesas ou carregue os dados demonstrativos.',
      );
    } else {
      if (receitas > 0) {
        recomendacoes.add(
          'Suas despesas representam '
          '${FormatadorMonetario.formatarPercentual(comprometimento)} '
          'das receitas registradas.',
        );
      }

      if (saldo < 0) {
        alertas.add(
          'Saldo negativo de ${FormatadorMonetario.formatarReais(saldo)}. '
          'As despesas superam as receitas.',
        );
        recomendacoes.add(
          'Priorize a redução de gastos na categoria '
          '${gerenciador.categoriaMaiorGasto ?? "principal"}.',
        );
      } else if (receitas > 0 && comprometimento >= 85) {
        alertas.add(
          'Comprometimento elevado: ${FormatadorMonetario.formatarPercentual(comprometimento)} '
          'das receitas já foram consumidas.',
        );
        recomendacoes.add(
          'Tente reservar ao menos 15% a 20% das receitas para sua margem de segurança.',
        );
      } else if (saldo > 0) {
        recomendacoes.add(
          'Seu saldo está positivo. Continue acompanhando seus gastos.',
        );
      }

      if (despesas > 0 && gerenciador.categoriaMaiorGasto != null) {
        final topCat = gerenciador.categoriaMaiorGasto!;
        final valorTop = categorias[topCat] ?? 0.0;
        final percTop = (valorTop / despesas) * 100.0;
        recomendacoes.add(
          '$topCat é sua categoria com maior volume de despesas.',
        );
        if (percTop >= 35.0) {
          alertas.add(
            'Concentração elevada na categoria $topCat '
            '(${FormatadorMonetario.formatarPercentual(percTop)} das despesas).',
          );
        }
      }

      // Crescimento de despesas entre períodos disponíveis
      if (mensal.length >= 2) {
        final anterior = mensal[mensal.length - 2];
        final atual = mensal.last;
        if (anterior.despesas > 0 && atual.despesas > anterior.despesas) {
          final aumento =
              ((atual.despesas - anterior.despesas) / anterior.despesas) *
              100.0;
          alertas.add(
            'Crescimento de ${FormatadorMonetario.formatarPercentual(aumento)} '
            'nas despesas entre ${anterior.rotulo} e ${atual.rotulo}.',
          );
        }
      }

      // Detecção de gasto fora do padrão histórico (quando houver >= 3 despesas)
      final listaDespesas = gerenciador.filtrarPorTipo(
        TipoMovimentacao.despesa,
      );
      if (listaDespesas.length >= 3) {
        final media = gerenciador.mediaDespesas;
        for (final desp in listaDespesas) {
          if (desp.valor > media * 2.0) {
            alertas.add(
              'Gasto fora do padrão: "${desp.descricao}" '
              '(${FormatadorMonetario.formatarReais(desp.valor)}) está acima de 2x '
              'a média histórica (${FormatadorMonetario.formatarReais(media)}).',
            );
          }
        }
      }

      // Alerta de despesas recorrentes registradas
      final recorrentes = listaDespesas.where((mov) => mov.recorrente).toList();
      if (recorrentes.isNotEmpty) {
        final totalRecorrente = recorrentes.fold<double>(
          0.0,
          (soma, m) => soma + m.valor,
        );
        recomendacoes.add(
          'Despesas recorrentes identificadas: ${recorrentes.length} registro(s) '
          'somando ${FormatadorMonetario.formatarReais(totalRecorrente)}.',
        );
      }
    }

    // Radar de tetos de gastos por categoria definidos em Metas
    var algumTetoEstourado = false;
    for (final meta in gerenciador.metas) {
      if (meta.tipo == TipoMeta.limiteCategoria && meta.categoriaAlvo != null) {
        final gastoCat = _gastoNaCategoria(categorias, meta.categoriaAlvo!);
        final perc = meta.calcularPercentual(gastoCat);
        if (gastoCat > meta.valorAlvo) {
          algumTetoEstourado = true;
          alertas.add(
            'Teto ultrapassado em ${meta.categoriaAlvo}: '
            '${FormatadorMonetario.formatarReais(gastoCat)} / '
            '${FormatadorMonetario.formatarReais(meta.valorAlvo)} '
            '(${FormatadorMonetario.formatarPercentual(perc)}).',
          );
        } else if (perc >= 80.0) {
          alertas.add(
            'Teto de ${meta.categoriaAlvo} próximo do limite '
            '(${FormatadorMonetario.formatarPercentual(perc)} utilizado).',
          );
        }
      }
    }

    final score = _calcularScore(
      gerenciador: gerenciador,
      taxaEconomia: taxaEconomia,
      comprometimento: comprometimento,
      algumTetoEstourado: algumTetoEstourado,
    );

    final conquistas = _avaliarConquistas(
      gerenciador: gerenciador,
      taxaEconomia: taxaEconomia,
      algumTetoEstourado: algumTetoEstourado,
    );

    return DiagnosticoFinanceiro(
      scoreSaude: score,
      classificacaoScore: _classificarScore(score),
      taxaEconomia: taxaEconomia,
      comprometimentoReceita: comprometimento,
      alertas: alertas,
      recomendacoes: recomendacoes,
      conquistas: conquistas,
      comparacaoMensal: mensal,
    );
  }

  /// Agrupa movimentações por mês/ano em ordem cronológica.
  static List<ResumoMensal> calcularComparacaoMensal(
    List<Movimentacao> movimentacoes,
  ) {
    final mapa = <String, ({int ano, int mes, int recCent, int despCent})>{};

    for (final mov in movimentacoes) {
      final chave =
          '${mov.data.year}-${mov.data.month.toString().padLeft(2, '0')}';
      final atual =
          mapa[chave] ??
          (ano: mov.data.year, mes: mov.data.month, recCent: 0, despCent: 0);

      if (mov.tipo == TipoMovimentacao.receita) {
        mapa[chave] = (
          ano: atual.ano,
          mes: atual.mes,
          recCent: atual.recCent + mov.valorEmCentavos,
          despCent: atual.despCent,
        );
      } else {
        mapa[chave] = (
          ano: atual.ano,
          mes: atual.mes,
          recCent: atual.recCent,
          despCent: atual.despCent + mov.valorEmCentavos,
        );
      }
    }

    final chavesOrdenadas = mapa.keys.toList()..sort();
    return [
      for (final chave in chavesOrdenadas)
        ResumoMensal(
          ano: mapa[chave]!.ano,
          mes: mapa[chave]!.mes,
          receitas: mapa[chave]!.recCent / 100.0,
          despesas: mapa[chave]!.despCent / 100.0,
        ),
    ];
  }

  static double _gastoNaCategoria(Map<String, double> categorias, String alvo) {
    final norm = alvo.trim().toLowerCase();
    for (final entry in categorias.entries) {
      if (entry.key.toLowerCase() == norm) {
        return entry.value;
      }
    }
    return 0.0;
  }

  static int _calcularScore({
    required GerenciadorFinanceiro gerenciador,
    required double taxaEconomia,
    required double comprometimento,
    required bool algumTetoEstourado,
  }) {
    if (gerenciador.quantidadeMovimentacoes == 0) return 0;

    var pontos = 40;

    if (gerenciador.saldoDisponivel > 0) {
      pontos += 20;
    } else if (gerenciador.saldoDisponivel < 0) {
      pontos -= 20;
    }

    if (gerenciador.totalReceitas > 0) {
      if (taxaEconomia >= 20) {
        pontos += 25;
      } else if (taxaEconomia >= 10) {
        pontos += 15;
      } else if (comprometimento < 100) {
        pontos += 5;
      }
    }

    if (gerenciador.metas.isNotEmpty) {
      pontos += algumTetoEstourado ? 0 : 15;
    } else if (gerenciador.totalDespesas > 0 && comprometimento <= 75) {
      pontos += 10;
    }

    return pontos.clamp(0, 100);
  }

  static String _classificarScore(int score) {
    if (score >= 80) return 'Excelente';
    if (score >= 60) return 'Saudável';
    if (score >= 40) return 'Atenção';
    if (score > 0) return 'Crítico';
    return 'Sem dados';
  }

  static List<ConquistaFinanceira> _avaliarConquistas({
    required GerenciadorFinanceiro gerenciador,
    required double taxaEconomia,
    required bool algumTetoEstourado,
  }) {
    final metaEconomiaAtingida = gerenciador.metas.any(
      (m) => m.tipo == TipoMeta.economia && m.valorAtual >= m.valorAlvo,
    );

    return [
      ConquistaFinanceira(
        titulo: 'Primeiro Passo',
        descricao: 'Cadastrou a primeira movimentação financeira.',
        desbloqueada: gerenciador.quantidadeMovimentacoes >= 1,
      ),
      ConquistaFinanceira(
        titulo: 'Organização Completa',
        descricao: 'Registrou 5 ou mais movimentações no gerenciador.',
        desbloqueada: gerenciador.quantidadeMovimentacoes >= 5,
      ),
      ConquistaFinanceira(
        titulo: 'Saldo no Azul',
        descricao: 'Manteve o saldo disponível positivo.',
        desbloqueada: gerenciador.saldoDisponivel > 0,
      ),
      ConquistaFinanceira(
        titulo: 'Poupador Inteligente',
        descricao: 'Alcançou taxa de economia igual ou superior a 20%.',
        desbloqueada: gerenciador.totalReceitas > 0 && taxaEconomia >= 20.0,
      ),
      ConquistaFinanceira(
        titulo: 'Mestre das Metas',
        descricao: 'Atingiu 100% de uma meta de economia.',
        desbloqueada: metaEconomiaAtingida,
      ),
      ConquistaFinanceira(
        titulo: 'Controle de Ferro',
        descricao: 'Definiu teto de gastos e manteve todas as categorias dentro do limite.',
        desbloqueada:
            gerenciador.metas.any((m) => m.tipo == TipoMeta.limiteCategoria) &&
            !algumTetoEstourado,
      ),
    ];
  }
}
