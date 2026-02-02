import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../manager/firebase_constants.dart';
import '../models/event.dart';

class QrCodeScanner extends StatefulWidget {
  const QrCodeScanner({
    super.key,
    required this.event,
  });

  final Event event;

  @override
  State<QrCodeScanner> createState() => _QrCodeScannerState();
}

class _QrCodeScannerState extends State<QrCodeScanner> {
  final MobileScannerController controller = MobileScannerController();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        openScanner();
      },
      child: const Icon(Icons.qr_code_scanner),
    );
  }

  void openScanner() {
    Get.to(
      Scaffold(
        appBar: AppBar(title: const Text('Scan QR')),
        body: MobileScanner(
          controller: controller,
          onDetect: (barcodeCapture) async {
            final barcode = barcodeCapture.barcodes.first;
            final String? qrCode = barcode.rawValue;

            if (qrCode == null) return;

            controller.stop();
            Get.back();

            handleQr(qrCode);
          },
        ),
      ),
    );
  }

  Future<void> handleQr(String qrCode) async {
    try {
      final ids = qrCode.split("-");
      final uid = ids[0];
      final eId = ids[1];

      if (eId == widget.event.id) {
        final participantRef = firestore
            .collection('events')
            .doc(widget.event.id)
            .collection('participants')
            .doc(uid);

        await participantRef.update({'haveAttended': true});

        Get.snackbar('Success!', 'Presence recorded.');
      } else {
        Get.snackbar('Failure!', 'Participant not registered in this event.');
      }
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        Get.snackbar('Failure!', 'User not registered.');
      } else {
        Get.snackbar('Failure!', e.message ?? 'Firebase error');
      }
    } catch (e) {
      Get.snackbar('Failure!', e.toString());
    }
  }
}
