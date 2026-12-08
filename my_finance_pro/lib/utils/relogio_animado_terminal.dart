import 'dart:io';

import 'animacoes_terminal.dart';
import 'cores_terminal.dart';

/// Relógio digital animado de padrão empresarial para o MY FINANCE PRO.
class RelogioAnimadoTerminal {
  static const List<String> _diasSemana = [
    'SEGUNDA-FEIRA',
    'TERÇA-FEIRA',
    'QUARTA-FEIRA',
    'QUINTA-FEIRA',
    'SEXTA-FEIRA',
    'SÁBADO',
    'DOMINGO',
  ];

  static const List<String> _meses = [
    'JANEIRO',
    'FEVEREIRO',
    'MARÇO',
    'ABRIL',
    'MAIO',
    'JUNHO',
    'JULHO',
    'AGOSTO',
    'SETEMBRO',
    'OUTUBRO',
    'NOVEMBRO',
    'DEZEMBRO',
  ];

  /// Dígitos grandes em estilo 3x3 para exibição do horário em painel.
  static const Map<String, List<String>> _digitosGrandes = {
    '0': ['┌─┐', '│ │', '└─┘'],
    '1': [' ┐ ', ' │ ', ' ┴ '],
    '2': ['┌─┐', '┌─┘', '└─┘'],
    '3': ['┌─┐', ' ─┤', '└─┘'],
    '4': ['┬ ┬', '└─┤', '  ┴'],
    '5': ['┌─┐', '└─┐', '└─┘'],
    '6': ['┌─┐', '├─┐', '└─┘'],
    '7': ['┌─┐', '  │', '  ┴'],
    '8': ['┌─┐', '├─┤', '└─┘'],
    '9': ['┌─┐', '└─┤', '└─┘'],
    ':': ['   ', ' ● ', ' ● '],
    ' ': ['   ', '   ', '   '],
  };

  static bool _emExecucao = false;
  static bool _animacoesAtivas = true;
  static int _linhasRenderizadas = 0;

  /// Indica se o relógio está em ciclo de atualização ativa.
  static bool get emExecucao => _emExecucao;

  /// Indica se as animações do relógio estão habilitadas.
  static bool get animacoesAtivas =>
      _animacoesAtivas && AnimacoesTerminal.animacoesAtivas;

  /// Habilita ou desabilita as animações específicas do relógio.
  static void definirAnimacoesAtivas(bool ativo) {
    _animacoesAtivas = ativo;
  }

  /// Formata [dataHora] no padrão `HH:mm:ss` (ou com espaço piscante quando [mostrarDoisPontos] for `false`).
  static String formatarHora(
    DateTime dataHora, {
    bool mostrarDoisPontos = true,
  }) {
    final h = dataHora.hour.toString().padLeft(2, '0');
    final m = dataHora.minute.toString().padLeft(2, '0');
    final s = dataHora.second.toString().padLeft(2, '0');
    final sep = mostrarDoisPontos ? ':' : ' ';
    return '$h$sep$m$sep$s';
  }

  /// Formata a data completa em português (ex: `04 DE DEZEMBRO DE 2026`).
  static String formatarData(DateTime dataHora) {
    final dia = dataHora.day.toString().padLeft(2, '0');
    final mes = _meses[dataHora.month - 1];
    final ano = dataHora.year.toString().padLeft(4, '0');
    return '$dia DE $mes DE $ano';
  }

  /// Retorna o dia da semana em português em maiúsculas (ex: `SEXTA-FEIRA`).
  static String obterDiaDaSemana(DateTime dataHora) {
    return _diasSemana[dataHora.weekday - 1];
  }

  /// Inicia o painel do relógio digital com efeito de inicialização e atualização
  /// controlada por [ciclos] (em passos de 500ms), encerrando automaticamente ao final.
  static Future<void> iniciarRelogio({int ciclos = 6}) async {
    if (_emExecucao) return;
    _emExecucao = true;

    try {
      if (!animacoesAtivas || !CoresTerminal.coresAtivas) {
        atualizarRelogio(agora: DateTime.now());
        return;
      }

      // Efeito de inicialização com brilho no cabeçalho
      print(
        CoresTerminal.colorir(
          '  Sincronizando relógio oficial MFP • ENTERPRISE...',
          CoresTerminal.cianoDestaque,
        ),
      );
      await Future.delayed(const Duration(milliseconds: 140));

      final passos = ciclos.clamp(1, 30);
      for (var i = 0; i < passos && _emExecucao; i++) {
        final piscar = i.isOdd;
        atualizarRelogio(
          agora: DateTime.now(),
          piscar: piscar,
          sobrescrever: i > 0,
        );
        if (i < passos - 1 && _emExecucao) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
    } finally {
      _emExecucao = false;
      _linhasRenderizadas = 0;
    }
  }

  /// Renderiza o painel completo do relógio no terminal.
  ///
  /// Quando [sobrescrever] for `true` e ANSI estiver ativo, reposiciona o cursor
  /// para atualizar o mesmo bloco sem poluir o histórico do terminal.
  static void atualizarRelogio({
    DateTime? agora,
    bool piscar = false,
    bool sobrescrever = false,
  }) {
    final instante = agora ?? DateTime.now();
    final horaTexto = formatarHora(instante, mostrarDoisPontos: !piscar);
    final dataCompleta =
        '${obterDiaDaSemana(instante)} • ${formatarData(instante)}';
    final barraSegundos = _construirBarraSegundos(instante.second);

    if (sobrescrever && _linhasRenderizadas > 0 && CoresTerminal.coresAtivas) {
      stdout.write('\x1B[${_linhasRenderizadas}A');
    }

    final linhas = <String>[];
    final usarAnsi = CoresTerminal.coresAtivas;
    final fundoAzul = usarAnsi ? '\x1B[44m' : '';
    final reset = usarAnsi ? CoresTerminal.reset : '';

    String montarLinha(String texto, String corTexto) {
      if (!usarAnsi) return texto;
      return '$fundoAzul$corTexto$texto$reset';
    }

    linhas.add(
      montarLinha(
        '┌──────────────────────────────────────────────────────────┐',
        CoresTerminal.brancoNegrito,
      ),
    );
    linhas.add(
      montarLinha(
        '│  MFP • ENTERPRISE                        SISTEMA ONLINE  │',
        CoresTerminal.brancoNegrito,
      ),
    );
    linhas.add(
      montarLinha(
        '│  HORÁRIO OFICIAL DO SISTEMA                              │',
        CoresTerminal.ciano,
      ),
    );

    if (!CoresTerminal.modoCompacto) {
      final grandes = _renderizarDigitosGrandes(horaTexto);
      for (final linhaGrande in grandes) {
        final conteudo = '  $linhaGrande'.padRight(58);
        linhas.add(montarLinha('│$conteudo│', CoresTerminal.cianoDestaque));
      }
    } else {
      final linhaHora = '  $horaTexto'.padRight(58);
      linhas.add(montarLinha('│$linhaHora│', CoresTerminal.cianoDestaque));
    }

    final linhaData = '  $dataCompleta'.padRight(58);
    linhas.add(montarLinha('│$linhaData│', CoresTerminal.brancoNegrito));
    final linhaBarra =
        '  SEG: $barraSegundos ${instante.second.toString().padLeft(2, '0')}s'
            .padRight(58);
    linhas.add(montarLinha('│$linhaBarra│', CoresTerminal.ciano));
    final statusTexto = animacoesAtivas
        ? '  ● TEMPO REAL   ● ATUALIZAÇÃO ATIVA'
        : '  ● MODO ESTÁTICO';
    linhas.add(
      montarLinha('│${statusTexto.padRight(58)}│', CoresTerminal.verdeDestaque),
    );
    linhas.add(
      montarLinha(
        '└──────────────────────────────────────────────────────────┘',
        CoresTerminal.brancoNegrito,
      ),
    );

    for (final linha in linhas) {
      if (CoresTerminal.coresAtivas) {
        stdout.writeln('\x1B[2K$linha');
      } else {
        stdout.writeln(linha);
      }
    }
    _linhasRenderizadas = linhas.length;
  }

  /// Exibe uma faixa compacta e alinhada do relógio para o cabeçalho do menu.
  static void exibirCabecalhoRelogio({DateTime? agora}) {
    final instante = agora ?? DateTime.now();
    final hora = formatarHora(instante);
    final dia = obterDiaDaSemana(instante);
    final data = formatarData(instante);
    final indicador = animacoesAtivas ? '● TEMPO REAL' : '● ESTÁTICO';

    print(
      '${CoresTerminal.colorir('MFP • ENTERPRISE', CoresTerminal.destaque)} | '
      '${CoresTerminal.colorir(hora, CoresTerminal.cianoDestaque)} | '
      '${CoresTerminal.colorir('$dia • $data', CoresTerminal.branco)} | '
      '${CoresTerminal.colorir(indicador, CoresTerminal.verdeDestaque)}',
    );
  }

  /// Interrompe imediatamente qualquer atualização ativa do relógio.
  static void pararRelogio() {
    _emExecucao = false;
    _linhasRenderizadas = 0;
  }

  static List<String> _renderizarDigitosGrandes(String horaTexto) {
    final l1 = StringBuffer();
    final l2 = StringBuffer();
    final l3 = StringBuffer();

    for (var i = 0; i < horaTexto.length; i++) {
      final char = horaTexto[i];
      final desenho = _digitosGrandes[char] ?? _digitosGrandes[' ']!;
      l1.write('${desenho[0]} ');
      l2.write('${desenho[1]} ');
      l3.write('${desenho[2]} ');
    }

    return [l1.toString(), l2.toString(), l3.toString()];
  }

  static String _construirBarraSegundos(int segundo) {
    const largura = 20;
    final preenchidos = ((segundo / 59.0) * largura).round().clamp(0, largura);
    final charCheio = CoresTerminal.modoCompacto ? '#' : '█';
    final charVazio = CoresTerminal.modoCompacto ? '-' : '░';
    return '[${charCheio * preenchidos}${charVazio * (largura - preenchidos)}]';
  }
}
