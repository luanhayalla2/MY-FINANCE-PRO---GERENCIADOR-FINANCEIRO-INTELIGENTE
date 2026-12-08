/// Tipo de movimentação financeira suportada pelo sistema.
enum TipoMovimentacao {
  receita('Receita'),
  despesa('Despesa');

  final String rotulo;
  const TipoMovimentacao(this.rotulo);
}

/// Representa uma movimentação financeira individual (receita ou despesa).
///
/// Armazena o valor internamente em centavos (`int`) para evitar erros de
/// arredondamento de ponto flutuante em cálculos financeiros.
class Movimentacao {
  final int _id;
  String _descricao;
  int _valorEmCentavos;

  /// Tipo da movimentação ([TipoMovimentacao.receita] ou [TipoMovimentacao.despesa]).
  TipoMovimentacao tipo;

  String _categoria;

  /// Data de registro da movimentação.
  DateTime data;

  /// Indica se a movimentação é recorrente (ex: assinatura, aluguel, salário fixo).
  bool recorrente;

  /// Cria uma nova [Movimentacao] validando seus campos obrigatórios.
  Movimentacao({
    required int id,
    required String descricao,
    required double valor,
    required this.tipo,
    required String categoria,
    DateTime? data,
    this.recorrente = false,
  }) : _id = id,
       _descricao = _validarTexto(descricao, 'Descrição'),
       _valorEmCentavos = _converterParaCentavos(valor),
       _categoria = _validarTexto(categoria, 'Categoria'),
       data = data ?? DateTime.now() {
    if (id <= 0) {
      throw ArgumentError('O identificador deve ser maior que zero.');
    }
  }

  /// Identificador único e imutável da movimentação.
  int get id => _id;

  /// Descrição detalhada da movimentação.
  String get descricao => _descricao;

  /// Valor financeiro em reais com precisão de duas casas decimais.
  double get valor => _valorEmCentavos / 100.0;

  /// Valor financeiro armazenado em centavos.
  int get valorEmCentavos => _valorEmCentavos;

  /// Categoria financeira associada à movimentação.
  String get categoria => _categoria;

  /// Atualiza a descrição após validar que não está vazia.
  set descricao(String novaDescricao) {
    _descricao = _validarTexto(novaDescricao, 'Descrição');
  }

  /// Atualiza o valor após validar que é finito e positivo.
  set valor(double novoValor) {
    _valorEmCentavos = _converterParaCentavos(novoValor);
  }

  /// Atualiza a categoria após validar que não está vazia.
  set categoria(String novaCategoria) {
    _categoria = _validarTexto(novaCategoria, 'Categoria');
  }

  static String _validarTexto(String texto, String nomeCampo) {
    final limpo = texto.trim();
    if (limpo.isEmpty) {
      throw ArgumentError('$nomeCampo não pode ser vazio.');
    }
    return limpo;
  }

  static int _converterParaCentavos(double valor) {
    if (valor.isNaN || valor.isInfinite || valor <= 0) {
      throw ArgumentError(
        'O valor deve ser um número finito e maior que zero.',
      );
    }
    final centavos = (valor * 100).round();
    if (centavos <= 0) {
      throw ArgumentError('O valor deve ser de pelo menos R\$ 0,01.');
    }
    return centavos;
  }

  @override
  String toString() {
    return 'Movimentacao(id: $_id, tipo: ${tipo.rotulo}, '
        'descricao: $_descricao, categoria: $_categoria, '
        'valor: ${valor.toStringAsFixed(2)}, data: $data)';
  }
}
