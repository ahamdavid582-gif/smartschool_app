// imports adjusted — PDF export handled by ResultSheetWrapper
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:smartschool_app/widgets/result_sheet_wrapper.dart';

// --- DATA STRUCTURES (Mock Data from Image) ---

class SubjectResult {
  final String name;
  final int ca1;
  final int ca2;
  final int ca3;
  final int exam;
  final int total;
  final String grade;
  final String position;
  final int highest;
  final int lowest;
  final int average;

  SubjectResult({
    required this.name,
    required this.ca1,
    required this.ca2,
    required this.ca3,
    required this.exam,
    required this.total,
    required this.grade,
    required this.position,
    required this.highest,
    required this.lowest,
    required this.average,
  });
}

class SkillResult {
  final String skill;
  final int rating; // Rating out of 5

  SkillResult({required this.skill, required this.rating});
}

// --- MOCK DATA ---
final List<SubjectResult> subjects = [
  SubjectResult(name: 'Mathematics', ca1: 9, ca2: 10, ca3: 10, exam: 70, total: 99, grade: 'A', position: '1st', highest: 99, lowest: 63, average: 78),
  SubjectResult(name: 'English Language', ca1: 6, ca2: 8, ca3: 12, exam: 70, total: 96, grade: 'A', position: '1st', highest: 96, lowest: 38, average: 60),
  SubjectResult(name: 'Computer Science', ca1: 7, ca2: 7, ca3: 8, exam: 70, total: 92, grade: 'A', position: '1st', highest: 92, lowest: 13, average: 59),
  SubjectResult(name: 'Quantitative Analysis', ca1: 6, ca2: 8, ca3: 6, exam: 70, total: 90, grade: 'B', position: '4th', highest: 90, lowest: 43, average: 70),
  SubjectResult(name: 'Religion', ca1: 8, ca2: 6, ca3: 6, exam: 70, total: 90, grade: 'B', position: '4th', highest: 95, lowest: 50, average: 73),
  SubjectResult(name: 'Integrated Science', ca1: 8, ca2: 4, ca3: 6, exam: 70, total: 88, grade: 'B', position: '3rd', highest: 87, lowest: 54, average: 72),
  SubjectResult(name: 'Agricultural Science', ca1: 3, ca2: 5, ca3: 6, exam: 70, total: 84, grade: 'D', position: '5th', highest: 97, lowest: 12, average: 61),
  SubjectResult(name: 'French Language', ca1: 6, ca2: 6, ca3: 8, exam: 70, total: 90, grade: 'B', position: '3rd', highest: 90, lowest: 59, average: 71),
  SubjectResult(name: 'Introductory Technology', ca1: 7, ca2: 7, ca3: 6, exam: 70, total: 90, grade: 'B', position: '1st', highest: 90, lowest: 55, average: 65),
  SubjectResult(name: 'Yoruba/Ibo/Hausa', ca1: 6, ca2: 6, ca3: 8, exam: 70, total: 90, grade: 'B', position: '4th', highest: 100, lowest: 58, average: 76),
];

final List<SkillResult> affectiveSkills = [
  SkillResult(skill: 'PUNCTUALITY', rating: 4),
  SkillResult(skill: 'POLITENESS', rating: 2),
  SkillResult(skill: 'NEATNESS', rating: 2),
  SkillResult(skill: 'HONESTY', rating: 5),
  SkillResult(skill: 'LEADERSHIP SKILL', rating: 3),
  SkillResult(skill: 'COOPERATION', rating: 4),
  SkillResult(skill: 'ATTENTIVENESS', rating: 4),
  SkillResult(skill: 'PERSEVERANCE', rating: 4),
  SkillResult(skill: 'ATTITUDE TO WORK', rating: 3),
];

final List<SkillResult> psychomotorSkills = [
  SkillResult(skill: 'HANDWRITING', rating: 2),
  SkillResult(skill: 'VERBAL FLUENCY', rating: 5),
  SkillResult(skill: 'SPORTS', rating: 3),
  SkillResult(skill: 'HANDLING TOOLS', rating: 5),
  SkillResult(skill: 'DRAWING & PAINTING', rating: 3),
];

// --- PAGE 1: INPUT FORM (Original Code updated with navigation) ---

typedef ResultBuilder = Widget Function(String studentName, String className);

class ResultsPage extends StatefulWidget {
  /// Optional builder used to create the result screen. Tests can pass a
  /// lightweight builder to avoid rendering the full sheet during widget tests.
  final ResultBuilder? resultBuilder;

  const ResultsPage({super.key, this.resultBuilder});

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  // Step 0: Session
  final List<String> sessions = ['2025/2026', '2026/2027'];
  String? selectedSession;

  // Step 1: Class type
  final List<String> classTypes = ['Basic Classes', 'Senior Secondary Classes'];
  String? selectedClassType;

  // Step 2: Specific classes
  final List<String> basicClasses = ['Basic 7', 'Basic 8', 'Basic 9'];
  final List<String> seniorClasses = ['SS1A', 'SS1B', 'SS2A', 'SS2B', 'SS3A', 'SS3B'];
  String? selectedClass;

  // Step 3: Terms
  final List<String> terms = ['First Term', 'Second Term', 'Third Term'];
  String? selectedTerm;

  // Step 4: Student ID and PIN
  final TextEditingController studentIDController = TextEditingController();
  final TextEditingController pinController = TextEditingController();

  @override
  void dispose() {
    studentIDController.dispose();
    pinController.dispose();
    super.dispose();
  }

  void _submit() {
    // Validation warning: we'll show a SnackBar if fields are incomplete,
    // but proceed to navigate with defaults so you can view the mock sheet.
    // Better validation and clearer feedback: collect missing fields
    final missing = <String>[];
    if (selectedSession == null) missing.add('Session');
    if (selectedClassType == null) missing.add('Class Type');
    if (selectedClass == null) missing.add('Class');
    if (selectedTerm == null) missing.add('Term');
    if (studentIDController.text.trim().isEmpty) missing.add('Student ID/Name');
    if (pinController.text.trim().isEmpty) missing.add('PIN');

    if (missing.isNotEmpty) {
      final message = 'Some fields are incomplete: ${missing.join(', ')}. Showing mock result sheet.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }

    // Debug trace to help diagnose navigation; will navigate regardless of missing fields
    debugPrint('Results submit -> session=$selectedSession, classType=$selectedClassType, class=$selectedClass, term=$selectedTerm, id=${studentIDController.text}, pin=${pinController.text}');

    // Use entered values when available, otherwise fall back to sensible defaults
    final studentName = studentIDController.text.trim().isNotEmpty ? studentIDController.text.trim() : 'IFUNANYA KELEMADE';
    final className = selectedClass ?? 'Primary 1';

    // Navigate to the Result Sheet Display screen regardless of validation state.
    // Use the injected builder when present (useful for tests); otherwise
    // fall back to the real ResultSheetScreen.
    final resultScreenBuilder = widget.resultBuilder ??
        (String n, String c) => ResultSheetScreen(studentName: n, className: c);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => resultScreenBuilder(studentName, className),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Results Portal')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Step 0: Session
            const Text(
              'Select Session:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Session',
              ),
              initialValue: selectedSession,
              items: sessions
                  .map((sess) => DropdownMenuItem(value: sess, child: Text(sess)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  selectedSession = val;
                  selectedClassType = null;
                  selectedClass = null;
                  selectedTerm = null;
                  studentIDController.clear();
                  pinController.clear();
                });
              },
            ),

            const SizedBox(height: 20),

            // Step 1: Class Type
            if (selectedSession != null) ...[
              const Text(
                'Select Class Type:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Class Type',
                ),
                initialValue: selectedClassType,
                items: classTypes
                    .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    selectedClassType = val;
                    selectedClass = null;
                    selectedTerm = null;
                    studentIDController.clear();
                    pinController.clear();
                  });
                },
              ),
            ],

            const SizedBox(height: 20),

            // Step 2: Specific Class
            if (selectedClassType != null) ...[
              const Text(
                'Select Class:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Class',
                ),
                initialValue: selectedClass,
                items: (selectedClassType == 'Basic Classes'
                        ? basicClasses
                        : seniorClasses)
                    .map((cls) => DropdownMenuItem(value: cls, child: Text(cls)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    selectedClass = val;
                    selectedTerm = null;
                    studentIDController.clear();
                    pinController.clear();
                  });
                },
              ),
            ],

            const SizedBox(height: 20),

            // Step 3: Term
            if (selectedClass != null) ...[
              const Text(
                'Select Term:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Term',
                ),
                initialValue: selectedTerm,
                items: terms
                    .map((term) => DropdownMenuItem(value: term, child: Text(term)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    selectedTerm = val;
                    studentIDController.clear();
                    pinController.clear();
                  });
                },
              ),
            ],

            const SizedBox(height: 20),

            // Step 4: Student ID & PIN
            if (selectedTerm != null) ...[
              TextField(
                controller: studentIDController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Student ID or Name',
                  hintText: 'e.g., STU/2020/1004 or IFUNANYA KELEMADE',
                ),
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: pinController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'PIN',
                  hintText: 'Enter 4-digit PIN',
                ),
                obscureText: true,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: const Color(0xFF0D47A1), // Dark Blue
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('VIEW RESULTS', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],

              // Quick view button (visible when term is not selected) so testers can open the
              // mock result sheet without completing the full form.
              if (selectedTerm == null) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      backgroundColor: const Color(0xFF0D47A1),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('VIEW RESULTS', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

// --- PAGE 2: RESULT SHEET DISPLAY ---

class ResultSheetScreen extends StatefulWidget {
  final String studentName;
  final String className;

  const ResultSheetScreen({super.key, required this.studentName, required this.className});

  @override
  State<ResultSheetScreen> createState() => _ResultSheetScreenState();
}

class _ResultSheetScreenState extends State<ResultSheetScreen> {
  // PDF export and pan/zoom handled by ResultSheetWrapper

  @override
  Widget build(BuildContext context) {
    // Make the whole screen vertically scrollable (safe for web & mobile).
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text('${widget.studentName}\'s Results'),
        backgroundColor: const Color(0xFF0D47A1), // Dark Blue AppBar
        actions: [],
      ),
      body: Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
          primary: true,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          // Give the scroll view child a minimum height equal to the viewport height
          // so inner Columns/Rows receive finite vertical constraints but the child
          // can still grow taller (and the scroll view will scroll when it does).
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height),
            child: Center(
              // Constrain width to avoid unbounded constraints on wide screens
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: ResultSheetWrapper(
                  contentWidth: 1000,
                  sheetContent: ResultSheetDisplay(studentName: widget.studentName, className: widget.className),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ResultSheetDisplay extends StatefulWidget {
  final String studentName;
  final String className;

  const ResultSheetDisplay({super.key, required this.studentName, required this.className});

  @override
  State<ResultSheetDisplay> createState() => _ResultSheetDisplayState();
}

class _ResultSheetDisplayState extends State<ResultSheetDisplay> {
  // Define a consistent border style for the entire sheet
  static const BorderSide borderStyle = BorderSide(color: Colors.black, width: 1.0);

  // Helper function for building cell containers
  Widget _buildCell(
    String text, {
    Alignment align = Alignment.center,
    double fontSize = 10,
    FontWeight fontWeight = FontWeight.normal,
    Color? textColor = Colors.black,
    Border? border,
    Color? color,
  }) {
    return Container(
      alignment: align,
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
      decoration: BoxDecoration(
        border: border,
        color: color,
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: textColor,
          height: 1.2,
        ),
      ),
    );
  }

  // --- WIDGET BUILDERS ---

  Widget _buildTopHeader(double width) {
    bool isMobile = width < 600;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Left: School Logo
        SizedBox(
          width: isMobile ? 60 : 80,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(border: Border.all(color: Colors.black)),
                padding: const EdgeInsets.all(3),
                child: Image.network(
                  'https://placehold.co/80x80/0D47A1/FFFFFF?text=LOGO',
                  height: isMobile ? 60 : 80,
                  width: isMobile ? 60 : 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => SizedBox(
                    height: isMobile ? 60 : 80,
                    width: isMobile ? 60 : 80,
                    child: Center(child: Text('School Logo', textAlign: TextAlign.center, style: TextStyle(fontSize: isMobile ? 7 : 8))),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text('STEP TO SUCCESS', style: TextStyle(fontSize: isMobile ? 7 : 8, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        SizedBox(width: isMobile ? 10 : 15),

        // Center: School Name and Address
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text('STEP TO SUCCESS DEMO SCHOOL', style: TextStyle(fontWeight: FontWeight.w900, fontSize: isMobile ? 14 : 16)),
              Text('Motto: Excellence Personified', style: TextStyle(fontStyle: FontStyle.italic, fontSize: isMobile ? 9 : 10)),
              const SizedBox(height: 5),
              Text('5 Blessing Okoh Way, Benin City', style: TextStyle(fontSize: isMobile ? 9 : 10)),
              Text('TEL: 08012345678, EMAIL: hello@mysch.ng', style: TextStyle(fontSize: isMobile ? 9 : 10)),
            ],
          ),
        ),
        SizedBox(width: isMobile ? 10 : 15),

        // Right: Student Picture and Term
        SizedBox(
          width: isMobile ? 60 : 80,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(border: Border.all(color: Colors.black)),
                padding: const EdgeInsets.all(3),
                child: Image.network(
                  'https://placehold.co/80x80/212121/FFFFFF?text=Photo',
                  height: isMobile ? 60 : 80,
                  width: isMobile ? 60 : 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => SizedBox(
                    height: isMobile ? 60 : 80,
                    width: isMobile ? 60 : 80,
                    child: const Center(child: Icon(Icons.person, size: 40)),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                children: [
                  Text('2nd ', style: TextStyle(fontSize: isMobile ? 10 : 12)),
                  Icon(Icons.looks_3_outlined, size: isMobile ? 10 : 12),
                  Text(' Term', style: TextStyle(fontSize: isMobile ? 10 : 12)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStudentInfo() {
    // Helper for structured info lines
    // A non-flexing tile used in Wrap so small viewports can wrap these items
    Widget infoTile(String label, String value, {bool boldValue = true}) {
      return SizedBox(
        width: 160,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0),
          child: Row(
            children: [
              SizedBox(width: 120, child: Text(label, style: const TextStyle(fontSize: 10))),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(fontSize: 10, fontWeight: boldValue ? FontWeight.bold : FontWeight.normal),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        color: Colors.grey[200], // Light background for the info section
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              widget.studentName,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.blue[900]),
            ),
          ),
          const Divider(color: Colors.black, thickness: 1),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              infoTile('Gender:', 'Female'),
              infoTile('Admission Number:', 'STU/2020/1004'),
              infoTile('Age:', '10 Years'),
            ],
          ),
          Row(
            children: [
              Flexible(
                fit: FlexFit.tight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Row(
                    children: [
                      SizedBox(width: 120, child: Text('Class:', style: const TextStyle(fontSize: 10))),
                      Expanded(child: Text(widget.className, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTermAndAttendanceSummary(BorderSide borderStyle, double width) {
    bool isMobile = width < 600;

    // Helper for a single summary block
    Widget summaryBlock(String label, String value) {
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$label: ', style: TextStyle(fontSize: isMobile ? 8 : 10)),
            TextSpan(text: value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: isMobile ? 8 : 10)),
          ],
        ),
      );
    }

    Widget buildColumn({required List<Widget> children}) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children.map((w) => Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: w)).toList(),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(border: Border.all(color: Colors.black)),
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Column 1: Term and Resumption
          buildColumn(
            children: [
              summaryBlock('Term', '1st Term'),
              summaryBlock('Session', '2021/2022'),
              summaryBlock('Resumption', '10th Jan 2022'),
            ],
          ),
          // Column 2: Class Info
          buildColumn(
            children: [
              summaryBlock('Class', widget.className),
              summaryBlock('Students in Class', '7'),
              summaryBlock('Class Teacher', 'Mr. John Doe'),
            ],
          ),
          // Column 3: Attendance
          buildColumn(
            children: [
              summaryBlock('Total Days In Term', '102'),
              summaryBlock('Total Days Present', '85'),
              summaryBlock('Total Days Absent', '17'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectsTable(BorderSide borderStyle) {
    final Color? lightGrey = Colors.grey[100];

    // Define column widths for the subject table (Flex values)
    const int flexSubject = 8;
    const int flexScore = 2;
    const int flexStat = 3;

    // --- TABLE HEADER ---
    Widget buildHeader() {
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 1.0),
          color: lightGrey,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: flexSubject,
              child: _buildCell(
                'SUBJECTS',
                fontSize: 8,
                fontWeight: FontWeight.bold,
                align: Alignment.center,
              ),
            ),
            Expanded(
              flex: 5 * flexScore, // 3 CA + EXAM + TOTAL
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: flexScore, child: _buildCell('1st CA (10)', fontSize: 8, fontWeight: FontWeight.bold)),
                  Expanded(flex: flexScore, child: _buildCell('2nd CA (10)', fontSize: 8, fontWeight: FontWeight.bold)),
                  Expanded(flex: flexScore, child: _buildCell('3rd CA (10)', fontSize: 8, fontWeight: FontWeight.bold)),
                  Expanded(flex: flexScore, child: _buildCell('EXAM (70)', fontSize: 8, fontWeight: FontWeight.bold)),
                  Expanded(flex: flexScore, child: _buildCell('TOTAL (100)', fontSize: 8, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              flex: flexScore,
              child: _buildCell('GRADE', fontSize: 8, fontWeight: FontWeight.bold),
            ),
            Expanded(
              flex: flexStat,
              child: _buildCell('SUBJECT POSITION', fontSize: 8, fontWeight: FontWeight.bold),
            ),
            Expanded(
              flex: flexStat,
              child: _buildCell('SUBJECT HIGHEST', fontSize: 8, fontWeight: FontWeight.bold),
            ),
            Expanded(
              flex: flexStat,
              child: _buildCell('SUBJECT LOWEST', fontSize: 8, fontWeight: FontWeight.bold),
            ),
            Expanded(
              flex: flexStat,
              child: _buildCell('SUBJECT AVERAGE', fontSize: 8, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    Widget buildDataRow(SubjectResult result, bool isLast) {
      final BorderSide dataBottomBorder = isLast ? borderStyle : const BorderSide(color: Colors.grey, width: 0.5);

      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: flexSubject,
            child: _buildCell(
              result.name,
              align: Alignment.centerLeft,
              fontSize: 9,
              border: Border(right: borderStyle, bottom: dataBottomBorder),
            ),
          ),
          Expanded(flex: flexScore, child: _buildCell(result.ca1.toString(), border: Border(right: borderStyle, bottom: dataBottomBorder))),
          Expanded(flex: flexScore, child: _buildCell(result.ca2.toString(), border: Border(right: borderStyle, bottom: dataBottomBorder))),
          Expanded(flex: flexScore, child: _buildCell(result.ca3.toString(), border: Border(right: borderStyle, bottom: dataBottomBorder))),
          Expanded(flex: flexScore, child: _buildCell(result.exam.toString(), border: Border(right: borderStyle, bottom: dataBottomBorder))),
          Expanded(flex: flexScore, child: _buildCell(result.total.toString(), border: Border(right: borderStyle, bottom: dataBottomBorder), fontWeight: FontWeight.bold)),
          Expanded(flex: flexScore, child: _buildCell(result.grade, border: Border(right: borderStyle, bottom: dataBottomBorder))),
          Expanded(flex: flexStat, child: _buildCell(result.position, border: Border(right: borderStyle, bottom: dataBottomBorder))),
          Expanded(flex: flexStat, child: _buildCell(result.highest.toString(), border: Border(right: borderStyle, bottom: dataBottomBorder))),
          Expanded(flex: flexStat, child: _buildCell(result.lowest.toString(), border: Border(right: borderStyle, bottom: dataBottomBorder))),
          Expanded(flex: flexStat, child: _buildCell(result.average.toString(), border: Border(bottom: dataBottomBorder))),
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(border: Border.all(color: Colors.black)),
      child: Column(
        children: [
          buildHeader(),
          ...subjects.map((s) {
            final bool isLast = s == subjects.last;
            return buildDataRow(s, isLast);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildSkillsTable(String title, List<SkillResult> skills, BorderSide borderStyle) {
    const headerTextStyle = TextStyle(fontSize: 9, fontWeight: FontWeight.bold);

    Widget buildSkillRow(SkillResult skill, bool isLast) {
      final BorderSide dataBottomBorder = isLast ? BorderSide.none : const BorderSide(color: Colors.grey, width: 0.5);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 4,
            child: _buildCell(skill.skill, align: Alignment.centerLeft, fontSize: 9, border: Border(bottom: dataBottomBorder)),
          ),
          Expanded(
            flex: 1,
            child: _buildCell(skill.rating.toString(), fontSize: 9, border: Border(bottom: dataBottomBorder)),
          ),
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(border: Border.all(color: Colors.black)),
      child: Column(
        children: [
          // Title/Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              border: Border(bottom: borderStyle),
              color: Colors.grey[100],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 4,
                  child: Center(child: Text(title, style: headerTextStyle)),
                ),
                Expanded(
                  flex: 1,
                  child: Center(child: Text('RATING', style: headerTextStyle)),
                ),
              ],
            ),
          ),
          // Data Rows
          // FIX: Removed .toList() to avoid "element is not a widget" error
          ...skills.map((s) => buildSkillRow(s, s == skills.last)),
        ],
      ),
    );
  }

  Widget _buildGradingSystem(BorderSide borderStyle) {
    const TextStyle tableStyle = TextStyle(fontSize: 9);
    final Map<String, String> grades = {
      'A': '80-100',
      'B': '60-79',
      'C': '55-59',
      'D': '45-54',
      'F': '0-44',
    };

    return Container(
      decoration: BoxDecoration(border: Border.all(color: Colors.black)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 5),
            color: Colors.grey[100],
            child: const Center(
              child: Text('GRADING SYSTEM', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ),
          // FIX: Removed .toList() to avoid "element is not a widget" error
          ...grades.entries.map((e) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              decoration: BoxDecoration(border: Border(bottom: e.key != 'F' ? const BorderSide(color: Colors.grey, width: 0.5) : BorderSide.none)),
              child: Row(
                children: [
                  Text(e.key, style: tableStyle.copyWith(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text(e.value, style: tableStyle),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSignatureStamp(BorderSide borderStyle) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: Colors.black)),
      padding: const EdgeInsets.all(8.0),
      child: const Center(
        child: Text(
          'SIGNATURE / STAMP',
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildSummaryAndRemarks() {
    final TextStyle labelStyle = TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.blue[900]);
    const TextStyle valueStyle = TextStyle(fontSize: 9, fontWeight: FontWeight.bold);
    const TextStyle remarkStyle = TextStyle(fontSize: 9);

    // Helper for Total/Avg/Grade Row (use Flexible instead of Expanded to avoid flex issues)
    Widget scoreSummaryRow(String label, String value, {Color? color}) {
      return Flexible(
        fit: FlexFit.tight,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
          decoration: BoxDecoration(border: Border.all(color: Colors.black)),
          child: Row(
            children: [
              Flexible(child: Text('$label: ', style: labelStyle)),
              Expanded(child: Text(value, style: valueStyle.copyWith(color: color ?? Colors.black), overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Score Summary Row
        Row(
          children: [
            scoreSummaryRow('SUMMARY', '', color: Colors.blue[900]),
            const SizedBox(width: 6),
            scoreSummaryRow('TOTAL SCORE', '752 / 1000', color: Colors.blue[900]),
            const SizedBox(width: 6),
            scoreSummaryRow('AVG. SCORE', '75.2%', color: Colors.blue[900]),
            const SizedBox(width: 6),
            scoreSummaryRow('GRADE', 'B', color: Colors.red),
          ],
        ),
        const SizedBox(height: 10),

        // Remarks
        Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(border: Border.all(color: Colors.black)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(child: Text('CLASS TEACHER REMARKS: ', style: labelStyle)),
                  Expanded(child: Text('A very promising child', style: remarkStyle, overflow: TextOverflow.ellipsis)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Flexible(child: Text('SCHOOL HEAD REMARKS: ', style: labelStyle)),
                  Expanded(child: Text('Brilliant performance', style: remarkStyle.copyWith(fontStyle: FontStyle.italic), overflow: TextOverflow.ellipsis)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Info to Parents
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: Colors.yellow[100],
            border: Border.all(color: Colors.black),
          ),
          child: const Text(
            'INFO TO PARENTS: We thank God for an awesome term. Please be aware that next term PTA meeting will be on January 10th. Kindly pay fees on time too',
            style: TextStyle(fontSize: 9, fontStyle: FontStyle.italic),
          ),
        ),
      ],
    );
  }

  // --- MAIN LAYOUT WIDGET ---
  @override
  Widget build(BuildContext context) {
    // Use LayoutBuilder to determine available width for responsive layout
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth.isFinite ? constraints.maxWidth : MediaQuery.of(context).size.width;
        // Determine the display width (Fixed on large screens, full width on small)
        final double displayWidth = width > 900 ? 900 : width;
        final bool isMobile = width < 600;

        // The main sheet content
        final Widget sheetContent = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // 1. TOP HEADER SECTION (Logo, Info, Picture)
            _buildTopHeader(width),
            const SizedBox(height: 10),

            // 2. STUDENT ACADEMIC REPORT CARD TITLE
            const Center(
              child: Text(
                '<< STUDENT\'S ACADEMIC REPORT CARD >>',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0),
              ),
            ),
            const SizedBox(height: 10),

            // 3. STUDENT NAME AND CLASS INFO
            _buildStudentInfo(),
            const SizedBox(height: 10),

            // 4. TERM AND ATTENDANCE SUMMARY
            _buildTermAndAttendanceSummary(borderStyle, width),
            const SizedBox(height: 15),

            // 5. MAIN CONTENT (Subjects Table + Skills/Grades Table)
            // Use a Column for mobile, Row for larger screens
            isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                          // Subjects table: give it the available document width so
                          // internal Expanded widgets receive finite constraints and
                          // we avoid horizontal scrolling.
                          SizedBox(width: displayWidth, child: _buildSubjectsTable(borderStyle)),
                      const SizedBox(height: 10),
                      _buildSkillsTable('AFFECTIVE SKILLS', affectiveSkills, borderStyle),
                      const SizedBox(height: 10),
                      _buildSkillsTable('PSYCHOMOTOR SKILLS', psychomotorSkills, borderStyle),
                      const SizedBox(height: 10),
                      _buildGradingSystem(borderStyle),
                      const SizedBox(height: 10),
                      _buildSignatureStamp(borderStyle),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // LEFT SIDE: SUBJECTS TABLE
                      Flexible(
                        flex: 70, // Increased flex and removed SizedBox to fix overflow
                        child: _buildSubjectsTable(borderStyle),
                      ),
                      const SizedBox(width: 10),

                      // RIGHT SIDE: AFFECTIVE/PSYCHOMOTOR SKILLS & GRADES
                      Flexible(
                        flex: 25, // Adjusted flex for layout balance
                        child: Column(
                          children: [
                            _buildSkillsTable('AFFECTIVE SKILLS', affectiveSkills, borderStyle),
                            const SizedBox(height: 10),
                            _buildSkillsTable('PSYCHOMOTOR SKILLS', psychomotorSkills, borderStyle),
                            const SizedBox(height: 10),
                            _buildGradingSystem(borderStyle),
                            const SizedBox(height: 10),
                            _buildSignatureStamp(borderStyle),
                          ],
                        ),
                      ),
                    ],
                  ),

            const SizedBox(height: 20),

            // 6. SUMMARY AND REMARKS
            _buildSummaryAndRemarks(),
          ],
        );

        // Wrap the content in a fixed-width box for a "document" look on wide screens
        if (width > 900) {
          return SizedBox(
            width: displayWidth,
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: sheetContent,
              ),
            ),
          );
        } else {
          // For mobile, just return the content padded
          return Padding(
            padding: const EdgeInsets.all(0.0),
            child: sheetContent,
          );
        }
      },
    );
  }
}
