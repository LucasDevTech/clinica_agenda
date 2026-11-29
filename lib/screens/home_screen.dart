import 'package:flutter/material.dart';
import 'calendario_screen.dart';
import 'clientes_screen.dart';
import 'profissionais_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indice = 0;

  @override
  Widget build(BuildContext context) {
    final telas = <Widget>[
      const _InicioPage(),
      const CalendarioScreen(),
      const ProfissionaisScreen(),
      const ClientesScreen(),
    ];

    return Scaffold(
      body: telas[_indice],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendário',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Profissionais',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_ind_outlined),
            selectedIcon: Icon(Icons.assignment_ind),
            label: 'Clientes',
          ),
        ],
      ),
    );
  }
}

class _InicioPage extends StatelessWidget {
  const _InicioPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clínica Agenda')),
      body: const Center(child: Text('Bem-vindo à agenda da clínica')),
    );
  }
}