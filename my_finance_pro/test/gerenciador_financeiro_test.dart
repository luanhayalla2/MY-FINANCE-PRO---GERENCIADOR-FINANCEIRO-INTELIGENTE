import 'package:my_finance_pro/models/movimentacao.dart';
import 'package:my_finance_pro/services/gerenciador_financeiro.dart';
import 'package:my_finance_pro/utils/formatador_monetario.dart';
import 'package:my_finance_pro/utils/validadores.dart';
import 'package:test/test.dart';

void main() {
  group('GerenciadorFinanceiro', () {
    late GerenciadorFinanceiro gerenciador;

    setUp(() {
      gerenciador = GerenciadorFinanceiro();
    });

    test('1. Deve cadastrar uma receita corretamente', () {
      final receita = gerenciador.cadastrarMovimentacao(
        descricao: 'Salário mensal',
        valor: 3500.00,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      );

      expect(receita.id, equals(1));
      expect(receita.descricao, equals('Salário mensal'));
      expect(receita.valor, equals(3500.00));
      expect(receita.tipo, equals(TipoMovimentacao.receita));
      expect(receita.categoria, equals('Salário'));
      expect(gerenciador.quantidadeMovimentacoes, equals(1));
    });

    test('2. Deve cadastrar uma despesa corretamente', () {
      final despesa = gerenciador.cadastrarMovimentacao(
        descricao: 'Aluguel',
        valor: 1200.50,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Moradia',
      );

      expect(despesa.id, equals(1));
      expect(despesa.tipo, equals(TipoMovimentacao.despesa));
      expect(despesa.valor, equals(1200.50));
      expect(despesa.categoria, equals('Moradia'));
    });

    test('3. Deve listar todas as movimentações cadastradas', () {
      gerenciador.cadastrarMovimentacao(
        descricao: 'Freelance',
        valor: 800.00,
        tipo: TipoMovimentacao.receita,
        categoria: 'Freelance',
      );
      gerenciador.cadastrarMovimentacao(
        descricao: 'Mercado',
        valor: 350.00,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );

      final lista = gerenciador.movimentacoes;
      expect(lista.length, equals(2));
      expect(lista[0].descricao, equals('Freelance'));
      expect(lista[1].descricao, equals('Mercado'));
    });

    test('4. Deve calcular o total de receitas com precisão', () {
      gerenciador.cadastrarMovimentacao(
        descricao: 'Salário',
        valor: 3000.10,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      );
      gerenciador.cadastrarMovimentacao(
        descricao: 'Bônus',
        valor: 500.20,
        tipo: TipoMovimentacao.receita,
        categoria: 'Outros',
      );
      gerenciador.cadastrarMovimentacao(
        descricao: 'Conta de luz',
        valor: 200.00,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Contas',
      );

      expect(gerenciador.totalReceitas, equals(3500.30));
    });

    test('5. Deve calcular o total de despesas com precisão', () {
      gerenciador.cadastrarMovimentacao(
        descricao: 'Aluguel',
        valor: 1000.00,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Moradia',
      );
      gerenciador.cadastrarMovimentacao(
        descricao: 'Internet',
        valor: 99.90,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Contas',
      );

      expect(gerenciador.totalDespesas, equals(1099.90));
    });

    test('6. Deve calcular o saldo positivo e negativo corretamente', () {
      gerenciador.cadastrarMovimentacao(
        descricao: 'Venda',
        valor: 500.00,
        tipo: TipoMovimentacao.receita,
        categoria: 'Vendas',
      );
      gerenciador.cadastrarMovimentacao(
        descricao: 'Compra grande',
        valor: 750.00,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Compras',
      );

      expect(gerenciador.saldoDisponivel, equals(-250.00));

      gerenciador.cadastrarMovimentacao(
        descricao: 'Salário',
        valor: 1000.00,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      );

      expect(gerenciador.saldoDisponivel, equals(750.00));
    });

    test(
      '7. Deve agrupar despesas por categoria ordenadas do maior para o menor',
      () {
        gerenciador.cadastrarMovimentacao(
          descricao: 'Ônibus',
          valor: 150.00,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Transporte',
        );
        gerenciador.cadastrarMovimentacao(
          descricao: 'Aluguel',
          valor: 1000.00,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Moradia',
        );
        gerenciador.cadastrarMovimentacao(
          descricao: 'Supermercado',
          valor: 400.00,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Alimentação',
        );
        gerenciador.cadastrarMovimentacao(
          descricao: 'Restaurante',
          valor: 200.00,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Alimentação',
        );

        final agrupado = gerenciador.agruparDespesasPorCategoria();
        expect(
          agrupado.keys.toList(),
          equals(['Moradia', 'Alimentação', 'Transporte']),
        );
        expect(agrupado['Moradia'], equals(1000.00));
        expect(agrupado['Alimentação'], equals(600.00));
        expect(agrupado['Transporte'], equals(150.00));
        expect(gerenciador.categoriaMaiorGasto, equals('Moradia'));
      },
    );

    test('8. Deve filtrar movimentações por tipo', () {
      gerenciador.cadastrarMovimentacao(
        descricao: 'Salário',
        valor: 2000.00,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      );
      gerenciador.cadastrarMovimentacao(
        descricao: 'Lanche',
        valor: 35.00,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );

      final receitas = gerenciador.filtrarPorTipo(TipoMovimentacao.receita);
      final despesas = gerenciador.filtrarPorTipo(TipoMovimentacao.despesa);

      expect(receitas.length, equals(1));
      expect(receitas.first.descricao, equals('Salário'));
      expect(despesas.length, equals(1));
      expect(despesas.first.descricao, equals('Lanche'));
    });

    test('9. Deve filtrar movimentações por categoria ignorando maiúsculas/minúsculas', () {
      gerenciador.cadastrarMovimentacao(
        descricao: 'Farmácia',
        valor: 85.00,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Saúde',
      );
      gerenciador.cadastrarMovimentacao(
        descricao: 'Cinema',
        valor: 60.00,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Lazer',
      );

      final filtradas = gerenciador.filtrarPorCategoria('saúde');
      expect(filtradas.length, equals(1));
      expect(filtradas.first.descricao, equals('Farmácia'));
    });

    test('10. Deve excluir movimentação sem reutilizar o ID removido', () {
      final m1 = gerenciador.cadastrarMovimentacao(
        descricao: 'Receita 1',
        valor: 100.00,
        tipo: TipoMovimentacao.receita,
        categoria: 'Outros',
      );
      final m2 = gerenciador.cadastrarMovimentacao(
        descricao: 'Despesa 1',
        valor: 50.00,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Outros',
      );

      final removida = gerenciador.excluirMovimentacao(m1.id);
      expect(removida.id, equals(1));
      expect(gerenciador.buscarPorId(1), isNull);
      expect(gerenciador.quantidadeMovimentacoes, equals(1));

      final m3 = gerenciador.cadastrarMovimentacao(
        descricao: 'Receita 2',
        valor: 200.00,
        tipo: TipoMovimentacao.receita,
        categoria: 'Outros',
      );
      expect(m2.id, equals(2));
      expect(m3.id, equals(3));
    });

    test(
      '11. Deve atualizar os totais automaticamente após exclusão e edição',
      () {
        gerenciador.cadastrarMovimentacao(
          descricao: 'Salário',
          valor: 2000.00,
          tipo: TipoMovimentacao.receita,
          categoria: 'Salário',
        );
        final despesa = gerenciador.cadastrarMovimentacao(
          descricao: 'Compra',
          valor: 500.00,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Compras',
        );

        expect(gerenciador.saldoDisponivel, equals(1500.00));

        gerenciador.editarMovimentacao(id: despesa.id, valor: 800.00);
        expect(gerenciador.totalDespesas, equals(800.00));
        expect(gerenciador.saldoDisponivel, equals(1200.00));

        gerenciador.excluirMovimentacao(despesa.id);
        expect(gerenciador.totalDespesas, equals(0.0));
        expect(gerenciador.saldoDisponivel, equals(2000.00));
      },
    );

    test(
      '12. Deve rejeitar valores inválidos, NaN, infinito e campos vazios',
      () {
        expect(
          () => gerenciador.cadastrarMovimentacao(
            descricao: 'Teste negativo',
            valor: -10.0,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Outros',
          ),
          throwsArgumentError,
        );

        expect(
          () => gerenciador.cadastrarMovimentacao(
            descricao: 'Teste zero',
            valor: 0.0,
            tipo: TipoMovimentacao.receita,
            categoria: 'Outros',
          ),
          throwsArgumentError,
        );

        expect(
          () => gerenciador.cadastrarMovimentacao(
            descricao: 'Teste NaN',
            valor: double.nan,
            tipo: TipoMovimentacao.receita,
            categoria: 'Outros',
          ),
          throwsArgumentError,
        );

        expect(
          () => gerenciador.cadastrarMovimentacao(
            descricao: 'Teste infinito',
            valor: double.infinity,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Outros',
          ),
          throwsArgumentError,
        );

        expect(
          () => gerenciador.cadastrarMovimentacao(
            descricao: '   ',
            valor: 100.0,
            tipo: TipoMovimentacao.receita,
            categoria: 'Salário',
          ),
          throwsArgumentError,
        );

        expect(
          () => gerenciador.cadastrarMovimentacao(
            descricao: 'Descrição válida',
            valor: 100.0,
            tipo: TipoMovimentacao.receita,
            categoria: '',
          ),
          throwsArgumentError,
        );
      },
    );

    test('13. Deve tratar identificadores inexistentes na busca, edição e exclusão', () {
      expect(gerenciador.buscarPorId(999), isNull);

      expect(
        () => gerenciador.editarMovimentacao(id: 999, valor: 100.0),
        throwsStateError,
      );

      expect(() => gerenciador.excluirMovimentacao(999), throwsStateError);
    });

    test('Deve gerar resumo financeiro assíncrono corretamente', () async {
      gerenciador.carregarDadosDemonstrativos();

      final resumo = await gerenciador.gerarResumoAssincrono(
        atraso: const Duration(milliseconds: 10),
      );

      expect(resumo.totalReceitas, equals(4750.00));
      expect(resumo.totalDespesas, equals(2300.00));
      expect(resumo.saldoDisponivel, equals(2450.00));
      expect(resumo.quantidadeMovimentacoes, equals(8));
      expect(resumo.mediaDespesas, equals(460.00));
      expect(resumo.maiorDespesa?.valor, equals(1000.00));
      expect(resumo.maiorReceita?.valor, equals(3500.00));
      expect(resumo.categoriaMaiorGasto, equals('Moradia'));
    });

    test('Deve impedir duplicação acidental dos dados demonstrativos', () {
      final qtd = gerenciador.carregarDadosDemonstrativos();
      expect(qtd, equals(8));
      expect(gerenciador.dadosDemonstrativosCarregados, isTrue);

      expect(() => gerenciador.carregarDadosDemonstrativos(), throwsStateError);

      final qtdExtra = gerenciador.carregarDadosDemonstrativos(
        confirmarDuplicacao: true,
      );
      expect(qtdExtra, equals(8));
      expect(gerenciador.quantidadeMovimentacoes, equals(16));
    });
  });

  group('Validadores e FormatadorMonetario', () {
    test('Deve validar e converter valores monetários em formato brasileiro e americano', () {
      expect(Validadores.validarValorMonetario('150,50'), equals(150.50));
      expect(Validadores.validarValorMonetario('1.250,75'), equals(1250.75));
      expect(Validadores.validarValorMonetario('99.90'), equals(99.90));
      expect(
        () => Validadores.validarValorMonetario('-50'),
        throwsFormatException,
      );
      expect(
        () => Validadores.validarValorMonetario('abc'),
        throwsFormatException,
      );
    });

    test('Deve formatar valores em reais corretamente', () {
      expect(FormatadorMonetario.formatarReais(1500.5), equals('R\$ 1.500,50'));
      expect(FormatadorMonetario.formatarReais(-250.0), equals('-R\$ 250,00'));
      expect(FormatadorMonetario.formatarReais(0.0), equals('R\$ 0,00'));
    });
  });
}
