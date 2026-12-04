import '../models/movimentacao.dart';

/// Categorias sugeridas e funções de validação de entrada de dados.
class Validadores {
  static const List<String> categoriasReceita = [
    'Salário',
    'Freelance',
    'Investimentos',
    'Vendas',
    'Outros',
  ];

  static const List<String> categoriasDespesa = [
    'Alimentação',
    'Moradia',
    'Transporte',
    'Saúde',
    'Educação',
    'Lazer',
    'Compras',
    'Contas',
    'Outros',
  ];

  /// Retorna a lista de categorias sugeridas de acordo com o [tipo].
  static List<String> categoriasPorTipo(TipoMovimentacao tipo) {
    return tipo == TipoMovimentacao.receita
        ? categoriasReceita
        : categoriasDespesa;
  }

  /// Valida um texto obrigatório (como descrição ou categoria).
  ///
  /// Lança [FormatException] se estiver vazio após remover espaços.
  static String validarTextoObrigatorio(String? entrada, String nomeCampo) {
    final limpo = entrada?.trim() ?? '';
    if (limpo.isEmpty) {
      throw FormatException('$nomeCampo não pode ficar em branco.');
    }
    return limpo;
  }

  /// Converte e valida uma entrada monetária (aceita `.` ou `,` como decimal).
  ///
  /// Lança [FormatException] para entradas não numéricas, `NaN`, infinito ou `<= 0`.
  static double validarValorMonetario(String? entrada) {
    final texto = entrada?.trim() ?? '';
    if (texto.isEmpty) {
      throw const FormatException('O valor não pode ficar em branco.');
    }

    var normalizado = texto.replaceAll('R\$', '').replaceAll(' ', '');

    if (normalizado.contains(',') && normalizado.contains('.')) {
      normalizado = normalizado.replaceAll('.', '').replaceAll(',', '.');
    } else if (normalizado.contains(',')) {
      normalizado = normalizado.replaceAll(',', '.');
    }

    final valor = double.tryParse(normalizado);
    if (valor == null || valor.isNaN || valor.isInfinite) {
      throw const FormatException(
        'Valor inválido. Informe um número válido (ex: 150,50).',
      );
    }

    if (valor <= 0) {
      throw const FormatException('O valor deve ser maior que zero.');
    }

    final arredondado = (valor * 100).round() / 100.0;
    if (arredondado <= 0) {
      throw const FormatException('O valor mínimo permitido é R\$ 0,01.');
    }

    return arredondado;
  }

  /// Valida e converte um identificador inteiro positivo.
  static int validarId(String? entrada) {
    final texto = entrada?.trim() ?? '';
    final id = int.tryParse(texto);
    if (id == null || id <= 0) {
      throw const FormatException(
        'ID inválido. Informe um número inteiro positivo.',
      );
    }
    return id;
  }

  /// Valida uma opção numérica dentro do intervalo `[min, max]`.
  static int validarOpcaoMenu(String? entrada, int min, int max) {
    final texto = entrada?.trim() ?? '';
    final opcao = int.tryParse(texto);
    if (opcao == null || opcao < min || opcao > max) {
      throw FormatException(
        'Opção inválida. Escolha um número entre $min e $max.',
      );
    }
    return opcao;
  }

  /// Faz o parsing e validação de uma data no formato `dd/MM/yyyy`.
  static DateTime validarData(String? entrada) {
    final texto = entrada?.trim() ?? '';
    final partes = texto.split('/');
    if (partes.length != 3) {
      throw const FormatException('Data inválida. Use o formato dd/mm/aaaa.');
    }

    final dia = int.tryParse(partes[0]);
    final mes = int.tryParse(partes[1]);
    final ano = int.tryParse(partes[2]);

    if (dia == null || mes == null || ano == null || ano < 1900 || ano > 2100) {
      throw const FormatException('Data inválida. Use o formato dd/mm/aaaa.');
    }

    final data = DateTime(ano, mes, dia);
    if (data.year != ano || data.month != mes || data.day != dia) {
      throw const FormatException('Data inexistente no calendário.');
    }

    return data;
  }
}
