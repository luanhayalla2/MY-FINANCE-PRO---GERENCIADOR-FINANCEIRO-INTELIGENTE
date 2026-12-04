/// Representa um evento registrado no histórico de operações da sessão.
class RegistroOperacao {
  final DateTime dataHora;
  final String acao;
  final String detalhes;

  RegistroOperacao({
    required this.acao,
    required this.detalhes,
    DateTime? dataHora,
  }) : dataHora = dataHora ?? DateTime.now();
}
