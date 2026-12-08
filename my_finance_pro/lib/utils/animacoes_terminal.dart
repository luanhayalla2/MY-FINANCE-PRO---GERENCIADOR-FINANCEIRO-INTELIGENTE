import 'dart:io';

import 'cores_terminal.dart';
import 'formatador_monetario.dart';

/// Níveis de duração para as animações no terminal.
enum NivelAnimacao {
  /// Feedback rápido (sucesso, erro, aviso).
  rapido,

  /// Carregamentos dinâmicos e barras de progresso.
  dinamico,

  /// Fluxos inteligentes (abertura, análise financeira, encerramento).
  inteligente,
}

/// Utilitário de animações assíncronas para CLI compatível com
/// Windows PowerShell e terminal integrado do VS Code.
class AnimacoesTerminal {
  static bool _animacoesAtivas = true;

  /// Indica se as animações estão habilitadas no momento.
  static bool get animacoesAtivas => _animacoesAtivas;

  /// Habilita ou desabilita todas as animações do terminal.
  static void definirAnimacoesAtivas(bool ativo) {
    _animacoesAtivas = ativo;
  }

  /// Tela de inicialização cinematográfica com revelação do logotipo MFP,
  /// barra de progresso e checklist de módulos carregados.
  static Future<void> iniciarSistema() async {
    print('');
    print(
      CoresTerminal.colorir(
        '============================================================',
        CoresTerminal.primaria,
      ),
    );

    if (!CoresTerminal.modoCompacto) {
      for (final linha in CoresTerminal.logotipoMfp) {
        print(
          CoresTerminal.colorir('              $linha', CoresTerminal.destaque),
        );
        if (_animacoesAtivas) {
          await Future.delayed(const Duration(milliseconds: 45));
        }
      }
      print('');
    }

    await mostrarDigitacao(
      '          M Y   F I N A N C E   P R O',
      cor: CoresTerminal.brancoNegrito,
      atrasoPorCaractere: const Duration(milliseconds: 10),
    );
    await mostrarDigitacao(
      '          ENTERPRISE PREMIUM EDITION',
      cor: CoresTerminal.info,
      atrasoPorCaractere: const Duration(milliseconds: 8),
    );
    print('');

    await mostrarBarraProgresso(
      'Inicializando ambiente financeiro',
      duracaoTotal: const Duration(milliseconds: 350),
    );

    print('');
    const etapas = [
      '✓ Núcleo financeiro carregado',
      '✓ Módulos de análise ativos',
      '✓ Sistema de movimentações pronto',
    ];
    for (final etapa in etapas) {
      if (_animacoesAtivas) {
        await Future.delayed(const Duration(milliseconds: 90));
      }
      print(CoresTerminal.colorir('  $etapa', CoresTerminal.verdeDestaque));
    }

    print('');
    await mostrarDigitacao(
      '  Bem-vindo ao seu futuro financeiro.',
      cor: CoresTerminal.cianoDestaque,
      atrasoPorCaractere: const Duration(milliseconds: 10),
    );
    print(
      CoresTerminal.colorir(
        '============================================================',
        CoresTerminal.primaria,
      ),
    );
  }

  /// Exibe uma transição visual limpa entre módulos/telas.
  static Future<void> transicaoTela(String titulo) async {
    if (_animacoesAtivas) {
      await Future.delayed(const Duration(milliseconds: 70));
    }
    print('');
    print(CoresTerminal.colorir('>>> $titulo', CoresTerminal.destaque));
  }

  /// Exibe [texto] com efeito de digitação caractere a caractere.
  static Future<void> mostrarDigitacao(
    String texto, {
    String cor = CoresTerminal.branco,
    Duration atrasoPorCaractere = const Duration(milliseconds: 12),
    bool quebrarLinha = true,
  }) async {
    if (!_animacoesAtivas) {
      if (quebrarLinha) {
        print(CoresTerminal.colorir(texto, cor));
      } else {
        stdout.write(CoresTerminal.colorir(texto, cor));
      }
      return;
    }

    if (CoresTerminal.coresAtivas) {
      stdout.write(cor);
    }
    for (var i = 0; i < texto.length; i++) {
      stdout.write(texto[i]);
      await Future.delayed(atrasoPorCaractere);
    }
    if (CoresTerminal.coresAtivas) {
      stdout.write(CoresTerminal.reset);
    }
    if (quebrarLinha) {
      stdout.writeln();
    }
  }

  /// Exibe um indicador de processamento com pontos animados na mesma linha (`\r`),
  /// aguardando a conclusão real de [tarefa] quando fornecida.
  static Future<T> mostrarCarregamento<T>(
    String mensagem, {
    Future<T> Function()? tarefa,
    Duration duracaoMinima = const Duration(milliseconds: 350),
  }) async {
    if (!_animacoesAtivas) {
      print(CoresTerminal.colorir('  ... $mensagem', CoresTerminal.ciano));
      if (tarefa != null) {
        return await tarefa();
      }
      return null as T;
    }

    const quadros = ['   ', '.  ', '.. ', '...'];
    var indice = 0;
    var concluido = false;
    late T resultado;
    Object? erroCapturado;
    StackTrace? stackCapturada;

    final execucaoTarefa = () async {
      try {
        if (tarefa != null) {
          resultado = await tarefa();
        } else {
          resultado = null as T;
        }
      } catch (e, s) {
        erroCapturado = e;
        stackCapturada = s;
      } finally {
        concluido = true;
      }
    }();

    final inicio = DateTime.now();
    while (!concluido || DateTime.now().difference(inicio) < duracaoMinima) {
      final pontos = quadros[indice % quadros.length];
      stdout.write(
        '\r${CoresTerminal.colorir('  [*] $mensagem$pontos', CoresTerminal.ciano)}',
      );
      indice++;
      await Future.delayed(const Duration(milliseconds: 85));
    }

    await execucaoTarefa;
    stdout.write('\r${' ' * (mensagem.length + 14)}\r');

    if (erroCapturado != null) {
      Error.throwWithStackTrace(erroCapturado!, stackCapturada!);
    }
    return resultado;
  }

  /// Exibe uma barra de progresso com porcentagem atualizada na mesma linha (`\r`).
  static Future<void> mostrarBarraProgresso(
    String rotulo, {
    Duration duracaoTotal = const Duration(milliseconds: 350),
    int larguraBarra = 20,
  }) async {
    final charCheio = CoresTerminal.modoCompacto ? '#' : '█';
    final charVazio = CoresTerminal.modoCompacto ? '-' : '░';

    if (!_animacoesAtivas) {
      final barra = charCheio * larguraBarra;
      print(
        CoresTerminal.colorir('  $rotulo [$barra] 100%', CoresTerminal.ciano),
      );
      return;
    }

    const passos = 10;
    final intervalo = Duration(
      milliseconds: (duracaoTotal.inMilliseconds / passos).round().clamp(
        15,
        180,
      ),
    );

    for (var i = 0; i <= passos; i++) {
      final percentual = (i * 100) ~/ passos;
      final preenchidos = (i * larguraBarra) ~/ passos;
      final vazios = larguraBarra - preenchidos;
      final barra = '${charCheio * preenchidos}${charVazio * vazios}';

      stdout.write(
        '\r  ${CoresTerminal.colorir(rotulo, CoresTerminal.ciano)} '
        '${CoresTerminal.colorir('[$barra]', CoresTerminal.destaque)} '
        '${CoresTerminal.colorir('${percentual.toString().padLeft(3)}%', CoresTerminal.verdeDestaque)}',
      );
      if (i < passos) {
        await Future.delayed(intervalo);
      }
    }
    stdout.writeln();
  }

  /// Anima um contador numérico em reais (`R$`) na mesma linha (`\r`).
  static Future<void> animarContadorValor(
    String rotulo,
    double valorFinal, {
    String cor = CoresTerminal.verdeDestaque,
    Duration duracao = const Duration(milliseconds: 280),
  }) async {
    if (!_animacoesAtivas) {
      print(
        '$rotulo${CoresTerminal.colorir(FormatadorMonetario.formatarReais(valorFinal), cor)}',
      );
      return;
    }

    const passos = 8;
    final intervalo = Duration(
      milliseconds: (duracao.inMilliseconds / passos).round().clamp(15, 90),
    );

    for (var i = 1; i <= passos; i++) {
      final valorParcial = valorFinal * (i / passos);
      final formatado = FormatadorMonetario.formatarReais(valorParcial);
      stdout.write('\r$rotulo${CoresTerminal.colorir(formatado, cor)}   ');
      if (i < passos) {
        await Future.delayed(intervalo);
      }
    }
    stdout.writeln();
  }

  /// Exibe mensagem de sucesso (Nível 1 - Rápido).
  static Future<void> mostrarSucesso(String mensagem) async {
    if (_animacoesAtivas) {
      await Future.delayed(const Duration(milliseconds: 40));
    }
    print(CoresTerminal.colorir('✓ $mensagem', CoresTerminal.verdeDestaque));
  }

  /// Exibe mensagem de erro (Nível 1 - Rápido).
  static Future<void> mostrarErro(String mensagem) async {
    if (_animacoesAtivas) {
      await Future.delayed(const Duration(milliseconds: 40));
    }
    print(
      CoresTerminal.colorir('[ERRO] $mensagem', CoresTerminal.vermelhoDestaque),
    );
  }

  /// Exibe mensagem de alerta/aviso (Nível 1 - Rápido).
  static Future<void> mostrarAviso(String mensagem) async {
    if (_animacoesAtivas) {
      await Future.delayed(const Duration(milliseconds: 40));
    }
    print(
      CoresTerminal.colorir('[AVISO] $mensagem', CoresTerminal.amareloDestaque),
    );
  }

  /// Animação contextual inteligente para o módulo MY FINANCE AI (Nível 3).
  static Future<void> animarAnaliseFinanceira({
    required int totalRegistros,
  }) async {
    print('');
    await mostrarDigitacao(
      'Iniciando MY FINANCE AI ($totalRegistros registro(s))...',
      cor: CoresTerminal.cianoDestaque,
      atrasoPorCaractere: const Duration(milliseconds: 8),
    );
    await mostrarCarregamento<void>(
      'Identificando receitas e agrupando despesas',
      duracaoMinima: const Duration(milliseconds: 220),
    );
    await mostrarCarregamento<void>(
      'Comparando categorias e calculando indicadores',
      duracaoMinima: const Duration(milliseconds: 220),
    );
    await mostrarBarraProgresso(
      'Consolidando diagnóstico financeiro',
      duracaoTotal: const Duration(milliseconds: 240),
    );
  }

  /// Tela animada de encerramento do sistema.
  static Future<void> encerrarSistema() async {
    print('');
    await mostrarCarregamento<void>(
      'Finalizando sessão do MY FINANCE PRO',
      duracaoMinima: const Duration(milliseconds: 260),
    );
    print(
      CoresTerminal.colorir(
        '============================================================',
        CoresTerminal.primaria,
      ),
    );
    await mostrarDigitacao(
      '  Obrigado por utilizar o MY FINANCE PRO!',
      cor: CoresTerminal.destaque,
      atrasoPorCaractere: const Duration(milliseconds: 10),
    );
    await mostrarDigitacao(
      '  Controle inteligente. Futuro financeiro melhor.',
      cor: CoresTerminal.info,
      atrasoPorCaractere: const Duration(milliseconds: 8),
    );
    print(
      CoresTerminal.colorir(
        '============================================================',
        CoresTerminal.primaria,
      ),
    );
  }
}
