import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../constants/Constant.dart';

/// Generates a UPI payment QR code widget.
///
/// Reads the UPI ID from GetStorage (Constant.qrCode)
/// and generates a payment QR for the provided amount.
Widget generateQrCodeWidget({required double amount}) {
  final box = GetStorage();
  final upiId = Constant.qrCode ?? '';

  if (upiId.isEmpty) {
    return const Text(
      'No UPI ID available for this clinic',
      style: TextStyle(color: Colors.redAccent, fontSize: 16),
    );
  }

  final upiUrl = 'upi://pay?pa=$upiId&am=$amount&cu=INR';

  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: QrImageView(
          data: upiUrl,
          version: QrVersions.auto,
          size: 180.0,
          backgroundColor: Colors.white,
        ),

      ),
      const SizedBox(height: 20),
      Text(
        'UPI ID: $upiId',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'Amount: ₹${amount.toStringAsFixed(2)}',
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black54,
        ),
      ),
    ],
  );
}
