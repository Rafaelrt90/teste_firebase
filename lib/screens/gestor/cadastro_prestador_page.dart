import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CadastroPrestadorPage extends StatefulWidget {
  const CadastroPrestadorPage({super.key});

  @override
  State<CadastroPrestadorPage> createState() => _CadastroPrestadorPageState();
}

class _CadastroPrestadorPageState extends State<CadastroPrestadorPage> {
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _carregando = false;

  // Pega o usuário (Gestor) que está logado no momento
  final User? usuarioLogado = FirebaseAuth.instance.currentUser;

  Future<void> _cadastrarPrestador() async {
  if (_nomeController.text.isEmpty || _emailController.text.isEmpty || _senhaController.text.length < 6) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Preencha tudo! Senha mínima 6 caracteres.")),
    ); // SnackBar
    return;
  }

  setState(() => _carregando = true);



  try {
    // 1. CRIAR UMA INSTÂNCIA TEMPORÁRIA (Para não deslogar o Gestor)
    FirebaseApp appAuxiliar = await Firebase.initializeApp(
      name: 'SecondaryApp',
      options: Firebase.app().options,
    );

    // 2. Criar o acesso usando essa instância auxiliar
    UserCredential credential = await FirebaseAuth.instanceFor(app: appAuxiliar)
        .createUserWithEmailAndPassword(
      email: _emailController.text.trim().toLowerCase(),
      password: _senhaController.text.trim(),
    );

    // 3. Salvar no Firestore (Usamos a instância normal aqui)
    await FirebaseFirestore.instance.collection('usuarios').doc(credential.user!.uid).set({
      'nome': _nomeController.text.trim(),
      'email': _emailController.text.trim().toLowerCase(),
      'perfil': 'prestador',
      'dataCadastro': DateTime.now(),
      'uid': credential.user!.uid,
    }); // set

    // 4. "MATAR" A INSTÂNCIA TEMPORÁRIA
    await appAuxiliar.delete();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Prestador cadastrado! Você continua logado como Gestor.")),
    ); // SnackBar

    _nomeController.clear();
    _emailController.clear();
    _senhaController.clear();
    
  } on FirebaseAuthException catch (e) {
    String msg = "Erro ao cadastrar";
    if (e.code == 'email-already-in-use') msg = "E-mail já cadastrado";
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Erro inesperado: $e")),
    ); // SnackBar
  } finally {
    if (mounted) setState(() => _carregando = false);
  }
} // _cadastrarPrestador

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E12),
      appBar: AppBar(
        title: const Text("Novo Prestador"),
        backgroundColor: const Color(0xFF0A0E12),
      ), // AppBar
      body: Column(
        children: [
          // Banner Informativo de quem está logado (Gestor)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.blueAccent.withAlpha(30),
            child: Row(
              children: [
                const Icon(Icons.person_outline, color: Colors.blueAccent, size: 20),
                const SizedBox(width: 10),
                Text(
                  "Gestor: ${usuarioLogado?.email}",
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ), // Text
              ], // children
            ), // Row
          ), // Container

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    controller: _nomeController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Nome do Prestador",
                      prefixIcon: Icon(Icons.person, color: Colors.blueAccent),
                      border: OutlineInputBorder(),
                    ), // InputDecoration
                  ), // TextField
                  const SizedBox(height: 15),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "E-mail de Acesso",
                      prefixIcon: Icon(Icons.email, color: Colors.blueAccent),
                      border: OutlineInputBorder(),
                    ), // InputDecoration
                  ), // TextField
                  const SizedBox(height: 15),
                  TextField(
                    controller: _senhaController,
                    obscureText: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Senha Inicial",
                      prefixIcon: Icon(Icons.lock, color: Colors.blueAccent),
                      border: OutlineInputBorder(),
                    ), // InputDecoration
                  ), // TextField
                  const SizedBox(height: 25),
                  _carregando
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: _cadastrarPrestador,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            minimumSize: const Size(double.infinity, 55),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ), // styleFrom
                          child: const Text("CRIAR ACESSO", style: TextStyle(fontWeight: FontWeight.bold)),
                        ), // ElevatedButton
                ], // children
              ), // Column
            ), // SingleChildScrollView
          ), // Expanded
        ], // children
      ), // Column
    ); // Scaffold
  }
}