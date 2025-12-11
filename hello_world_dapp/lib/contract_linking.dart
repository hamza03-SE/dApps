import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:web3dart/web3dart.dart';
import 'package:web_socket_channel/io.dart';

class ContractLinking extends ChangeNotifier {
  final String _rpcUrl = "http://10.0.2.2:7545";   // pour Android emulator
  final String _wsUrl = "ws://10.0.2.2:7545/";
  final String _privateKey = "0x7c87fb95ec67556d808586dd5e4ea33d779ed69caf58646068d2b029bfa4f8ae";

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

  Future<void> initialSetup() async {
    _client = Web3Client(
      _rpcUrl,
      Client(),
      socketConnector: () => IOWebSocketChannel.connect(_wsUrl).cast<String>(),
    );

    await getAbi();
    await getCredentials();
    await getDeployedContract();
  }

  Future<void> getAbi() async {
    String abiStringFile =
        await rootBundle.loadString("../Ganache/src/artifacts/HelloWorld.json");

    var jsonAbi = jsonDecode(abiStringFile);

    _abiCode = jsonEncode(jsonAbi["abi"]);

    var networkId = jsonAbi["networks"].keys.first;

    _contractAddress =
        EthereumAddress.fromHex(jsonAbi["networks"][networkId]["address"]);
  }

  Future<void> getCredentials() async {
    _credentials = EthPrivateKey.fromHex(_privateKey);
  }

  Future<void> getDeployedContract() async {
    _contract = DeployedContract(
        ContractAbi.fromJson(_abiCode, "HelloWorld"), _contractAddress);

    _yourName = _contract.function("yourName");
    _setName = _contract.function("setName");

    await getName();
  }

  Future<void> getName() async {
    var result =
        await _client.call(contract: _contract, function: _yourName, params: []);
    deployedName = result[0].toString();

    isLoading = false;
    notifyListeners();
  }

  Future<void> setName(String newName) async {
    isLoading = true;
    notifyListeners();

    await _client.sendTransaction(
      _credentials,
      Transaction.callContract(
          contract: _contract, function: _setName, parameters: [newName]),
      fetchChainIdFromNetworkId: true,
    );

    await getName();
  }
}
