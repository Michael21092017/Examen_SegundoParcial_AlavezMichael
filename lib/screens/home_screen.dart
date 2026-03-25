import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/game.dart';
import 'add_game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override

  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Game> _games = [];
  String _statusFilter = 'Todos';
  int _ratingFilter = 0;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGames();


  }

  Future<void> _loadGames() async {
    setState(() => _isLoading = true);
    final games = await DatabaseHelper.instance.getAllGames();
    setState(() {
      _games = games;
      _isLoading = false;
    });
  }

  Future<void> _deleteGame(int id) async {
    await DatabaseHelper.instance.deleteGame(id);
    _loadGames();
  }

  Future<void> _openEdit(Game game) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddGameScreen(gameToEdit: game)),
    );
    if (updated == true) _loadGames();
  }

  Future<void> _changeStatusQuick(Game game) async {
    final statuses = const ['Pending', 'Playing', 'Completed'];
    final currentIndex = statuses.indexOf(game.status);
    final nextStatus = statuses[(currentIndex + 1) % statuses.length];
    await DatabaseHelper.instance.updateStatusByCreatedAt(
      game.createdAt.toIso8601String(),
      nextStatus,
    );
    _loadGames();
  }

  List<Game> get _filteredGames {
    return _games.where((game) {
      final matchStatus = _statusFilter == 'Todos' || game.status == _statusFilter;
      final matchRating = _ratingFilter == 0 || game.rating.round() == _ratingFilter;
      return matchStatus && matchRating;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredGames;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Videojuegos'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFD50000), Color(0xFF000000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFFFFFF00)),
              )
            : Column(
                children: [
                  _FilterBar(
                    selectedStatus: _statusFilter,
                    selectedRating: _ratingFilter,
                    onStatusChanged: (value) {
                      setState(() => _statusFilter = value);
                    },
                    onRatingChanged: (value) {
                      setState(() => _ratingFilter = value);
                    },
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              'No hay juegos con esos filtros.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFFFFFF00),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadGames,
                            child: ListView.builder(
                              padding: const EdgeInsets.only(bottom: 90),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final game = filtered[index];
                                return _GameCard(
                                  game: game,
                                  onDelete: () => _deleteGame(game.id!),
                                  onEdit: () => _openEdit(game),
                                  onQuickStatus: () => _changeStatusQuick(game),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddGameScreen()),
          );
          if (added == true) _loadGames();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selectedStatus,
    required this.selectedRating,
    required this.onStatusChanged,
    required this.onRatingChanged,
  });

  final String selectedStatus;
  final int selectedRating;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<int> onRatingChanged;

  static const _statuses = ['Todos', 'Pending', 'Playing', 'Completed'];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFF00).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filtros',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _statuses.map((status) {
              return ChoiceChip(
                label: Text(status),
                selected: selectedStatus == status,
                onSelected: (_) => onStatusChanged(status),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: List.generate(6, (index) {
              final value = index;
              final label = value == 0 ? 'Todas las estrellas' : '$value estrella(s)';
              return ChoiceChip(
                label: Text(label),
                selected: selectedRating == value,
                onSelected: (_) => onRatingChanged(value),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.game,
    required this.onDelete,
    required this.onEdit,
    required this.onQuickStatus,
  });

  final Game game;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onQuickStatus;

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'playing':
        return const Color(0xFFFFFF00);
      case 'completed':
        return const Color(0xFFD50000);
      case 'pending':
        return const Color(0xFF000000);
      default:
        return const Color(0xFF000000);
    }
  }

  Color _statusTextColor(String status) {
    if (status.toLowerCase() == 'playing') {
      return const Color(0xFF000000);
    }
    return const Color(0xFFFFFF00);
  }

  Color _ratingColor(double rating) {
    final stars = rating.round();
    switch (stars) {
      case 1:
        return const Color(0xFF000000);
      case 2:
        return const Color(0xFFD50000);
      case 3:
        return const Color(0xFFFFFF00);
      case 4:
        return const Color(0xFFD50000);
      case 5:
        return const Color(0xFFFFFF00);
      default:
        return const Color(0xFF000000);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ratingColor = _ratingColor(game.rating);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: ratingColor,
          child: Text(
            game.rating.toStringAsFixed(0),
            style: TextStyle(
              color: ratingColor == const Color(0xFFFFFF00)
                  ? const Color(0xFF000000)
                  : const Color(0xFFFFFF00),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          game.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${game.platform}  •  ${game.genre ?? "Sin género"}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(
              label: Text(
                game.status,
                style: TextStyle(
                  fontSize: 11,
                  color: _statusTextColor(game.status),
                ),
              ),
              backgroundColor: _statusColor(game.status),
              padding: EdgeInsets.zero,
            ),
            IconButton(
              tooltip: 'Cambiar estado',
              icon: const Icon(Icons.sync_alt, color: Color(0xFF000000)),
              onPressed: onQuickStatus,
            ),
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit_outlined, color: Color(0xFFD50000)),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Color(0xFFD50000)),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Eliminar'),
                    content: Text('¿Eliminar "${game.title}"?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'Eliminar',
                          style: TextStyle(color: Color(0xFFD50000)),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirm == true) onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }
}
