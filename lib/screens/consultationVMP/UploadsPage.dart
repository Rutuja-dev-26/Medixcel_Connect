import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Model/Appointment/ExtractPrescriptionResponse.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../constants/Theme.dart';
import 'package:path/path.dart' as path;

import '../appointment/consultation_photo.dart';

class UploadsPage extends StatefulWidget {
  final Appointments appointment;
  final AppointmentData? appointmentData;
  List<File> uploadAttachmentFiles;
  List<File> uploadPrecriptionFiles;
  List<Map<String, dynamic>> medicines;
  final GlobalKey<ScaffoldState> scaffoldKey;
  final ValueChanged<List<ExtractPrescriptionResponse>?> onPrescriptionAdded;
  List<ExtractPrescriptionResponse>? extractPrescriptionResponse;

  UploadsPage(
      {super.key,
      required this.appointment,
      this.appointmentData,
      required this.uploadAttachmentFiles,
      required this.uploadPrecriptionFiles,
      required this.medicines,
      required this.scaffoldKey,
      required this.onPrescriptionAdded,
      required this.extractPrescriptionResponse});

  @override
  State<UploadsPage> createState() => _UploadsPageState();
}

class _UploadsPageState extends State<UploadsPage> {
  /*List<File> _uploadAttachmentFiles = [];
  List<File> _uploadPrecriptionFiles = [];*/
  final ImagePicker _picker = ImagePicker();
  bool uploadprescriptionFlag = false;

  Future<void> _checkCameraPermissionAndPick(
      BuildContext context, List<File> _uploadedFiles) async {
    PermissionStatus status = await Permission.camera.status;

    if (status.isGranted) {
      final pickedFile = await _picker.pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        setState(() {
          _uploadedFiles.add(File(pickedFile.path));
        });

        if (uploadprescriptionFlag) {
          widget.onPrescriptionAdded(widget.extractPrescriptionResponse); // 🔥 notify parent
        }
      }
    } else if (status.isDenied) {
      // Ask once
      final newStatus = await Permission.camera.request();
      if (newStatus.isGranted) {
        final pickedFile = await _picker.pickImage(source: ImageSource.camera);
        if (pickedFile != null) {
          setState(() {
            _uploadedFiles.add(File(pickedFile.path));
          });

          if (uploadprescriptionFlag) {
            widget.onPrescriptionAdded(widget.extractPrescriptionResponse); // 🔥 notify parent
          }
        }
      } else {
        // Optional: Show an explanation dialog
        _showPermissionInfoDialog(context,
            "Camera access is required to take photos. Please go to app settings to enable permission.");
      }
    } else if (status.isPermanentlyDenied) {
      _showPermissionInfoDialog(context,
          "Camera access is required to take photos. Please go to app settings to enable permission.");
    }
  }

  void _showPermissionInfoDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Permission Required"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await openAppSettings();
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

  /// 🖼️ GALLERY
  Future<void> _checkGalleryPermissionAndPick(
      BuildContext context, List<File> _uploadedFiles) async {
    PermissionStatus status;

    if (Platform.isAndroid) {
      // Android 13 (API 33) and above use READ_MEDIA_IMAGES
      if (await DeviceInfoPlugin()
          .androidInfo
          .then((info) => info.version.sdkInt >= 33)) {
        // status = await Permission.photos.status;
        Permission permission = await Permission.storage.isGranted
            ? Permission.storage
            : Permission.photos;

        status = await permission.status;
      } else {
        // Below Android 13 uses storage permission
        status = await Permission.storage.status;
      }
    } else {
      // iOS uses photos permission
      status = await Permission.photos.status;
    }

    if (status.isGranted) {
      await _pickImageFromGallery(_uploadedFiles);
    } else if (status.isDenied) {
      final newStatus = await (Platform.isAndroid
          ? (await DeviceInfoPlugin()
                  .androidInfo
                  .then((info) => info.version.sdkInt >= 33)
              ? Permission.photos.request()
              : Permission.storage.request())
          : Permission.photos.request());

      if (newStatus.isGranted) {
        await _pickImageFromGallery(_uploadedFiles);
      } else {
        _showPermissionInfoDialog(
          context,
          "Gallery access is required to pick images. Please go to app settings to enable permission.",
        );
      }
    } else if (status.isPermanentlyDenied) {
      _showPermissionInfoDialog(
        context,
        "Gallery access is required to pick images. Please go to app settings to enable permission.",
      );
    }
  }

  Future<void> _showUploadDialog(
      BuildContext context, List<File> _uploadedFiles) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text("Upload File"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt, color: ArgonColors.blueApp),
                title: const Text("Camera"),
                onTap: () async {
                  Navigator.pop(context);
                  await _checkCameraPermissionAndPick(context, _uploadedFiles);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: ArgonColors.green),
                title: const Text("Gallery"),
                onTap: () async {
                  Navigator.pop(context);
                  await _checkGalleryPermissionAndPick(context, _uploadedFiles);
                },
              ),
              ListTile(
                leading: Icon(Icons.file_copy_outlined, color: Colors.red),
                title: const Text("Document"),
                onTap: () async {
                  Navigator.pop(context);
                  await _checkStoragePermissionAndPick(context, _uploadedFiles);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// 📄 DOCUMENT
  Future<void> _checkStoragePermissionAndPick(
      BuildContext context, List<File> _uploadedFiles) async {
    if (Platform.isAndroid && await _isAndroid13OrAbove(_uploadedFiles)) {
      // No storage permission needed on Android 13+
      await _pickPdf(_uploadedFiles);
      return;
    }

    PermissionStatus status = await Permission.storage.status;

    if (status.isGranted) {
      await _pickPdf(_uploadedFiles);
    } else if (status.isDenied) {
      final newStatus = await Permission.storage.request();
      if (newStatus.isGranted) {
        await _pickPdf(_uploadedFiles);
      } else {
        _showPermissionInfoDialog(context,
            "Storage access is required to upload documents. Please go to app settings to enable permission.");
      }
    } else if (status.isPermanentlyDenied) {
      _showPermissionInfoDialog(context,
          "Storage access is required to upload documents. Please go to app settings to enable permission.");
    }
  }

  Future<void> _pickImageFromGallery(List<File> _uploadedFiles) async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _uploadedFiles.add(File(pickedFile.path));
      });

      if (uploadprescriptionFlag) {
        widget.onPrescriptionAdded(widget.extractPrescriptionResponse); // 🔥 notify parent
      }
    }
  }

  Future<bool> _isAndroid13OrAbove(List<File> _uploadedFiles) async {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    return androidInfo.version.sdkInt >= 33;
  }

  Future<void> _pickPdf(List<File> _uploadedFiles) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      setState(() {
        _uploadedFiles.add(File(result.files.single.path!));
      });

      if (uploadprescriptionFlag) {
        widget.onPrescriptionAdded(widget.extractPrescriptionResponse); // 🔥 notify parent
      }
    }
  }

  Widget uploadOptionSoftAccent({
    required String title,
    required VoidCallback onTap,
  }) {
    const primary = Color(0xFF4A90E2);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: 64,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FBFF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: primary.withOpacity(0.28),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center, // 🔑 FIX
          children: [
            /// Accent strip
            Container(
              width: 7,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    primary,
                    primary.withOpacity(0.7),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),

            const SizedBox(width: 14),

            /// Icon container (FIXED)
            SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: Image.asset(
                  'assets/img/photo_consultation2.png',
                  width: 22, // 👈 fixed size (not sp)
                  height: 22,
                  fit: BoxFit.contain,
                  color: ArgonColors.blueApp,
                ),
              ),
            ),

            const SizedBox(width: 14),

            /// Title (centered automatically)
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft, // keeps text aligned
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget uploadRow(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: uploadOptionSoftAccent(
                title: "Upload Attachment",
                // icon: Icons.upload_file,
                //  color: Colors.blue,
                onTap: () {
                  setState(() {
                    uploadprescriptionFlag = false;
                  });
                  _showUploadDialog(context, widget.uploadAttachmentFiles);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: uploadOptionSoftAccent(
                title: "Upload Prescription",
                //icon: Icons.receipt_long,
                //  color: Colors.green,
                onTap: () {
                  setState(() {
                    uploadprescriptionFlag = true;
                  });
                  _showUploadDialog(context, widget.uploadPrecriptionFiles);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: (widget.uploadPrecriptionFiles.isEmpty &&
                widget.uploadAttachmentFiles.isEmpty)
            ? Padding(
                padding: const EdgeInsets.fromLTRB(10, 16, 10, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      "Upload Files",
                      style: TextStyle(
                          fontSize: 14,
                          color: const Color(0xFF333333),
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    uploadRow(context),
                  ],
                ))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      "Upload Files",
                      style: TextStyle(
                          fontSize: 14,
                          color: const Color(0xFF333333),
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  _uploadSection(),
                  if (widget.uploadAttachmentFiles.isNotEmpty)
                    const SizedBox(height: 10),
                  if (widget.uploadAttachmentFiles.isNotEmpty)
                    _uploadedFile(
                        "Uploaded Files", widget.uploadAttachmentFiles),
                  if (widget.uploadPrecriptionFiles.isNotEmpty)
                    const SizedBox(height: 10),
                  if (widget.uploadPrecriptionFiles.isNotEmpty)
                    _uploadedFile("Extracted Prescription",
                        widget.uploadPrecriptionFiles),
                  if (widget.extractPrescriptionResponse!.isNotEmpty)
                    const SizedBox(height: 16),
                  if (widget.extractPrescriptionResponse!.isNotEmpty)
                    /*Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: extractedDetailsPreviewCard(
                          widget.extractPrescriptionResponse),
                    ),*/
                    /*Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: widget.extractPrescriptionResponse!.length,
                        itemBuilder: (context, index) {
                          return extractedDetailsPreviewCard(widget.extractPrescriptionResponse![index],);
                        },
                      ),
                    ),*/
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: extractedDetailsPreviewCard(
                          widget.extractPrescriptionResponse!),
                    ),
                ],
              ),
      ),
    );
  }

  // 🔹 Upload Area
  Widget _uploadSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  uploadprescriptionFlag = false;
                });
                _showUploadDialog(context, widget.uploadAttachmentFiles);
              },
              child: _uploadOption(
                "assets/img/photo_consultation2.png",
                'Upload Attachment',
                widget.uploadAttachmentFiles.isNotEmpty,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  uploadprescriptionFlag = true;
                });
                _showUploadDialog(context, widget.uploadPrecriptionFiles);
              },
              child: _uploadOption(
                "assets/img/photo_consultation2.png",
                'Upload Prescription',
                widget.uploadPrecriptionFiles.isNotEmpty,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadOption(String iconPath, String title, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFE8F0FE) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          width: 1.5,
          color: isActive ? ArgonColors.primary : Colors.grey,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            iconPath,
            width: 20,
            height: 20,
            color: ArgonColors.primary,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // 🔹 Uploaded Files List
  void _openViewer(File file) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  child: file.path.endsWith(".pdf")
                      ? PDFView(
                    filePath: file.path,
                    autoSpacing: false,
                    pageFling: false,
                    pageSnap: false,
                    onPageChanged: (int? currentPage, int? totalPages) {
                      print("Page $currentPage of $totalPages");
                    },
                  )
                      : Image.file(file, fit: BoxFit.contain),
                ),
              ),

              // Gradient top bar
              Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),

              // Close icon
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, color: Colors.white, size: 22),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
  Widget _uploadedFile(String title, List<File> uploadedFiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF333333),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        /// 🔹 Dynamic file list
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: uploadedFiles.length,
          separatorBuilder: (_, __) => const Divider(
            thickness: 0.5,
            color: Color(0xFF999999),
            indent: 16,
            endIndent: 16,
          ),
          itemBuilder: (context, index) {
            final file = uploadedFiles[index];
            final fileName = path.basename(file.path);
            final extension = path.extension(file.path);

            return InkWell(
              onTap: () => _openViewer(file),
              child: _fileTile(
                fileName,
                extension,
                _getFileInfo(file),
                onDelete: () {
                  setState(() {
                    uploadedFiles.removeAt(index);
                  });
                },
              ),
            );
          },
        ),
      ],
    );
  }

  String _getFileInfo(File file) {
    final bytes = file.lengthSync();
    final sizeMB = (bytes / (1024 * 1024)).toStringAsFixed(1);

    final date = DateTime.fromMillisecondsSinceEpoch(
      file.lastModifiedSync().millisecondsSinceEpoch,
    );

    return '$sizeMB MB • Uploaded: ${date.day} ${_month(date.month)} ${date.year}';
  }

  String _month(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  /// 🔹 Extension → Asset mapping
  String _getIconByExtension(String ext) {
    /// 🖼 Images
    if (['.jpg', '.jpeg', '.png', '.webp', '.bmp'].contains(ext)) {
      return 'assets/img/image.png';
    }

    /// 📄 PDF
    if (ext == '.pdf') {
      return 'assets/img/pdf.png';
    }

   /* /// 🩻 DICOM
    if (ext == '.dcm') {
      return 'assets/img/dcm.png';
    }*/

    /// ❓ Default
    return 'assets/img/docs.png';
  }

  Widget _fileTile(
    String name,
    String extension,
    String size, {
    required VoidCallback onDelete,
  }) {
    return ListTile(
      leading: Image.asset(
        _getIconByExtension(extension),
        width: 30,
        height: 30,
        fit: BoxFit.contain,
      ),
      /*const Icon(
        Icons.picture_as_pdf,
        color: Colors.red,
        size: 30,
      ),*/
      title: Text(
        name,
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF333333),
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        size,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF666666),
        ),
      ),
      trailing: IconButton(
        icon: const Icon(
          Icons.delete,
          size: 20,
          color: Colors.red, //Color(0xFF666666),
        ),
        onPressed: onDelete,
      ),
    );
  }

  // 🔹 Extracted Details
  Widget extractedDetailsPreviewCard(
      List<ExtractPrescriptionResponse> extractedList) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 0,
        color: const Color(0xFFE8F0FE),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Title (ONLY ONCE)
              const Text(
                'Extracted Details Preview:',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF333333),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              // 🔹 List of White Cards
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: extractedList.length,
                itemBuilder: (context, index) {
                  final item = extractedList[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _previewRow(
                              title: 'Complaints',
                              value: item.complaints != null &&
                                  item.complaints!.isNotEmpty
                                  ? item.complaints!
                                  : 'N/A',
                            ),
                            _previewRow(
                              title: 'Diagnosis',
                              value: item.diagnosis != null &&
                                  item.diagnosis!.isNotEmpty
                                  ? item.diagnosis!
                                  : 'N/A',
                            ),
                            _previewRow(
                              title: 'Medication',
                              value: item.medications != null &&
                                  item.medications!.isNotEmpty
                                  ? getMedicationNames(item.medications!)
                                  : 'No medicines detected',
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /* Widget extractedDetailsPreviewCard(
      ExtractPrescriptionResponse? extractPrescriptionResponse) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 0,
        color: const Color(0xFFE8F0FE),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Title
              const Text(
                'Extracted Details Preview:',
                style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF333333),
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // 🔹 Content
                          _previewRow(
                              title: 'Complaints',
                              value: (extractPrescriptionResponse!
                                      .complaints!.isNotEmpty
                                  ? extractPrescriptionResponse.complaints
                                  : "N/A")!),
                          _previewRow(
                              title: 'Diagnosis',
                              value: (extractPrescriptionResponse!
                                      .diagnosis!.isNotEmpty
                                  ? extractPrescriptionResponse.diagnosis
                                  : "N/A")!),
                          _previewRow(
                            title: 'Medication',
                            value: extractPrescriptionResponse!
                                    .medications!.isNotEmpty
                                ? getMedicationNames(
                                    extractPrescriptionResponse.medications,
                                  )
                                : "No medicines detected",
                          ),
                        ],
                      ),
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }*/

  String getMedicationNames(List<Medications>? medications) {
    if (medications == null || medications.isEmpty) return "-";

    return medications
        .map((m) => m.name?.trim())
        .where((name) => name != null && name!.isNotEmpty)
        .join(', ');
  }

  Widget _previewRow({
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title + ":",
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF666666),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style:
                const TextStyle(fontSize: 12, color: const Color(0xFF333333)),
          ),
        ],
      ),
    );
  }

  /*Widget _previewRow({
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black87,
          ),
          children: [
            TextSpan(
              text: '$title: ',
              style: const TextStyle(color:Colors.grey,fontWeight: FontWeight.bold,fontSize: 12),
            ),
            TextSpan(text: value,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }*/
}
