import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import '../models/wird.dart';

class PdfFullscreenScreen extends StatefulWidget {
  final String pdfPath;
  final Wird wird;

  const PdfFullscreenScreen({
    super.key,
    required this.pdfPath,
    required this.wird,
  });

  @override
  State<PdfFullscreenScreen> createState() => _PdfFullscreenScreenState();
}

class _PdfFullscreenScreenState extends State<PdfFullscreenScreen> {
  PDFViewController? _pdfController;
  int _currentPage = 0;
  bool _showControls = true;
  bool _isNavigating = false;

  int get _startIndex => widget.wird.pdfStartPage - 1;
  int get _endIndex => widget.wird.pdfEndPage - 1;
  int get _totalPages =>
      widget.wird.pdfEndPage - widget.wird.pdfStartPage + 1;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.wird.pdfStartPage;
    // Hide status bar for true fullscreen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    // Restore status bar when leaving
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _goToPreviousPage() async {
    if (_pdfController == null || _isNavigating) return;
    if (_currentPage <= widget.wird.pdfStartPage) return;
    _isNavigating = true;
    await _pdfController!.setPage(_currentPage - 2);
    _isNavigating = false;
  }

  void _goToNextPage() async {
    if (_pdfController == null || _isNavigating) return;
    if (_currentPage >= widget.wird.pdfEndPage) return;
    _isNavigating = true;
    await _pdfController!.setPage(_currentPage);
    _isNavigating = false;
  }

  @override
  Widget build(BuildContext context) {
    int pageInRange =
        (_currentPage - widget.wird.pdfStartPage + 1).clamp(1, _totalPages);
    bool canGoPrev = _currentPage > widget.wird.pdfStartPage;
    bool canGoNext = _currentPage < widget.wird.pdfEndPage;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => setState(() => _showControls = !_showControls),
        child: Stack(
          children: [
            // ── PDF Viewer fills all screen ────────────────────────────────
            Positioned.fill(
              child: PDFView(
                filePath: widget.pdfPath,
                enableSwipe: true,
                swipeHorizontal: false,
                autoSpacing: false,
                pageFling: true,
                fitEachPage: true,
                fitPolicy: FitPolicy.BOTH,
                defaultPage: _startIndex,
                onViewCreated: (controller) {
                  _pdfController = controller;
                  Future.delayed(const Duration(milliseconds: 300), () {
                    controller.setPage(_startIndex);
                  });
                },
                onPageChanged: (page, total) async {
                  if (page == null) return;
                  if (page < _startIndex) {
                    await Future.delayed(const Duration(milliseconds: 50));
                    _pdfController?.setPage(_startIndex);
                    setState(() => _currentPage = widget.wird.pdfStartPage);
                    return;
                  }
                  if (page > _endIndex) {
                    await Future.delayed(const Duration(milliseconds: 50));
                    _pdfController?.setPage(_endIndex);
                    setState(() => _currentPage = widget.wird.pdfEndPage);
                    return;
                  }
                  setState(() => _currentPage = page + 1);
                },
              ),
            ),

            // ── Top bar (dismiss + title) ──────────────────────────────────
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: !_showControls,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.75),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Row(
                          children: [
                            // Close fullscreen
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.black45,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.fullscreen_exit_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    widget.wird.title,
                                    style: GoogleFonts.cairo(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    widget.wird.verseRange,
                                    style: GoogleFonts.cairo(
                                      color: const Color(0xFFD4AF37),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Page indicator badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD4AF37).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      const Color(0xFFD4AF37).withOpacity(0.5),
                                ),
                              ),
                              child: Text(
                                '$pageInRange / $_totalPages',
                                style: GoogleFonts.cairo(
                                  color: const Color(0xFFD4AF37),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Bottom nav arrows ──────────────────────────────────────────
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: !_showControls,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.75),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 32),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _navBtn(
                            icon: Icons.arrow_forward_ios_rounded,
                            enabled: canGoPrev,
                            onTap: _goToPreviousPage,
                            label: 'السابقة',
                          ),
                          Text(
                            'اضغط على الشاشة لإظهار أو إخفاء الأدوات',
                            style: GoogleFonts.cairo(
                              color: Colors.white38,
                              fontSize: 11,
                            ),
                          ),
                          _navBtn(
                            icon: Icons.arrow_back_ios_rounded,
                            enabled: canGoNext,
                            onTap: _goToNextPage,
                            label: 'التالية',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navBtn({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
    required String label,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: enabled
                  ? const Color(0xFFD4AF37).withOpacity(0.9)
                  : Colors.white12,
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: const Color(0xFFD4AF37).withOpacity(0.35),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              color: enabled ? Colors.white : Colors.white24,
              size: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.cairo(
              color: enabled ? Colors.white70 : Colors.white24,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
