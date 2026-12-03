import 'dart:io';

import '../models/movimentacao.dart';
import '../reports/relatorio_financeiro.dart';
import '../services/gerenciador_financeiro.dart';
import '../utils/cores_terminal.dart';
import '../utils/formatador_monetario.dart';
import '../utils/validadores.dart';

/// Interface de linha de comando (CLI) interativa do MY FINANCE PRO.
class MenuCli {
  final GerenciadorFinanceiro _gerenciador;

  MenuCli(this._gerenciador);

  /// Inicia o loop principal do menu até que o usuário escolha sair.
  Future<void> iniciar() async {
    var executando = true;

    while (executando) {
      _exibirMenuPrincipal();
      final entrada = stdin.readLineSync();
      if (entrada == null) {
        break;
      }

      try {
        final opcao = Validadores.validarOpcaoMenu(entrada, 0, 10);
        switch (opcao) {
          case 1:
            _fluxoCadastrar();
          case 2:
            _fluxoListar();
          case 3:
            _fluxoConsultarPorId();
          case 4:
            _fluxoFiltrar();
          case 5:
            _fluxoEditar();
          case 6:
            _fluxoExcluir();
          case 7:
            await _fluxoResumoFinanceiro();
          case 8:
            _fluxoRelatorioCategorias();
          case 9:
            _fluxoAnaliseInteligente();
          case 10:
            _fluxoCarregarDadosDemonstrativos();
          case 0:
            executando = false;
            _exibirDespedida();
        }
      } on FormatException catch (e) {
        _exibirErro(e.message);
      } catch (e) {
        _exibirErro('Erro inesperado: $e');
      }

      if (executando) {
        _pausar();
      }
    }
  }

  void _exibirMenuPrincipal() {
    print('');
    print(CoresTerminal.colorir('MY FINANCE PRO', CoresTerminal.azulDestaque));
    print(
      CoresTerminal.colorir(
        'Controle inteligente. Futuro financeiro melhor.',
        CoresTerminal.ciano,
      ),
    );
    print(CoresTerminal.colorir('========================================', CoresTerminal.azulPrincipal));
    print('Bem-vindo ao seu Gerenciador Financeiro!');
    print('');
    print('Controle suas receitas, despesas e seu futuro.');
    print('');
    print('1. Cadastrar movimentação');
    print('2. Listar movimentações');
    print('3. Consultar movimentação por ID');
    print('4. Filtrar movimentações');
    print('5. Editar movimentação');
    print('6. Excluir movimentação');
    print('7. Resumo financeiro');
    print('8. Relatórios por categoria');
    print('9. Análise financeira inteligente');
    print('10. Carregar dados demonstrativos');
    print('0. Sair');
    print('');
    print(CoresTerminal.colorir('========================================', CoresTerminal.azulPrincipal));
    stdout.write(CoresTerminal.colorir('Escolha uma opção: ', CoresTerminal.brancoNegrito));
  }

  void _fluxoCadastrar() {
    print('');
    print(CoresTerminal.colorir('--- CADASTRAR MOVIMENTAÇÃO ---', CoresTerminal.azulDestaque));

    final tipo = _solicitarTipo();
    final descricao = _solicitarTexto('Descrição: ', 'Descrição');
    final valor = _solicitarValor('Valor (ex: 150,50): ');
    final categoria = _solicitarCategoria(tipo);

    print('');
    print(CoresTerminal.colorir('Resumo do cadastro:', CoresTerminal.cianoDestaque));
    print('  Tipo:      ${tipo.rotulo}');
    print('  Descrição: $descricao');
    print('  Valor:     ${FormatadorMonetario.formatarReais(valor)}');
    print('  Categoria: $categoria');

    if (!_solicitarConfirmacao('Confirmar cadastro? (S/N): ')) {
      _exibirAlerta('Cadastro cancelado pelo usuário.');
      return;
    }

    final criada = _gerenciador.cadastrarMovimentacao(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );

    _exibirSucesso(
      'Movimentação #${criada.id} cadastrada com sucesso!',
    );
  }

  void _fluxoListar() {
    RelatorioFinanceiro.exibirTabelaMovimentacoes(
      _gerenciador.movimentacoes,
      titulo: 'TODAS AS MOVIMENTAÇÕES',
    );
  }

  void _fluxoConsultarPorId() {
    print('');
    print(CoresTerminal.colorir('--- CONSULTAR POR ID ---', CoresTerminal.azulDestaque));
    final id = _solicitarId('Informe o ID da movimentação: ');
    final mov = _gerenciador.buscarPorId(id);

    if (mov == null) {
      _exibirErro('Nenhuma movimentação encontrada com o ID #$id.');
      return;
    }

    RelatorioFinanceiro.exibirDetalhesMovimentacao(mov);
  }

  void _fluxoFiltrar() {
    print('');
    print(CoresTerminal.colorir('--- FILTRAR MOVIMENTAÇÕES ---', CoresTerminal.azulDestaque));
    print('1. Somente Receitas');
    print('2. Somente Despesas');
    print('3. Por Categoria');
    print('4. Por Período');
    print('0. Voltar');
    stdout.write('Escolha uma opção de filtro: ');

    final entrada = stdin.readLineSync();
    final opcao = Validadores.validarOpcaoMenu(entrada, 0, 4);

    switch (opcao) {
      case 0:
        return;
      case 1:
        RelatorioFinanceiro.exibirTabelaMovimentacoes(
          _gerenciador.filtrarPorTipo(TipoMovimentacao.receita),
          titulo: 'FILTRO: RECEITAS',
        );
      case 2:
        RelatorioFinanceiro.exibirTabelaMovimentacoes(
          _gerenciador.filtrarPorTipo(TipoMovimentacao.despesa),
          titulo: 'FILTRO: DESPESAS',
        );
      case 3:
        final categoria = _solicitarTexto('Informe a categoria: ', 'Categoria');
        RelatorioFinanceiro.exibirTabelaMovimentacoes(
          _gerenciador.filtrarPorCategoria(categoria),
          titulo: 'FILTRO: CATEGORIA "${categoria.toUpperCase()}"',
        );
      case 4:
        final inicio = _solicitarData('Data inicial (dd/mm/aaaa): ');
        final fim = _solicitarData('Data final (dd/mm/aaaa): ');
        try {
          final resultado = _gerenciador.filtrarPorPeriodo(inicio, fim);
          RelatorioFinanceiro.exibirTabelaMovimentacoes(
            resultado,
            titulo:
                'FILTRO: PERÍODO ${FormatadorMonetario.formatarData(inicio)} '
                'a ${FormatadorMonetario.formatarData(fim)}',
          );
        } on ArgumentError catch (e) {
          _exibirErro(e.message.toString());
        }
    }
  }

  void _fluxoEditar() {
    print('');
    print(CoresTerminal.colorir('--- EDITAR MOVIMENTAÇÃO ---', CoresTerminal.azulDestaque));
    final id = _solicitarId('Informe o ID da movimentação que deseja editar: ');
    final mov = _gerenciador.buscarPorId(id);

    if (mov == null) {
      _exibirErro('Não é possível editar: ID #$id não existe.');
      return;
    }

    var editando = true;
    while (editando) {
      RelatorioFinanceiro.exibirDetalhesMovimentacao(mov);
      print('O que deseja alterar?');
      print('1. Tipo');
      print('2. Descrição');
      print('3. Valor');
      print('4. Categoria');
      print('5. Data');
      print('0. Concluir edição');
      stdout.write('Escolha uma opção: ');

      try {
        final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 0, 5);
        switch (opcao) {
          case 0:
            editando = false;
            _exibirSucesso('Edição da movimentação #$id concluída. Indicadores atualizados.');
          case 1:
            final novoTipo = _solicitarTipo();
            _gerenciador.editarMovimentacao(id: id, tipo: novoTipo);
            _exibirSucesso('Tipo atualizado.');
          case 2:
            final novaDesc = _solicitarTexto('Nova descrição: ', 'Descrição');
            _gerenciador.editarMovimentacao(id: id, descricao: novaDesc);
            _exibirSucesso('Descrição atualizada.');
          case 3:
            final novoValor = _solicitarValor('Novo valor (ex: 250,00): ');
            _gerenciador.editarMovimentacao(id: id, valor: novoValor);
            _exibirSucesso('Valor atualizado.');
          case 4:
            final novaCat = _solicitarCategoria(mov.tipo);
            _gerenciador.editarMovimentacao(id: id, categoria: novaCat);
            _exibirSucesso('Categoria atualizada.');
          case 5:
            final novaData = _solicitarData('Nova data (dd/mm/aaaa): ');
            _gerenciador.editarMovimentacao(id: id, data: novaData);
            _exibirSucesso('Data atualizada.');
        }
      } on FormatException catch (e) {
        _exibirErro(e.message);
      } on StateError catch (e) {
        _exibirErro(e.message);
        editando = false;
      }
    }
  }

  void _fluxoExcluir() {
    print('');
    print(CoresTerminal.colorir('--- EXCLUIR MOVIMENTAÇÃO ---', CoresTerminal.azulDestaque));
    final id = _solicitarId('Informe o ID da movimentação que deseja excluir: ');
    final mov = _gerenciador.buscarPorId(id);

    if (mov == null) {
      _exibirErro('Não é possível excluir: ID #$id não existe.');
      return;
    }

    RelatorioFinanceiro.exibirDetalhesMovimentacao(mov);

    if (!_solicitarConfirmacao('Tem certeza que deseja excluir este registro? (S/N): ')) {
      _exibirAlerta('Exclusão cancelada.');
      return;
    }

    try {
      _gerenciador.excluirMovimentacao(id);
      _exibirSucesso(
        'Movimentação #$id excluída com sucesso! Indicadores financeiros recalculados.',
      );
    } on StateError catch (e) {
      _exibirErro(e.message);
    }
  }

  Future<void> _fluxoResumoFinanceiro() async {
    print('');
    print(
      CoresTerminal.colorir(
        'Calculando seu resumo financeiro...',
        CoresTerminal.ciano,
      ),
    );
    final resumo = await _gerenciador.gerarResumoAssincrono();
    RelatorioFinanceiro.exibirResumoFinanceiro(resumo);
  }

  void _fluxoRelatorioCategorias() {
    RelatorioFinanceiro.exibirRelatorioCategorias(_gerenciador);
  }

  void _fluxoAnaliseInteligente() {
    RelatorioFinanceiro.exibirAnaliseInteligente(_gerenciador);
  }

  void _fluxoCarregarDadosDemonstrativos() {
    print('');
    print(CoresTerminal.colorir('--- CARREGAR DADOS DEMONSTRATIVOS ---', CoresTerminal.azulDestaque));

    if (_gerenciador.dadosDemonstrativosCarregados) {
      _exibirAlerta(
        'Os dados demonstrativos já foram carregados nesta sessão.',
      );
      if (!_solicitarConfirmacao(
        'Deseja carregar novamente e duplicar os registros de exemplo? (S/N): ',
      )) {
        _exibirAlerta('Carregamento cancelado.');
        return;
      }
      final quantidade = _gerenciador.carregarDadosDemonstrativos(
        confirmarDuplicacao: true,
      );
      _exibirSucesso('$quantidade movimentações demonstrativas adicionadas!');
      return;
    }

    final quantidade = _gerenciador.carregarDadosDemonstrativos();
    _exibirSucesso('$quantidade movimentações demonstrativas carregadas com sucesso!');
  }

  TipoMovimentacao _solicitarTipo() {
    while (true) {
      print('Tipo da movimentação:');
      print('  ${CoresTerminal.colorir('1. Receita', CoresTerminal.verde)}');
      print('  ${CoresTerminal.colorir('2. Despesa', CoresTerminal.vermelho)}');
      stdout.write('Escolha (1 ou 2): ');

      try {
        final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 1, 2);
        return opcao == 1 ? TipoMovimentacao.receita : TipoMovimentacao.despesa;
      } on FormatException catch (e) {
        _exibirErro(e.message);
      }
    }
  }

  String _solicitarTexto(String prompt, String nomeCampo) {
    while (true) {
      stdout.write(prompt);
      try {
        return Validadores.validarTextoObrigatorio(stdin.readLineSync(), nomeCampo);
      } on FormatException catch (e) {
        _exibirErro(e.message);
      }
    }
  }

  double _solicitarValor(String prompt) {
    while (true) {
      stdout.write(prompt);
      try {
        return Validadores.validarValorMonetario(stdin.readLineSync());
      } on FormatException catch (e) {
        _exibirErro(e.message);
      }
    }
  }

  String _solicitarCategoria(TipoMovimentacao tipo) {
    final opcoes = Validadores.categoriasPorTipo(tipo);

    while (true) {
      print('Categorias sugeridas para ${tipo.rotulo}:');
      for (var i = 0; i < opcoes.length; i++) {
        print('  ${i + 1}. ${opcoes[i]}');
      }
      final opcaoCustom = opcoes.length + 1;
      print('  $opcaoCustom. Digitar outra categoria');
      stdout.write('Escolha uma opção (1-$opcaoCustom): ');

      try {
        final escolha = Validadores.validarOpcaoMenu(
          stdin.readLineSync(),
          1,
          opcaoCustom,
        );
        if (escolha == opcaoCustom) {
          return _solicitarTexto('Nome da categoria: ', 'Categoria');
        }
        return opcoes[escolha - 1];
      } on FormatException catch (e) {
        _exibirErro(e.message);
      }
    }
  }

  int _solicitarId(String prompt) {
    while (true) {
      stdout.write(prompt);
      try {
        return Validadores.validarId(stdin.readLineSync());
      } on FormatException catch (e) {
        _exibirErro(e.message);
      }
    }
  }

  DateTime _solicitarData(String prompt) {
    while (true) {
      stdout.write(prompt);
      try {
        return Validadores.validarData(stdin.readLineSync());
      } on FormatException catch (e) {
        _exibirErro(e.message);
      }
    }
  }

  bool _solicitarConfirmacao(String prompt) {
    while (true) {
      stdout.write(CoresTerminal.colorir(prompt, CoresTerminal.amarelo));
      final resposta = (stdin.readLineSync() ?? '').trim().toUpperCase();
      if (resposta == 'S' || resposta == 'SIM') return true;
      if (resposta == 'N' || resposta == 'NAO' || resposta == 'NÃO') return false;
      _exibirErro('Responda com S (Sim) ou N (Não).');
    }
  }

  void _pausar() {
    print('');
    stdout.write(
      CoresTerminal.colorir(
        'Pressione ENTER para voltar ao menu principal...',
        CoresTerminal.fraco,
      ),
    );
    stdin.readLineSync();
  }

  void _exibirSucesso(String mensagem) {
    print(CoresTerminal.colorir('✔ $mensagem', CoresTerminal.verdeDestaque));
  }

  void _exibirAlerta(String mensagem) {
    print(CoresTerminal.colorir('⚠ $mensagem', CoresTerminal.amareloDestaque));
  }

  void _exibirErro(String mensagem) {
    print(CoresTerminal.colorir('✖ $mensagem', CoresTerminal.vermelhoDestaque));
  }

  void _exibirDespedida() {
    print('');
    print(CoresTerminal.colorir('========================================', CoresTerminal.azulPrincipal));
    print(
      CoresTerminal.colorir(
        'Obrigado por utilizar o MY FINANCE PRO!',
        CoresTerminal.azulDestaque,
      ),
    );
    print(
      CoresTerminal.colorir(
        'Controle inteligente. Futuro financeiro melhor.',
        CoresTerminal.ciano,
      ),
    );
    print(CoresTerminal.colorir('========================================', CoresTerminal.azulPrincipal));
  }
}
