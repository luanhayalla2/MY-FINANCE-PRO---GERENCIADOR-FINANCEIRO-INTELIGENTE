import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../utils/formatador_monetario.dart';
import 'analisador_inteligente.dart';
import 'gerenciador_financeiro.dart';

/// Serviço responsável por gerar e exportar relatórios financeiros em TXT, CSV e PDF.
class ExportadorRelatorio {
  /// Gera o conteúdo textual completo do relatório financeiro.
  static String gerarConteudoTxt(GerenciadorFinanceiro gerenciador) {
    final buffer = StringBuffer();
    final analise = AnalisadorInteligente.analisar(gerenciador);

    buffer.writeln(
      '============================================================',
    );
    buffer.writeln('MY FINANCE PRO - RELATÓRIO FINANCEIRO EXECUTIVO');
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
      'Cofre de Economia: ${FormatadorMonetario.formatarReais(gerenciador.saldoCofre)}',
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

  /// Gera os bytes de um documento PDF 1.4 válido com o relatório executivo completo.
  static List<int> gerarBytesPdfExecutivo(GerenciadorFinanceiro gerenciador) {
    final linhas = gerarConteudoTxt(gerenciador).split('\n');
    return _construirPdf(
      titulo: 'MY FINANCE PRO - RELATÓRIO EXECUTIVO',
      linhas: linhas,
    );
  }

  /// Gera os bytes de um documento PDF 1.4 válido apenas com a tabela de movimentações.
  static List<int> gerarBytesPdfMovimentacoes(
    GerenciadorFinanceiro gerenciador,
  ) {
    final linhas = <String>[
      '========================================================================',
      'MY FINANCE PRO - EXTRATO DE MOVIMENTAÇÕES',
      'Gerado em: ${FormatadorMonetario.formatarData(DateTime.now())}',
      '========================================================================',
      '',
      'ID   | DATA       | TIPO     | CATEGORIA      | DESCRIÇÃO            | VALOR',
      '------------------------------------------------------------------------',
    ];

    if (gerenciador.movimentacoes.isEmpty) {
      linhas.add('Nenhuma movimentação cadastrada.');
    } else {
      for (final mov in gerenciador.movimentacoes) {
        final id = mov.id.toString().padRight(4);
        final data = FormatadorMonetario.formatarData(mov.data).padRight(10);
        final tipo = mov.tipo.rotulo.padRight(8);
        final cat = _truncar(mov.categoria, 14).padRight(14);
        final desc = _truncar(mov.descricao, 20).padRight(20);
        final val = FormatadorMonetario.formatarReais(mov.valor).padLeft(12);
        linhas.add('$id | $data | $tipo | $cat | $desc | $val');
      }
    }

    linhas.addAll([
      '------------------------------------------------------------------------',
      'Total de Receitas: ${FormatadorMonetario.formatarReais(gerenciador.totalReceitas)}',
      'Total de Despesas: ${FormatadorMonetario.formatarReais(gerenciador.totalDespesas)}',
      'Saldo Disponível:  ${FormatadorMonetario.formatarReais(gerenciador.saldoDisponivel)}',
    ]);

    return _construirPdf(
      titulo: 'MY FINANCE PRO - MOVIMENTAÇÕES',
      linhas: linhas,
    );
  }

  /// Exporta um arquivo `.txt`, `.csv`, `pdf` (executivo) ou `pdf_movimentacoes`
  /// para [diretorioDestino] e retorna o caminho salvo.
  static Future<String> exportar({
    required GerenciadorFinanceiro gerenciador,
    required String formato,
    String diretorioDestino = 'relatorios_exportados',
  }) async {
    final formatoNorm = formato.trim().toLowerCase();
    const formatosValidos = ['txt', 'csv', 'pdf', 'pdf_movimentacoes'];
    if (!formatosValidos.contains(formatoNorm)) {
      throw ArgumentError(
        'Formato inválido. Utilize "txt", "csv", "pdf" ou "pdf_movimentacoes".',
      );
    }

    final dir = Directory(diretorioDestino);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final agora = DateTime.now();
    final carimbo =
        '${agora.year}${agora.month.toString().padLeft(2, '0')}${agora.day.toString().padLeft(2, '0')}_'
        '${agora.hour.toString().padLeft(2, '0')}${agora.minute.toString().padLeft(2, '0')}${agora.second.toString().padLeft(2, '0')}';

    final extensao = formatoNorm.startsWith('pdf') ? 'pdf' : formatoNorm;
    final prefixo = formatoNorm == 'pdf_movimentacoes'
        ? 'movimentacoes_mfp'
        : 'relatorio_mfp';
    final nomeArquivo = '${prefixo}_$carimbo.$extensao';
    final caminho = p.join(dir.path, nomeArquivo);

    if (formatoNorm == 'txt') {
      await File(caminho).writeAsString(gerarConteudoTxt(gerenciador));
    } else if (formatoNorm == 'csv') {
      await File(caminho).writeAsString(gerarConteudoCsv(gerenciador));
    } else if (formatoNorm == 'pdf') {
      await File(caminho).writeAsBytes(gerarBytesPdfExecutivo(gerenciador));
    } else {
      await File(caminho).writeAsBytes(gerarBytesPdfMovimentacoes(gerenciador));
    }

    gerenciador.registrarOperacao('EXPORTACAO', 'Relatório salvo em $caminho');
    return caminho;
  }

  /// Constrói um documento PDF 1.4 válido em Dart puro com paginação automática (A4).
  static List<int> _construirPdf({
    required String titulo,
    required List<String> linhas,
  }) {
    const linhasPorPagina = 48;
    final paginas = <List<String>>[];

    for (var i = 0; i < linhas.length; i += linhasPorPagina) {
      final fim = (i + linhasPorPagina < linhas.length)
          ? i + linhasPorPagina
          : linhas.length;
      paginas.add(linhas.sublist(i, fim));
    }
    if (paginas.isEmpty) {
      paginas.add(['']);
    }

    final objetos = <String>[];
    // Objeto 1: Catalog, Objeto 2: Pages, Objeto 3: Font Courier (WinAnsiEncoding)
    final idsPaginas = <int>[];
    for (var pIdx = 0; pIdx < paginas.length; pIdx++) {
      idsPaginas.add(4 + (pIdx * 2));
    }

    objetos.add('<< /Type /Catalog /Pages 2 0 R >>');
    objetos.add(
      '<< /Type /Pages /Kids [${idsPaginas.map((id) => '$id 0 R').join(' ')}] '
      '/Count ${idsPaginas.length} >>',
    );
    objetos.add(
      '<< /Type /Font /Subtype /Type1 /BaseFont /Courier /Encoding /WinAnsiEncoding >>',
    );

    for (var pIdx = 0; pIdx < paginas.length; pIdx++) {
      final pageId = 4 + (pIdx * 2);
      final contentId = pageId + 1;

      objetos.add(
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
        '/Resources << /Font << /F1 3 0 R >> >> '
        '/Contents $contentId 0 R >>',
      );

      final stream = StringBuffer();
      stream.writeln('BT');
      stream.writeln('/F1 9 Tf');
      stream.writeln('40 800 Td');
      stream.writeln(
        '(${_escaparPdf('$titulo (Pág. ${pIdx + 1}/${paginas.length})')}) Tj',
      );
      stream.writeln('0 -20 Td');

      for (final linha in paginas[pIdx]) {
        final tratada = _escaparPdf(linha);
        stream.writeln('($tratada) Tj');
        stream.writeln('0 -14 Td');
      }
      stream.write('ET');

      final conteudoStream = stream.toString();
      final tamanhoBytes = latin1.encode(conteudoStream).length;
      objetos.add(
        '<< /Length $tamanhoBytes >>\nstream\n$conteudoStream\nendstream',
      );
    }

    final pdf = StringBuffer();
    pdf.write('%PDF-1.4\n');
    final offsets = <int>[0];

    for (var i = 0; i < objetos.length; i++) {
      offsets.add(latin1.encode(pdf.toString()).length);
      pdf.write('${i + 1} 0 obj\n${objetos[i]}\nendobj\n');
    }

    final inicioXref = latin1.encode(pdf.toString()).length;
    pdf.write('xref\n');
    pdf.write('0 ${objetos.length + 1}\n');
    pdf.write('0000000000 65535 f \n');
    for (var i = 1; i < offsets.length; i++) {
      final off = offsets[i].toString().padLeft(10, '0');
      pdf.write('$off 00000 n \n');
    }

    pdf.write('trailer\n');
    pdf.write('<< /Size ${objetos.length + 1} /Root 1 0 R >>\n');
    pdf.write('startxref\n');
    pdf.write('$inicioXref\n');
    pdf.write('%%EOF\n');

    return latin1.encode(pdf.toString());
  }

  static String _escaparPdf(String texto) {
    final buffer = StringBuffer();
    final normalizado = texto.replaceAll('—', '-').replaceAll('•', '*');
    for (final codeUnit in normalizado.runes) {
      if (codeUnit == 0x28 || codeUnit == 0x29 || codeUnit == 0x5C) {
        buffer.write('\\${String.fromCharCode(codeUnit)}');
      } else if (codeUnit >= 0x20 && codeUnit <= 0xFF) {
        buffer.writeCharCode(codeUnit);
      } else {
        buffer.write(' ');
      }
    }
    return buffer.toString();
  }

  static String _truncar(String texto, int limite) {
    if (texto.length <= limite) return texto;
    return '${texto.substring(0, limite - 3)}...';
  }
}
