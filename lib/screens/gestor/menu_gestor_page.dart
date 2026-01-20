import 'package:flutter/material.dart';
import 'cadastro_prestador_page.dart';
import 'lista_relatorios_page';
import '../login_page.dart';

class MenuGestorPage extends StatelessWidget {
  const MenuGestorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0E12),
        appBar: AppBar(
  title: const Text("Painel do Gestor"),
  backgroundColor: const Color(0xFF0A0E12),
  centerTitle: true,
  // O leading como null remove qualquer ícone automático da esquerda
  leading: null, 
  actions: [
    IconButton(
      icon: const Icon(Icons.logout),
      onPressed: () {
        // Função para deslogar e limpar a pilha de telas
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        ); // pushAndRemoveUntil
      }, // onPressed
    ), // IconButton
    const SizedBox(width: 8), // Pequeno respiro na borda direita
  ], // actions
), // AppBarar
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: .center,
            children: [
              _buildCardMenu(
                context,
                titulo: "Cadastrar Prestador",
                subtitulo: "Adicione novos membros à equipe",
                icone: Icons.person_add_alt_1_rounded,
                cor: Colors.blueAccent,
                destino: const CadastroPrestadorPage(),
              ), // _buildCardMenu
              const SizedBox(height: 20),
              _buildCardMenu(
                context,
                titulo: "Ver Relatórios",
                subtitulo: "Acompanhe o progresso da obra",
                icone: Icons.assignment_rounded,
                cor: Colors.greenAccent,
                destino: const ListaRelatoriosPage(),
              ), // _buildCardMenu
            ], // children
          ), // Column
        ), // Padding
      ),
    ); // Scaffold
  }

  Widget _buildCardMenu(BuildContext context, {
    required String titulo, 
    required String subtitulo, 
    required IconData icone, 
    required Color cor, 
    required Widget destino
  }) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => destino)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cor.withAlpha(40)),
        ), // BoxDecoration
        child: Row(
          children: [
            Icon(icone, color: cor, size: 40),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: .start,
              children: [
                Text(titulo, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text(subtitulo, style: const TextStyle(color: Colors.white54, fontSize: 14)),
              ], // children
            ), // Column
          ], // children
        ), // Row
      ), // Container
    ); // GestureDetector
  } // _buildCardMenu
}