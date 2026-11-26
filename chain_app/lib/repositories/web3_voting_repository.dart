import 'dart:async';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:web3dart/web3dart.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/candidate.dart';
import 'voting_repository.dart';
import '../config.dart';

class Web3VotingRepository implements VotingRepository {
  late final Web3Client _client;
  late final DeployedContract _contract;
  late final EthPrivateKey _credentials;

  late final ContractFunction _jumlahKandidat;
  late final ContractFunction _ambilKandidat;
  late final ContractFunction _voting;
  late final ContractFunction _cekSudahMemilih;

  Web3VotingRepository() {
    _client = Web3Client(AppConfig.rpcUrl, http.Client());
    _credentials = EthPrivateKey.fromHex(dotenv.env['PRIVATE_KEY']!);
  }

  Future<void> init() async {
    final abiString = await rootBundle.loadString('assets/voting.abi.json');
    _contract = DeployedContract(
      ContractAbi.fromJson(abiString, 'Voting'),
      EthereumAddress.fromHex(AppConfig.contractAddress),
    );
    _jumlahKandidat = _contract.function('jumlahKandidat');
    _ambilKandidat = _contract.function('ambilKandidat');
    _voting = _contract.function('voting');
    _cekSudahMemilih = _contract.function('cekApakahSudahMemilih');
  }

  @override
  Future<void> connectWallet() async {}

  @override
  Future<String?> get currentAddress async => _credentials.address.hex;

  @override
  Future<bool> get hasVoted async {
    final result = await _client.call(
      contract: _contract,
      function: _cekSudahMemilih,
      params: [_credentials.address],
    );
    return result.first as bool;
  }

  @override
  Future<List<Candidate>> getCandidates() async {
    final countResult = await _client.call(
      contract: _contract,
      function: _jumlahKandidat,
      params: [],
    );
    final int total = (countResult.first as BigInt).toInt();

    List<Candidate> candidates = [];
    for (int i = 0; i < total; i++) {
      final result = await _client.call(
        contract: _contract,
        function: _ambilKandidat,
        params: [BigInt.from(i)],
      );
      
      candidates.add(Candidate(
        id: (result[0] as BigInt).toInt(),
        name: result[1] as String,
        voteCount: (result[2] as BigInt).toInt(),
      ));
    }
    return candidates;
  }

  @override
  Future<String> vote(int id) async {
    final txHash = await _client.sendTransaction(
      _credentials,
      Transaction.callContract(
        contract: _contract,
        function: _voting,
        parameters: [BigInt.from(id)],
        maxGas: 100000,
      ),
      chainId: AppConfig.chainId,
    );
    await _waitForReceipt(txHash);
    return txHash;
  }

  Future<void> _waitForReceipt(String txHash) async {
    bool mined = false;
    while (!mined) {
      try {
        final receipt = await _client.getTransactionReceipt(txHash);
        if (receipt != null) mined = true;
      } catch (e) {
        // Abaikan error
      }
      if (!mined) await Future.delayed(const Duration(seconds: 3));
    }
  }
}