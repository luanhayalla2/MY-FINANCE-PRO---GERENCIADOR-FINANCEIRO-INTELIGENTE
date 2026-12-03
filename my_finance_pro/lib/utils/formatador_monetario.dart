/// Utilitários para formatação monetária em reais (R$), datas e percentuais.
class FormatadorMonetario {
  /// Formata um valor numérico no padrão monetário brasileiro (`R$ 1.234,56`).
  ///
  /// Valores negativos são formatados como `-R$ 1.234,56`.
  static String formatarReais(double valor) {
    final centavosTotais = (valor * 100).round();
    final negativo = centavosTotais < 0;
    final absoluto = centavosTotais.abs();

    final reais = absoluto ~/ 100;
    final centavos = absoluto % 100;

    final reaisFormatado = _adicionarSeparadorMilhar(reais.toString());
    final centavosFormatado = centavos.toString().padLeft(2, '0');
    final sinal = negativo ? '-' : '';

    return '${sinal}R\$ $reaisFormatado,$centavosFormatado';
  }

  /// Formata um valor inteiro em centavos diretamente para reais (`R$ 1.234,56`).
  static String formatarCentavos(int centavos) {
    return formatarReais(centavos / 100.0);
  }

  /// Formata uma [DateTime] no padrão brasileiro `dd/MM/yyyy`.
  static String formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final ano = data.year.toString().padLeft(4, '0');
    return '$dia/$mes/$ano';
  }

  /// Formata um percentual com uma casa decimal (ex: `65,4%`).
  static String formatarPercentual(double percentual) {
    final arredondado = percentual.toStringAsFixed(1).replaceAll('.', ',');
    return '$arredondado%';
  }

  static String _adicionarSeparadorMilhar(String digitos) {
    final buffer = StringBuffer();
    var contador = 0;

    for (var i = digitos.length - 1; i >= 0; i--) {
      if (contador > 0 && contador % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digitos[i]);
      contador++;
    }

    return buffer.toString().split('').reversed.join();
  }
}
