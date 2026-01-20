import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/login_page.dart';

class DiarioObraPage extends StatefulWidget {
  final String tipoPerfil; // 'dono' ou 'prestador'

  const DiarioObraPage({super.key, required this.tipoPerfil});

  @override
  State<DiarioObraPage> createState() => _DiarioObraPageState();
}

class _DiarioObraPageState extends State<DiarioObraPage> {
  File? _imagemSelecionada;
  final ImagePicker _picker = ImagePicker();
  final _comentarioController = TextEditingController();
  bool _carregando = false;
  String _subTelaGestor = 'menu';

  Future<void> _enviarRelatorio() async {
    if (_comentarioController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Escreva um comentário antes de enviar!")),
      ); // SnackBar
      return;
    }

    setState(() => _carregando = true);

    try {
      await FirebaseFirestore.instance.collection('relatorios').add({
        'comentario': _comentarioController.text,
        'data': DateTime.now(),
        'perfil': widget.tipoPerfil,
        'status': 'Pendente',
        'usuario': 'prestador@teste.com', 
      }); // add

      _comentarioController.clear();
      setState(() => _imagemSelecionada = null);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Relatório enviado com sucesso!")),
      ); // SnackBar
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao enviar: $e")),
      ); // SnackBar
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  } // _enviarRelatorio

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.tipoPerfil == 'dono' ? "Painel do Dono" : "Diário do Prestador"),
          backgroundColor: const Color(0xFF0A0E12),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),(route) => false,
        ) // pushAndRemoveUntil,
            ), // IconButton
          ],
        ), // AppBar
        backgroundColor: const Color(0xFF0A0E12),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              if (widget.tipoPerfil == 'prestador') ...[
                const Text(
                  "Relate o progresso de hoje:",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ), // Text
                const SizedBox(height: 20),
                TextField(
                  controller: _comentarioController,
                  maxLines: 10, // Conforme você pediu
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Ex: Finalizei o reboco da sala...",
                    hintStyle: const TextStyle(color: Colors.white24),
                    fillColor: Colors.white10,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ), // OutlineInputBorder
                  ), // InputDecoration
                ), // TextField
                const SizedBox(height: 20),
                _carregando
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                        onPressed: _enviarRelatorio,
                        icon: const Icon(Icons.send),
                        label: const Text("ENVIAR RELATÓRIO"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          minimumSize: const Size(double.infinity, 50),
                        ), // styleFrom
                      ), // ElevatedButton.icon
              ] else ...[
                const Text(
                  "Relatórios Recebidos:",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ), // Text
                const SizedBox(height: 20),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('relatorios')
                      .orderBy('data', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return const Text("Erro ao carregar", style: TextStyle(color: Colors.red));
                    if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator();
      
                    return ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: snapshot.data!.docs.map((DocumentSnapshot document) {
                        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
                        return Card(
                          color: Colors.white10,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(
                              data['comentario'],
                              style: const TextStyle(color: Colors.white),
                            ), // Text
                            subtitle: Text(
                              "Status: ${data['status']}",
                              style: const TextStyle(color: Colors.blueAccent),
                            ), // Text
                            trailing: const Icon(Icons.check_circle_outline, color: Colors.green),
                          ), // ListTile
                        ); // Card
                      }).toList(),
                    ); // ListView
                  }, // builder
                ), // StreamBuilder
              ],
            ], // children
          ), // Column
        ), // SingleChildScrollView
      ),
    ); // Scaffold
  }
}