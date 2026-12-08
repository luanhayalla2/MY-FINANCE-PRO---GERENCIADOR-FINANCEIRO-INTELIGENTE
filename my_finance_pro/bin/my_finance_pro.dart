import 'package:my_finance_pro/cli/menu_cli.dart';
import 'package:my_finance_pro/services/gerenciador_financeiro.dart';
import 'package:my_finance_pro/utils/animacoes_terminal.dart';
import 'package:my_finance_pro/utils/cores_terminal.dart';

/// Ponto de entrada principal da aplicação CLI MY FINANCE PRO.
Future<void> main(List<String> arguments) async {
  if (arguments.contains('--sem-animacoes')) {
    AnimacoesTerminal.definirAnimacoesAtivas(false);
  }
  if (arguments.contains('--sem-cores')) {
    CoresTerminal.definirCoresAtivas(false);
  }
  if (arguments.contains('--compacto')) {
    CoresTerminal.definirModoCompacto(true);
  }

  final gerenciador = GerenciadorFinanceiro();
  final cli = MenuCli(gerenciador);
  await cli.iniciar();
}
