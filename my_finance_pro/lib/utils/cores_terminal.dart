/// Códigos de cores ANSI e estilos para a interface de terminal do MY FINANCE PRO.
class CoresTerminal {
  static const String reset = '\x1B[0m';
  static const String negrito = '\x1B[1m';
  static const String fraco = '\x1B[2m';

  /// Azul escuro para identidade principal do sistema.
  static const String azulPrincipal = '\x1B[34m';
  static const String azulDestaque = '\x1B[1;34m';

  /// Verde para receitas e indicadores positivos.
  static const String verde = '\x1B[32m';
  static const String verdeDestaque = '\x1B[1;32m';

  /// Vermelho para despesas e alertas críticos.
  static const String vermelho = '\x1B[31m';
  static const String vermelhoDestaque = '\x1B[1;31m';

  /// Amarelo para alertas e avisos.
  static const String amarelo = '\x1B[33m';
  static const String amareloDestaque = '\x1B[1;33m';

  /// Ciano para informações e rótulos auxiliares.
  static const String ciano = '\x1B[36m';
  static const String cianoDestaque = '\x1B[1;36m';

  static const String brancoNegrito = '\x1B[1;37m';

  /// Envolve [texto] com o código ANSI informado e restaura ao final.
  static String colorir(String texto, String cor) {
    return '$cor$texto$reset';
  }
}
