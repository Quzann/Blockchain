import '../models/candidate.dart';

abstract class VotingRepository {
  Future<void> connectWallet();
  Future<String?> get currentAddress;
  Future<bool> get hasVoted;
  Future<List<Candidate>> getCandidates();
  Future<String> vote(int id);
}