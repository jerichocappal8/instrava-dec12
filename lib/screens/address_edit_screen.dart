// lib/screens/address_edit_screen.dart
import 'package:flutter/material.dart';

class AddressEditScreen extends StatefulWidget {
  final Map<String, String>? initial;
  const AddressEditScreen({Key? key, this.initial}) : super(key: key);

  @override
  State<AddressEditScreen> createState() => _AddressEditScreenState();
}

class _AddressEditScreenState extends State<AddressEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController emailCtrl;
  late final TextEditingController passwordCtrl;
  late final TextEditingController pincodeCtrl;
  late final TextEditingController addressCtrl;
  late final TextEditingController cityCtrl;
  String stateValue = '';
  late final TextEditingController countryCtrl;
  late final TextEditingController bankAccCtrl;
  late final TextEditingController accHolderCtrl;
  late final TextEditingController ifscCtrl;

  final List<String> _states = [
    'Select state',
    'Delhi',
    'Karnataka',
    'Maharashtra',
    'Tamil Nadu',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    final init = widget.initial ?? {};
    emailCtrl = TextEditingController(text: init['email'] ?? '');
    passwordCtrl = TextEditingController(text: init['password'] ?? '');
    pincodeCtrl = TextEditingController(text: init['pincode'] ?? '');
    addressCtrl = TextEditingController(text: init['address'] ?? '');
    cityCtrl = TextEditingController(text: init['city'] ?? '');
    stateValue = init['state'] ?? _states[0];
    countryCtrl = TextEditingController(text: init['country'] ?? '');
    bankAccCtrl = TextEditingController(text: init['bank_account'] ?? '');
    accHolderCtrl = TextEditingController(text: init['account_holder'] ?? '');
    ifscCtrl = TextEditingController(text: init['ifsc'] ?? '');
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    pincodeCtrl.dispose();
    addressCtrl.dispose();
    cityCtrl.dispose();
    countryCtrl.dispose();
    bankAccCtrl.dispose();
    accHolderCtrl.dispose();
    ifscCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final result = <String, String>{
      'email': emailCtrl.text.trim(),
      'password': passwordCtrl.text,
      'pincode': pincodeCtrl.text.trim(),
      'address': addressCtrl.text.trim(),
      'city': cityCtrl.text.trim(),
      'state': stateValue,
      'country': countryCtrl.text.trim(),
      'bank_account': bankAccCtrl.text.trim(),
      'account_holder': accHolderCtrl.text.trim(),
      'ifsc': ifscCtrl.text.trim(),
    };

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    const edge = EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title:
            const Text('Edit Address', style: TextStyle(color: Colors.black87)),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Stack(
                children: [
                  const CircleAvatar(
                      radius: 38,
                      backgroundImage:
                          AssetImage('assets/images/onboard1.png')),
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: IconButton(
                      icon: const CircleAvatar(
                          radius: 14, child: Icon(Icons.edit, size: 16)),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text('Personal Details',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Padding(
              padding: edge,
              child: TextFormField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                    labelText: 'Email Address', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter email' : null,
              ),
            ),
            Padding(
              padding: edge,
              child: TextFormField(
                controller: passwordCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  suffix: GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Change Password'),
                          content:
                              const Text('Password change flow (simulated).'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('OK'))
                          ],
                        ),
                      );
                    },
                    child: const Text('Change Password',
                        style: TextStyle(color: Colors.pink)),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter password' : null,
              ),
            ),
            const Divider(height: 28),
            const Text('Business Address Details',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Padding(
              padding: edge,
              child: TextFormField(
                controller: pincodeCtrl,
                decoration: const InputDecoration(
                    labelText: 'Pincode', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter pincode' : null,
              ),
            ),
            Padding(
              padding: edge,
              child: TextFormField(
                controller: addressCtrl,
                decoration: const InputDecoration(
                    labelText: 'Address', border: OutlineInputBorder()),
                maxLines: 2,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter address' : null,
              ),
            ),
            Padding(
              padding: edge,
              child: TextFormField(
                controller: cityCtrl,
                decoration: const InputDecoration(
                    labelText: 'City', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter city' : null,
              ),
            ),
            Padding(
              padding: edge,
              child: DropdownButtonFormField<String>(
                value: stateValue.isEmpty ? _states[0] : stateValue,
                items: _states
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => stateValue = v ?? _states[0]),
                decoration: const InputDecoration(
                    labelText: 'State', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v == _states[0]) ? 'Select state' : null,
              ),
            ),
            Padding(
              padding: edge,
              child: TextFormField(
                controller: countryCtrl,
                decoration: const InputDecoration(
                    labelText: 'Country', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter country' : null,
              ),
            ),
            const Divider(height: 28),
            const Text('Bank Account Details',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Padding(
              padding: edge,
              child: TextFormField(
                controller: bankAccCtrl,
                decoration: const InputDecoration(
                    labelText: 'Bank Account Number',
                    border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter account number'
                    : null,
              ),
            ),
            Padding(
              padding: edge,
              child: TextFormField(
                controller: accHolderCtrl,
                decoration: const InputDecoration(
                    labelText: 'Account Holder\'s Name',
                    border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter name' : null,
              ),
            ),
            Padding(
              padding: edge,
              child: TextFormField(
                controller: ifscCtrl,
                decoration: const InputDecoration(
                    labelText: 'IFSC Code', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter IFSC' : null,
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFAEFB2),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Save',
                      style: TextStyle(color: Colors.black87, fontSize: 16)),
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
