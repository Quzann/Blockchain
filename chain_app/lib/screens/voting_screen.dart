import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/voting_provider.dart';
import '../models/candidate.dart';

class VotingScreen extends StatefulWidget {
  const VotingScreen({super.key});

  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VotingProvider>().connect();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<VotingProvider>();

    if (p.lastTxHash != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Voting Berhasil! Tx: ${p.lastTxHash!.substring(0, 10)}...'),
                ),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
        p.clearTxHash();
      });
    }

    // Hitung total suara untuk persentase
    int totalVotes = p.candidates.fold(0, (sum, item) => sum + item.voteCount);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Voting Ketua Kelas', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: () => p.refresh(),
          )
        ],
      ),
      body: p.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (p.error != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: Colors.red.shade100,
                    child: Text(p.error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  ),
                
                // Banner Status Memilih
                if (p.hasVoted)
                  Container(
                    width: double.infinity,
                    color: Colors.green.shade100,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(Icons.verified, color: Colors.green.shade800),
                        const SizedBox(width: 8),
                        Text("Anda sudah menggunakan hak suara Anda.", 
                          style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => p.refresh(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: p.candidates.length,
                      itemBuilder: (_, i) {
                        final c = p.candidates[i];
                        double percentage = totalVotes == 0 ? 0 : (c.voteCount / totalVotes) * 100;
                        
                        return _buildCandidateCard(c, percentage, p);
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildCandidateCard(Candidate c, double percentage, VotingProvider p) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  c.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${c.voteCount} Suara',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Progress Bar Persentase
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: percentage / 100,
                minHeight: 10,
                backgroundColor: Colors.grey.shade300,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            
            // Tombol Vote
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: p.hasVoted ? null : () => _showConfirmVoteDialog(c, p), // Disable jika sudah vote
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(p.hasVoted ? 'Sudah Memilih' : 'Pilih Kandidat Ini'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmVoteDialog(Candidate c, VotingProvider p) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi Pilihan'),
        content: Text('Apakah Anda yakin ingin memilih ${c.name}? Pilihan tidak dapat diubah.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              p.submitVote(c.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            child: const Text('Ya, Pilih!'),
          ),
        ],
      ),
    );
  }
}