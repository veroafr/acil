import 'package:acil_webpage/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart'; // kIsWeb

import '../services/pix_service.dart';
import '../widgets/acil_page_shell.dart';
import '../widgets/pix_payment_content.dart';
import '../widgets/recaptcha_widget.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  // --- Conta do usuário
  final _usernameController = TextEditingController();
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  // Requisitos senha
  String _passwordStrength = '';
  bool _hasMinLength = false;
  bool _hasUppercase = false;
  bool _hasNumber = false;
  bool _hasSpecialChar = false;
  bool _obscurePassword = true;

  // --- Dados da empresa
  final _empresaNomeController = TextEditingController(); // Nome
  final _fantasiaController = TextEditingController(); // Nome fantasia
  final _cnpjController = TextEditingController(); // CNPJ
  final _enderecoController = TextEditingController(); // Endereço
  final _tipoEmpresaController = TextEditingController(); // Tipo de empresa
  final _numFuncionariosController =
      TextEditingController(); // nº de funcionários

  // Listas dinâmicas
  final List<_PessoaDoc> _proprietarios = [_PessoaDoc()];
  final List<_PessoaDoc> _diretores = [_PessoaDoc()];

  bool _isLoading = false;
  String? _errorMessage;

  // --- PIX
  late final PixService _pixService;
  Map<String, dynamic>? _pixData;
  bool _isPixLoading = false;
  String? _pixError;

  // --- reCAPTCHA
  String? _recaptchaToken;
  bool _recaptchaOk = false;
  String _recaptchaStatus = 'Verificando captcha…';

  @override
  void initState() {
    super.initState();
    final baseUrl = dotenv.env['WP_BASE_URL'] ?? '';
    _pixService = PixService(baseUrl);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();

    _empresaNomeController.dispose();
    _fantasiaController.dispose();
    _cnpjController.dispose();
    _enderecoController.dispose();
    _tipoEmpresaController.dispose();
    _numFuncionariosController.dispose();
    super.dispose();
  }

  // -------- Password meter
  void _checkPassword(String v) {
    setState(() {
      _hasMinLength = v.length >= 6;
      _hasUppercase = RegExp(r'[A-Z]').hasMatch(v);
      _hasNumber = RegExp(r'\d').hasMatch(v);
      _hasSpecialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(v);

      final score =
          [
            _hasMinLength,
            _hasUppercase,
            _hasNumber,
            _hasSpecialChar,
          ].where((e) => e).length;

      _passwordStrength =
          ['Fraca', 'Fraca', 'Média', 'Boa', 'Muito Forte'][score];
    });
  }

  // --------- Enviar
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Exige captcha somente na Web
    if (kIsWeb && (!_recaptchaOk || _recaptchaToken == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete o captcha antes de finalizar o cadastro.'),
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _pixError = null;
      _pixData = null;
    });

    try {
      // 1) registra usuário
      await auth.register(
        _usernameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
        _firstnameController.text.trim(),
        _lastnameController.text.trim(),
      );

      // 2) Monta o payload de empresa (futuro uso na API)
      // ignore: unused_local_variable
      final empresaPayload = {
        'nome': _empresaNomeController.text.trim(),
        'nome_fantasia': _fantasiaController.text.trim(),
        'cnpj': _cnpjController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        'endereco': _enderecoController.text.trim(),
        'tipo_empresa': _tipoEmpresaController.text.trim(),
        'num_funcionarios':
            int.tryParse(_numFuncionariosController.text.trim()) ?? 0,
        'proprietarios': _proprietarios.map((p) => p.toMap()).toList(),
        'diretores': _diretores.map((p) => p.toMap()).toList(),
      };
      // TODO: enviar empresaPayload para a API quando estiver pronto

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cadastro realizado com sucesso! Gerando PIX...'),
        ),
      );

      await _generatePix();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _generatePix() async {
    setState(() {
      _isPixLoading = true;
      _pixError = null;
    });

    try {
      // Em teoria só chega aqui com captcha OK na Web,
      // mas deixamos a checagem de segurança.
      if (kIsWeb && (_recaptchaToken == null || !_recaptchaOk)) {
        throw Exception('Captcha não verificado.');
      }

      final data = await _pixService.createPixPayment(
        amount: 100.0, // TODO: ajustar valor conforme necessidade
        description: 'Cadastro de associado ACIL',
        payerEmail: _emailController.text.trim(),
        recaptchaToken: _recaptchaToken ?? '',
      );

      if (!mounted) return;
      setState(() {
        _pixData = data;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pixError = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isPixLoading = false;
      });
    }
  }

  // --------- UI
  @override
  Widget build(BuildContext context) {
    return AcilPageShell(
      currentRoute: '/register',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 48.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Cadastro de Associado',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Dados de acesso do usuário',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),

                      _grid([
                        _f(_usernameController, 'Usuário', validator: _req),
                        _f(
                          _emailController,
                          'Email',
                          keyboard: TextInputType.emailAddress,
                          validator: _email,
                        ),
                        _f(_firstnameController, 'Nome', validator: _req),
                        _f(_lastnameController, 'Sobrenome', validator: _req),
                        _pw(),
                        _pwConfirm(),
                      ], columns: 2),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 12),
                      const Text(
                        'Dados da Empresa',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),

                      _grid([
                        _f(
                          _empresaNomeController,
                          'Nome da Empresa',
                          validator: _req,
                        ),
                        _f(_fantasiaController, 'Nome Fantasia'),
                        _f(
                          _cnpjController,
                          'CNPJ',
                          keyboard: TextInputType.number,
                          validator: _cnpj,
                        ),
                        _f(
                          _tipoEmpresaController,
                          'Tipo de Empresa',
                          validator: _req,
                        ),
                        _f(
                          _numFuncionariosController,
                          'Nº de Funcionários',
                          keyboard: TextInputType.number,
                        ),
                        _f(_enderecoController, 'Endereço', maxLines: 1),
                      ], columns: 2),

                      const SizedBox(height: 16),
                      _listaPessoas('Proprietário(s)', _proprietarios),
                      const SizedBox(height: 12),
                      _listaPessoas('Diretores', _diretores),

                      const SizedBox(height: 24),

                      // BLOCO reCAPTCHA – somente na Web
                      if (kIsWeb && !_recaptchaOk) ...[
                        const Text(
                          'Confirme que você não é um robô:',
                          style: TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 8),

                        RecaptchaWidget(
                          onVerified: (token) {
                            setState(() {
                              _recaptchaToken = token;
                              _recaptchaOk = true;
                              _recaptchaStatus =
                                  'Captcha verificado com sucesso!';
                            });
                          },
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Icon(
                              Icons.autorenew_rounded,
                              size: 20,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _recaptchaStatus, // "Validando segurança..."
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                      ],

                      // Após verificado, mostrar só a mensagem verde
                      if (kIsWeb && _recaptchaOk) ...[
                        Row(
                          children: const [
                            Icon(Icons.verified, size: 20, color: Colors.green),
                            SizedBox(width: 8),
                            Text(
                              'Captcha verificado com sucesso!',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],

                      if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              255,
                              22,
                              7,
                              84,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                            textStyle: const TextStyle(fontSize: 20),
                          ),
                          onPressed: _isLoading ? null : _submit,
                          child:
                              _isLoading
                                  ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : const Text('Finalizar Cadastro'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_isPixLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (_pixData != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: PixPaymentContent(pixData: _pixData!),
                        ),
                      if (_pixError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            _pixError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- helpers UI/validators

  // Campo padrão
  Widget _f(
    TextEditingController c,
    String label, {
    TextInputType? keyboard,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: c,
      decoration: InputDecoration(labelText: label),
      keyboardType: keyboard,
      validator: validator,
      maxLines: maxLines,
    );
  }

  // Grid responsivo
  Widget _grid(List<Widget> children, {int columns = 2}) {
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 720;
        final cols = wide ? columns : 1;
        const gap = 12.0;
        final itemW = (c.maxWidth - (cols - 1) * gap) / cols;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children:
              children.map((w) => SizedBox(width: itemW, child: w)).toList(),
        );
      },
    );
  }

  // Password + medidor
  Widget _pw() {
    return Column(
      children: [
        TextFormField(
          controller: _passwordController,
          decoration: InputDecoration(
            labelText: 'Senha',
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed:
                  () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          obscureText: _obscurePassword,
          onChanged: _checkPassword,
          validator: (v) {
            if ((v ?? '').isEmpty) return 'Crie uma senha';
            if (!_hasMinLength ||
                !_hasUppercase ||
                !_hasNumber ||
                !_hasSpecialChar) {
              return 'Senha não atende aos requisitos';
            }
            return null;
          },
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child:
              _passwordStrength.isEmpty
                  ? const SizedBox.shrink()
                  : Text(
                    'Força: $_passwordStrength',
                    style: TextStyle(
                      color:
                          _passwordStrength == 'Fraca'
                              ? Colors.red
                              : _passwordStrength == 'Média'
                              ? Colors.orange
                              : Colors.green,
                    ),
                  ),
        ),
        const SizedBox(height: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _reqRow('Mínimo 6 caracteres', _hasMinLength),
            _reqRow('Letra maiúscula', _hasUppercase),
            _reqRow('Número', _hasNumber),
            _reqRow('Caractere especial (!@#\$%^&*)', _hasSpecialChar),
          ],
        ),
      ],
    );
  }

  Widget _pwConfirm() {
    return TextFormField(
      controller: _confirmController,
      decoration: const InputDecoration(labelText: 'Confirme a Senha'),
      obscureText: true,
      validator:
          (v) =>
              v != _passwordController.text
                  ? 'As senhas não correspondem'
                  : null,
    );
  }

  Widget _reqRow(String text, bool ok) => Row(
    children: [
      Icon(
        ok ? Icons.check_circle : Icons.cancel,
        size: 16,
        color: ok ? Colors.green : Colors.red,
      ),
      const SizedBox(width: 6),
      Text(text),
    ],
  );

  // Lista dinâmica (Proprietários/Diretores)
  Widget _listaPessoas(String titulo, List<_PessoaDoc> lista) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ...List.generate(lista.length, (i) {
          final p = lista[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: p.nome,
                    decoration: const InputDecoration(labelText: 'Nome'),
                    validator: _req,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: p.cpf,
                    decoration: const InputDecoration(labelText: 'CPF'),
                    keyboardType: TextInputType.number,
                    validator: _cpf,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Remover',
                  onPressed:
                      lista.length > 1
                          ? () => setState(() => lista.removeAt(i))
                          : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
          );
        }),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => lista.add(_PessoaDoc())),
            icon: const Icon(Icons.add),
            label: const Text('Adicionar'),
          ),
        ),
      ],
    );
  }

  // Validadores simples
  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Obrigatório' : null;

  String? _email(String? v) {
    if (v == null || v.isEmpty) return 'Forneça seu Email';
    return RegExp(r'^\S+@\S+\.\S+$').hasMatch(v) ? null : 'Email inválido';
  }

  String? _cnpj(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 14) return 'CNPJ inválido';
    return null;
  }

  String? _cpf(String? v) {
    final d = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (d.length != 11) return 'CPF inválido';
    return null;
  }
}

class _PessoaDoc {
  final TextEditingController nome = TextEditingController();
  final TextEditingController cpf = TextEditingController();

  Map<String, dynamic> toMap() => {
    'nome': nome.text.trim(),
    'cpf': cpf.text.replaceAll(RegExp(r'[^0-9]'), ''),
  };
}
