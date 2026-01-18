import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:teste_firebase/screens/diario_obra_page.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicialização obrigatória do Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // Firebase.initializeApp

  runApp(const MyApp());
} // main

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gestão de Obras',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.blueAccent,
      ), // ThemeData
      home: const LoginPage(),
    ); // MaterialApp
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _carregando = false;

  // Função de Login Real com Firebase
  void _tentarLogin() async {
    setState(() => _carregando = true);

    try {
      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      ); // signInWithEmailAndPassword

      if (userCredential.user != null) {
        String emailLogado = userCredential.user!.email ?? "";
        String perfil = emailLogado == "dono@teste.com" ? "dono" : "prestador";

        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DiarioObraPage(tipoPerfil: perfil),
          ), // MaterialPageRoute
        );
      }
    } on FirebaseAuthException catch (e) {
      String mensagem = "Erro ao entrar";
      if (e.code == 'user-not-found') mensagem = "Usuário não encontrado";
      if (e.code == 'wrong-password') mensagem = "Senha incorreta";
      if (e.code == 'invalid-email') mensagem = "E-mail inválido";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagem)),
      ); // SnackBar
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  } // _tentarLogin

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E12),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: .center,
          children: [
            const Icon(
              Icons.construction_rounded,
              size: 80,
              color: Colors.blueAccent,
            ), // Icon
            const SizedBox(height: 20),
            const Text(
              "Gestão de Obras",
              style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: .bold),
            ), // Text
            const SizedBox(height: 40),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: "E-mail",
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.white24),
                  borderRadius: BorderRadius.circular(12),
                ), // OutlineInputBorder
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.blueAccent),
                  borderRadius: BorderRadius.circular(12),
                ), // OutlineInputBorder
              ), // InputDecoration
            ), // TextField
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Senha",
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.white24),
                  borderRadius: BorderRadius.circular(12),
                ), // OutlineInputBorder
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.blueAccent),
                  borderRadius: BorderRadius.circular(12),
                ), // OutlineInputBorder
              ), // InputDecoration
            ), // TextField
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: _carregando
                  ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
                  : ElevatedButton(
                      onPressed: _tentarLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ), // RoundedRectangleBorder
                      ), // styleFrom
                      child: const Text(
                        "ENTRAR",
                        style: TextStyle(color: Colors.white, fontWeight: .bold),
                      ), // Text
                    ), // ElevatedButton
            ),





            //Parte para teste com botões


            SizedBox(height: 30),

            SizedBox( width: .infinity,
              child: ElevatedButton(
                        onPressed: (){
                           
                          _emailController.text = 'prestador@teste.com';
                          _passwordController.text = '123456';
                          _tentarLogin();
                        
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ), // RoundedRectangleBorder
                        ), // styleFrom
                        child: const Text(
                          "ENTRAR COMO PRESTADOR",
                          style: TextStyle(color: Colors.white, fontWeight: .bold),
                        ), // Text
                      ),
            ),
                    
                    
                    SizedBox( width: .infinity,
                      child: ElevatedButton(

                        onPressed: (){
                          _emailController.text = 'dono@teste.com';
                          _passwordController.text = '123456';
                          _tentarLogin();
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ), // RoundedRectangleBorder
                        ), // styleFrom
                        child: const Text(
                          "ENTRAR COMO GESTOR",
                          style: TextStyle(color: Colors.white, fontWeight: .bold),
                        ), // Text
                      ),
                    ), // ElevatedButton // ElevatedButton













             // SizedBox
          ], // children
        ), // Column
      ), // Padding
    ); // Scaffold
  }
} // _LoginPageState