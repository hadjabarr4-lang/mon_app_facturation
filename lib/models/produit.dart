class Produit {
  String? id;
  String nom;
  String? codeBarre;
  String? imagePath;
  String? categorie;
  double prixAchat;
  double prixVente;
  double prixGros;
  double prixDetail;
  int quantite;
  int seuilAlerte;

  Produit({
    this.id,
    required this.nom,
    this.codeBarre,
    this.imagePath,
    this.categorie,
    this.prixAchat = 0.0,
    this.prixVente = 0.0,
    this.prixGros = 0.0,
    this.prixDetail = 0.0,
    this.quantite = 0,
    this.seuilAlerte = 5,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nom': nom,
      'code_barre': codeBarre,
      'image_path': imagePath,
      'categorie': categorie,
      'prix_achat': prixAchat,
      'prix_vente': prixVente,
      'prix_gros': prixGros,
      'prix_detail': prixDetail,
      'quantite': quantite,
      'seuil_alerte': seuilAlerte,
    };
  }

  factory Produit.fromMap(Map<String, dynamic> map) {
    return Produit(
      id: map['id']?.toString(),
      nom: map['nom']?.toString() ?? '',
      codeBarre: map['code_barre']?.toString(),
      imagePath: map['image_path']?.toString(),
      categorie: map['categorie']?.toString(),
      prixAchat: (map['prix_achat'] as num?)?.toDouble() ?? 0.0,
      prixVente: (map['prix_vente'] as num?)?.toDouble() ?? 0.0,
      prixGros: (map['prix_gros'] as num?)?.toDouble() ?? 0.0,
      prixDetail: (map['prix_detail'] as num?)?.toDouble() ?? 0.0,
      quantite: (map['quantite'] as num?)?.toInt() ?? 0,
      seuilAlerte: (map['seuil_alerte'] as num?)?.toInt() ?? 5,
    );
  }
}