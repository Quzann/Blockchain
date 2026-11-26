import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'providers/voting_provider.dart';
import 'repositories/web3_voting_repository.dart';
import 'screens/voting_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await dotenv.load(fileName: ".env");
  
  final repo = Web3VotingRepository();
  await repo.init(); 

  runApp(
    ChangeNotifierProvider(
      create: (_) => VotingProvider(repo),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: VotingScreen(),
      ),
    ),
  );
}