import 'package:flutter/material.dart';
import '../models/person.dart';
import '../services/api_service.dart';

// Écran pour modifier un contact existant (Person)
class EditPersonScreen extends StatefulWidget {
  final Person person; // La personne à modifier

  EditPersonScreen({required this.person});

  @override
  _EditPersonScreenState createState() => _EditPersonScreenState();
}

class _EditPersonScreenState extends State<EditPersonScreen> {
  // Clé du formulaire pour validation
  final _formKey = GlobalKey<FormState>();
  
  // Contrôleurs pour les champs du formulaire
  late TextEditingController _prenomController;
  late TextEditingController _nomController;
  late TextEditingController _telephoneController;
  
  // Indique si une opération de sauvegarde est en cours
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialise les champs avec les valeurs existantes de la personne
    _prenomController = TextEditingController(text: widget.person.prenom);
    _nomController = TextEditingController(text: widget.person.nom);
    _telephoneController = TextEditingController(text: widget.person.telephone);
  }

  // Fonction pour soumettre le formulaire et mettre à jour la personne
  Future<void> _submitForm() async {
    // Vérifie si le formulaire est valide
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true); // Active le chargement

    try {
      // Crée un objet Person mis à jour avec les nouvelles valeurs
      final updatedPerson = Person(
        id: widget.person.id,
        prenom: _prenomController.text.trim(),
        nom: _nomController.text.trim(),
        telephone: _telephoneController.text.trim(),
      );

      // Appelle le service API pour mettre à jour la personne
      await ApiService.updatePerson(widget.person.id!, updatedPerson);
      
      // Ferme l'écran et retourne true pour indiquer succès
      Navigator.pop(context, true);
      
      // Affiche un message de confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Contact modifié avec succès'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false); // Désactive le chargement
      _showErrorDialog(e.toString()); // Affiche l'erreur
    }
  }

  // Affiche une boîte de dialogue en cas d'erreur
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text('Erreur'),
          ],
        ),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF667eea),
            ),
            child: Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barre d'application avec gradient et titre
      appBar: AppBar(
        title: Text('Modifier le Contact', style: TextStyle(fontWeight: FontWeight.bold)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
            ),
          ),
        ),
      ),
      // Corps de l'écran
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFf093fb).withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Icône centrale
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.edit,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    
                    // Champ Prénom
                    TextFormField(
                      controller: _prenomController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Prénom *',
                        prefixIcon: Icon(Icons.person, color: Color(0xFFf5576c)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Color(0xFFf5576c), width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Veuillez entrer un prénom';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    
                    // Champ Nom
                    TextFormField(
                      controller: _nomController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Nom *',
                        prefixIcon: Icon(Icons.badge, color: Color(0xFFf5576c)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Color(0xFFf5576c), width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Veuillez entrer un nom';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    
                    // Champ Téléphone
                    TextFormField(
                      controller: _telephoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Téléphone *',
                        prefixIcon: Icon(Icons.phone, color: Color(0xFFf5576c)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Color(0xFFf5576c), width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        hintText: '+216 12 345 678',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Veuillez entrer un numéro de téléphone';
                        }
                        if (!RegExp(r'^[0-9+\s\-()]+$').hasMatch(value)) {
                          return 'Numéro de téléphone invalide';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 32),
                    
                    // Bouton Modifier
                    SizedBox(
                      height: 55,
                      child: _isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFf5576c),
                              ),
                            )
                          : ElevatedButton.icon(
                              onPressed: _submitForm,
                              icon: Icon(Icons.save, color: Colors.white),
                              label: Text(
                                'Enregistrer les Modifications',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFFf5576c),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 3,
                              ),
                            ),
                    ),
                    SizedBox(height: 12),
                    
                    // Bouton Annuler
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Annuler',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Libération des contrôleurs pour éviter les fuites mémoire
    _prenomController.dispose();
    _nomController.dispose();
    _telephoneController.dispose();
    super.dispose();
  }
}
