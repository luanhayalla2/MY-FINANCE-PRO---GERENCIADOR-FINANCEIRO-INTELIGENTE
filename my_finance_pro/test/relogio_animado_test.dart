import 'package:my_finance_pro/utils/animacoes_terminal.dart';
import 'package:my_finance_pro/utils/cores_terminal.dart';
import 'package:my_finance_pro/utils/relogio_animado_terminal.dart';
import 'package:test/test.dart';

void main() {
  group('RelogioAnimadoTerminal', () {
    tearDown(() {
      RelogioAnimadoTerminal.pararRelogio();
      RelogioAnimadoTerminal.definirAnimacoesAtivas(true);
      AnimacoesTerminal.definirAnimacoesAtivas(true);
      CoresTerminal.definirCoresAtivas(true);
      CoresTerminal.definirModoCompacto(false);
    });

    test('Deve formatar horário HH:mm:ss com e sem dois-pontos piscando', () {
      final data = DateTime(2026, 12, 4, 18, 53, 42);
      expect(RelogioAnimadoTerminal.formatarHora(data), equals('18:53:42'));
      expect(
        RelogioAnimadoTerminal.formatarHora(data, mostrarDoisPontos: false),
        equals('18 53 42'),
      );

      final madrugada = DateTime(2026, 1, 5, 7, 4, 9);
      expect(
        RelogioAnimadoTerminal.formatarHora(madrugada),
        equals('07:04:09'),
      );
    });

    test('Deve formatar a data completa em português', () {
      final data = DateTime(2026, 12, 4, 18, 53, 42);
      expect(
        RelogioAnimadoTerminal.formatarData(data),
        equals('04 DE DEZEMBRO DE 2026'),
      );
    });

    test('Deve obter o dia da semana em português', () {
      final sexta = DateTime(2026, 12, 4);
      final domingo = DateTime(2026, 12, 6);
      expect(
        RelogioAnimadoTerminal.obterDiaDaSemana(sexta),
        equals('SEXTA-FEIRA'),
      );
      expect(
        RelogioAnimadoTerminal.obterDiaDaSemana(domingo),
        equals('DOMINGO'),
      );
    });

    test(
      'Deve permitir ativar, desativar e encerrar o relógio corretamente',
      () async {
        RelogioAnimadoTerminal.definirAnimacoesAtivas(false);
        expect(RelogioAnimadoTerminal.animacoesAtivas, isFalse);

        // Em modo desativado deve exibir de forma estática sem travar
        await RelogioAnimadoTerminal.iniciarRelogio(ciclos: 3);
        expect(RelogioAnimadoTerminal.emExecucao, isFalse);

        RelogioAnimadoTerminal.definirAnimacoesAtivas(true);
        CoresTerminal.definirCoresAtivas(false);
        RelogioAnimadoTerminal.atualizarRelogio(
          agora: DateTime(2026, 12, 4, 18, 53, 42),
        );
        RelogioAnimadoTerminal.exibirCabecalhoRelogio(
          agora: DateTime(2026, 12, 4, 18, 53, 42),
        );

        RelogioAnimadoTerminal.pararRelogio();
        expect(RelogioAnimadoTerminal.emExecucao, isFalse);
      },
    );
  });
}
