import 'package:flutter/material.dart';
import 'ajustes_screen.dart';
import 'dispositivos_screen.dart';
import 'estado_screen.dart';
import 'reporte_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController controller;

  @override
  void initState() {
    super.initState();
    controller = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SKYNET - Control de Riego"),
        bottom: TabBar(
          controller: controller,
          tabs: const [
            Tab(text: "Ajustes"),
            Tab(text: "Dispositivos"),
            Tab(text: "Estado"),
            Tab(text: "Reporte"),
          ],
        ),
      ),
      body: TabBarView(
        controller: controller,
        children: const [
          AjustesScreen(),
          DispositivosScreen(),
          EstadoScreen(),
          ReporteScreen(),
        ],
      ),
    );
  }
}
