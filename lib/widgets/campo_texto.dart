import 'package:flutter/material.dart';

/// Campo de texto reutilizável (com opção de mostrar/ocultar senha).
class CampoTexto extends StatefulWidget {
  final TextEditingController controller;
  final String rotulo;
  final IconData? icone;
  final bool senha;
  final TextInputType? teclado;
  final TextInputAction? acao;
  final int maxLinhas;
  final String? Function(String?)? validador;
  final void Function(String)? aoEnviar;

  const CampoTexto({
    super.key,
    required this.controller,
    required this.rotulo,
    this.icone,
    this.senha = false,
    this.teclado,
    this.acao,
    this.maxLinhas = 1,
    this.validador,
    this.aoEnviar,
  });

  @override
  State<CampoTexto> createState() => _CampoTextoState();
}

class _CampoTextoState extends State<CampoTexto> {
  bool _oculto = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.senha && _oculto,
      keyboardType: widget.teclado,
      textInputAction: widget.acao,
      maxLines: widget.senha ? 1 : widget.maxLinhas,
      validator: widget.validador,
      onFieldSubmitted: widget.aoEnviar,
      decoration: InputDecoration(
        labelText: widget.rotulo,
        prefixIcon: widget.icone == null ? null : Icon(widget.icone),
        suffixIcon: widget.senha
            ? IconButton(
                icon: Icon(_oculto ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _oculto = !_oculto),
              )
            : null,
      ),
    );
  }
}
