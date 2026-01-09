import 'package:flutter/material.dart';
import 'package:agilite_app/services/auth_service.dart';
import 'package:agilite_app/screens/add_wash_screen.dart';
import 'package:agilite_app/screens/add_cost_screen.dart';
import 'package:agilite_app/screens/chatbot_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _onAddWashPressed() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddWashScreen()),
    );
  }

  void _onAddCostPressed() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddCostScreen()),
    );
  }

  void _onChatbotPressed() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChatbotScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Definindo a cor única para todos os cards
    const Color cardColor = Colors.lightBlue;

    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          'assets/images/', // Caminho para sua imagem
          height: 80,
        ),
        centerTitle: true, // Centraliza o logo no AppBar
      ),
      body: Center(
        // Centraliza a coluna no meio da tela
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment
                .center, // Centraliza os itens verticalmente na coluna
            crossAxisAlignment: CrossAxisAlignment
                .stretch, // Faz os cards ocuparem a largura total disponível
            children: <Widget>[
              // Primeiro quadrado: Adicionar lavagem
              _buildMenuItem(
                icon: Icons.local_car_wash,
                title: 'Adicionar Lavagem',
                onTap: _onAddWashPressed,
                color: cardColor,
              ),
              const SizedBox(height: 16), // Espaçamento entre os cards
              // Segundo quadrado: Adicionar custo
              _buildMenuItem(
                icon: Icons.attach_money,
                title: 'Adicionar Custo',
                onTap: _onAddCostPressed,
                color: cardColor,
              ),
              const SizedBox(height: 16), // Espaçamento entre os cards
              // Terceiro quadrado: Chatbot
              _buildMenuItem(
                icon: Icons.chat_bubble_outline,
                title: 'Chatbot',
                onTap: _onChatbotPressed,
                color: cardColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget auxiliar para construir cada item do menu (mantido igual)
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      color: color,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 24.0,
          ), // Ajuste o padding interno para o tamanho dos cards
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
