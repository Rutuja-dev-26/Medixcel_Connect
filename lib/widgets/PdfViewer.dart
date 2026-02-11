import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:share_plus/share_plus.dart';

class PdfViewerPage extends StatefulWidget {
  final String base64Data;
  final String title;

  const PdfViewerPage({
    Key? key,
    required this.base64Data,
    required this.title,
  }) : super(key: key);

  @override
  _PdfViewerPageState createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  late PdfControllerPinch pdfController;

  @override
  void initState() {
    super.initState();
    try {
      final bytes = base64Decode(widget.base64Data);

      pdfController = PdfControllerPinch(
        document: PdfDocument.openData(bytes),
      );
    }
    catch(e){
      print(e);
    }

    sharePdf();
  }

  @override
  void dispose() {
    pdfController.dispose();
    super.dispose();
  }

  // SHARE PDF
  Future<void> sharePdf() async {
    try{
    final bytes = base64Decode(widget.base64Data);

    final tempDir = await getTemporaryDirectory();
    final file = File("${tempDir.path}/${widget.title}.pdf");
    await file.writeAsBytes(bytes);

    await Share.shareXFiles([XFile(file.path)], text: "Share ${widget.title}");
    }
    catch(e){
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        elevation: 1,
        backgroundColor: ArgonColors.primary,
        surfaceTintColor: Colors.white,
        title: Text(
          widget.title,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18.0,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.share_rounded, color: Colors.white),
            onPressed: sharePdf,
          ),
        ],
      ),
      body: SafeArea(
        child: PdfViewPinch(
          controller: pdfController,
        ),
      ),
    );
  }
}
