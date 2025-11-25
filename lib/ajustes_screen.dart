import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AjustesScreen extends StatefulWidget {
  const AjustesScreen({super.key});

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  String selectedSensor = "Humedad";

  int valorActual = 0;
  int valorMinimo = 0;
  int valorMaximo = 0;

  String nombreUsuario = "Cargando...";

  @override
  void initState() {
    super.initState();
    cargarDatosUsuario();
  }

  Future<void> cargarDatosUsuario() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      DocumentSnapshot userData = await FirebaseFirestore.instance
          .collection("Usuarios")
          .doc(uid)
          .get();

      if (userData.exists) {
        setState(() {
          nombreUsuario = userData["nombre"] ?? "Usuario";
        });
      }
    } catch (e) {
      setState(() {
        nombreUsuario = "Error";
      });
    }
  }

  // Widget: flechas ↑ ↓
  Widget numberControl(int value, void Function(int) onChanged) {
    return Row(
      children: [
        Text(value.toString(), style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Column(
          children: [
            GestureDetector(
              onTap: () => onChanged(value + 1),
              child: const Icon(Icons.arrow_drop_up, size: 32),
            ),
            GestureDetector(
              onTap: () => onChanged(value - 1),
              child: const Icon(Icons.arrow_drop_down, size: 32),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajustes"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // ----------------------- TITULO PRINCIPAL -----------------------
              const Text(
                "SKYNET - SISTEMA DE RIEGO",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 25),

              // ----------------------- USUARIO + FOTO -----------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    nombreUsuario,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.person, size: 40, color: Colors.white),
                  ),
                ],
              ),

              const SizedBox(height: 35),

              // ----------------------- SELECTOR SENSOR -----------------------
              Row(
                children: [
                  const Text(
                    "Seleccionar sensor:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 15),
                  DropdownButton<String>(
                    value: selectedSensor,
                    items: const [
                      DropdownMenuItem(
                          value: "Humedad", child: Text("Humedad")),
                      DropdownMenuItem(
                          value: "Temperatura", child: Text("Temperatura")),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedSensor = value!;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // ----------------------- TITULO SENSOR -----------------------
              Text(
                "Sensor de $selectedSensor",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              // ----------------------- VALOR ACTUAL -----------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Valor actual:", style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 15),

                  // TEXTO + FLECHAS
                  numberControl(valorActual, (nuevo) {
                    setState(() => valorActual = nuevo);
                  }),

                  const SizedBox(width: 10),

                  Text(
                    selectedSensor == "Humedad" ? "g/m3" : "°C",
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // ----------------------- VALOR MÍNIMO -----------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Valor mínimo:", style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 15),

                  numberControl(valorMinimo, (nuevo) {
                    setState(() => valorMinimo = nuevo);
                  }),

                  const SizedBox(width: 10),

                  Text(
                    selectedSensor == "Humedad" ? "g/m3" : "°C",
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // ----------------------- VALOR MÁXIMO -----------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Valor máximo:", style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 15),

                  numberControl(valorMaximo, (nuevo) {
                    setState(() => valorMaximo = nuevo);
                  }),

                  const SizedBox(width: 10),

                  Text(
                    selectedSensor == "Humedad" ? "g/m3" : "°C",
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // ----------------------- BOTONES GUARDAR / CANCELAR -----------------------
              Align(
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ElevatedButton(
                      onPressed: () {},
                      child: const Text("Guardar"),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancelar"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
