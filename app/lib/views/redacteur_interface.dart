import 'package:flutter/material.dart';
import 'package:app/modeles/redacteur.dart';
import 'package:app/services/database_manager.dart';

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final DatabaseManager dbManager = DatabaseManager.instance;

  List<RedacteurModel> redacteurs = [];

  final TextEditingController nomController = TextEditingController();
  final TextEditingController prenomController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _updateRedacteurMapList();
  }

  Future<void> _updateRedacteurMapList() async {
    final List<Map<String, dynamic>> list =
        await dbManager.getAllRedacteur();

    setState(() {
      redacteurs = list.map((e) => RedacteurModel.fromMap(e)).toList();
    });
  }

  Future<void> _ajouterRedacteur() async {
    if (nomController.text.isEmpty ||
        prenomController.text.isEmpty ||
        emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez remplir tous les champs"),
        ),
      );
      return;
    }

    await dbManager.insertRedacteur({
      "nom": nomController.text.trim(),
      "prenom": prenomController.text.trim(),
      "email": emailController.text.trim(),
    });

    nomController.clear();
    prenomController.clear();
    emailController.clear();

    _updateRedacteurMapList();
  }

  Future<void> _deleteRedacteur(int id) async {
    await dbManager.deleteRedacteur(id);
    _updateRedacteurMapList();
  }

  void _showFormDialog(RedacteurModel redacteur) {
    final nom = TextEditingController(text: redacteur.nom);
    final prenom = TextEditingController(text: redacteur.prenom);
    final email = TextEditingController(text: redacteur.email);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Modifier le rédacteur"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nom,
                  decoration: const InputDecoration(labelText: "Nom"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: prenom,
                  decoration: const InputDecoration(labelText: "Prénom"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: email,
                  decoration: const InputDecoration(labelText: "Email"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Modifier"),
              onPressed: () async {
                await dbManager.updateRedacteur({
                  "id": redacteur.id,
                  "nom": nom.text.trim(),
                  "prenom": prenom.text.trim(),
                  "email": email.text.trim(),
                });

                Navigator.pop(context);
                _updateRedacteurMapList();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des rédacteurs"),
        centerTitle: true,
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        leading: const Icon(Icons.menu),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: nomController,
              decoration: const InputDecoration(labelText: "Nom"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: prenomController,
              decoration: const InputDecoration(labelText: "Prénom"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
                onPressed: _ajouterRedacteur,
                icon: const Icon(Icons.add),
                label: const Text("Ajouter un Rédacteur"),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: redacteurs.length,
                itemBuilder: (context, index) {
                  final r = redacteurs[index];

                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    child: ListTile(
                      title: Text(
                        "${r.nom} ${r.prenom}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        r.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                     
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              _deleteRedacteur(r.id);
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              _showFormDialog(r);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}