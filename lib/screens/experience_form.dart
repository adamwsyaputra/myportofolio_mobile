import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/form_validators.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Form page allowing authenticated users to create (`POST`) or edit (`PATCH`) an [Experience].
class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({this.existingExperience, super.key});

  /// Existing experience when editing; null when creating a new entry.
  final Experience? existingExperience;

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  static const String _defaultCategory = 'full-time';

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _thumbnailController;

  late String _category;
  late bool _isOngoing;
  bool _isSubmitting = false;

  bool get _isEditing => widget.existingExperience != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingExperience;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _thumbnailController = TextEditingController(
      text: existing?.thumbnail ?? '',
    );
    _category =
        existing != null &&
            Experience.categoryLabels.containsKey(existing.category)
        ? existing.category
        : _defaultCategory;
    _isOngoing = existing?.isOngoing ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _thumbnailController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _titleController.clear();
    _descriptionController.clear();
    _thumbnailController.clear();
    setState(() {
      _category = _defaultCategory;
      _isOngoing = true;
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() {
      _isSubmitting = true;
    });

    final payload = Experience(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      thumbnail: _thumbnailController.text.trim(),
      isOngoing: _isOngoing,
    );

    try {
      final apiClient = context.read<ApiClient>();
      final saved = _isEditing
          ? await apiClient.updateExperience(
              widget.existingExperience!.id!,
              payload,
              token: token,
            )
          : await apiClient.createExperience(payload, token: token);

      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });

      final thumbnailText = saved.thumbnail.trim().isEmpty
          ? '-'
          : saved.thumbnail.trim();
      final statusText = saved.isOngoing ? 'Sedang berlangsung' : 'Selesai';

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(
              _isEditing
                  ? 'Pengalaman berhasil diperbarui!'
                  : 'Pengalaman berhasil disimpan!',
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Judul: ${saved.title}'),
                  const SizedBox(height: 4),
                  Text('Kategori: ${saved.displayCategory}'),
                  const SizedBox(height: 4),
                  Text('Deskripsi: ${saved.description}'),
                  const SizedBox(height: 4),
                  Text('Thumbnail: $thumbnailText'),
                  const SizedBox(height: 4),
                  Text('Status: $statusText'),
                ],
              ),
            ),
            actions: [
              if (!_isEditing)
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ExperienceListScreen(),
                      ),
                    );
                  },
                  child: const Text('Lihat Daftar'),
                ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  if (_isEditing) {
                    Navigator.pop(context, saved);
                  } else {
                    _resetForm();
                  }
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isAuthFailure) {
        await context.read<AuthState>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Sesi berakhir. Silakan login kembali.'),
            ),
          );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Gagal menyimpan pengalaman (HTTP ${e.statusCode}).',
              ),
            ),
          );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal menyimpan pengalaman: $e')),
        );
    } finally {
      if (mounted && _isSubmitting) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Text(_isEditing ? 'Edit Pengalaman' : 'Tambah Pengalaman'),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: _isEditing ? null : const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Judul Pengalaman ===
              TextFormField(
                controller: _titleController,
                maxLength: 255,
                decoration: InputDecoration(
                  hintText: 'Contoh: Software Engineer Intern',
                  labelText: 'Judul Pengalaman',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                validator: (value) => FormValidators.validateRequiredText(
                  value,
                  fieldLabel: 'Judul pengalaman',
                  maxLength: 255,
                ),
              ),
              const SizedBox(height: 12.0),

              // === Kategori ===
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                initialValue: _category,
                items: Experience.categoryLabels.entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: (newValue) {
                  if (newValue == null) return;
                  setState(() {
                    _category = newValue;
                  });
                },
              ),
              const SizedBox(height: 16.0),

              // === Deskripsi Peran ===
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Ceritakan peran dan kontribusi Anda...',
                  labelText: 'Deskripsi Peran',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                validator: (value) => FormValidators.validateRequiredText(
                  value,
                  fieldLabel: 'Deskripsi peran',
                ),
              ),
              const SizedBox(height: 16.0),

              // === URL Thumbnail ===
              TextFormField(
                controller: _thumbnailController,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  hintText: 'https://example.com/image.png',
                  labelText: 'URL Thumbnail (Opsional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                validator: (value) => FormValidators.validateOptionalUrl(
                  value,
                  fieldLabel: 'URL thumbnail',
                ),
              ),
              const SizedBox(height: 16.0),

              // === Sedang Berlangsung ===
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sedang Berlangsung'),
                subtitle: const Text(
                  'Aktifkan jika pengalaman ini masih berjalan',
                ),
                value: _isOngoing,
                onChanged: (value) {
                  setState(() {
                    _isOngoing = value;
                  });
                },
              ),
              const SizedBox(height: 20.0),

              // === Tombol Simpan ===
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                  ),
                  onPressed: _isSubmitting ? null : _submitForm,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
