import 'package:flutter/material.dart';
import 'package:cryptogram_app/utils/responsive_utils.dart';

class LearnFBAPage extends StatelessWidget {
  const LearnFBAPage({super.key});

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    final screenSize = MediaQuery.of(context).size;
    final contentWidth = screenSize.width * 0.9; // 90% of screen width
    final headerFontSize = contentWidth * 0.07; // 7% of content width
    final bodyFontSize = contentWidth * 0.04; // 4% of content width

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Who Are Foundational Black Americans',
          style: TextStyle(
            fontSize: ResponsiveUtils.scale(16), // Responsive scaling
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        backgroundColor: Colors.green[900],
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: contentWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Main Header
                _buildSectionHeader(
                  'Foundational Black Americans (FBA)',
                  fontSize: headerFontSize,
                ),
                const SizedBox(height: 20),

                // Introduction Paragraph
                _buildContentParagraph(
                  'Foundational Black Americans (FBA) are an amalgamation of the indigenous '
                  '(so-called Native) American Tribes and the small percentage of melanated '
                  'people who found their way to the shores of North America through various '
                  'means including the transatlantic slave trade.',
                  fontSize: bodyFontSize,
                ),
                const SizedBox(height: 16),

                // Historical Context
                _buildContentParagraph(
                  'There is much debate about the original inhabitants of North America, but '
                  'the documented proof we do have through archeological information, oral '
                  'traditions, and the exploration narratives and travelogues of the earliest '
                  'navigators of the earth\'s oceans and seas speak of the "copper-colored," '
                  '"Ethiopians" they encountered when they arrived.',
                  fontSize: bodyFontSize,
                ),
                const SizedBox(height: 24),

                // Italicized Historical Note
                _buildContentParagraph(
                  'European colonization forced the merging of these tribes, and through their '
                  'administrative tyranny and reclassification, remains the dominant historical '
                  'narrative, because in war, the victor writes the narrative. Nevertheless, '
                  'from Indian, Colored, Negro, Black, and African American, has brought us '
                  'to a tipping point.',
                  fontSize: bodyFontSize,
                  isItalic: true,
                ),
                const SizedBox(height: 24),

                // Historical Development Section
                _buildSectionHeader(
                  'Historical Development',
                  fontSize: headerFontSize * 0.85,
                ),
                const SizedBox(height: 16),

                _buildContentParagraph(
                  'A young historian, Tariq Nasheed, taking cues from esteemed elder '
                  'Dr. Claud Anderson, who popularized the term "Native Black American," '
                  'envisioned building upon this term but stripping it of the colonial '
                  'perversion of the term "native." Hence "foundational" was the '
                  'replacement because it recognized the builders of this new country '
                  'called the "United States of America."',
                  fontSize: bodyFontSize,
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String text, {required double fontSize}) {
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: Colors.green[900],
        height: 1.3,
      ),
    );
  }

  Widget _buildContentParagraph(String text, {required double fontSize, bool isItalic = false}) {
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        color: Colors.black87,
        height: 1.6,
        fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
      ),
      textAlign: TextAlign.justify,
    );
  }
}