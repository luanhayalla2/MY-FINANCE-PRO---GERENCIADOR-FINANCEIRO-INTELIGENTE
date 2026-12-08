/// Tipo de meta financeira suportada pelo sistema.
enum TipoMeta {
  economia('Meta de Economia'),
  limiteCategoria('Teto de Gastos por Categoria');

  final String rotulo;
  const TipoMeta(this.rotulo);
}

/// Representa uma meta financeira de economia ou um limite de gasto por categoria.
class MetaFinanceira {
  final int id;
  final String titulo;
  final TipoMeta tipo;
  final String? categoriaAlvo;
  int _valorAlvoCentavos;
  int _valorAtualCentavos;

  MetaFinanceira({
    required this.id,
    required String titulo,
    required this.tipo,
    required double valorAlvo,
    double valorAtual = 0.0,
    this.categoriaAlvo,
  }) : titulo = _validarTexto(titulo, 'Título da meta'),
       _valorAlvoCentavos = _validarCentavosPositivos(valorAlvo),
       _valorAtualCentavos = _validarCentavosNaoNegativos(valorAtual) {
    if (id <= 0) {
      throw ArgumentError('O ID da meta deve ser maior que zero.');
    }
    if (tipo == TipoMeta.limiteCategoria &&
        (categoriaAlvo == null || categoriaAlvo!.trim().isEmpty)) {
      throw ArgumentError('Metas de teto de gastos exigem uma categoria alvo.');
    }
  }

  /// Valor alvo da meta em reais.
  double get valorAlvo => _valorAlvoCentavos / 100.0;

  /// Valor acumulado atualmente (para metas de economia) em reais.
  double get valorAtual => _valorAtualCentavos / 100.0;

  /// Atualiza o valor alvo em reais.
  set valorAlvo(double novoValor) {
    _valorAlvoCentavos = _validarCentavosPositivos(novoValor);
  }

  /// Atualiza o valor acumulado em reais.
  set valorAtual(double novoValor) {
    _valorAtualCentavos = _validarCentavosNaoNegativos(novoValor);
  }

  /// Calcula quanto ainda falta para atingir o valor alvo (nunca negativo).
  double get valorFaltante {
    final diff = _valorAlvoCentavos - _valorAtualCentavos;
    return diff > 0 ? diff / 100.0 : 0.0;
  }

  /// Indica se a meta de economia já atingiu ou superou 100%.
  bool get concluida =>
      tipo == TipoMeta.economia && _valorAtualCentavos >= _valorAlvoCentavos;

  /// Registra uma contribuição positiva para a meta de economia.
  void registrarContribuicao(double valor) {
    final adicional = _validarCentavosPositivos(valor);
    _valorAtualCentavos += adicional;
  }

  /// Calcula o percentual atingido com base em [valorReferencia] (ou `valorAtual`).
  double calcularPercentual([double? valorReferencia]) {
    final referencia = valorReferencia ?? valorAtual;
    if (_valorAlvoCentavos <= 0) return 0.0;
    return (referencia / valorAlvo) * 100.0;
  }

  static String _validarTexto(String texto, String campo) {
    final limpo = texto.trim();
    if (limpo.isEmpty) {
      throw ArgumentError('$campo não pode ficar em branco.');
    }
    return limpo;
  }

  static int _validarCentavosPositivos(double valor) {
    if (valor.isNaN || valor.isInfinite || valor <= 0) {
      throw ArgumentError('O valor alvo deve ser finito e maior que zero.');
    }
    return (valor * 100).round();
  }

  static int _validarCentavosNaoNegativos(double valor) {
    if (valor.isNaN || valor.isInfinite || valor < 0) {
      throw ArgumentError('O valor atual não pode ser negativo ou inválido.');
    }
    return (valor * 100).round();
  }
}
