import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/wird.dart';
import '../widgets/audio_player_widget.dart';
import 'pdf_fullscreen_screen.dart';

class WirdDetailScreen extends StatefulWidget {
  final Wird wird;

  const WirdDetailScreen({super.key, required this.wird});

  @override
  State<WirdDetailScreen> createState() => _WirdDetailScreenState();
}

class _WirdDetailScreenState extends State<WirdDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _pdfPath;
  bool _pdfReady = false;
  PDFViewController? _pdfController;
  int _currentPage = 0;
  bool _isLoading = true;
  bool _isNavigating = false;

  int get _startIndex => widget.wird.pdfStartPage - 1;
  int get _endIndex => widget.wird.pdfEndPage - 1;
  int get _totalPages =>
      widget.wird.pdfEndPage - widget.wird.pdfStartPage + 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _currentPage = widget.wird.pdfStartPage;
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    try {
      final ByteData data = await rootBundle.load('assets/el_baqra.pdf');
      final Directory tempDir = await getTemporaryDirectory();
      final File tempFile = File('${tempDir.path}/el_baqra.pdf');
      await tempFile.writeAsBytes(data.buffer.asUint8List(), flush: true);
      if (mounted) {
        setState(() {
          _pdfPath = tempFile.path;
          _pdfReady = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openQuizLink() async {
    final Uri url = Uri.parse(widget.wird.quizUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('لا يمكن فتح الرابط', style: GoogleFonts.cairo()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _markAsCompleted() {
    setState(() => widget.wird.isCompleted = !widget.wird.isCompleted);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.wird.isCompleted ? '✅ تم تحديد الورد كمكتمل!' : 'تم إلغاء اكتمال الورد',
          style: GoogleFonts.cairo(color: Colors.white),
          textAlign: TextAlign.center,
        ),
        backgroundColor:
            widget.wird.isCompleted ? const Color(0xFF16A34A) : const Color(0xFF6B7280),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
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
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A1628),
        body: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildListeningTab(),
                  _buildTafseerTab(),
                  _buildQuizTab(),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  // ─── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A3A5C), Color(0xFF0D1F3C)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 12),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.wird.title,
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.wird.verseRange,
                      style: GoogleFonts.cairo(
                        color: const Color(0xFFD4AF37),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _markAsCompleted,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: widget.wird.isCompleted
                        ? const Color(0xFF16A34A)
                        : const Color(0xFF1E3A5F),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.wird.isCompleted
                          ? const Color(0xFF4ADE80)
                          : const Color(0xFFD4AF37).withOpacity(0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        widget.wird.isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: widget.wird.isCompleted
                            ? Colors.white
                            : const Color(0xFFD4AF37),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.wird.isCompleted ? 'مكتمل' : 'إكمال',
                        style: GoogleFonts.cairo(
                          color: widget.wird.isCompleted
                              ? Colors.white
                              : const Color(0xFFD4AF37),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Tab Bar ───────────────────────────────────────────────────────────────

  Widget _buildTabBar() {
    return Container(
      color: const Color(0xFF0D1F3C),
      child: TabBar(
        controller: _tabController,
        indicatorColor: const Color(0xFFD4AF37),
        indicatorWeight: 3,
        labelColor: const Color(0xFFD4AF37),
        unselectedLabelColor: Colors.white54,
        labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
        unselectedLabelStyle: GoogleFonts.cairo(fontSize: 13),
        tabs: const [
          Tab(text: '🎵 الاستماع'),
          Tab(text: '📖 التفسير'),
          Tab(text: '✏️ الاختبار'),
        ],
      ),
    );
  }

  // ─── Listening Tab ─────────────────────────────────────────────────────────

  Widget _buildListeningTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section label
          _sectionLabel('🕌 التلاوة', 'رواية حفص عن عاصم'),
          const SizedBox(height: 12),

          // Quran audio player (with repeat control)
          AudioPlayerWidget(
            audioPath: widget.wird.quranAudioPath,
            title: 'سورة البقرة - ${widget.wird.verseRange}',
            subtitle: 'رواية حفص عن عاصم',
            accentColor: const Color(0xFF2563EB),
            iconColor: const Color(0xFF60A5FA),
            showRepeatControl: true,
          ),

          const SizedBox(height: 28),

          // Section label
          _sectionLabel('📚 التفسير الصوتي', 'تفسير الشيخ السعدي رحمه الله'),
          const SizedBox(height: 12),

          // Tafseer audio player
          AudioPlayerWidget(
            audioPath: widget.wird.tafseerAudioPath,
            title: 'تفسير السعدي - ${widget.wird.verseRange}',
            subtitle: 'تفسير الشيخ عبد الرحمن السعدي',
            accentColor: const Color(0xFFD4AF37),
            iconColor: const Color(0xFFD4AF37),
            showRepeatControl: false,
          ),

          const SizedBox(height: 16),

          // Tip card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A5F).withOpacity(0.5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                const Text('💡', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'استمع للتلاوة أولاً ثم انتقل للتفسير الصوتي لفهم المعنى',
                    style: GoogleFonts.cairo(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          subtitle,
          style: GoogleFonts.cairo(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ─── Tafseer (PDF) Tab ─────────────────────────────────────────────────────

  Widget _buildTafseerTab() {
    if (_isLoading) {
      return Container(
        color: const Color(0xFF0A1628),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Color(0xFFD4AF37)),
            const SizedBox(height: 16),
            Text(
              'جاري تحميل التفسير...',
              style: GoogleFonts.cairo(color: Colors.white70, fontSize: 15),
            ),
          ],
        ),
      );
    }

    if (!_pdfReady || _pdfPath == null) {
      return Container(
        color: const Color(0xFF0A1628),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 60),
              const SizedBox(height: 16),
              Text(
                'تعذر تحميل ملف التفسير',
                style: GoogleFonts.cairo(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    int pageInRange = (_currentPage - widget.wird.pdfStartPage + 1).clamp(1, _totalPages);
    bool canGoPrev = _currentPage > widget.wird.pdfStartPage;
    bool canGoNext = _currentPage < widget.wird.pdfEndPage;

    return Stack(
      children: [
        Positioned.fill(
          child: PDFView(
            filePath: _pdfPath!,
            enableSwipe: true,
            swipeHorizontal: false,
            autoSpacing: false,
            pageFling: true,
            fitEachPage: true,
            fitPolicy: FitPolicy.BOTH,
            preventLinkNavigation: false,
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

        // Top indicator + fullscreen button
        Positioned(
          top: 12,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Fullscreen button
                GestureDetector(
                  onTap: () {
                    if (_pdfPath != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PdfFullscreenScreen(
                            pdfPath: _pdfPath!,
                            wird: widget.wird,
                          ),
                        ),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A1628).withOpacity(0.88),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF2563EB).withOpacity(0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.fullscreen_rounded,
                          color: Color(0xFF60A5FA),
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'ملء الشاشة',
                          style: GoogleFonts.cairo(
                            color: const Color(0xFF60A5FA),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Page indicator
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A1628).withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFFD4AF37).withOpacity(0.5)),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.3), blurRadius: 8)
                    ],
                  ),
                  child: Text(
                    'صفحة $_currentPage  •  $pageInRange / $_totalPages',
                    style: GoogleFonts.cairo(
                      color: const Color(0xFFD4AF37),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Navigation arrows
        Positioned(
          bottom: 16,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _navButton(
                icon: Icons.arrow_forward_ios_rounded,
                enabled: canGoPrev,
                onTap: _goToPreviousPage,
                tooltip: 'الصفحة السابقة',
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A1628).withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFF2563EB).withOpacity(0.5)),
                ),
                child: Text(
                  'النطاق: ${widget.wird.pdfStartPage} - ${widget.wird.pdfEndPage}',
                  style: GoogleFonts.cairo(
                    color: const Color(0xFF60A5FA),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              _navButton(
                icon: Icons.arrow_back_ios_rounded,
                enabled: canGoNext,
                onTap: _goToNextPage,
                tooltip: 'الصفحة التالية',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _navButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: enabled
                ? const Color(0xFFD4AF37).withOpacity(0.9)
                : const Color(0xFF1E3A5F).withOpacity(0.6),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Icon(icon,
              color: enabled ? Colors.white : Colors.white24, size: 18),
        ),
      ),
    );
  }

  // ─── Quiz Tab ──────────────────────────────────────────────────────────────

  Widget _buildQuizTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7C3AED).withOpacity(0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(child: Text('✏️', style: TextStyle(fontSize: 44))),
          ),
          const SizedBox(height: 20),
          Text(
            'اختبار ${widget.wird.title}',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            widget.wird.verseRange,
            style: GoogleFonts.cairo(
              color: const Color(0xFFD4AF37),
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E3A5F), Color(0xFF162D4A)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFF7C3AED).withOpacity(0.4)),
            ),
            child: Column(
              children: [
                _infoRow(
                  icon: Icons.menu_book_rounded,
                  title: 'نطاق الاختبار',
                  value: widget.wird.verseRange,
                  color: const Color(0xFF60A5FA),
                ),
                const Divider(color: Colors.white12, height: 24),
                _infoRow(
                  icon: Icons.timer_outlined,
                  title: 'نوع الاختبار',
                  value: 'اختيار من متعدد',
                  color: const Color(0xFFA78BFA),
                ),
                const Divider(color: Colors.white12, height: 24),
                _infoRow(
                  icon: Icons.cloud_outlined,
                  title: 'المنصة',
                  value: 'Google Forms',
                  color: const Color(0xFF34D399),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _openQuizLink,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C3AED).withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Container(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        'ابدأ الاختبار',
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'سيتم فتح رابط الاختبار في المتصفح',
            style: GoogleFonts.cairo(color: Colors.white38, fontSize: 12),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: GoogleFonts.cairo(color: Colors.white54, fontSize: 12)),
            Text(value,
                style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  // ─── Bottom Bar ────────────────────────────────────────────────────────────

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1F3C),
        border: Border(
          top: BorderSide(color: const Color(0xFFD4AF37).withOpacity(0.2)),
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: _markAsCompleted,
        icon: Icon(
          widget.wird.isCompleted
              ? Icons.check_circle_rounded
              : Icons.check_circle_outline_rounded,
          size: 20,
        ),
        label: Text(
          widget.wird.isCompleted ? 'تم الإكمال ✓' : 'تحديد الورد كمكتمل',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: widget.wird.isCompleted
              ? const Color(0xFF16A34A)
              : const Color(0xFF1E3A5F),
          foregroundColor:
              widget.wird.isCompleted ? Colors.white : const Color(0xFFD4AF37),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: widget.wird.isCompleted
                  ? Colors.transparent
                  : const Color(0xFFD4AF37).withOpacity(0.4),
            ),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
