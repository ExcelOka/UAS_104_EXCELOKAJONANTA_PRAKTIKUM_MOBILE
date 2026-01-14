import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'models/note.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Note> _notes = [];
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNotes(); // Mengambil data saat aplikasi dibuka
  }

  // --- FUNGSI LOAD DATA ---
  void _loadNotes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonNotes = prefs.getString('notes_list');
    if (jsonNotes != null) {
      setState(() {
        _notes = Note.decode(jsonNotes);
      });
    }
  }

  // --- FUNGSI SIMPAN DATA KE LOKAL ---
  void _saveNotes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('notes_list', Note.encode(_notes));
  }

  // --- FUNGSI ALERT KONFIRMASI HAPUS & NOTIFIKASI ---
  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Hapus"),
        content: const Text("Apakah anda yakin ingin menghapus catatan ini?"),
        actions: [
          // Tombol Batal
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          // Tombol Hapus
          TextButton(
            onPressed: () {
              setState(() {
                _notes.removeWhere((n) => n.id == id);
                _saveNotes(); // Simpan perubahan setelah hapus
              });

              // Tutup Dialog
              Navigator.pop(context);

              // Tampilkan Notifikasi (SnackBar) Berhasil
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Catatan berhasil dihapus"),
                  backgroundColor: Colors.redAccent,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // --- FUNGSI FORM TAMBAH / EDIT ---
  void _showNoteForm({Note? note}) {
    if (note != null) {
      _titleController.text = note.title;
      _contentController.text = note.content;
    } else {
      _titleController.clear();
      _contentController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(note == null ? "Tambah Catatan" : "Edit Catatan"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Judul Catatan"),
            ),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: "Isi Catatan"),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              if (_titleController.text.isNotEmpty) {
                setState(() {
                  if (note == null) {
                    // Tambah Baru
                    _notes.add(Note(
                      id: DateTime.now().toString(),
                      title: _titleController.text,
                      content: _contentController.text,
                      date: DateTime.now(),
                    ));
                  } else {
                    // Update / Edit
                    note.title = _titleController.text;
                    note.content = _contentController.text;
                    note.date = DateTime.now();
                  }
                  _saveNotes(); // Simpan ke storage
                });
                Navigator.pop(context);

                // Notifikasi Berhasil Simpan
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Berhasil menyimpan catatan")),
                );
              }
            },
            child: const Text("Simpan"),
          )
        ],
      ),
    );
  }

  // --- FUNGSI LOGOUT ---
  void _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    if (!mounted) return;
    Navigator.pushReplacement(
      context, 
      MaterialPageRoute(builder: (context) => const LoginPage())
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Oka NotePad"),
        backgroundColor: const Color.fromARGB(255, 198, 34, 220),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _logout, 
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
          )
        ],
      ),
      body: _notes.isEmpty
          ? const Center(child: Text("Belum ada catatan. Klik + untuk menambah."))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final n = _notes[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(15),
                    title: Text(
                      n.title, 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Text(n.content),
                        const SizedBox(height: 10),
                        Text(
                          DateFormat('dd MMM yyyy, HH:mm').format(n.date),
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Tombol Edit
                        IconButton(
                          icon: const Icon(Icons.edit, color: const Color.fromARGB(255, 198, 34, 220)),
                          onPressed: () => _showNoteForm(note: n),
                        ),
                        // Tombol Hapus (dengan konfirmasi)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(n.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNoteForm(),
        backgroundColor: const Color.fromARGB(255, 198, 34, 220),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}