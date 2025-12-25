import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ResumeAnalysisScreen extends StatefulWidget {
  const ResumeAnalysisScreen({super.key});

  @override
  State<ResumeAnalysisScreen> createState() => _ResumeAnalysisScreenState();
}

class _ResumeAnalysisScreenState extends State<ResumeAnalysisScreen> {
  File? _selectedFile;
  bool _isLoading = false;
  Map<String, dynamic>? _analysisResult;

  static const Color primaryColor = Color(0xFF7C4DFF);
  static const Color darkText = Color(0xFF2D3142);

  // --- LOGIC: Pick File ---
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _analysisResult = null; // Reset previous results
      });
    }
  }

  // --- LOGIC: API Request ---
  Future<void> _analyzeResume() async {
    if (_selectedFile == null) return;

    setState(() => _isLoading = true);

    try {
      // Replace with your actual IP if testing on a real device (not 127.0.0.1)
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://127.0.0.1:8000/analyze_resume'),
      );

      request.files.add(await http.MultipartFile.fromPath(
        'file',
        _selectedFile!.path,
        contentType: MediaType('application', 'pdf'),
      ));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        setState(() {
          _analysisResult = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        throw Exception("Failed to analyze resume");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: darkText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("RESUME INTELLIGENCE",
            style: TextStyle(color: darkText, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // 1. UPLOAD AREA
            _buildUploadZone(),

            const SizedBox(height: 20),

            // 2. ANALYZE BUTTON (Only shows if file selected & no results yet)
            if (_selectedFile != null && _analysisResult == null)
              _buildActionButton("ANALYZE RESUME", _isLoading ? null : _analyzeResume),

            if (_isLoading) ...[
              const SizedBox(height: 40),
              const CircularProgressIndicator(color: primaryColor, strokeWidth: 2),
              const SizedBox(height: 20),
              const Text("Nexus AI is processing your document...",
                  style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
            ],

            // 3. RESULTS AREA
            if (_analysisResult != null) _buildResults(),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadZone() {
    return GestureDetector(
      onTap: _isLoading ? null : _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FE),
          border: Border.all(color: _selectedFile != null ? primaryColor : Colors.grey.withOpacity(0.2), width: 1.5),
        ),
        child: Column(
          children: [
            Icon(
              _selectedFile != null ? Icons.check_circle_rounded : Icons.cloud_upload_outlined,
              size: 40,
              color: _selectedFile != null ? Colors.green : primaryColor.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedFile != null ? _selectedFile!.path.split('/').last : "Select Resume (PDF)",
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800, color: darkText, fontSize: 14),
            ),
            const SizedBox(height: 8),
            const Text("Tap to browse files from your phone",
                style: TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: darkText,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1, fontSize: 12)),
      ),
    );
  }

  Widget _buildResults() {
    final scores = _analysisResult!['category_scores'] as List;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        // Overall Score Card
        Container(
          padding: const EdgeInsets.all(24),
          color: darkText,
          child: Row(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("OVERALL ATS SCORE", style: TextStyle(color: Colors.white60, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1)),
                  SizedBox(height: 4),
                  Text("Optimization Level", style: TextStyle(color: Colors.white, fontSize: 12)),
                ],
              ),
              const Spacer(),
              Text("${_analysisResult!['overall_score']}",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 42)),
              const Text("/100", style: TextStyle(color: Colors.white38, fontWeight: FontWeight.w900, fontSize: 16)),
            ],
          ),
        ),

        const SizedBox(height: 32),
        _buildSectionTitle("CATEGORY BREAKDOWN"),
        const SizedBox(height: 16),
        ...scores.map((s) => _buildScoreBar(s['category'], s['score'])),

        const SizedBox(height: 32),
        _buildSectionTitle("STRENGTHS"),
        ...(_analysisResult!['strengths'] as List).map((item) => _buildPoint(item, Icons.check_circle_outline, Colors.green)),

        const SizedBox(height: 24),
        _buildSectionTitle("ACTIONABLE SUGGESTIONS"),
        ...(_analysisResult!['actionable_suggestions'] as List).map((item) => _buildPoint(item, Icons.lightbulb_outline, primaryColor)),

        const SizedBox(height: 40),
        _buildActionButton("ANALYZE ANOTHER", () => setState(() => _selectedFile = null)),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.black38, letterSpacing: 1.5));
  }

  Widget _buildScoreBar(String label, int score) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: darkText))),
              Text("$score%", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: primaryColor)),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: score / 100,
            backgroundColor: const Color(0xFFF0F0F0),
            color: primaryColor,
            minHeight: 3,
          )
        ],
      ),
    );
  }

  Widget _buildPoint(String text, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: darkText, height: 1.4))),
        ],
      ),
    );
  }
}