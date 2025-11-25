import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  bool isLoading = false;

  Future<void> registerUser() async {
    final String name = nameController.text.trim();
    final String email = emailController.text.trim();
    final String pass = passController.text.trim();

    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // 1) Crear usuario en Firebase Auth
      UserCredential userCred =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: pass,
      );

      final User? user = userCred.user;
      if (user == null) {
        throw Exception("Registro falló: usuario null después de createUserWithEmailAndPassword");
      }

      final String uid = user.uid;
      print("Registro: uid = $uid, email = $email, nombre = $name");

      // 2) Actualizar displayName en FirebaseAuth (opcional pero útil)
      await user.updateDisplayName(name);
      await user.reload(); // refrescar usuario local
      print("DisplayName actualizado en FirebaseAuth: ${FirebaseAuth.instance.currentUser?.displayName}");

      // 3) Guardar datos en Firestore (colección Usuarios, documento = uid)
      final docRef = FirebaseFirestore.instance.collection("Usuarios").doc(uid);

      await docRef.set({
        "nombre": name,
        "email": email,
        "uid": uid,
        "fecha_registro": FieldValue.serverTimestamp(),
      });

      print("Firestore: documento guardado en Usuarios/$uid");

      // 4) Verificar leyendo el documento inmediatamente
      final snap = await docRef.get();
      if (snap.exists) {
        print("Firestore verificado: ${snap.data()}");
      } else {
        print("Firestore: documento NO existe tras set (sospechoso)");
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Usuario registrado con éxito")),
      );

      Navigator.pop(context);
    } on FirebaseAuthException catch (fae) {
      print("FirebaseAuthException: code=${fae.code} message=${fae.message}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Auth error: ${fae.message}")),
      );
    } on FirebaseException catch (fe) {
      // Errores específicos de Firestore / Firebase
      print("FirebaseException: code=${fe.code} message=${fe.message}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Firebase error: ${fe.message}")),
      );
    } catch (e, st) {
      print("Error general al registrar usuario: $e\n$st");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registrar Usuario"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Nombre
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Nombre",
              ),
            ),
            const SizedBox(height: 20),

            // Correo
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Correo",
              ),
            ),
            const SizedBox(height: 20),

            // Contraseña
            TextField(
              controller: passController,
              obscureText: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Contraseña",
              ),
            ),
            const SizedBox(height: 30),

            // Botón Registrar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : registerUser,
                child: isLoading
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text("Registrar Usuario"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
