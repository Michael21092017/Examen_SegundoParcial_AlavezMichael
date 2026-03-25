import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/game.dart';

class AddGameScreen extends StatefulWidget {
  const AddGameScreen({super.key, this.gameToEdit});

  final Game? gameToEdit;

  @override
  State<AddGameScreen> createState() => _AddGameScreenState();
}

class _AddGameScreenState extends State<AddGameScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _genreController = TextEditingController();
  final _imageUrlController = TextEditingController();

  String _platform = 'PC';
  String _status = 'Pending';
  int _rating = 3;

  static const _platforms = [
    'PC',
    'PlayStation',
    'Xbox',
    'Switch',
    'Mobile',
    'Other',
  ];

  static const _statuses = ['Pending', 'Playing', 'Completed'];

  bool _isSaving = false;

  bool get _isEditMode => widget.gameToEdit != null;

  @override
  void initState() {
    super.initState();
    final game = widget.gameToEdit;
    if (game != null) {
      _titleController.text = game.title;
      _genreController.text = game.genre ?? '';
      _imageUrlController.text = game.imageUrl ?? '';
      _platform = game.platform;
      _status = game.status;
      _rating = game.rating.round().clamp(1, 5);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _genreController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final baseGame = widget.gameToEdit;
    final game = Game(
      id: baseGame?.id,
      title: _titleController.text.trim(),
      platform: _platform,
      status: _status,
      rating: _rating.toDouble(),
      genre: _genreController.text.trim().isEmpty
          ? null
          : _genreController.text.trim(),
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
      createdAt: baseGame?.createdAt,
    );

    if (_isEditMode) {
      await DatabaseHelper.instance.updateGameByCreatedAt(
        game,
        widget.gameToEdit!.createdAt.toIso8601String(),
      );
    } else {
      await DatabaseHelper.instance.insertGame(game);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? '"${game.title}" actualizado correctamente!'
                : '"${game.title}" agregado correctamente!',
          ),
          backgroundColor: const Color(0xFFD50000),
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Editar Videojuego' : 'Agregar Videojuego'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.videogame_asset),
                ), 
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'El título es obligatorio'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _platform,
                decoration: const InputDecoration(
                  labelText: 'Plataforma',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.devices),
                ),
                items: _platforms
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) => setState(() => _platform = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Estado',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                items: _statuses
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: 16),
              const Text('Calificación', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Row(
                children: List.generate(5, (index) {
                  final star = index + 1;
                  return IconButton(
                    icon: Icon(
                      star <= _rating ? Icons.star : Icons.star_border,
                      color: const Color(0xFFFFFF00),
                      size: 36,
                    ),
                    onPressed: () => setState(() => _rating = star),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  );
                }),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _genreController,
                decoration: const InputDecoration(
                  labelText: 'Género (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL de imagen (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.image_outlined),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFFFFF00),
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(_isEditMode ? 'Guardar cambios' : 'Guardar'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}