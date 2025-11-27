import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:projeto_guia_de_alunos/screens/home_screen.dart';
import 'package:projeto_guia_de_alunos/controllers/home_controller.dart';
import 'package:projeto_guia_de_alunos/controllers/guide_controller.dart';


// Variável global para acesso fácil ao cliente Supabase
final supabase = Supabase.instance.client;

void main() {
  // Chamamos o InitializationScreen no run para gerenciar o estado assíncrono
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeController()),
        ChangeNotifierProvider(create: (_) => GuideController()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sala Certa',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // === CORREÇÃO: Removendo o selo de debug ===
      debugShowCheckedModeBanner: false,
      // ===========================================

      home: const InitializationScreen(),
    );
  }
}

// O restante da lógica de inicialização (InitializationScreen) precisa ser mantida
// para carregar o .env e o Supabase.

class InitializationScreen extends StatefulWidget {
  const InitializationScreen({super.key});

  @override
  State<InitializationScreen> createState() => _InitializationScreenState();
}

class _InitializationScreenState extends State<InitializationScreen> {
  String _statusMessage = 'Carregando variáveis de ambiente...';
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();

      await dotenv.load(fileName: ".env");

      final supabaseUrl = dotenv.env['SUPABASE_URL'];
      final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

      if (supabaseUrl == null || supabaseAnonKey == null) {
        throw Exception("Erro: Variáveis SUPABASE_URL ou SUPABASE_ANON_KEY não encontradas.");
      }

      setState(() {
        _statusMessage = 'Inicializando Supabase com URL: $supabaseUrl';
      });

      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
        debug: true,
      );

      setState(() {
        _isInitialized = true;
      });

    } catch (e) {
      setState(() {
        _statusMessage = 'ERRO FATAL NA INICIALIZAÇÃO: $e\nO APP NÃO PODE CONTINUAR.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitialized) {
      // Se inicializado com sucesso, navega para a Home
      return const HomeScreen();
    }

    // Caso contrário, exibe o status de carregamento ou o erro
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sala Certa'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_statusMessage.contains('ERRO'))
                const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _statusMessage.contains('ERRO') ? Colors.red : Colors.black87,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}