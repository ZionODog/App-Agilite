import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:agilite_app/services/api_service.dart';

class AddCostScreen extends StatefulWidget {
  const AddCostScreen({super.key});

  @override
  State<AddCostScreen> createState() => _AddCostScreenState();
}

class _AddCostScreenState extends State<AddCostScreen> {
  final _formKey = GlobalKey<FormState>();

  final _dateController = TextEditingController();
  final _detalheController = TextEditingController();
  final _valorController = TextEditingController();

  String? _selectedCusto;

  final List<String> _tiposDeCusto = [
    'Funcionário',
    'Freelancer',
    'Material/Produto',
    'Valor',
  ];

  final Color _mainColor = Colors.lightBlue;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
  }

  @override
  void dispose() {
    _dateController.dispose();
    _detalheController.dispose();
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

  Future<void> _salvarCusto() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    // As chaves do Map DEVEM ser idênticas aos cabeçalhos na aba "custos"
    final data = {
      'Data': _dateController.text,
      'Custo': _selectedCusto,
      'Detalhe': _detalheController.text,
      'Valor': 'R\$ ${_valorController.text}',
    };

    try {
      await ApiService().addCusto(data);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Custo salvo com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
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
        title: const Text('Adicionar Custo'),
        backgroundColor: _mainColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _dateController,
                  decoration: _customInputDecoration(label: 'Data'),
                  readOnly: true,
                  onTap: () => _selectDate(context),
                  validator: (value) =>
                      value!.isEmpty ? 'Selecione uma data' : null,
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  value: _selectedCusto,
                  decoration: _customInputDecoration(label: 'Custo'),
                  items: _tiposDeCusto
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedCusto = value),
                  validator: (value) =>
                      value == null ? 'Selecione um custo' : null,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _detalheController,
                  decoration: _customInputDecoration(label: 'Detalhe'),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) =>
                      value!.isEmpty ? 'Adicione um detalhe' : null,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _valorController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d,.]')),
                  ],
                  decoration: _customInputDecoration(
                    label: 'Valor',
                    prefixText: 'R\$ ',
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Adicione um valor' : null,
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _mainColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                  ),
                  onPressed: _isSaving ? null : _salvarCusto,
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Salvar Custo',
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
