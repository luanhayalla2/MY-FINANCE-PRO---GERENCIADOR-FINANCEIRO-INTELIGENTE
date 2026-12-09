import 'dart:convert';
import 'dart:io';

import 'package:my_finance_pro/models/meta_financeira.dart';
import 'package:my_finance_pro/models/movimentacao.dart';
import 'package:my_finance_pro/services/analisador_inteligente.dart';
import 'package:my_finance_pro/services/exportador_relatorio.dart';
import 'package:my_finance_pro/services/gerenciador_financeiro.dart';
import 'package:my_finance_pro/services/radar_financeiro.dart';
import 'package:my_finance_pro/utils/animacoes_terminal.dart';
import 'package:my_finance_pro/utils/cores_terminal.dart';
import 'package:test/test.dart';

void main() {
  group('Enterprise Upgrade — Temas e Animações', () {
    tearDown(() {
      CoresTerminal.definirTema(TemaVisual.corporativoAzul);
      CoresTerminal.definirCoresAtivas(true);
      CoresTerminal.definirModoCompacto(false);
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

    test('Deve exportar relatórios em TXT, CSV e PDF corretamente', () async {
      gerenciador.carregarDadosDemonstrativos();

      final txt = ExportadorRelatorio.gerarConteudoTxt(gerenciador);
      expect(txt, contains('MY FINANCE PRO'));
      expect(txt, contains('Score de Saúde:'));

      final csv = ExportadorRelatorio.gerarConteudoCsv(gerenciador);
      expect(csv, startsWith('ID;DATA;TIPO;CATEGORIA;DESCRICAO;VALOR'));

      final pdfExecBytes = ExportadorRelatorio.gerarBytesPdfExecutivo(
        gerenciador,
      );
      final pdfExecTexto = latin1.decode(pdfExecBytes);
      expect(pdfExecTexto, startsWith('%PDF-1.4'));
      expect(pdfExecTexto.trimRight(), endsWith('%%EOF'));

      final pdfMovBytes = ExportadorRelatorio.gerarBytesPdfMovimentacoes(
        gerenciador,
      );
      final pdfMovTexto = latin1.decode(pdfMovBytes);
      expect(pdfMovTexto, startsWith('%PDF-1.4'));
      expect(pdfMovTexto.trimRight(), endsWith('%%EOF'));

      final tempDir = await Directory.systemTemp.createTemp('mfp_export_test_');
      try {
        final caminhoTxt = await ExportadorRelatorio.exportar(
          gerenciador: gerenciador,
          formato: 'txt',
          diretorioDestino: tempDir.path,
        );
        expect(await File(caminhoTxt).exists(), isTrue);

        final caminhoPdfExec = await ExportadorRelatorio.exportar(
          gerenciador: gerenciador,
          formato: 'pdf',
          diretorioDestino: tempDir.path,
        );
        expect(caminhoPdfExec, endsWith('.pdf'));
        expect(await File(caminhoPdfExec).exists(), isTrue);

        final caminhoPdfMov = await ExportadorRelatorio.exportar(
          gerenciador: gerenciador,
          formato: 'pdf_movimentacoes',
          diretorioDestino: tempDir.path,
        );
        expect(caminhoPdfMov, endsWith('.pdf'));
        expect(await File(caminhoPdfMov).exists(), isTrue);
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    });

    test('Deve gerenciar contribuições em metas, Cofre de Economia e Radar Financeiro', () {
      final meta = gerenciador.cadastrarMeta(
        titulo: 'Notebook',
        tipo: TipoMeta.economia,
        valorAlvo: 4000.0,
        valorAtual: 3000.0,
      );
      expect(meta.valorFaltante, equals(1000.0));
      expect(meta.concluida, isFalse);

      gerenciador.contribuirParaMeta(id: meta.id, valorContribuicao: 500.0);
      expect(meta.valorAtual, equals(3500.0));
      expect(meta.valorFaltante, equals(500.0));

      // Cofre de Economia
      expect(gerenciador.depositarNoCofre(1200.0), equals(1200.0));
      expect(gerenciador.resgatarDoCofre(200.0), equals(1000.0));
      expect(() => gerenciador.resgatarDoCofre(5000.0), throwsStateError);

      // Radar Financeiro com limite global + meta próxima (87.5%)
      gerenciador.cadastrarMovimentacao(
        descricao: 'Compra',
        valor: 1500.0,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Compras',
      );
      gerenciador.definirLimiteDespesasGlobal(1000.0);

      final alertas = RadarFinanceiro.escanear(gerenciador);
      expect(
        alertas.any((a) => a.titulo.contains('Limite Global Ultrapassado')),
        isTrue,
      );
      expect(
        alertas.any((a) => a.titulo.contains('Meta Próxima de Ser Atingida')),
        isTrue,
      );
    });

    test(
      'MY FINANCE AI deve detectar gasto fora do padrão e despesas recorrentes',
      () {
        gerenciador.cadastrarMovimentacao(
          descricao: 'Assinatura Streaming',
          valor: 50.0,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Lazer',
          recorrente: true,
        );
        gerenciador.cadastrarMovimentacao(
          descricao: 'Lanche',
          valor: 50.0,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Alimentação',
        );
        gerenciador.cadastrarMovimentacao(
          descricao: 'Viagem Emergencial',
          valor: 1000.0,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Outros',
        );

        final diag = AnalisadorInteligente.analisar(gerenciador);
        expect(
          diag.alertas.any((a) => a.contains('Gasto fora do padrão')),
          isTrue,
        );
        expect(
          diag.recomendacoes.any(
            (r) => r.contains('Despesas recorrentes identificadas'),
          ),
          isTrue,
        );
      },
    );

    test('Deve desativar escapes ANSI quando coresAtivas for false', () {
      CoresTerminal.definirCoresAtivas(false);
      expect(
        CoresTerminal.colorir('Texto puro', CoresTerminal.verdeDestaque),
        equals('Texto puro'),
      );
    });
  });
}
