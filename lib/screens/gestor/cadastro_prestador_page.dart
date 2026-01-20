import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CadastroPrestadorPage extends StatefulWidget {
  const CadastroPrestadorPage({super.key});

  @override
  State<CadastroPrestadorPage> createState() => _CadastroPrestadorPageState();
}

class _CadastroPrestadorPageState extends State<CadastroPrestadorPage> {
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  bool _carregando = false;

  Future<void> _cadastrar() async {
    if (_nomeController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Preencha todos os campos!")),
      ); // SnackBar
      return;
    }

    setState(() => _carregando = true);

    try {
      await FirebaseFirestore.instance.collection('usuarios').add({
        'nome': _nomeController.text.trim(),
        'email': _emailController.text.trim().toLowerCase(),
        'perfil': 'prestador',
        'dataCadastro': DateTime.now(),
      }); // add

      _nomeController.clear();
      _emailController.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Prestador cadastrado!")),
      ); // SnackBar
    } catch (e) {
      print(e);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  } // _cadastrar

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E12),
      appBar: AppBar(
        title: const Text("Cadastrar Equipe"),
        backgroundColor: const Color(0xFF0A0E12),
      ), // AppBar
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _nomeController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: "Nome do Prestador",
                    labelStyle: TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(),
                  ), // InputDecoration
                ), // TextField
                const SizedBox(height: 15),
                TextField(
                  controller: _emailController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: "E-mail",
                    labelStyle: TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(),
                  ), // InputDecoration
                ), // TextField
                const SizedBox(height: 20),
                _carregando
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _cadastrar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          minimumSize: const Size(double.infinity, 50),
                        ), // styleFrom
                        child: const Text("SALVAR PRESTADOR"),
                      ), // ElevatedButton
              ], // children
            ), // Column
          ), // Padding
          const Divider(color: Colors.white12),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text("Prestadores Ativos", style: TextStyle(color: Colors.white54)),
          ), // Padding
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('usuarios')
                  .where('perfil', isEqualTo: 'prestador')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var doc = snapshot.data!.docs[index];
                    return ListTile(
                      leading: const CircleAvatar(backgroundColor: Colors.white10, child: Icon(Icons.person, color: Colors.blueAccent)),
                      title: Text(doc['nome'], style: const TextStyle(color: Colors.white)),
                      subtitle: Text(doc['email'], style: const TextStyle(color: Colors.white38)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
                        onPressed: () => FirebaseFirestore.instance.collection('usuarios').doc(doc.id).delete(),
                      ), // IconButton
                    ); // ListTile
                  }, // itemBuilder
                ); // ListView.builder
              }, // builder
            ), // StreamBuilder
          ), // Expanded
        ], // children
      ), // Column
    ); // Scaffold
  }
}