import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../constants/Constant.dart';
import '../../constants/utils.dart';

class UpdatePINScreen extends StatefulWidget {
  const UpdatePINScreen({super.key});

  @override
  State<UpdatePINScreen> createState() => _UpdatePINScreenState();
}

class _UpdatePINScreenState extends State<UpdatePINScreen> {
  int oldPINLength = 4;
  int newPINLength = 4;
  String _oldPIN = '', _enterPin = '', _reEnterPin = '';
  String? _savedOldPIN = "";
  bool _isOldPinVisible = false; // Toggle for PIN visibility
  bool _isNewPinVisible = false; // Toggle for PIN visibility
  bool _isConfirmNewPinVisible = false; // Toggle for PIN visibility
  final box = GetStorage();

  @override
  void initState() {
    setState(() {
      _savedOldPIN = (box.read(Constant.PIN) ?? "");
      oldPINLength = _savedOldPIN!.length;
    });
    super.initState();
  }

  void _validateAndSubmit() {
    setState(() {
      if (_oldPIN.length != oldPINLength) {
        Utils.showToastMessage("Old PIN must be $oldPINLength digits.");
      } else if (_oldPIN != _savedOldPIN) {
        Utils.showToastMessage("Old PIN is incorrect!");
      } else if (_enterPin.length != newPINLength) {
        Utils.showToastMessage("New PIN must be $newPINLength digits.");
      } else if (_reEnterPin.length != newPINLength) {
        Utils.showToastMessage("Confirm PIN must be $newPINLength digits.");
      } else if (_enterPin != _reEnterPin) {
        Utils.showToastMessage("New PIN and Confirm PIN do not match!");
      } else if (_enterPin == _savedOldPIN) {
        Utils.showToastMessage("New PIN must be different from your current PIN");
      } else {
        box.write(Constant.PIN, _enterPin);
        Utils.showToastMessage("PIN updated successfully!");
        Navigator.pop(context);
      }
    });
  }

  Widget _buildPinField(String label, int length, Function(String) onChanged,
      bool isVisible, VoidCallback onToggleVisibility) {
    double containerWidth =
        (40 * length) + (10 * (length - 1)); // Dynamic width

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: containerWidth, // Dynamic width based on PIN length
                child: PinCodeTextField(
                  key: ValueKey(length), // Forces rebuild when length changes
                  appContext: context,
                  length: length,
                  obscureText: !isVisible, // Hide/Show PIN based on toggle
                  obscuringCharacter: "*",
                  onChanged: onChanged,
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(8),
                    fieldHeight: 40,
                    fieldWidth: 40, // Fixed width for each box
                    activeFillColor: Colors.white,
                    inactiveFillColor: Colors.white,
                    selectedFillColor: Colors.white,
                    activeColor: ArgonColors.primary,
                    selectedColor: ArgonColors.primary,
                    inactiveColor: Colors.grey,
                  ),
                  keyboardType: TextInputType.number,
                  cursorColor: ArgonColors.primary,
                ),
              ),
              SizedBox(width: 10),
              IconButton(
                icon: Icon(
                  isVisible ? Icons.visibility : Icons.visibility_off,
                  color: Colors.black,
                ),
                onPressed:
                    onToggleVisibility, // Calls the state update function
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          "Update PIN",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: ArgonColors.black)
        ),
        leading: Container(
          padding: EdgeInsets.all(2.0),
          margin: EdgeInsets.only(left: 16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4.0,
                spreadRadius: 1.0,
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
            iconSize: 20.0,
            color: Colors.black,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                'assets/img/update_PIN.png',
                height: 250,
                width: 250,
                fit: BoxFit.contain,
              ),
            ),
            _buildPinField(
                "Old PIN",
                oldPINLength,
                (value) => _oldPIN = value,
                _isOldPinVisible,
                () => setState(() => _isOldPinVisible = !_isOldPinVisible)),
            Text('New PIN', style: TextStyle(fontSize: 15)),
            SizedBox(height: 10),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      newPINLength = 4;
                      _enterPin = '';
                      _reEnterPin = '';
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        newPINLength == 4 ? ArgonColors.primary : Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text("4 Digits",
                      style: TextStyle(
                          color:
                              newPINLength == 4 ? Colors.white : Colors.black,
                          fontSize: 15)),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      newPINLength = 6;
                      _enterPin = '';
                      _reEnterPin = '';
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        newPINLength == 6 ? ArgonColors.primary : Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text("6 Digits",
                      style: TextStyle(
                          color:
                              newPINLength == 6 ? Colors.white : Colors.black,
                          fontSize: 15)),
                ),
              ],
            ),
            SizedBox(height: 10),
            _buildPinField(
                "Enter New PIN",
                newPINLength,
                (value) => _enterPin = value,
                _isNewPinVisible,
                () => setState(() => _isNewPinVisible = !_isNewPinVisible)),
            _buildPinField(
                "Confirm PIN",
                newPINLength,
                (value) => _reEnterPin = value,
                _isConfirmNewPinVisible,
                () => setState(
                    () => _isConfirmNewPinVisible = !_isConfirmNewPinVisible)),
            SizedBox(height: 10),
            Center(
              child: ElevatedButton(
                onPressed: _validateAndSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ArgonColors.primary,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text("Update PIN",
                    style: TextStyle(fontSize: 15, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
