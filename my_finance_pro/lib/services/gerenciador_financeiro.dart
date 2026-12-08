import '../models/meta_financeira.dart';
import '../models/movimentacao.dart';
import '../models/registro_operacao.dart';

/// Dados consolidados do resumo financeiro do sistema.
class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final double saldoDisponivel;
  final int quantidadeMovimentacoes;
  final double mediaDespesas;
  final Movimentacao? maiorDespesa;
  final Movimentacao? maiorReceita;
  final String? categoriaMaiorGasto;

  const ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.saldoDisponivel,
    required this.quantidadeMovimentacoes,
    required this.mediaDespesas,
    required this.maiorDespesa,
    required this.maiorReceita,
    required this.categoriaMaiorGasto,
  });
}

/// Serviço central responsável por gerenciar movimentações, filtros e cálculos.
class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  final List<MetaFinanceira> _metas = [];
  final List<RegistroOperacao> _historico = [];
  int _proximoId = 1;
  int _proximoIdMeta = 1;
  int _saldoCofreCentavos = 0;
  int? _limiteDespesasGlobalCentavos;
  bool _dadosDemonstrativosCarregados = false;

  /// Retorna o saldo reservado no Cofre de Economia em reais.
  double get saldoCofre => _saldoCofreCentavos / 100.0;

  /// Retorna o limite global de despesas configurado, ou `null` se não definido.
  double? get limiteDespesasGlobal => _limiteDespesasGlobalCentavos != null
      ? _limiteDespesasGlobalCentavos! / 100.0
      : null;

  /// Configura ou remove (`null`) o limite global de despesas para o Radar Financeiro.
  void definirLimiteDespesasGlobal(double? limite) {
    if (limite == null) {
      _limiteDespesasGlobalCentavos = null;
      registrarOperacao('RADAR_LIMITE', 'Limite global de despesas removido');
      return;
    }
    if (limite.isNaN || limite.isInfinite || limite <= 0) {
      throw ArgumentError('O limite global deve ser finito e maior que zero.');
    }
    _limiteDespesasGlobalCentavos = (limite * 100).round();
    registrarOperacao(
      'RADAR_LIMITE',
      'Limite global definido em R\$ ${limite.toStringAsFixed(2)}',
    );
  }

  /// Deposita um [valor] positivo no Cofre de Economia.
  double depositarNoCofre(double valor) {
    if (valor.isNaN || valor.isInfinite || valor <= 0) {
      throw ArgumentError(
        'O valor do depósito deve ser finito e maior que zero.',
      );
    }
    _saldoCofreCentavos += (valor * 100).round();
    registrarOperacao(
      'COFRE_DEPOSITO',
      'Depósito de R\$ ${valor.toStringAsFixed(2)} no cofre',
    );
    return saldoCofre;
  }

  /// Resgata um [valor] positivo do Cofre de Economia.
  double resgatarDoCofre(double valor) {
    if (valor.isNaN || valor.isInfinite || valor <= 0) {
      throw ArgumentError(
        'O valor do resgate deve ser finito e maior que zero.',
      );
    }
    final centavos = (valor * 100).round();
    if (centavos > _saldoCofreCentavos) {
      throw StateError('Saldo insuficiente no Cofre de Economia.');
    }
    _saldoCofreCentavos -= centavos;
    registrarOperacao(
      'COFRE_RESGATE',
      'Resgate de R\$ ${valor.toStringAsFixed(2)} do cofre',
    );
    return saldoCofre;
  }

  /// Retorna uma lista imutável com todas as movimentações cadastradas.
  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  /// Retorna uma lista imutável com todas as metas financeiras cadastradas.
  List<MetaFinanceira> get metas => List.unmodifiable(_metas);

  /// Retorna uma lista imutável com o histórico de operações da sessão.
  List<RegistroOperacao> get historicoOperacoes =>
      List.unmodifiable(_historico);

  /// Registra um evento no histórico de operações.
  void registrarOperacao(String acao, String detalhes) {
    _historico.add(RegistroOperacao(acao: acao, detalhes: detalhes));
  }

  /// Indica se os dados demonstrativos já foram carregados ao menos uma vez.
  bool get dadosDemonstrativosCarregados => _dadosDemonstrativosCarregados;

  /// Quantidade total de movimentações registradas.
  int get quantidadeMovimentacoes => _movimentacoes.length;

  /// Cadastra uma nova movimentação gerando um ID único não reutilizável.
  Movimentacao cadastrarMovimentacao({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
    DateTime? data,
    bool recorrente = false,
  }) {
    final movimentacao = Movimentacao(
      id: _proximoId,
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
      data: data,
      recorrente: recorrente,
    );
    _proximoId++;
    _movimentacoes.add(movimentacao);
    registrarOperacao(
      'CADASTRO',
      'ID #${movimentacao.id} | ${movimentacao.tipo.rotulo}: ${movimentacao.descricao}',
    );
    return movimentacao;
  }

  /// Busca uma movimentação pelo seu [id]. Retorna `null` se não existir.
  Movimentacao? buscarPorId(int id) {
    for (final mov in _movimentacoes) {
      if (mov.id == id) {
        return mov;
      }
    }
    return null;
  }

  /// Retorna todas as movimentações do [tipo] especificado.
  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) {
    return _movimentacoes.where((mov) => mov.tipo == tipo).toList();
  }

  /// Retorna todas as movimentações cuja categoria corresponde a [categoria].
  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final alvo = categoria.trim().toLowerCase();
    return _movimentacoes
        .where((mov) => mov.categoria.toLowerCase() == alvo)
        .toList();
  }

  /// Retorna movimentações registradas entre [inicio] e [fim] (inclusive).
  List<Movimentacao> filtrarPorPeriodo(DateTime inicio, DateTime fim) {
    final dataInicio = DateTime(inicio.year, inicio.month, inicio.day);
    final dataFim = DateTime(fim.year, fim.month, fim.day, 23, 59, 59, 999);

    if (dataFim.isBefore(dataInicio)) {
      throw ArgumentError('A data final não pode ser anterior à data inicial.');
    }

    return _movimentacoes.where((mov) {
      return !mov.data.isBefore(dataInicio) && !mov.data.isAfter(dataFim);
    }).toList();
  }

  /// Edita os campos informados de uma movimentação existente identificada por [id].
  ///
  /// Lança [StateError] se o [id] não existir.
  Movimentacao editarMovimentacao({
    required int id,
    String? descricao,
    double? valor,
    TipoMovimentacao? tipo,
    String? categoria,
    DateTime? data,
    bool? recorrente,
  }) {
    final mov = buscarPorId(id);
    if (mov == null) {
      throw StateError('Movimentação com ID $id não encontrada.');
    }

    if (descricao != null) mov.descricao = descricao;
    if (valor != null) mov.valor = valor;
    if (tipo != null) mov.tipo = tipo;
    if (categoria != null) mov.categoria = categoria;
    if (data != null) mov.data = data;
    if (recorrente != null) mov.recorrente = recorrente;

    registrarOperacao('EDICAO', 'ID #$id | ${mov.descricao} atualizada');
    return mov;
  }

  /// Remove uma movimentação pelo [id] e a retorna.
  ///
  /// Lança [StateError] se o [id] não existir. O ID removido não é reutilizado.
  Movimentacao excluirMovimentacao(int id) {
    final indice = _movimentacoes.indexWhere((mov) => mov.id == id);
    if (indice == -1) {
      throw StateError('Movimentação com ID $id não encontrada.');
    }
    final removida = _movimentacoes.removeAt(indice);
    registrarOperacao('EXCLUSAO', 'ID #$id | ${removida.descricao} removida');
    return removida;
  }

  /// Cadastra uma nova meta financeira (economia ou teto de categoria).
  MetaFinanceira cadastrarMeta({
    required String titulo,
    required TipoMeta tipo,
    required double valorAlvo,
    double valorAtual = 0.0,
    String? categoriaAlvo,
  }) {
    final meta = MetaFinanceira(
      id: _proximoIdMeta,
      titulo: titulo,
      tipo: tipo,
      valorAlvo: valorAlvo,
      valorAtual: valorAtual,
      categoriaAlvo: categoriaAlvo,
    );
    _proximoIdMeta++;
    _metas.add(meta);
    registrarOperacao('META_CRIADA', '${meta.titulo} (${meta.tipo.rotulo})');
    return meta;
  }

  /// Atualiza o valor acumulado de uma meta de economia pelo seu [id].
  MetaFinanceira atualizarProgressoMeta({
    required int id,
    required double novoValorAtual,
  }) {
    final meta = _metas.cast<MetaFinanceira?>().firstWhere(
      (m) => m?.id == id,
      orElse: () => null,
    );
    if (meta == null) {
      throw StateError('Meta com ID $id não encontrada.');
    }
    meta.valorAtual = novoValorAtual;
    registrarOperacao('META_ATUALIZADA', 'Meta #$id atualizada');
    return meta;
  }

  /// Registra uma contribuição positiva em uma meta de economia pelo seu [id].
  MetaFinanceira contribuirParaMeta({
    required int id,
    required double valorContribuicao,
  }) {
    final meta = _metas.cast<MetaFinanceira?>().firstWhere(
      (m) => m?.id == id,
      orElse: () => null,
    );
    if (meta == null) {
      throw StateError('Meta com ID $id não encontrada.');
    }
    if (meta.tipo != TipoMeta.economia) {
      throw StateError(
        'Contribuições só podem ser registradas em metas de economia.',
      );
    }
    meta.registrarContribuicao(valorContribuicao);
    registrarOperacao(
      'META_CONTRIBUICAO',
      'Contribuição de R\$ ${valorContribuicao.toStringAsFixed(2)} na meta #$id',
    );
    return meta;
  }

  /// Remove uma meta financeira pelo seu [id].
  MetaFinanceira removerMeta(int id) {
    final indice = _metas.indexWhere((m) => m.id == id);
    if (indice == -1) {
      throw StateError('Meta com ID $id não encontrada.');
    }
    final removida = _metas.removeAt(indice);
    registrarOperacao('META_REMOVIDA', 'Meta #$id (${removida.titulo})');
    return removida;
  }

  int _somarCentavosPorTipo(TipoMovimentacao tipo) {
    var soma = 0;
    for (final mov in _movimentacoes) {
      if (mov.tipo == tipo) {
        soma += mov.valorEmCentavos;
      }
    }
    return soma;
  }

  /// Soma total das receitas em reais.
  double get totalReceitas =>
      _somarCentavosPorTipo(TipoMovimentacao.receita) / 100.0;

  /// Soma total das despesas em reais.
  double get totalDespesas =>
      _somarCentavosPorTipo(TipoMovimentacao.despesa) / 100.0;

  /// Saldo disponível (receitas - despesas), podendo ser negativo.
  double get saldoDisponivel {
    final saldoCentavos =
        _somarCentavosPorTipo(TipoMovimentacao.receita) -
        _somarCentavosPorTipo(TipoMovimentacao.despesa);
    return saldoCentavos / 100.0;
  }

  /// Média aritmética das despesas cadastradas (ou 0.0 se não houver despesas).
  double get mediaDespesas {
    final despesas = filtrarPorTipo(TipoMovimentacao.despesa);
    if (despesas.isEmpty) return 0.0;

    final totalCentavos = _somarCentavosPorTipo(TipoMovimentacao.despesa);
    final mediaCentavos = (totalCentavos / despesas.length).round();
    return mediaCentavos / 100.0;
  }

  /// Retorna a movimentação de despesa com maior valor, ou `null` se não houver.
  Movimentacao? get maiorDespesa => _maiorPorTipo(TipoMovimentacao.despesa);

  /// Retorna a movimentação de receita com maior valor, ou `null` se não houver.
  Movimentacao? get maiorReceita => _maiorPorTipo(TipoMovimentacao.receita);

  Movimentacao? _maiorPorTipo(TipoMovimentacao tipo) {
    Movimentacao? maior;
    for (final mov in _movimentacoes) {
      if (mov.tipo == tipo) {
        if (maior == null || mov.valorEmCentavos > maior.valorEmCentavos) {
          maior = mov;
        }
      }
    }
    return maior;
  }

  /// Agrupa as despesas por categoria e retorna um [Map] ordenado do maior para o menor gasto.
  Map<String, double> agruparDespesasPorCategoria() {
    final centavosPorCategoria = <String, int>{};

    for (final mov in _movimentacoes) {
      if (mov.tipo == TipoMovimentacao.despesa) {
        centavosPorCategoria.update(
          mov.categoria,
          (atual) => atual + mov.valorEmCentavos,
          ifAbsent: () => mov.valorEmCentavos,
        );
      }
    }

    final entradasOrdenadas = centavosPorCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      for (final entrada in entradasOrdenadas)
        entrada.key: entrada.value / 100.0,
    };
  }

  /// Retorna o nome da categoria com maior gasto acumulado, ou `null` se não houver despesas.
  String? get categoriaMaiorGasto {
    final agrupado = agruparDespesasPorCategoria();
    if (agrupado.isEmpty) return null;
    return agrupado.keys.first;
  }

  /// Calcula e retorna o [ResumoFinanceiro] de forma assíncrona.
  Future<ResumoFinanceiro> gerarResumoAssincrono({
    Duration atraso = const Duration(milliseconds: 800),
  }) async {
    await Future.delayed(atraso);
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      saldoDisponivel: saldoDisponivel,
      quantidadeMovimentacoes: quantidadeMovimentacoes,
      mediaDespesas: mediaDespesas,
      maiorDespesa: maiorDespesa,
      maiorReceita: maiorReceita,
      categoriaMaiorGasto: categoriaMaiorGasto,
    );
  }

  /// Carrega um conjunto padrão de dados fictícios para demonstração.
  ///
  /// Se já tiver sido carregado e [confirmarDuplicacao] for `false`,
  /// lança [StateError] para evitar duplicação acidental.
  int carregarDadosDemonstrativos({bool confirmarDuplicacao = false}) {
    if (_dadosDemonstrativosCarregados && !confirmarDuplicacao) {
      throw StateError(
        'Os dados demonstrativos já foram carregados anteriormente.',
      );
    }

    final agora = DateTime.now();
    final registrosExemplo =
        <
          ({
            String descricao,
            double valor,
            TipoMovimentacao tipo,
            String categoria,
            int diasAtras,
          })
        >[
          (
            descricao: 'Salário mensal',
            valor: 3500.00,
            tipo: TipoMovimentacao.receita,
            categoria: 'Salário',
            diasAtras: 10,
          ),
          (
            descricao: 'Projeto freelance',
            valor: 800.00,
            tipo: TipoMovimentacao.receita,
            categoria: 'Freelance',
            diasAtras: 6,
          ),
          (
            descricao: 'Venda de equipamentos',
            valor: 450.00,
            tipo: TipoMovimentacao.receita,
            categoria: 'Vendas',
            diasAtras: 3,
          ),
          (
            descricao: 'Supermercado e feira',
            valor: 650.00,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Alimentação',
            diasAtras: 8,
          ),
          (
            descricao: 'Aluguel e condomínio',
            valor: 1000.00,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Moradia',
            diasAtras: 9,
          ),
          (
            descricao: 'Combustível e transporte',
            valor: 300.00,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Transporte',
            diasAtras: 5,
          ),
          (
            descricao: 'Curso de especialização',
            valor: 200.00,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Educação',
            diasAtras: 4,
          ),
          (
            descricao: 'Cinema e lazer',
            valor: 150.00,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Lazer',
            diasAtras: 1,
          ),
        ];

    for (final item in registrosExemplo) {
      cadastrarMovimentacao(
        descricao: item.descricao,
        valor: item.valor,
        tipo: item.tipo,
        categoria: item.categoria,
        data: agora.subtract(Duration(days: item.diasAtras)),
      );
    }

    _dadosDemonstrativosCarregados = true;
    return registrosExemplo.length;
  }
}
