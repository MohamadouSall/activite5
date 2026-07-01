class RedacteurModel {
  final int id;
  final String nom;
  final String prenom;
  final String email;

  RedacteurModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {"id": id, "nom": nom, "prenom": prenom, "email": email};
  }

  factory RedacteurModel.fromMap(Map<String, dynamic> map) {
    return RedacteurModel(
      id: map['id'],
      nom: map['nom'],
      prenom: map['prenom'],
      email: map['email'],
    );
  }
}
