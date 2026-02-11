import 'dart:io';
import 'package:flutter/material.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;

import '../constants/utils.dart';

class Pdfviewerusingtoken extends StatefulWidget {
  final String token;
  final String title;

  const Pdfviewerusingtoken({
    Key? key,
    required this.token,
    required this.title,
  }) : super(key: key);

  @override
  _PdfviewerusingtokenState createState() => _PdfviewerusingtokenState();
}

class _PdfviewerusingtokenState extends State<Pdfviewerusingtoken> {
  PdfControllerPinch? pdfController;
  File? downloadedFile;

  @override
  void initState() {
    super.initState();
    loadPdfFromUrl();
    sharePdf();
  }

  // -------------------------------
  // DOWNLOAD PDF USING TOKEN
  // -------------------------------
  Future<void> loadPdfFromUrl() async {
    try {
      final url = Uri.parse(
        "https://connectprod.medixcel.in/viewFile.php?token=${widget.token}",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final file = File("${tempDir.path}/${widget.title}.pdf");
        await file.writeAsBytes(response.bodyBytes);

        downloadedFile = file;

        pdfController = PdfControllerPinch(
          document: PdfDocument.openFile(file.path),
        );

        setState(() {});
      } else {
        throw Exception("Failed to load PDF (status: ${response.statusCode})");
      }
    } catch (e) {
      debugPrint("PDF Load Error: $e");
      Utils.showToastMessage("Failed to load PDF");
    }
  }

  // -------------------------------
  // SHARE PDF
  // -------------------------------
  Future<void> sharePdf() async {
    if (downloadedFile == null) return;

    await Share.shareXFiles(
      [XFile(downloadedFile!.path)],
      text: "Share ${widget.title}",
    );
  }

  @override
  void dispose() {
    pdfController?.dispose();
    super.dispose();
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

      // -------------------------------
      // PDF VIEW UI
      // -------------------------------
      body: SafeArea(
        child: pdfController == null
            ? Center(child: CircularProgressIndicator()) // waiting for download
            : PdfViewPinch(controller: pdfController!),
      ),
    );
  }
}
