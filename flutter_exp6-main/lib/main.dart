import 'package:flutter/material.dart';
import 'account.dart';
import 'database_helper.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bank Account Manager',
      home: AccountManager(),
    );
  }
}

class AccountManager extends StatefulWidget {
  @override
  _AccountManagerState createState() => _AccountManagerState();
}

class _AccountManagerState extends State<AccountManager> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _accountHolderController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  List<Account> _accounts = [];
  double _totalBalance = 0.0;

  @override
  void initState() {
    super.initState();
    _refreshAccountList();
  }

  void _refreshAccountList() async {
    List<Account> list = await DatabaseHelper.instance.getAllAccounts();
    double total = await DatabaseHelper.instance.getTotalBalance();
    setState(() {
      _accounts = list;
      _totalBalance = total;
    });
  }

  void _saveAccount() async {
    if (_formKey.currentState!.validate()) {
      Account account = Account(
        accountHolder: _accountHolderController.text,
        balance: double.parse(_balanceController.text),
      );
      await DatabaseHelper.instance.insertAccount(account);
      _accountHolderController.clear();
      _balanceController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Account saved')),
      );
      _refreshAccountList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bank Account Manager')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _accountHolderController,
                    decoration: InputDecoration(labelText: 'Account Holder'),
                    validator: (value) => value!.isEmpty ? 'Enter account holder name' : null,
                  ),
                  TextFormField(
                    controller: _balanceController,
                    decoration: InputDecoration(labelText: 'Initial Balance'),
                    validator: (value) => value!.isEmpty ? 'Enter initial balance' : null,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(onPressed: _saveAccount, child: Text('Save Account')),
                ],
              ),
            ),
            SizedBox(height: 20),
            Text('Account List:', style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: _accounts.length,
                itemBuilder: (context, index) {
                  var acc = _accounts[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text(acc.accountHolder[0])),
                    title: Text(acc.accountHolder),
                    subtitle: acc.balance == 0
                        ? Text("Low Balance!", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
                        : Text("Balance: ₹${acc.balance.toStringAsFixed(2)}"),
                  );
                },
              ),
            ),
            SizedBox(height: 12),
            Text('Total Money in Bank: ₹${_totalBalance.toStringAsFixed(2)}',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
