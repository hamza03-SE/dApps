import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'contract_linking.dart';
import 'helloUI.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ContractLinking(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Hello World DApp',
        theme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: Colors.cyan,
        ),
        home: HelloUI(),
      ),
    );
  }
}
