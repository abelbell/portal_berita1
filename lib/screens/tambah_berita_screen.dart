// File: tambah_berita_screen.dart (MODIFIED)
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/berita_provider.dart';

// Import untuk platform-agnostik:
import 'package:flutter/foundation.dart' show kIsWeb;
// Import untuk Uint8List
import 'package:flutter/foundation.dart'; 

class TambahBeritaScreen extends StatefulWidget {
  const TambahBeritaScreen({super.key});

  @override
  State<TambahBeritaScreen> createState() => _TambahBeritaScreenState();
}

class _TambahBeritaScreenState extends State<TambahBeritaScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _isiController = TextEditingController();
  String _kategori = 'teknologi'; 
  
  // File untuk non-Web
  File? _imageFile;
  // Data byte untuk Web dan preview Lintas Platform
  Uint8List? _imageBytes; 

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    
    if (picked != null) {
      if (kIsWeb) {
        // Web: Baca langsung byte
        final bytes = await picked.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _imageFile = null; 
        });
      } else {
        // Mobile/Desktop: Gunakan File
        setState(() {
          _imageFile = File(picked.path);
          _imageBytes = null; // Pastikan byte null
        });
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Validasi tambahan untuk gambar (wajib ada gambar di semua platform)
    if (_imageFile == null && _imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gambar wajib diisi')),
      );
      return;
    }
    
    final beritaProvider = Provider.of<BeritaProvider>(context, listen: false);

    // Panggil createBerita dengan passing kedua parameter
    final result = await beritaProvider.createBerita(
      judul: _judulController.text.trim(),
      isi: _isiController.text.trim(),
      gambarFile: _imageFile, // File (non-Web)
      gambarBytes: _imageBytes, // Byte (Web)
    );

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Berita berhasil ditambahkan')),
      );
      if (mounted) {
        Navigator.of(context).pop(); 
      }
    } else {
      final msg = result['message'] ?? 'Gagal menambahkan berita';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final beritaProvider = Provider.of<BeritaProvider>(context);
    
    // Logika untuk menampilkan preview gambar LINTAS PLATFORM
    Widget imagePreviewWidget;
    if (_imageFile != null) {
      // Non-Web: Image.file
      imagePreviewWidget = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          _imageFile!,
          height: 160,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    } 
    else if (_imageBytes != null) {
      // Web/Non-Web: Image.memory (lebih kompatibel di Web)
      imagePreviewWidget = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          _imageBytes!,
          height: 160,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    } 
    else {
      // Placeholder
      imagePreviewWidget = Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Center(child: Text('Belum ada gambar')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Berita'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Judul
              TextFormField(
                controller: _judulController,
                decoration: const InputDecoration(
                  labelText: 'Judul Berita',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              // Isi / Konten
              TextFormField(
                controller: _isiController,
                decoration: const InputDecoration(
                  labelText: 'Isi Berita',
                  border: OutlineInputBorder(),
                ),
                maxLines: 6,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Isi wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              // Kategori
              DropdownButtonFormField<String>(
                value: _kategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: [
                  'teknologi',
                  'olahraga',
                  'politik',
                  'ekonomi',
                  'hiburan',
                  'kesehatan',
                ]
                    .map((k) => DropdownMenuItem(
                          value: k,
                          child: Text(k.toUpperCase()),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _kategori = val);
                },
              ),
              const SizedBox(height: 12),

              // Preview Gambar
              imagePreviewWidget,
              const SizedBox(height: 8),

              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.image),
                    label: const Text('Pilih Gambar'),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _imageFile = null;
                        _imageBytes = null; // Hapus data byte juga
                      });
                    },
                    child: const Text('Hapus Gambar'),
                  )
                ],
              ),

              const SizedBox(height: 20),

              // Tombol Submit (gunakan isLoadingCreateBerita dari provider)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: beritaProvider.isLoadingCreateBerita 
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Tambah Berita'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}