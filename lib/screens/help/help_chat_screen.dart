import 'package:flutter/material.dart';

class HelpChatScreen extends StatefulWidget {
  const HelpChatScreen({super.key});

  @override
  State<HelpChatScreen> createState() => _HelpChatScreenState();
}

class _HelpChatScreenState extends State<HelpChatScreen> {
  final TextEditingController _pesanController = TextEditingController();
  
  // Simulasi daftar pesan (Data Dummy)
  final List<Map<String, dynamic>> _daftarPesan = [
    {
      "teks": "Halo! Ada yang bisa kami bantu terkait layanan Gym Otista?",
      "isMe": false,
      "waktu": "10:00"
    },
    {
      "teks": "Kak, kalau mau reschedule kelas Zumba bisa tidak?",
      "isMe": true,
      "waktu": "10:05"
    },
    {
      "teks": "Tentu bisa kak! Maksimal pembatalan adalah 2 jam sebelum kelas dimulai ya. Nanti kuotanya akan otomatis kembali.",
      "isMe": false,
      "waktu": "10:06"
    },
  ];

  void _kirimPesan() {
    if (_pesanController.text.trim().isNotEmpty) {
      setState(() {
        _daftarPesan.add({
          "teks": _pesanController.text,
          "isMe": true,
          "waktu": "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}"
        });
        _pesanController.clear();
      });
      
      // Simulasi balasan otomatis dari CS setelah 1.5 detik
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _daftarPesan.add({
              "teks": "Baik kak, pesan sudah kami terima. CS kami akan segera mengecek data kakak. Mohon ditunggu sebentar ya.",
              "isMe": false,
              "waktu": "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}"
            });
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final warnaTema = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black, // Tema gelap Otista Gym
      appBar: AppBar(
        backgroundColor: const Color(0xFF39FF14), // Hijau Neon
        foregroundColor: Colors.black, // Ikon/Teks hitam agar kontras
        title: const Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.black,
              child: Icon(Icons.support_agent, color: Color(0xFF39FF14), size: 20),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CS Otista Gym', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('Online', style: TextStyle(fontSize: 12, color: Colors.black87)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Area Daftar Chat
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _daftarPesan.length,
              itemBuilder: (context, index) {
                final pesan = _daftarPesan[index];
                final isMe = pesan['isMe'] as bool;

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75, // Maksimal lebar gelembung 75% layar
                    ),
                    decoration: BoxDecoration(
                      color: isMe ? const Color(0xFF39FF14) : warnaTema.surface,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isMe ? 16 : 0), // Sudut lancip untuk CS
                        bottomRight: Radius.circular(isMe ? 0 : 16), // Sudut lancip untuk Pengguna
                      ),
                      border: Border.all(
                        color: isMe ? Colors.transparent : Colors.grey.shade800,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          pesan['teks'],
                          style: TextStyle(
                            color: isMe ? Colors.black : Colors.white, // Sesuaikan warna teks
                            fontSize: 15,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          pesan['waktu'],
                          style: TextStyle(
                            color: isMe ? Colors.black54 : Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Area Ketik Pesan (Bottom Input)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: warnaTema.surface,
              border: Border(top: BorderSide(color: Colors.grey.shade900)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attach_file, color: Colors.grey),
                    onPressed: () {}, // Simulasi lampirkan foto keluhan
                  ),
                  Expanded(
                    child: TextField(
                      controller: _pesanController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Ketik pesan...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: Colors.black,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      // Mengirim pesan saat tombol enter/selesai di keyboard ditekan
                      onSubmitted: (_) => _kirimPesan(), 
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF39FF14),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.black, size: 20),
                      onPressed: _kirimPesan, // Panggil fungsi kirim
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}