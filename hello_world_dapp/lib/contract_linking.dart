import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart';
import 'package:web3dart/web3dart.dart';

class ContractLinking extends ChangeNotifier {
  final String _rpcUrl = "http://127.0.0.1:7545"; // RPC Ganache
  final String _privateKey =
      "0xc2e06867c0e5a7d2bc13dd3920d7055d4e8a6c1b581b51b1157e4fa7197365b8";

  late Web3Client _client;

  bool isLoading = true;

  late String _abiCode;
  late EthereumAddress _contractAddress;
  late Credentials _credentials;
  late DeployedContract _contract;
  late ContractFunction _yourName;
  late ContractFunction _setName;

  String deployedName = "";

  ContractLinking() {
    initialSetup();
  }

  /// INITIALISATION
  Future<void> initialSetup() async {
    _client = Web3Client(_rpcUrl, Client());

    await getAbi();
    await getCredentials();
    await getDeployedContract();
  }

  /// CHARGER ABI
  Future<void> getAbi() async {
    final abiString = await rootBundle.loadString("assets/abi/HelloWorld.json");
    final jsonAbi = jsonDecode(abiString);

    _abiCode = jsonEncode(jsonAbi["abi"]);

    // Ganache network id = 5777
    _contractAddress = EthereumAddress.fromHex(
      jsonAbi["networks"]["5777"]["address"],
    );
  }

  /// CHARGER CLÉ PRIVÉE
  Future<void> getCredentials() async {
    _credentials = EthPrivateKey.fromHex(_privateKey);
  }

  /// CHARGER CONTRAT
  Future<void> getDeployedContract() async {
    _contract = DeployedContract(
      ContractAbi.fromJson(_abiCode, "HelloWorld"),
      _contractAddress,
    );

    _yourName = _contract.function("yourName");
    _setName = _contract.function("setName");

    await getName();
  }

  /// LECTURE SMART CONTRACT
  Future<void> getName() async {
    final result = await _client.call(
      contract: _contract,
      function: _yourName,
      params: [],
    );

    deployedName = result.first.toString();

    isLoading = false;
    notifyListeners();
  }

  /// ÉCRITURE SMART CONTRACT
  Future<void> setName(String newName) async {
    isLoading = true;
    notifyListeners();

    await _client.sendTransaction(
      _credentials,
      Transaction.callContract(
        contract: _contract,
        function: _setName,
        parameters: [newName],
      ),
      fetchChainIdFromNetworkId: true, // ✅ laisse web3dart récupérer le chainId
      chainId: null,                   // ⚠️ ne pas mettre de chainId manuel
    );

    await getName();
  }
}
