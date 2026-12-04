import 'dart:io';

import 'package:my_finance_pro/models/meta_financeira.dart';
import 'package:my_finance_pro/models/movimentacao.dart';
import 'package:my_finance_pro/services/analisador_inteligente.dart';
import 'package:my_finance_pro/services/exportador_relatorio.dart';
import 'package:my_finance_pro/services/gerenciador_financeiro.dart';
import 'package:my_finance_pro/utils/animacoes_terminal.dart';
import 'package:my_finance_pro/utils/cores_terminal.dart';
import 'package:test/test.dart';

void main() {
  group('Enterprise Upgrade — Temas e Animações', () {
    tearDown(() {
      CoresTerminal.definirTema(TemaVisual.corporativoAzul);
      AnimacoesTerminal.definirAnimacoesAtivas(true);
    });

    test('Deve alternar temas visuais corretamente', () {
      expect(CoresTerminal.temaAtual, equals(TemaVisual.corporativoAzul));
      expect(CoresTerminal.primaria, equals(CoresTerminal.azulPrincipal));

      CoresTerminal.definirTema(TemaVisual.esmeraldaExecutivo);
      expect(CoresTerminal.temaAtual, equals(TemaVisual.esmeraldaExecutivo));
      expect(CoresTerminal.primaria, equals(CoresTerminal.verde));

      CoresTerminal.definirTema(TemaVisual.altoContraste);
      expect(CoresTerminal.temaAtual, equals(TemaVisual.altoContraste));
      expect(CoresTerminal.primaria, equals(CoresTerminal.brancoNegrito));
    });

    test('Deve executar animações sem bloquear quando desativadas', () async {
      AnimacoesTerminal.definirAnimacoesAtivas(false);
      expect(AnimacoesTerminal.animacoesAtivas, isFalse);

      await AnimacoesTerminal.iniciarSistema();
      final valor = await AnimacoesTerminal.mostrarCarregamento<int>(
        'Testando carregamento',
        tarefa: () async => 42,
      );
      expect(valor, equals(42));

      await AnimacoesTerminal.mostrarBarraProgresso('Progresso');
      await AnimacoesTerminal.animarAnaliseFinanceira(totalRegistros: 3);
      await AnimacoesTerminal.encerrarSistema();
    });
  });

  group('Enterprise Upgrade — Metas, Histórico e MY FINANCE AI', () {
    late GerenciadorFinanceiro gerenciador;

    setUp(() {
      gerenciador = GerenciadorFinanceiro();
    });

    test('Deve cadastrar, atualizar e remover metas financeiras', () {
      final metaEco = gerenciador.cadastrarMeta(
        titulo: 'Reserva de emergência',
        tipo: TipoMeta.economia,
        valorAlvo: 5000.00,
        valorAtual: 1000.00,
      );
      expect(metaEco.id, equals(1));
      expect(metaEco.calcularPercentual(), equals(20.0));

      gerenciador.atualizarProgressoMeta(
        id: metaEco.id,
        novoValorAtual: 5000.0,
      );
      expect(metaEco.calcularPercentual(), equals(100.0));

      final metaTeto = gerenciador.cadastrarMeta(
        titulo: 'Limite Alimentação',
        tipo: TipoMeta.limiteCategoria,
        valorAlvo: 600.00,
        categoriaAlvo: 'Alimentação',
      );
      expect(metaTeto.categoriaAlvo, equals('Alimentação'));

      gerenciador.removerMeta(metaEco.id);
      expect(gerenciador.metas.length, equals(1));
    });

    test('Deve registrar histórico automático das operações', () {
      final mov = gerenciador.cadastrarMovimentacao(
        descricao: 'Salário',
        valor: 3000.0,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      );
      gerenciador.editarMovimentacao(id: mov.id, valor: 3200.0);
      gerenciador.excluirMovimentacao(mov.id);

      expect(gerenciador.historicoOperacoes.length, equals(3));
      expect(gerenciador.historicoOperacoes[0].acao, equals('CADASTRO'));
      expect(gerenciador.historicoOperacoes[1].acao, equals('EDICAO'));
      expect(gerenciador.historicoOperacoes[2].acao, equals('EXCLUSAO'));
    });

    test('MY FINANCE AI deve calcular score, alertas de teto, comparação mensal e conquistas', () {
      gerenciador.cadastrarMovimentacao(
        descricao: 'Salário Jan',
        valor: 4000.0,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
        data: DateTime(2026, 1, 5),
      );
      gerenciador.cadastrarMovimentacao(
        descricao: 'Mercado Jan',
        valor: 900.0,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
        data: DateTime(2026, 1, 10),
      );
      gerenciador.cadastrarMovimentacao(
        descricao: 'Salário Fev',
        valor: 4000.0,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
        data: DateTime(2026, 2, 5),
      );
      gerenciador.cadastrarMeta(
        titulo: 'Teto Alimentação',
        tipo: TipoMeta.limiteCategoria,
        valorAlvo: 700.0,
        categoriaAlvo: 'Alimentação',
      );

      final diag = AnalisadorInteligente.analisar(gerenciador);

      expect(diag.scoreSaude, greaterThan(0));
      expect(diag.taxaEconomia, greaterThan(20.0));
      expect(diag.comparacaoMensal.length, equals(2));
      expect(diag.comparacaoMensal[0].rotulo, equals('01/2026'));
      expect(diag.comparacaoMensal[1].rotulo, equals('02/2026'));
      expect(diag.alertas.any((a) => a.contains('Teto ultrapassado')), isTrue);
      expect(
        diag.conquistas.any(
          (c) => c.titulo == 'Poupador Inteligente' && c.desbloqueada,
        ),
        isTrue,
      );
    });

    test('Deve exportar relatórios em TXT e CSV corretamente', () async {
      gerenciador.carregarDadosDemonstrativos();

      final txt = ExportadorRelatorio.gerarConteudoTxt(gerenciador);
      expect(txt, contains('MY FINANCE PRO'));
      expect(txt, contains('Score de Saúde:'));

      final csv = ExportadorRelatorio.gerarConteudoCsv(gerenciador);
      expect(csv, startsWith('ID;DATA;TIPO;CATEGORIA;DESCRICAO;VALOR'));

      final tempDir = await Directory.systemTemp.createTemp('mfp_export_test_');
      try {
        final caminhoTxt = await ExportadorRelatorio.exportar(
          gerenciador: gerenciador,
          formato: 'txt',
          diretorioDestino: tempDir.path,
        );
        expect(await File(caminhoTxt).exists(), isTrue);
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });
  });
}
