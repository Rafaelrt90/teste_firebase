import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'gestor/menu_gestor_page.dart';
import 'diario_obra_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _carregando = false;

  Future<void> _tentarLogin() async {
    setState(() => _carregando = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Lógica de perfil por e-mail (para teste)
      String perfil = _emailController.text.contains('dono') ? 'dono' : 'prestador';

      if (!mounted) return;

      if (perfil == 'dono') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MenuGestorPage()),
        ); // MaterialPageRoute
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DiarioObraPage(tipoPerfil: perfil)),
        ); // MaterialPageRoute
      }
    } on FirebaseAuthException catch (e) {
      String mensagem = "Erro ao entrar";
      if (e.code == 'user-not-found') mensagem = "Usuário não encontrado";
      if (e.code == 'wrong-password') mensagem = "Senha incorreta";
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagem)),
      ); // SnackBar
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  } // _tentarLogin

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(        
        backgroundColor: const Color(0xFF0A0E12),
        body: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: .center,
            children: [
              const Icon(Icons.construction, size: 80, color: Colors.blueAccent),
              const SizedBox(height: 30),
              TextField(
                controller: _emailController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "E-mail",
                  fillColor: Colors.white10,
                  filled: true,
                  border: OutlineInputBorder(),
                ), // InputDecoration
              ), // TextField
              const SizedBox(height: 15),
              TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "Senha",
                  fillColor: Colors.white10,
                  filled: true,
                  border: OutlineInputBorder(),
                ), // InputDecoration
              ), // TextField
              const SizedBox(height: 25),
              _carregando
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _tentarLogin,
                      
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        
                      ), // styleFrom
                      child: const Text("ENTRAR"),
                    ), // ElevatedButton
              
              // Botões de Teste Rápido
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _emailController.text = "dono@teste.com";
                        _passwordController.text = "123456";
                        _tentarLogin();
                      }, // onPressed
                      child: const Text("TESTE DONO"),                      
                    ), // OutlinedButton
                  ), // Expanded
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _emailController.text = "prestador@teste.com";
                        _passwordController.text = "123456";
                        _tentarLogin();
                      }, // onPressed
                      child: const Text("TESTE PREST."),
                    ), // OutlinedButton
                  ), // Expanded
                ], // children
              ), // Row
            ], // children
          ), // Column
        ), // Padding
      ),
    ); // Scaffold
  }
}