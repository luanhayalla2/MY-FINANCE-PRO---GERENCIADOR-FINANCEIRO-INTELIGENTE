import 'package:my_finance_pro/cli/menu_cli.dart';
import 'package:my_finance_pro/services/gerenciador_financeiro.dart';

/// Ponto de entrada principal da aplicação CLI MY FINANCE PRO.
Future<void> main(List<String> arguments) async {
  final gerenciador = GerenciadorFinanceiro();
  final cli = MenuCli(gerenciador);
  await cli.iniciar();
}
