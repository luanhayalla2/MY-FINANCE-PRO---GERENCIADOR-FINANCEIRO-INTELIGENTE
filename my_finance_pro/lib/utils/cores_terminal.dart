import 'dart:io';

/// Temas visuais configuráveis para a interface CLI do MY FINANCE PRO.
enum TemaVisual {
  corporativoAzul('Corporativo Azul (Padrão)'),
  esmeraldaExecutivo('Esmeralda Executivo'),
  altoContraste('Alto Contraste');

  final String nome;
  const TemaVisual(this.nome);
}

/// Códigos de cores ANSI, identidade visual, acessibilidade e temas para o terminal.
class CoresTerminal {
  static const String reset = '\x1B[0m';
  static const String negrito = '\x1B[1m';
  static const String fraco = '\x1B[2m';

  /// Azul-marinho para identidade institucional do sistema.
  static const String azulPrincipal = '\x1B[34m';
  static const String azulDestaque = '\x1B[1;34m';

  /// Verde para receitas, economia e sucesso.
  static const String verde = '\x1B[32m';
  static const String verdeDestaque = '\x1B[1;32m';

  /// Vermelho para despesas, erros e alertas críticos.
  static const String vermelho = '\x1B[31m';
  static const String vermelhoDestaque = '\x1B[1;31m';

  /// Amarelo para avisos e recomendações.
  static const String amarelo = '\x1B[33m';
  static const String amareloDestaque = '\x1B[1;33m';

  /// Ciano para processamento e informações.
  static const String ciano = '\x1B[36m';
  static const String cianoDestaque = '\x1B[1;36m';

  static const String branco = '\x1B[37m';
  static const String brancoNegrito = '\x1B[1;37m';

  static TemaVisual _temaAtual = TemaVisual.corporativoAzul;
  static bool _coresAtivas = _detectarSuporteAnsi();
  static bool _modoCompacto = false;

  static bool _detectarSuporteAnsi() {
    try {
      return stdout.supportsAnsiEscapes;
    } catch (_) {
      return true;
    }
  }

  /// Retorna o tema visual atualmente ativo.
  static TemaVisual get temaAtual => _temaAtual;

  /// Indica se as cores ANSI estão habilitadas.
  static bool get coresAtivas => _coresAtivas;

  /// Indica se o modo compacto de exibição está ativo.
  static bool get modoCompacto => _modoCompacto;

  /// Altera o tema visual ativo da aplicação.
  static void definirTema(TemaVisual tema) {
    _temaAtual = tema;
  }

  /// Ativa ou desativa a emissão de códigos ANSI de cor.
  static void definirCoresAtivas(bool ativo) {
    _coresAtivas = ativo;
  }

  /// Ativa ou desativa o modo compacto de interface.
  static void definirModoCompacto(bool compacto) {
    _modoCompacto = compacto;
  }

  /// Cor primária de bordas e identidade conforme o tema ativo.
  static String get primaria {
    switch (_temaAtual) {
      case TemaVisual.corporativoAzul:
        return azulPrincipal;
      case TemaVisual.esmeraldaExecutivo:
        return verde;
      case TemaVisual.altoContraste:
        return brancoNegrito;
    }
  }

  /// Cor de títulos e destaques conforme o tema ativo.
  static String get destaque {
    switch (_temaAtual) {
      case TemaVisual.corporativoAzul:
        return azulDestaque;
      case TemaVisual.esmeraldaExecutivo:
        return verdeDestaque;
      case TemaVisual.altoContraste:
        return cianoDestaque;
    }
  }

  /// Cor de informações secundárias conforme o tema ativo.
  static String get info {
    switch (_temaAtual) {
      case TemaVisual.corporativoAzul:
        return ciano;
      case TemaVisual.esmeraldaExecutivo:
        return cianoDestaque;
      case TemaVisual.altoContraste:
        return branco;
    }
  }

  /// Logotipo ASCII exclusivo com as iniciais MFP.
  static const List<String> logotipoMfp = [
    r'  __  __ _____ ____  ',
    r' |  \/  |  ___|  _ \ ',
    r' | |\/| | |_  | |_) |',
    r' | |  | |  _| |  __/ ',
    r' |_|  |_|_|   |_|    ',
  ];

  /// Envolve [texto] com o código ANSI informado caso [coresAtivas] seja `true`.
  static String colorir(String texto, String cor) {
    if (!_coresAtivas) return texto;
    return '$cor$texto$reset';
  }
}
