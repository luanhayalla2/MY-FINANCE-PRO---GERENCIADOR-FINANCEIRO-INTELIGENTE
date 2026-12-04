import 'dart:io';

import '../models/meta_financeira.dart';
import '../models/movimentacao.dart';
import '../reports/dashboard_executivo.dart';
import '../reports/relatorio_financeiro.dart';
import '../services/exportador_relatorio.dart';
import '../services/gerenciador_financeiro.dart';
import '../utils/animacoes_terminal.dart';
import '../utils/cores_terminal.dart';
import '../utils/formatador_monetario.dart';
import '../utils/validadores.dart';

/// Interface de linha de comando (CLI) interativa do MY FINANCE PRO.
class MenuCli {
  final GerenciadorFinanceiro _gerenciador;

  MenuCli(this._gerenciador);

  /// Inicia o sistema com tela animada de abertura e mantém o menu em execução.
  Future<void> iniciar() async {
    await AnimacoesTerminal.iniciarSistema();

    var executando = true;
    while (executando) {
      _exibirMenuPrincipal();
      final entrada = stdin.readLineSync();
      if (entrada == null) {
        break;
      }

      try {
        final opcao = Validadores.validarOpcaoMenu(entrada, 0, 16);
        switch (opcao) {
          case 1:
            await _fluxoCadastrar();
          case 2:
            await _fluxoListar();
          case 3:
            await _fluxoConsultarPorId();
          case 4:
            await _fluxoFiltrar();
          case 5:
            await _fluxoEditar();
          case 6:
            await _fluxoExcluir();
          case 7:
            await _fluxoResumoFinanceiro();
          case 8:
            await _fluxoRelatorioCategorias();
          case 9:
            await _fluxoAnaliseInteligente();
          case 10:
            await _fluxoCarregarDadosDemonstrativos();
          case 11:
            await DashboardExecutivo.exibirDashboard(_gerenciador);
          case 12:
            await DashboardExecutivo.exibirMyFinanceAi(_gerenciador);
          case 13:
            await _fluxoMetas();
          case 14:
            await DashboardExecutivo.exibirComparacaoMensal(_gerenciador);
          case 15:
            await _fluxoHistoricoEExportacao();
          case 16:
            await _fluxoConfiguracoesVisuais();
          case 0:
            executando = false;
            await AnimacoesTerminal.encerrarSistema();
        }
      } on FormatException catch (e) {
        await AnimacoesTerminal.mostrarErro(e.message);
      } catch (e) {
        await AnimacoesTerminal.mostrarErro('Erro inesperado: $e');
      }

      if (executando) {
        _pausar();
      }
    }
  }

  void _exibirMenuPrincipal() {
    print('');
    print(CoresTerminal.colorir('MY FINANCE PRO', CoresTerminal.destaque));
    print(
      CoresTerminal.colorir(
        'Controle inteligente. Futuro financeiro melhor.',
        CoresTerminal.info,
      ),
    );
    print(
      CoresTerminal.colorir(
        '========================================',
        CoresTerminal.primaria,
      ),
    );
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
    print(
      CoresTerminal.colorir('--- RECURSOS ENTERPRISE ---', CoresTerminal.info),
    );
    print('11. Dashboard executivo');
    print('12. Assistente MY FINANCE AI & Conquistas');
    print('13. Metas financeiras & Alertas');
    print('14. Comparação mensal');
    print('15. Histórico de operações & Exportar relatório');
    print('16. Configurações visuais (Tema e Animações)');
    print('0. Sair');
    print('');
    print(
      CoresTerminal.colorir(
        '========================================',
        CoresTerminal.primaria,
      ),
    );
    stdout.write(
      CoresTerminal.colorir('Escolha uma opção: ', CoresTerminal.brancoNegrito),
    );
  }

  Future<void> _fluxoCadastrar() async {
    print('');
    print(
      CoresTerminal.colorir(
        '--- CADASTRAR MOVIMENTAÇÃO ---',
        CoresTerminal.destaque,
      ),
    );

    final tipo = _solicitarTipo();
    final descricao = _solicitarTexto('Descrição: ', 'Descrição');
    final valor = _solicitarValor('Valor (ex: 150,50): ');
    final categoria = _solicitarCategoria(tipo);

    print('');
    print(
      CoresTerminal.colorir('Resumo do cadastro:', CoresTerminal.cianoDestaque),
    );
    print('  Tipo:      ${tipo.rotulo}');
    print('  Descrição: $descricao');
    print('  Valor:     ${FormatadorMonetario.formatarReais(valor)}');
    print('  Categoria: $categoria');

    if (!_solicitarConfirmacao('Confirmar cadastro? (S/N): ')) {
      await AnimacoesTerminal.mostrarAviso('Cadastro cancelado pelo usuário.');
      return;
    }

    final criada = await AnimacoesTerminal.mostrarCarregamento(
      'Validando, registrando e atualizando indicadores',
      tarefa: () async => _gerenciador.cadastrarMovimentacao(
        descricao: descricao,
        valor: valor,
        tipo: tipo,
        categoria: categoria,
      ),
    );

    await AnimacoesTerminal.mostrarSucesso(
      'Movimentação #${criada.id} cadastrada com sucesso!',
    );
  }

  Future<void> _fluxoListar() async {
    final movimentacoes = await AnimacoesTerminal.mostrarCarregamento(
      'Carregando movimentações registradas',
      duracaoMinima: const Duration(milliseconds: 220),
      tarefa: () async => _gerenciador.movimentacoes,
    );
    RelatorioFinanceiro.exibirTabelaMovimentacoes(
      movimentacoes,
      titulo: 'TODAS AS MOVIMENTAÇÕES',
    );
  }

  Future<void> _fluxoConsultarPorId() async {
    print('');
    print(
      CoresTerminal.colorir('--- CONSULTAR POR ID ---', CoresTerminal.destaque),
    );
    final id = _solicitarId('Informe o ID da movimentação: ');
    final mov = await AnimacoesTerminal.mostrarCarregamento(
      'Localizando registro #$id',
      duracaoMinima: const Duration(milliseconds: 220),
      tarefa: () async => _gerenciador.buscarPorId(id),
    );

    if (mov == null) {
      await AnimacoesTerminal.mostrarErro(
        'Nenhuma movimentação encontrada com o ID #$id.',
      );
      return;
    }

    RelatorioFinanceiro.exibirDetalhesMovimentacao(mov);
  }

  Future<void> _fluxoFiltrar() async {
    print('');
    print(
      CoresTerminal.colorir(
        '--- FILTRAR MOVIMENTAÇÕES ---',
        CoresTerminal.destaque,
      ),
    );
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
        final receitas = await AnimacoesTerminal.mostrarCarregamento(
          'Filtrando receitas cadastradas',
          duracaoMinima: const Duration(milliseconds: 220),
          tarefa: () async =>
              _gerenciador.filtrarPorTipo(TipoMovimentacao.receita),
        );
        RelatorioFinanceiro.exibirTabelaMovimentacoes(
          receitas,
          titulo: 'FILTRO: RECEITAS',
        );
      case 2:
        final despesas = await AnimacoesTerminal.mostrarCarregamento(
          'Filtrando despesas cadastradas',
          duracaoMinima: const Duration(milliseconds: 220),
          tarefa: () async =>
              _gerenciador.filtrarPorTipo(TipoMovimentacao.despesa),
        );
        RelatorioFinanceiro.exibirTabelaMovimentacoes(
          despesas,
          titulo: 'FILTRO: DESPESAS',
        );
      case 3:
        final categoria = _solicitarTexto('Informe a categoria: ', 'Categoria');
        final porCategoria = await AnimacoesTerminal.mostrarCarregamento(
          'Filtrando categoria "$categoria"',
          duracaoMinima: const Duration(milliseconds: 220),
          tarefa: () async => _gerenciador.filtrarPorCategoria(categoria),
        );
        RelatorioFinanceiro.exibirTabelaMovimentacoes(
          porCategoria,
          titulo: 'FILTRO: CATEGORIA "${categoria.toUpperCase()}"',
        );
      case 4:
        final inicio = _solicitarData('Data inicial (dd/mm/aaaa): ');
        final fim = _solicitarData('Data final (dd/mm/aaaa): ');
        try {
          final resultado = await AnimacoesTerminal.mostrarCarregamento(
            'Filtrando movimentações por período',
            duracaoMinima: const Duration(milliseconds: 220),
            tarefa: () async => _gerenciador.filtrarPorPeriodo(inicio, fim),
          );
          RelatorioFinanceiro.exibirTabelaMovimentacoes(
            resultado,
            titulo:
                'FILTRO: PERÍODO ${FormatadorMonetario.formatarData(inicio)} '
                'a ${FormatadorMonetario.formatarData(fim)}',
          );
        } on ArgumentError catch (e) {
          await AnimacoesTerminal.mostrarErro(e.message.toString());
        }
    }
  }

  Future<void> _fluxoEditar() async {
    print('');
    print(
      CoresTerminal.colorir(
        '--- EDITAR MOVIMENTAÇÃO ---',
        CoresTerminal.destaque,
      ),
    );
    final id = _solicitarId('Informe o ID da movimentação que deseja editar: ');
    final mov = _gerenciador.buscarPorId(id);

    if (mov == null) {
      await AnimacoesTerminal.mostrarErro(
        'Não é possível editar: ID #$id não existe.',
      );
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
            await AnimacoesTerminal.mostrarCarregamento<void>(
              'Recalculando indicadores financeiros',
              duracaoMinima: const Duration(milliseconds: 280),
            );
            await AnimacoesTerminal.mostrarSucesso(
              'Edição da movimentação #$id concluída. Indicadores atualizados.',
            );
          case 1:
            final novoTipo = _solicitarTipo();
            _gerenciador.editarMovimentacao(id: id, tipo: novoTipo);
            await AnimacoesTerminal.mostrarSucesso('Tipo atualizado.');
          case 2:
            final novaDesc = _solicitarTexto('Nova descrição: ', 'Descrição');
            _gerenciador.editarMovimentacao(id: id, descricao: novaDesc);
            await AnimacoesTerminal.mostrarSucesso('Descrição atualizada.');
          case 3:
            final novoValor = _solicitarValor('Novo valor (ex: 250,00): ');
            _gerenciador.editarMovimentacao(id: id, valor: novoValor);
            await AnimacoesTerminal.mostrarSucesso('Valor atualizado.');
          case 4:
            final novaCat = _solicitarCategoria(mov.tipo);
            _gerenciador.editarMovimentacao(id: id, categoria: novaCat);
            await AnimacoesTerminal.mostrarSucesso('Categoria atualizada.');
          case 5:
            final novaData = _solicitarData('Nova data (dd/mm/aaaa): ');
            _gerenciador.editarMovimentacao(id: id, data: novaData);
            await AnimacoesTerminal.mostrarSucesso('Data atualizada.');
        }
      } on FormatException catch (e) {
        await AnimacoesTerminal.mostrarErro(e.message);
      } on StateError catch (e) {
        await AnimacoesTerminal.mostrarErro(e.message);
        editando = false;
      }
    }
  }

  Future<void> _fluxoExcluir() async {
    print('');
    print(
      CoresTerminal.colorir(
        '--- EXCLUIR MOVIMENTAÇÃO ---',
        CoresTerminal.destaque,
      ),
    );
    final id = _solicitarId(
      'Informe o ID da movimentação que deseja excluir: ',
    );
    final mov = _gerenciador.buscarPorId(id);

    if (mov == null) {
      await AnimacoesTerminal.mostrarErro(
        'Não é possível excluir: ID #$id não existe.',
      );
      return;
    }

    RelatorioFinanceiro.exibirDetalhesMovimentacao(mov);

    if (!_solicitarConfirmacao(
      'Tem certeza que deseja excluir este registro? (S/N): ',
    )) {
      await AnimacoesTerminal.mostrarAviso('Exclusão cancelada.');
      return;
    }

    try {
      await AnimacoesTerminal.mostrarCarregamento(
        'Removendo registro e atualizando saldos',
        tarefa: () async => _gerenciador.excluirMovimentacao(id),
      );
      await AnimacoesTerminal.mostrarSucesso(
        'Movimentação #$id excluída com sucesso! Indicadores financeiros recalculados.',
      );
    } on StateError catch (e) {
      await AnimacoesTerminal.mostrarErro(e.message);
    }
  }

  Future<void> _fluxoResumoFinanceiro() async {
    print('');
    final resumo = await AnimacoesTerminal.mostrarCarregamento(
      'Calculando seu resumo financeiro',
      tarefa: () => _gerenciador.gerarResumoAssincrono(
        atraso: const Duration(milliseconds: 300),
      ),
    );
    await AnimacoesTerminal.mostrarBarraProgresso(
      'Consolidando receitas, despesas e saldo',
      duracaoTotal: const Duration(milliseconds: 280),
    );
    RelatorioFinanceiro.exibirResumoFinanceiro(resumo);
  }

  Future<void> _fluxoRelatorioCategorias() async {
    print('');
    await AnimacoesTerminal.mostrarCarregamento<void>(
      'Agrupando categorias e ordenando resultados',
      duracaoMinima: const Duration(milliseconds: 300),
    );
    RelatorioFinanceiro.exibirRelatorioCategorias(_gerenciador);
  }

  Future<void> _fluxoAnaliseInteligente() async {
    await AnimacoesTerminal.animarAnaliseFinanceira(
      totalRegistros: _gerenciador.quantidadeMovimentacoes,
    );
    RelatorioFinanceiro.exibirAnaliseInteligente(_gerenciador);
  }

  Future<void> _fluxoCarregarDadosDemonstrativos() async {
    print('');
    print(
      CoresTerminal.colorir(
        '--- CARREGAR DADOS DEMONSTRATIVOS ---',
        CoresTerminal.destaque,
      ),
    );

    if (_gerenciador.dadosDemonstrativosCarregados) {
      await AnimacoesTerminal.mostrarAviso(
        'Os dados demonstrativos já foram carregados nesta sessão.',
      );
      if (!_solicitarConfirmacao(
        'Deseja carregar novamente e duplicar os registros de exemplo? (S/N): ',
      )) {
        await AnimacoesTerminal.mostrarAviso('Carregamento cancelado.');
        return;
      }
      final quantidade = await AnimacoesTerminal.mostrarCarregamento(
        'Carregando dados demonstrativos',
        tarefa: () async =>
            _gerenciador.carregarDadosDemonstrativos(confirmarDuplicacao: true),
      );
      await AnimacoesTerminal.mostrarSucesso(
        '$quantidade movimentações demonstrativas adicionadas!',
      );
      return;
    }

    final quantidade = await AnimacoesTerminal.mostrarCarregamento(
      'Carregando dados demonstrativos',
      tarefa: () async => _gerenciador.carregarDadosDemonstrativos(),
    );
    await AnimacoesTerminal.mostrarSucesso(
      '$quantidade movimentações demonstrativas carregadas com sucesso!',
    );
  }

  Future<void> _fluxoMetas() async {
    var gerenciandoMetas = true;
    while (gerenciandoMetas) {
      DashboardExecutivo.exibirMetas(_gerenciador);
      print('1. Criar meta de economia');
      print('2. Criar teto de gastos por categoria');
      print('3. Atualizar progresso de meta de economia');
      print('4. Remover meta');
      print('0. Voltar ao menu principal');
      stdout.write('Escolha uma opção: ');

      final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 0, 4);
      switch (opcao) {
        case 0:
          gerenciandoMetas = false;
        case 1:
          final titulo = _solicitarTexto('Título da meta: ', 'Título');
          final alvo = _solicitarValor('Valor alvo (ex: 5000,00): ');
          stdout.write('Valor inicial já economizado (ENTER para R\$ 0,00): ');
          final entradaInicial = (stdin.readLineSync() ?? '').trim();
          final atual = entradaInicial.isEmpty
              ? 0.0
              : Validadores.validarValorMonetario(entradaInicial);
          _gerenciador.cadastrarMeta(
            titulo: titulo,
            tipo: TipoMeta.economia,
            valorAlvo: alvo,
            valorAtual: atual,
          );
          await AnimacoesTerminal.mostrarSucesso('Meta de economia criada!');
        case 2:
          final titulo = _solicitarTexto('Título do alerta/teto: ', 'Título');
          final categoria = _solicitarCategoria(TipoMovimentacao.despesa);
          final limite = _solicitarValor('Valor máximo mensal (ex: 800,00): ');
          _gerenciador.cadastrarMeta(
            titulo: titulo,
            tipo: TipoMeta.limiteCategoria,
            valorAlvo: limite,
            categoriaAlvo: categoria,
          );
          await AnimacoesTerminal.mostrarSucesso(
            'Teto de gastos para $categoria configurado!',
          );
        case 3:
          final id = _solicitarId('ID da meta para atualizar: ');
          final novoValor = _solicitarValor('Novo valor acumulado: ');
          _gerenciador.atualizarProgressoMeta(
            id: id,
            novoValorAtual: novoValor,
          );
          await AnimacoesTerminal.mostrarSucesso(
            'Progresso da meta atualizado!',
          );
        case 4:
          final id = _solicitarId('ID da meta para remover: ');
          _gerenciador.removerMeta(id);
          await AnimacoesTerminal.mostrarSucesso('Meta #$id removida!');
      }
    }
  }

  Future<void> _fluxoHistoricoEExportacao() async {
    print('');
    print(
      CoresTerminal.colorir(
        '--- HISTÓRICO & EXPORTAÇÃO ---',
        CoresTerminal.destaque,
      ),
    );
    print('1. Visualizar histórico de operações da sessão');
    print('2. Exportar relatório completo (.TXT)');
    print('3. Exportar movimentações (.CSV)');
    print('0. Voltar');
    stdout.write('Escolha uma opção: ');

    final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 0, 3);
    switch (opcao) {
      case 0:
        return;
      case 1:
        DashboardExecutivo.exibirHistoricoOperacoes(_gerenciador);
      case 2:
        final caminho = await AnimacoesTerminal.mostrarCarregamento(
          'Gerando relatório executivo TXT',
          tarefa: () => ExportadorRelatorio.exportar(
            gerenciador: _gerenciador,
            formato: 'txt',
          ),
        );
        await AnimacoesTerminal.mostrarSucesso(
          'Relatório TXT exportado para: $caminho',
        );
      case 3:
        final caminho = await AnimacoesTerminal.mostrarCarregamento(
          'Exportando movimentações CSV',
          tarefa: () => ExportadorRelatorio.exportar(
            gerenciador: _gerenciador,
            formato: 'csv',
          ),
        );
        await AnimacoesTerminal.mostrarSucesso(
          'Arquivo CSV exportado para: $caminho',
        );
    }
  }

  Future<void> _fluxoConfiguracoesVisuais() async {
    print('');
    print(
      CoresTerminal.colorir(
        '--- CONFIGURAÇÕES VISUAIS ---',
        CoresTerminal.destaque,
      ),
    );
    print('Tema atual: ${CoresTerminal.temaAtual.nome}');
    print(
      'Animações:  ${AnimacoesTerminal.animacoesAtivas ? "Ativadas" : "Desativadas"}',
    );
    print('');
    print('1. Tema Corporativo Azul (Padrão)');
    print('2. Tema Esmeralda Executivo');
    print('3. Tema Alto Contraste');
    print('4. Alternar animações (Ativar/Desativar)');
    print('0. Voltar');
    stdout.write('Escolha uma opção: ');

    final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 0, 4);
    switch (opcao) {
      case 0:
        return;
      case 1:
        CoresTerminal.definirTema(TemaVisual.corporativoAzul);
        await AnimacoesTerminal.mostrarSucesso(
          'Tema alterado para Corporativo Azul.',
        );
      case 2:
        CoresTerminal.definirTema(TemaVisual.esmeraldaExecutivo);
        await AnimacoesTerminal.mostrarSucesso(
          'Tema alterado para Esmeralda Executivo.',
        );
      case 3:
        CoresTerminal.definirTema(TemaVisual.altoContraste);
        await AnimacoesTerminal.mostrarSucesso(
          'Tema alterado para Alto Contraste.',
        );
      case 4:
        final novoEstado = !AnimacoesTerminal.animacoesAtivas;
        AnimacoesTerminal.definirAnimacoesAtivas(novoEstado);
        await AnimacoesTerminal.mostrarSucesso(
          'Animações ${novoEstado ? "ativadas" : "desativadas"}.',
        );
    }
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
        print(
          CoresTerminal.colorir(
            '[ERRO] ${e.message}',
            CoresTerminal.vermelhoDestaque,
          ),
        );
      }
    }
  }

  String _solicitarTexto(String prompt, String nomeCampo) {
    while (true) {
      stdout.write(prompt);
      try {
        return Validadores.validarTextoObrigatorio(
          stdin.readLineSync(),
          nomeCampo,
        );
      } on FormatException catch (e) {
        print(
          CoresTerminal.colorir(
            '[ERRO] ${e.message}',
            CoresTerminal.vermelhoDestaque,
          ),
        );
      }
    }
  }

  double _solicitarValor(String prompt) {
    while (true) {
      stdout.write(prompt);
      try {
        return Validadores.validarValorMonetario(stdin.readLineSync());
      } on FormatException catch (e) {
        print(
          CoresTerminal.colorir(
            '[ERRO] ${e.message}',
            CoresTerminal.vermelhoDestaque,
          ),
        );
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
        print(
          CoresTerminal.colorir(
            '[ERRO] ${e.message}',
            CoresTerminal.vermelhoDestaque,
          ),
        );
      }
    }
  }

  int _solicitarId(String prompt) {
    while (true) {
      stdout.write(prompt);
      try {
        return Validadores.validarId(stdin.readLineSync());
      } on FormatException catch (e) {
        print(
          CoresTerminal.colorir(
            '[ERRO] ${e.message}',
            CoresTerminal.vermelhoDestaque,
          ),
        );
      }
    }
  }

  DateTime _solicitarData(String prompt) {
    while (true) {
      stdout.write(prompt);
      try {
        return Validadores.validarData(stdin.readLineSync());
      } on FormatException catch (e) {
        print(
          CoresTerminal.colorir(
            '[ERRO] ${e.message}',
            CoresTerminal.vermelhoDestaque,
          ),
        );
      }
    }
  }

  bool _solicitarConfirmacao(String prompt) {
    while (true) {
      stdout.write(CoresTerminal.colorir(prompt, CoresTerminal.amarelo));
      final resposta = (stdin.readLineSync() ?? '').trim().toUpperCase();
      if (resposta == 'S' || resposta == 'SIM') return true;
      if (resposta == 'N' || resposta == 'NAO' || resposta == 'NÃO') {
        return false;
      }
      print(
        CoresTerminal.colorir(
          '[ERRO] Responda com S (Sim) ou N (Não).',
          CoresTerminal.vermelhoDestaque,
        ),
      );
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
}
