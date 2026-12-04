import 'dart:io';

import 'package:path/path.dart' as p;

import '../utils/formatador_monetario.dart';
import 'analisador_inteligente.dart';
import 'gerenciador_financeiro.dart';

/// Serviço responsável por gerar e exportar relatórios financeiros em TXT e CSV.
class ExportadorRelatorio {
  /// Gera o conteúdo textual completo do relatório financeiro.
  static String gerarConteudoTxt(GerenciadorFinanceiro gerenciador) {
    final buffer = StringBuffer();
    final analise = AnalisadorInteligente.analisar(gerenciador);

    buffer.writeln(
      '============================================================',
    );
    buffer.writeln('MY FINANCE PRO — RELATÓRIO FINANCEIRO EXECUTIVO');
    buffer.writeln(
      'Gerado em: ${FormatadorMonetario.formatarData(DateTime.now())}',
    );
    buffer.writeln(
      '============================================================',
    );
    buffer.writeln('');
    buffer.writeln('1. RESUMO FINANCEIRO');
    buffer.writeln(
      'Total de Receitas: ${FormatadorMonetario.formatarReais(gerenciador.totalReceitas)}',
    );
    buffer.writeln(
      'Total de Despesas: ${FormatadorMonetario.formatarReais(gerenciador.totalDespesas)}',
    );
    buffer.writeln(
      'Saldo Disponível:  ${FormatadorMonetario.formatarReais(gerenciador.saldoDisponivel)}',
    );
    buffer.writeln(
      'Score de Saúde:    ${analise.scoreSaude}/100 (${analise.classificacaoScore})',
    );
    buffer.writeln('');
    buffer.writeln('2. GASTOS POR CATEGORIA');
    final categorias = gerenciador.agruparDespesasPorCategoria();
    if (categorias.isEmpty) {
      buffer.writeln('Nenhuma despesa cadastrada.');
    } else {
      for (final entry in categorias.entries) {
        buffer.writeln(
          '- ${entry.key}: ${FormatadorMonetario.formatarReais(entry.value)}',
        );
      }
    }
    buffer.writeln('');
    buffer.writeln('3. MOVIMENTAÇÕES (${gerenciador.quantidadeMovimentacoes})');
    for (final mov in gerenciador.movimentacoes) {
      buffer.writeln(
        '#${mov.id} | ${FormatadorMonetario.formatarData(mov.data)} | '
        '${mov.tipo.rotulo} | ${mov.categoria} | ${mov.descricao} | '
        '${FormatadorMonetario.formatarReais(mov.valor)}',
      );
    }
    buffer.writeln('');
    buffer.writeln('4. ALERTAS E RECOMENDAÇÕES MY FINANCE AI');
    for (final alerta in analise.alertas) {
      buffer.writeln('- $alerta');
    }
    for (final rec in analise.recomendacoes) {
      buffer.writeln('- $rec');
    }

    return buffer.toString();
  }

  /// Gera o conteúdo CSV das movimentações cadastradas (separador `;`).
  static String gerarConteudoCsv(GerenciadorFinanceiro gerenciador) {
    final buffer = StringBuffer();
    buffer.writeln('ID;DATA;TIPO;CATEGORIA;DESCRICAO;VALOR');
    for (final mov in gerenciador.movimentacoes) {
      final descLimpa = mov.descricao.replaceAll(';', ',');
      final catLimpa = mov.categoria.replaceAll(';', ',');
      buffer.writeln(
        '${mov.id};${FormatadorMonetario.formatarData(mov.data)};'
        '${mov.tipo.rotulo};$catLimpa;$descLimpa;'
        '${mov.valor.toStringAsFixed(2)}',
      );
    }
    return buffer.toString();
  }

  /// Exporta um arquivo `.txt` ou `.csv` para [diretorioDestino] e retorna o caminho salvo.
  static Future<String> exportar({
    required GerenciadorFinanceiro gerenciador,
    required String formato,
    String diretorioDestino = 'relatorios_exportados',
  }) async {
    final formatoNorm = formato.trim().toLowerCase();
    if (formatoNorm != 'txt' && formatoNorm != 'csv') {
      throw ArgumentError('Formato inválido. Utilize "txt" ou "csv".');
    }

    final dir = Directory(diretorioDestino);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final agora = DateTime.now();
    final carimbo =
        '${agora.year}${agora.month.toString().padLeft(2, '0')}${agora.day.toString().padLeft(2, '0')}_'
        '${agora.hour.toString().padLeft(2, '0')}${agora.minute.toString().padLeft(2, '0')}${agora.second.toString().padLeft(2, '0')}';
    final nomeArquivo = 'relatorio_mfp_$carimbo.$formatoNorm';
    final caminho = p.join(dir.path, nomeArquivo);

    final conteudo = formatoNorm == 'txt'
        ? gerarConteudoTxt(gerenciador)
        : gerarConteudoCsv(gerenciador);

    await File(caminho).writeAsString(conteudo);
    gerenciador.registrarOperacao('EXPORTACAO', 'Relatório salvo em $caminho');
    return caminho;
  }
}
