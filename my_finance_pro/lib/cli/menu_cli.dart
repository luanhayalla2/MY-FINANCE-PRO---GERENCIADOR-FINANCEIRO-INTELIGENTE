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
import '../utils/relogio_animado_terminal.dart';
import '../utils/validadores.dart';

/// Interface de linha de comando (CLI) Enterprise Premium do MY FINANCE PRO.
class MenuCli {
  final GerenciadorFinanceiro _gerenciador;

  MenuCli(this._gerenciador);

  /// Inicia o sistema com inicialização cinematográfica e mantém o menu em execução.
  Future<void> iniciar() async {
    await AnimacoesTerminal.iniciarSistema();
    await RelogioAnimadoTerminal.iniciarRelogio(ciclos: 6);

    try {
      var executando = true;
      while (executando) {
        _exibirMenuPrincipal();
        final entrada = stdin.readLineSync();
        if (entrada == null) {
          break;
        }

        try {
          final opcao = Validadores.validarOpcaoMenu(entrada, 0, 17);
          switch (opcao) {
            case 1:
              await AnimacoesTerminal.transicaoTela('DASHBOARD EXECUTIVO');
              await DashboardExecutivo.exibirDashboard(_gerenciador);
            case 2:
              await _fluxoCadastrar();
            case 3:
              await _fluxoListar();
            case 4:
              await _fluxoConsultarPorId();
            case 5:
              await _fluxoFiltrar();
            case 6:
              await _fluxoEditar();
            case 7:
              await _fluxoExcluir();
            case 8:
              await _fluxoResumoFinanceiro();
            case 9:
              await _fluxoRelatoriosAvancados();
            case 10:
              await DashboardExecutivo.exibirMyFinanceAi(_gerenciador);
            case 11:
              await _fluxoMetasECofre();
            case 12:
              await _fluxoRadarFinanceiro();
            case 13:
              DashboardExecutivo.exibirHistoricoOperacoes(_gerenciador);
            case 14:
              await _fluxoExportarRelatorios();
            case 15:
              await _fluxoConfiguracoes();
            case 16:
              await _fluxoCarregarDadosDemonstrativos();
            case 17:
              await RelogioAnimadoTerminal.iniciarRelogio(ciclos: 12);
            case 0:
              executando = false;
              RelogioAnimadoTerminal.pararRelogio();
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
    } finally {
      RelogioAnimadoTerminal.pararRelogio();
    }
  }

  void _exibirMenuPrincipal() {
    print('');
    RelogioAnimadoTerminal.exibirCabecalhoRelogio();
    print(
      CoresTerminal.colorir(
        'MY FINANCE PRO — ENTERPRISE PREMIUM',
        CoresTerminal.destaque,
      ),
    );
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
    print('1.  Dashboard executivo');
    print('2.  Cadastrar movimentação');
    print('3.  Listar movimentações');
    print('4.  Consultar por ID');
    print('5.  Filtrar movimentações');
    print('6.  Editar movimentação');
    print('7.  Excluir movimentação');
    print('8.  Resumo financeiro');
    print('9.  Relatórios avançados');
    print('10. MY FINANCE AI');
    print('11. Metas financeiras & Cofre');
    print('12. Radar financeiro');
    print('13. Histórico de atividades');
    print('14. Exportar relatórios');
    print('15. Configurações & Modo Apresentação');
    print('16. Carregar dados demonstrativos');
    print('17. Relógio digital em tempo real');
    print('0.  Encerrar sistema');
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
    await AnimacoesTerminal.transicaoTela('CADASTRAR MOVIMENTAÇÃO');

    final tipo = _solicitarTipo();
    final descricao = _solicitarTexto('Descrição: ', 'Descrição');
    final valor = _solicitarValor('Valor (ex: 150,50): ');
    final categoria = _solicitarCategoria(tipo);
    final recorrente = _solicitarConfirmacao(
      'Esta movimentação é recorrente? (S/N): ',
    );

    print('');
    print(
      CoresTerminal.colorir('Resumo do cadastro:', CoresTerminal.cianoDestaque),
    );
    print('  Tipo:       ${tipo.rotulo}');
    print('  Descrição:  $descricao');
    print('  Valor:      ${FormatadorMonetario.formatarReais(valor)}');
    print('  Categoria:  $categoria');
    print('  Recorrente: ${recorrente ? "Sim" : "Não"}');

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
        recorrente: recorrente,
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
    await AnimacoesTerminal.transicaoTela('CONSULTAR POR ID');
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
    await AnimacoesTerminal.transicaoTela('FILTRAR MOVIMENTAÇÕES');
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
    await AnimacoesTerminal.transicaoTela('EDITAR MOVIMENTAÇÃO');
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
      print('6. Recorrência (${mov.recorrente ? "Sim" : "Não"})');
      print('0. Concluir edição');
      stdout.write('Escolha uma opção: ');

      try {
        final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 0, 6);
        switch (opcao) {
          case 0:
            editando = false;
            await AnimacoesTerminal.mostrarCarregamento<void>(
              'Recalculando indicadores financeiros',
              duracaoMinima: const Duration(milliseconds: 240),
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
          case 6:
            final novaRec = !mov.recorrente;
            _gerenciador.editarMovimentacao(id: id, recorrente: novaRec);
            await AnimacoesTerminal.mostrarSucesso(
              'Recorrência alterada para ${novaRec ? "Sim" : "Não"}.',
            );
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
    await AnimacoesTerminal.transicaoTela('EXCLUIR MOVIMENTAÇÃO');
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
    await AnimacoesTerminal.transicaoTela('RESUMO FINANCEIRO');
    final resumo = await AnimacoesTerminal.mostrarCarregamento(
      'Calculando seu resumo financeiro',
      tarefa: () => _gerenciador.gerarResumoAssincrono(
        atraso: const Duration(milliseconds: 260),
      ),
    );
    await AnimacoesTerminal.mostrarBarraProgresso(
      'Consolidando receitas, despesas e saldo',
      duracaoTotal: const Duration(milliseconds: 240),
    );
    RelatorioFinanceiro.exibirResumoFinanceiro(resumo);
  }

  Future<void> _fluxoRelatoriosAvancados() async {
    await AnimacoesTerminal.transicaoTela('RELATÓRIOS AVANÇADOS');
    print('1. Relatório de receitas');
    print('2. Relatório de despesas');
    print('3. Relatório por categoria (gráfico em barras)');
    print('4. Relatório mensal e comparação entre períodos');
    print('5. Exportar relatório executivo completo (.PDF)');
    print('6. Exportar movimentações (.PDF)');
    print('0. Voltar');
    stdout.write('Escolha uma opção: ');

    final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 0, 6);
    switch (opcao) {
      case 0:
        return;
      case 1:
        final receitas = await AnimacoesTerminal.mostrarCarregamento(
          'Gerando relatório de receitas',
          duracaoMinima: const Duration(milliseconds: 220),
          tarefa: () async =>
              _gerenciador.filtrarPorTipo(TipoMovimentacao.receita),
        );
        RelatorioFinanceiro.exibirTabelaMovimentacoes(
          receitas,
          titulo: 'RELATÓRIO DE RECEITAS',
        );
      case 2:
        final despesas = await AnimacoesTerminal.mostrarCarregamento(
          'Gerando relatório de despesas',
          duracaoMinima: const Duration(milliseconds: 220),
          tarefa: () async =>
              _gerenciador.filtrarPorTipo(TipoMovimentacao.despesa),
        );
        RelatorioFinanceiro.exibirTabelaMovimentacoes(
          despesas,
          titulo: 'RELATÓRIO DE DESPESAS',
        );
      case 3:
        await AnimacoesTerminal.mostrarCarregamento<void>(
          'Agrupando categorias e ordenando resultados',
          duracaoMinima: const Duration(milliseconds: 240),
        );
        RelatorioFinanceiro.exibirRelatorioCategorias(_gerenciador);
      case 4:
        await DashboardExecutivo.exibirComparacaoMensal(_gerenciador);
      case 5:
        final caminho = await AnimacoesTerminal.mostrarCarregamento(
          'Gerando relatório executivo PDF',
          tarefa: () => ExportadorRelatorio.exportar(
            gerenciador: _gerenciador,
            formato: 'pdf',
          ),
        );
        await AnimacoesTerminal.mostrarSucesso(
          'Relatório PDF exportado para: $caminho',
        );
      case 6:
        final caminho = await AnimacoesTerminal.mostrarCarregamento(
          'Exportando movimentações PDF',
          tarefa: () => ExportadorRelatorio.exportar(
            gerenciador: _gerenciador,
            formato: 'pdf_movimentacoes',
          ),
        );
        await AnimacoesTerminal.mostrarSucesso(
          'Arquivo PDF de movimentações exportado para: $caminho',
        );
    }
  }

  Future<void> _fluxoMetasECofre() async {
    var gerenciando = true;
    while (gerenciando) {
      DashboardExecutivo.exibirMetas(_gerenciador);
      print('1. Criar meta de economia');
      print('2. Criar teto de gastos por categoria');
      print('3. Registrar contribuição em meta de economia');
      print('4. Remover meta');
      print('5. Depositar no Cofre de Economia');
      print('6. Resgatar do Cofre de Economia');
      print('0. Voltar ao menu principal');
      stdout.write('Escolha uma opção: ');

      final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 0, 6);
      switch (opcao) {
        case 0:
          gerenciando = false;
        case 1:
          final titulo = _solicitarTexto('Título da meta: ', 'Título');
          final alvo = _solicitarValor('Valor desejado (ex: 5000,00): ');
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
          final titulo = _solicitarTexto('Título do teto/alerta: ', 'Título');
          final categoria = _solicitarCategoria(TipoMovimentacao.despesa);
          final limite = _solicitarValor('Valor máximo (ex: 800,00): ');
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
          final id = _solicitarId('ID da meta de economia: ');
          final valor = _solicitarValor('Valor da contribuição: ');
          _gerenciador.contribuirParaMeta(id: id, valorContribuicao: valor);
          await AnimacoesTerminal.mostrarSucesso(
            'Contribuição registrada com sucesso!',
          );
        case 4:
          final id = _solicitarId('ID da meta para remover: ');
          _gerenciador.removerMeta(id);
          await AnimacoesTerminal.mostrarSucesso('Meta #$id removida!');
        case 5:
          final valor = _solicitarValor('Valor para depositar no cofre: ');
          _gerenciador.depositarNoCofre(valor);
          await AnimacoesTerminal.mostrarSucesso(
            'Depósito realizado! Saldo do cofre: '
            '${FormatadorMonetario.formatarReais(_gerenciador.saldoCofre)}',
          );
        case 6:
          final valor = _solicitarValor('Valor para resgatar do cofre: ');
          _gerenciador.resgatarDoCofre(valor);
          await AnimacoesTerminal.mostrarSucesso(
            'Resgate realizado! Saldo do cofre: '
            '${FormatadorMonetario.formatarReais(_gerenciador.saldoCofre)}',
          );
      }
    }
  }

  Future<void> _fluxoRadarFinanceiro() async {
    await DashboardExecutivo.exibirRadarFinanceiro(_gerenciador);
    print('');
    print('1. Definir limite global de despesas');
    print('2. Remover limite global de despesas');
    print('0. Voltar');
    stdout.write('Escolha uma opção: ');

    final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 0, 2);
    switch (opcao) {
      case 0:
        return;
      case 1:
        final limite = _solicitarValor('Novo limite global de despesas: ');
        _gerenciador.definirLimiteDespesasGlobal(limite);
        await AnimacoesTerminal.mostrarSucesso(
          'Limite global configurado para '
          '${FormatadorMonetario.formatarReais(limite)}.',
        );
      case 2:
        _gerenciador.definirLimiteDespesasGlobal(null);
        await AnimacoesTerminal.mostrarSucesso(
          'Limite global de despesas removido.',
        );
    }
  }

  Future<void> _fluxoExportarRelatorios() async {
    await AnimacoesTerminal.transicaoTela('EXPORTAR RELATÓRIOS');
    print('1. Exportar relatório executivo completo (.TXT)');
    print('2. Exportar movimentações (.CSV)');
    print('3. Exportar relatório executivo completo (.PDF)');
    print('4. Exportar movimentações (.PDF)');
    print('0. Voltar');
    stdout.write('Escolha uma opção: ');

    final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 0, 4);
    switch (opcao) {
      case 0:
        return;
      case 1:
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
      case 2:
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
      case 3:
        final caminho = await AnimacoesTerminal.mostrarCarregamento(
          'Gerando relatório executivo PDF',
          tarefa: () => ExportadorRelatorio.exportar(
            gerenciador: _gerenciador,
            formato: 'pdf',
          ),
        );
        await AnimacoesTerminal.mostrarSucesso(
          'Relatório PDF exportado para: $caminho',
        );
      case 4:
        final caminho = await AnimacoesTerminal.mostrarCarregamento(
          'Exportando movimentações PDF',
          tarefa: () => ExportadorRelatorio.exportar(
            gerenciador: _gerenciador,
            formato: 'pdf_movimentacoes',
          ),
        );
        await AnimacoesTerminal.mostrarSucesso(
          'Arquivo PDF de movimentações exportado para: $caminho',
        );
    }
  }

  Future<void> _fluxoConfiguracoes() async {
    await AnimacoesTerminal.transicaoTela('CONFIGURAÇÕES & MODO APRESENTAÇÃO');
    print('Tema atual:    ${CoresTerminal.temaAtual.nome}');
    print(
      'Animações:     ${AnimacoesTerminal.animacoesAtivas ? "Ativadas" : "Desativadas"}',
    );
    print(
      'Relógio anim.: ${RelogioAnimadoTerminal.animacoesAtivas ? "Ativado" : "Estático"}',
    );
    print(
      'Cores ANSI:    ${CoresTerminal.coresAtivas ? "Ativadas" : "Desativadas"}',
    );
    print(
      'Modo compacto: ${CoresTerminal.modoCompacto ? "Ativado" : "Desativado"}',
    );
    print('');
    print('1. Tema Corporativo Azul (Padrão)');
    print('2. Tema Esmeralda Executivo');
    print('3. Tema Alto Contraste');
    print('4. Alternar animações (Ativar/Desativar)');
    print('5. Alternar cores ANSI (Ativar/Desativar)');
    print('6. Alternar modo compacto (Ativar/Desativar)');
    print('7. Iniciar Modo Apresentação (vitrine guiada)');
    print('8. Alternar animação do relógio (Tempo Real / Estático)');
    print('9. Exibir Relógio Digital em Tempo Real');
    print('0. Voltar');
    stdout.write('Escolha uma opção: ');

    final opcao = Validadores.validarOpcaoMenu(stdin.readLineSync(), 0, 9);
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
        final novo = !AnimacoesTerminal.animacoesAtivas;
        AnimacoesTerminal.definirAnimacoesAtivas(novo);
        await AnimacoesTerminal.mostrarSucesso(
          'Animações ${novo ? "ativadas" : "desativadas"}.',
        );
      case 5:
        final novo = !CoresTerminal.coresAtivas;
        CoresTerminal.definirCoresAtivas(novo);
        await AnimacoesTerminal.mostrarSucesso(
          'Cores ANSI ${novo ? "ativadas" : "desativadas"}.',
        );
      case 6:
        final novo = !CoresTerminal.modoCompacto;
        CoresTerminal.definirModoCompacto(novo);
        await AnimacoesTerminal.mostrarSucesso(
          'Modo compacto ${novo ? "ativado" : "desativado"}.',
        );
      case 7:
        await _executarModoApresentacao();
      case 8:
        final novo = !RelogioAnimadoTerminal.animacoesAtivas;
        RelogioAnimadoTerminal.definirAnimacoesAtivas(novo);
        await AnimacoesTerminal.mostrarSucesso(
          'Animação do relógio ${novo ? "ativada" : "desativada (estático)"}.',
        );
      case 9:
        await RelogioAnimadoTerminal.iniciarRelogio(ciclos: 6);
    }
  }

  Future<void> _executarModoApresentacao() async {
    await AnimacoesTerminal.transicaoTela('MODO APRESENTAÇÃO');
    if (_gerenciador.quantidadeMovimentacoes == 0 &&
        !_gerenciador.dadosDemonstrativosCarregados) {
      _gerenciador.carregarDadosDemonstrativos();
      await AnimacoesTerminal.mostrarSucesso(
        'Dados demonstrativos carregados para a apresentação.',
      );
    }

    await DashboardExecutivo.exibirDashboard(_gerenciador);
    RelatorioFinanceiro.exibirRelatorioCategorias(_gerenciador);
    await DashboardExecutivo.exibirMyFinanceAi(_gerenciador);
    await DashboardExecutivo.exibirRadarFinanceiro(_gerenciador);
  }

  Future<void> _fluxoCarregarDadosDemonstrativos() async {
    await AnimacoesTerminal.transicaoTela('CARREGAR DADOS DEMONSTRATIVOS');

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
