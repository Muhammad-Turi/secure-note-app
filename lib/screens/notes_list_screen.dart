import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:secure_notes_app1/utils/app_theme.dart';
import 'package:secure_notes_app1/widgets/empty_state.dart';

import '../models/note_model.dart';
import '../providers/notes_provider.dart';
import '../utils/constants.dart';
import '../widgets/note_card.dart';
import 'note_form_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final _searchCtrl = TextEditingController();
  final _filters = ['All', ...AppConstants.categories];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openForm({NoteModel? note}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteFormScreen(note: note)),
    );
  }

  Future<bool> _confirmDelete() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Notes'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.lock_outline, color: Color(0xFF5B5BD6)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('New Note'),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildChips(),
          Expanded(
            child: Consumer<NotesProvider>(
              builder: (context, provider, _) =>
                  _buildBody(provider, provider.notes),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _searchCtrl,
        builder: (context, value, _) {
          return TextField(
            controller: _searchCtrl,
            onChanged: context.read<NotesProvider>().setQuery,
            decoration: InputDecoration(
              hintText: 'Search notes...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        context.read<NotesProvider>().setQuery('');
                      },
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChips() {
    return SizedBox(
      height: 52,
      child: Selector<NotesProvider, String>(
        selector: (_, p) => p.category,
        builder: (context, selected, _) {
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final isSelected = selected == _filters[i];
              return ChoiceChip(
                label: Text(_filters[i]),
                selected: isSelected,
                showCheckmark: false,
                backgroundColor: Colors.white,
                selectedColor: AppTheme.primary,
                side: BorderSide(
                  color: isSelected ? AppTheme.primary : AppTheme.border,
                ),
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppTheme.textDark,
                ),
                onSelected: (_) =>
                    context.read<NotesProvider>().setCategory(_filters[i]),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBody(NotesProvider provider, List<NoteModel> notes) {
    if (notes.isEmpty) {
      return provider.hasAnyNotes
          ? const EmptyState(
              icon: Icons.search_off,
              title: 'No results',
              message: 'Try a different search or category.',
            )
          : const EmptyState(
              icon: Icons.lock_outline,
              title: 'Your vault is empty',
              message: 'Tap "New Note" to add your first secure note.',
            );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;

        if (isWide) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 400,
              mainAxisExtent: 190,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: notes.length,
            itemBuilder: (_, i) => _buildItem(notes[i]),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          itemCount: notes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _buildItem(notes[i]),
        );
      },
    );
  }

  Widget _buildItem(NoteModel note) {
    return Dismissible(
      key: ValueKey(note.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(),
      onDismissed: (_) {
        context.read<NotesProvider>().deleteNote(note.id);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Note deleted')));
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: NoteCard(
        note: note,
        onTap: () => _openForm(note: note),
      ),
    );
  }
}
