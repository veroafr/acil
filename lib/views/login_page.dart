import 'package:acil_webpage/widgets/acil_drawer.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:provider/provider.dart';

import 'package:acil_webpage/widgets/acil_header.dart';
import 'package:acil_webpage/widgets/acil_footer.dart';
import 'package:acil_webpage/providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _obscure = true;

  

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    await auth.login(_email.text.trim(), _pass.text);

    if (!mounted) return;

    if (auth.logged) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login efetuado com sucesso!')),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/socios', (_) => false);
    } else {
      final msg =
          auth.error ?? 'Erro ao fazer login. Verifique suas credenciais.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    bool isCompact = MediaQuery.of(context).size.width < 1250;

    // Si ya está logado, redirigir
    if (auth.logged) {
      Future.microtask(() {
        Navigator.pushNamedAndRemoveUntil(context, '/socios', (_) => false);
      });
    }

    final primaryColor = const Color(0xFF160754);

    // Estilos de Input unificados
    OutlineInputBorder _greyBorder(double radius) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: Colors.grey, width: 1),
        );

    return Scaffold(
      appBar: AcilHeader(currentRoute: '/login'),
      drawer: isCompact ? AcilDrawer(currentRoute: '/login') : null,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey, width: 0),
                        ),
                        child: Icon(
                          Icons.person,
                          size: 50,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // Campo Email / Usuário
                            SizedBox(
                              width: 320,
                              child: TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w800,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Usuário ou e-mail',
                                  hintStyle:
                                      const TextStyle(color: Colors.black45),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  border: _greyBorder(50),
                                  enabledBorder: _greyBorder(50),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(50),
                                    borderSide: BorderSide(
                                      color: primaryColor,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                validator: (v) => (v == null ||
                                        v.trim().isEmpty)
                                    ? 'Informe o usuário ou e-mail'
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Campo Senha
                            SizedBox(
                              width: 320,
                              child: TextFormField(
                                controller: _pass,
                                obscureText: _obscure,
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w800,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Senha',
                                  hintStyle:
                                      const TextStyle(color: Colors.black45),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  border: _greyBorder(50),
                                  enabledBorder: _greyBorder(50),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(50),
                                    borderSide: BorderSide(
                                      color: primaryColor,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                validator: (v) => (v == null || v.isEmpty)
                                    ? 'Informe a senha'
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Botón Login
                            SizedBox(
                              width: 180,
                              child: GFButton(
                                onPressed: auth.loading ? null : _submit,
                                text: auth.loading
                                    ? 'Entrando...'
                                    : 'Fazer Login',
                                icon: const Icon(
                                  Icons.login,
                                  color: Colors.white,
                                ),
                                shape: GFButtonShape.pills,
                                color: primaryColor,
                                fullWidthButton: true,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Ainda não é associado?",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: primaryColor.withOpacity(0.85),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GFButton(
                            onPressed: () {
                              Navigator.pushReplacementNamed(
                                  context, "/register");
                            },
                            text: "Cadastre-se",
                            icon: const Icon(
                              Icons.person_add,
                              color: Colors.white,
                            ),
                            color: const Color.fromARGB(225, 22, 7, 84),
                            shape: GFButtonShape.pills,
                            size: GFSize.SMALL,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const AcilFooter(
            logoAsset: 'assets/img/logo.png',
            address: 'Av. Tamandaré nº 2101 - Centro',
            phone: '(55) 3242-3200',
          ),
        ],
      ),
    );
  }
}
