import '../models/meta_financeira.dart';
import '../utils/formatador_monetario.dart';
import 'analisador_inteligente.dart';
import 'gerenciador_financeiro.dart';

/// Severidade de um alerta emitido pelo Radar Financeiro.
enum SeveridadeAlerta {
  critico('CRÍTICO'),
  atencao('ATENÇÃO'),
  info('INFO');

  final String rotulo;
  const SeveridadeAlerta(this.rotulo);
}

/// Representa uma notificação ou alerta detectado pelo Radar Financeiro.
class NotificacaoRadar {
  final SeveridadeAlerta severidade;
  final String titulo;
  final String mensagem;

  const NotificacaoRadar({
    required this.severidade,
    required this.titulo,
    required this.mensagem,
  });
}

/// Radar Financeiro para detecção contínua de limites, anomalias e metas.
class RadarFinanceiro {
  /// Executa a varredura completa e retorna a lista de notificações ativas.
  static List<NotificacaoRadar> escanear(GerenciadorFinanceiro gerenciador) {
    final notificacoes = <NotificacaoRadar>[];
    final receitas = gerenciador.totalReceitas;
    final despesas = gerenciador.totalDespesas;
    final saldo = gerenciador.saldoDisponivel;
    final categorias = gerenciador.agruparDespesasPorCategoria();

    // 1. Saldo negativo
    if (saldo < 0) {
      notificacoes.add(
        NotificacaoRadar(
          severidade: SeveridadeAlerta.critico,
          titulo: 'Saldo Negativo',
          mensagem:
              'Seu saldo atual está negativo em '
              '${FormatadorMonetario.formatarReais(saldo)}.',
        ),
      );
    }

    // 2. Receitas insuficientes para cobrir despesas
    if (despesas > 0 && receitas < despesas) {
      final deficit = despesas - receitas;
      notificacoes.add(
        NotificacaoRadar(
          severidade: SeveridadeAlerta.critico,
          titulo: 'Receitas Insuficientes',
          mensagem:
              'As despesas superam as receitas em '
              '${FormatadorMonetario.formatarReais(deficit)}.',
        ),
      );
    }

    // 3. Limite global de despesas definido pelo usuário
    final limiteGlobal = gerenciador.limiteDespesasGlobal;
    if (limiteGlobal != null && despesas > limiteGlobal) {
      notificacoes.add(
        NotificacaoRadar(
          severidade: SeveridadeAlerta.critico,
          titulo: 'Limite Global Ultrapassado',
          mensagem:
              'Despesas totais (${FormatadorMonetario.formatarReais(despesas)}) '
              'ultrapassaram o teto configurado de '
              '${FormatadorMonetario.formatarReais(limiteGlobal)}.',
        ),
      );
    } else if (limiteGlobal != null &&
        limiteGlobal > 0 &&
        (despesas / limiteGlobal) >= 0.85) {
      final perc = (despesas / limiteGlobal) * 100.0;
      notificacoes.add(
        NotificacaoRadar(
          severidade: SeveridadeAlerta.atencao,
          titulo: 'Próximo do Limite Global',
          mensagem:
              'Você já utilizou ${FormatadorMonetario.formatarPercentual(perc)} '
              'do teto global de despesas.',
        ),
      );
    }

    // 4. Metas de teto por categoria e metas de economia próximas da conclusão
    for (final meta in gerenciador.metas) {
      if (meta.tipo == TipoMeta.limiteCategoria && meta.categoriaAlvo != null) {
        final gastoCat = _gastoCategoria(categorias, meta.categoriaAlvo!);
        final perc = meta.calcularPercentual(gastoCat);
        if (gastoCat > meta.valorAlvo) {
          notificacoes.add(
            NotificacaoRadar(
              severidade: SeveridadeAlerta.critico,
              titulo: 'Teto Estourado (${meta.categoriaAlvo})',
              mensagem:
                  'Gasto de ${FormatadorMonetario.formatarReais(gastoCat)} '
                  'superou o limite de ${FormatadorMonetario.formatarReais(meta.valorAlvo)}.',
            ),
          );
        } else if (perc >= 80.0) {
          notificacoes.add(
            NotificacaoRadar(
              severidade: SeveridadeAlerta.atencao,
              titulo: 'Categoria em Alerta (${meta.categoriaAlvo})',
              mensagem:
                  '${FormatadorMonetario.formatarPercentual(perc)} do limite '
                  'de ${meta.categoriaAlvo} já foi consumido.',
            ),
          );
        }
      } else if (meta.tipo == TipoMeta.economia) {
        final perc = meta.calcularPercentual();
        if (meta.concluida) {
          notificacoes.add(
            NotificacaoRadar(
              severidade: SeveridadeAlerta.info,
              titulo: 'Meta Concluída!',
              mensagem:
                  'A meta "${meta.titulo}" atingiu '
                  '${FormatadorMonetario.formatarPercentual(perc)}!',
            ),
          );
        } else if (perc >= 80.0) {
          notificacoes.add(
            NotificacaoRadar(
              severidade: SeveridadeAlerta.info,
              titulo: 'Meta Próxima de Ser Atingida',
              mensagem:
                  'Faltam apenas ${FormatadorMonetario.formatarReais(meta.valorFaltante)} '
                  'para concluir "${meta.titulo}".',
            ),
          );
        }
      }
    }

    // 5. Aumento de despesas entre períodos disponíveis
    final mensal = AnalisadorInteligente.calcularComparacaoMensal(
      gerenciador.movimentacoes,
    );
    if (mensal.length >= 2) {
      final anterior = mensal[mensal.length - 2];
      final atual = mensal.last;
      if (atual.despesas > anterior.despesas && anterior.despesas > 0) {
        final aumentoPerc =
            ((atual.despesas - anterior.despesas) / anterior.despesas) * 100.0;
        if (aumentoPerc >= 15.0) {
          notificacoes.add(
            NotificacaoRadar(
              severidade: SeveridadeAlerta.atencao,
              titulo: 'Crescimento de Despesas',
              mensagem:
                  'As despesas em ${atual.rotulo} subiram '
                  '${FormatadorMonetario.formatarPercentual(aumentoPerc)} '
                  'em relação a ${anterior.rotulo}.',
            ),
          );
        }
      }
    }

    return notificacoes;
  }

  static double _gastoCategoria(Map<String, double> categorias, String alvo) {
    final norm = alvo.trim().toLowerCase();
    for (final entry in categorias.entries) {
      if (entry.key.toLowerCase() == norm) return entry.value;
    }
    return 0.0;
  }
}
