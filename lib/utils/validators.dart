/// Validações básicas de formulário.
class Validators {
  static String? obrigatorio(String? valor, {String campo = 'Este campo'}) {
    if (valor == null || valor.trim().isEmpty) {
      return '$campo é obrigatório.';
    }
    return null;
  }

  static String? nome(String? valor) {
    final erro = obrigatorio(valor, campo: 'O nome');
    if (erro != null) return erro;
    if (valor!.trim().length < 2) return 'O nome deve ter pelo menos 2 letras.';
    return null;
  }

  static String? email(String? valor) {
    final erro = obrigatorio(valor, campo: 'O e-mail');
    if (erro != null) return erro;
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(valor!.trim())) return 'Informe um e-mail válido.';
    return null;
  }

  static String? senha(String? valor) {
    final erro = obrigatorio(valor, campo: 'A senha');
    if (erro != null) return erro;
    if (valor!.length < 6) return 'A senha deve ter pelo menos 6 caracteres.';
    return null;
  }

  static String? confirmarSenha(String? valor, String senha) {
    final erro = obrigatorio(valor, campo: 'A confirmação de senha');
    if (erro != null) return erro;
    if (valor != senha) return 'As senhas não conferem.';
    return null;
  }

  /// Aceita vírgula ou ponto como separador decimal.
  static double? converterPreco(String texto) {
    return double.tryParse(texto.trim().replaceAll(',', '.'));
  }

  static String? preco(String? valor) {
    final erro = obrigatorio(valor, campo: 'O preço');
    if (erro != null) return erro;
    final p = converterPreco(valor!);
    if (p == null || p < 0) return 'Informe um preço válido (ex.: 5,50).';
    return null;
  }

  static String? estoque(String? valor) {
    final erro = obrigatorio(valor, campo: 'O estoque');
    if (erro != null) return erro;
    final n = int.tryParse(valor!.trim());
    if (n == null || n < 0) return 'Informe um número inteiro (0 ou mais).';
    return null;
  }
}
