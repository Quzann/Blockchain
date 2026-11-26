import 'package:flutter/foundation.dart';
import '../models/candidate.dart';
import '../repositories/voting_repository.dart';

class VotingProvider extends ChangeNotifier {
  final VotingRepository repo;
  VotingProvider(this.repo);

  List<Candidate> candidates = [];
  bool loading = false;
  bool hasVoted = false;
  String? error;
  String? address;
  String? lastTxHash;

  void clearTxHash() => lastTxHash = null;

  Future<void> connect() async {
    loading = true; error = null; notifyListeners();
    try {
      await repo.connectWallet();
      address = await repo.currentAddress;
      await refresh();
    } catch (e) { error = e.toString(); }
    finally { loading = false; notifyListeners(); }
  }

  Future<void> refresh() async {
    try { 
      candidates = await repo.getCandidates(); 
      hasVoted = await repo.hasVoted;
      error = null;
    } catch (e) { error = e.toString(); }
    notifyListeners();
  }

  Future<void> submitVote(int id) async {
    loading = true; error = null; lastTxHash = null; notifyListeners();
    try { 
      lastTxHash = await repo.vote(id); 
      await Future.delayed(const Duration(seconds: 2)); // Jeda sinkronisasi RPC
      await refresh(); 
    } catch (e) { 
      error = e.toString(); 
    } finally { 
      loading = false; notifyListeners(); 
    }
  }
}