import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:agilite_app/services/api_service.dart';

class AddWashScreen extends StatefulWidget {
  const AddWashScreen({super.key});

  @override
  State<AddWashScreen> createState() => _AddWashScreenState();
}

class _AddWashScreenState extends State<AddWashScreen> {
  // Chave para o formulário, para validação
  final _formKey = GlobalKey<FormState>();

  final _dateController = TextEditingController();
  final _valorController = TextEditingController();

  String? _selectedCliente;
  String? _selectedTipo;
  // Variável de estado para o quinto input
  String? _selectedPagamento;

  // Lista de opções para o novo dropdown
  final List<String> _formasDePagamento = [
    'Débito',
    'Crédito',
    'Pix',
    'Dinheiro',
  ];
  final List<String> _clientes = [
    'Localiza Centro',
    'Localiza Aeroporto',
    'Particular',
  ];
  List<String> _tiposDeLavagemDisponiveis = [];

  static const Map<String, Map<String, double>> _tabelaDePrecos = {
    'Localiza': {
      'Simples': 22.00,
      'Especial P': 40.00,
      'Especial M': 70.00,
      'Especial G': 150.00,
    },
    'Particular': {
      'Simples': 80.00,
      'Completa': 100.00,
      'SUV': 130.00,
      'Caminhonete': 180.00,
    },
  };

  final Color _mainColor = Colors.lightBlue;
  // Variável para controlar o estado de carregamento do botão Salvar
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
  }

  @override
  void dispose() {
    _dateController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  void _updateTipoOptions(String clienteSelecionado) {
    setState(() {
      if (clienteSelecionado.startsWith('Localiza')) {
        _tiposDeLavagemDisponiveis = [
          'Simples',
          'Especial P',
          'Especial M',
          'Especial G',
        ];
      } else if (clienteSelecionado == 'Particular') {
        _tiposDeLavagemDisponiveis = [
          'Simples',
          'Completa',
          'SUV',
          'Caminhonete',
        ];
      } else {
        _tiposDeLavagemDisponiveis = [];
      }
      _selectedTipo = null;
      _valorController.text = '';
      _selectedPagamento = null;
    });
  }

  void _atualizarValor() {
    if (_selectedCliente == null || _selectedTipo == null) {
      _valorController.text = '';
      return;
    }
    String clienteKey = _selectedCliente!.startsWith('Localiza')
        ? 'Localiza'
        : 'Particular';
    double? preco = _tabelaDePrecos[clienteKey]?[_selectedTipo!];

    if (preco != null) {
      // Agora colocamos apenas o número no controlador, sem "R$"
      _valorController.text = preco.toStringAsFixed(2).replaceAll('.', ',');
    } else {
      _valorController.text = '';
    }
  }

  // Lógica completa para salvar os dados na planilha
  Future<void> _salvarLavagem() async {
    // 1. Validar o formulário
    if (!_formKey.currentState!.validate()) {
      return; // Se algum campo for inválido, não faz nada
    }

    setState(() => _isSaving = true);

    // 2. Montar o Map de dados para enviar para a API
    // As chaves do Map DEVEM ser idênticas aos cabeçalhos das colunas na sua planilha!
    final data = {
      'Data': _dateController.text,
      'Cliente': _selectedCliente,
      'Tipo': _selectedTipo,
      // Adicionamos "R$ " aqui para salvar o valor formatado na planilha
      'Valor': 'R\$ ${_valorController.text}',
      'Forma de Pagamento': _selectedPagamento,
    };

    try {
      // 3. Chamar o ApiService
      await ApiService().addLavagem(data);

      // 4. Mostrar feedback de sucesso e fechar a tela
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lavagem salva com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      // 5. Mostrar feedback de erro
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      // 6. Garantir que o estado de loading seja desativado
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  InputDecoration _customInputDecoration({
    required String label,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      prefixText: prefixText,
      filled: true,
      fillColor: Colors.grey[200],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30.0),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30.0),
        borderSide: BorderSide(color: _mainColor, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agilite Auto - Adicionar Lavagem'),
        backgroundColor: _mainColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          // Envolvemos a coluna com um widget Form
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Campos de Data e Cliente (sem alteração)
                TextFormField(
                  controller: _dateController,
                  decoration: _customInputDecoration(label: 'Data'),
                  readOnly: true,
                  onTap: () => _selectDate(context),
                  validator: (value) =>
                      value!.isEmpty ? 'Por favor, selecione uma data' : null,
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  value: _selectedCliente,
                  decoration: _customInputDecoration(label: 'Cliente'),
                  items: _clientes
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCliente = value;
                      if (value != null) _updateTipoOptions(value);
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Por favor, selecione um cliente' : null,
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  value: _selectedTipo,
                  decoration: _customInputDecoration(label: 'Tipo'),
                  disabledHint: const Text('Selecione um cliente primeiro'),
                  items: _tiposDeLavagemDisponiveis
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: _selectedCliente == null
                      ? null
                      : (value) {
                          setState(() {
                            _selectedTipo = value;
                            _atualizarValor();
                          });
                        },
                  validator: (value) =>
                      value == null ? 'Por favor, selecione um tipo' : null,
                ),
                const SizedBox(height: 24),
                // --- CAMPO DE VALOR  ---
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        controller: _valorController,
                        // Removemos o readOnly e adicionamos o tipo de teclado
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        // Adicionamos um formatador para aceitar apenas números, vírgulas e pontos
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[\d,.]')),
                        ],
                        decoration: _customInputDecoration(
                          label: 'Valor',
                          prefixText: 'R\$ ',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        validator: (value) => value!.isEmpty
                            ? 'O valor não pode ser vazio'
                            : null,
                      ),
                    ),
                    const Expanded(flex: 2, child: SizedBox()),
                  ],
                ),
                const SizedBox(height: 24),
                // Quinto input
                DropdownButtonFormField<String>(
                  value: _selectedPagamento,
                  decoration: _customInputDecoration(
                    label: 'Forma de Pagamento',
                  ),
                  items: _formasDePagamento
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPagamento = value;
                    });
                  },
                  validator: (value) => value == null
                      ? 'Por favor, selecione um pagamento'
                      : null,
                ),
                const SizedBox(height: 40),
                // --- BOTÃO DE SALVAR ---
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _mainColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                  ),
                  // Mostra um loading enquanto salva
                  onPressed: _isSaving ? null : _salvarLavagem,
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Salvar Lavagem',
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
