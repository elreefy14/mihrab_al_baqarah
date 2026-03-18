class Wird {
  final int number;
  final String title;
  final String verseRange;
  final int pdfStartPage;
  final int pdfEndPage;
  final String quizUrl;
  final String? quranAudioPath;   // e.g. "part 1/1سورة البقرة حفص(١_١٠)(1).mp3"
  final String? tafseerAudioPath; // e.g. "part 1/01 تفسير السعدي(1).mp3"
  bool isCompleted;

  Wird({
    required this.number,
    required this.title,
    required this.verseRange,
    required this.pdfStartPage,
    required this.pdfEndPage,
    required this.quizUrl,
    this.quranAudioPath,
    this.tafseerAudioPath,
    this.isCompleted = false,
  });
}
