import '../models/inventory_item.dart';

class IgvLanguageMeta {
  const IgvLanguageMeta({
    required this.name,
    required this.nativeLabel,
    required this.code,
    required this.colorHex,
  });

  final String name;
  final String nativeLabel;
  final String code;
  final int colorHex;
}

class IgvBookEntry {
  const IgvBookEntry({
    required this.serialNo,
    required this.title,
    required this.price,
    required this.language,
    required this.langCode,
  });

  final int serialNo;
  final String title;
  final double price;
  final String language;
  final String langCode;
}

/// Complete language-wise catalog of 223 books from IGV Book Stall.
class IgvBooksCatalog {
  IgvBooksCatalog._();

  static const List<IgvLanguageMeta> languages = [
    IgvLanguageMeta(
        name: 'Telugu', nativeLabel: 'తెలుగు', code: 'TE', colorHex: 0xFF5E35B1),
    IgvLanguageMeta(
        name: 'Kannada', nativeLabel: 'ಕನ್ನಡ', code: 'KN', colorHex: 0xFF1565C0),
    IgvLanguageMeta(
        name: 'Odia', nativeLabel: 'ଓଡ଼ିଆ', code: 'OD', colorHex: 0xFF00796B),
    IgvLanguageMeta(
        name: 'Urdu', nativeLabel: 'اُردُو', code: 'UR', colorHex: 0xFFC2185B),
    IgvLanguageMeta(
        name: 'Hindi', nativeLabel: 'हिंदी', code: 'HI', colorHex: 0xFFE65100),
  ];

  static const List<IgvBookEntry> allBooks = [
    // Telugu (103 Books)
    IgvBookEntry(serialNo: 1, title: 'ఆదిత్య', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 2, title: 'ఆధ్యాత్మిక ప్రశ్నలు - జవాబులు', price: 400.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 3, title: 'ఆత్మలింగార్థము', price: 110.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 4, title: 'ఏ మతములో ఎంత మతద్వేషము?', price: 65.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 5, title: 'ఏది నిజమైన జ్ఞానము?', price: 100.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 6, title: 'ఏది సత్యము-ఏది అసత్యము', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 7, title: 'ఏసు చనిపోయాడా? చంపబడ్డాడా ?', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 8, title: 'అజ్ఞానముతో ఉగ్రవాద బీజాలు', price: 80.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 9, title: 'అంతిమ దైవ గ్రంథములో వజ్ర వాక్యములు', price: 515.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 10, title: 'అంతిమ దైవగ్రంథములో జ్ఞానవాక్యములు', price: 500.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 11, title: 'భక్తిలో మీరు సంసారులా? వ్యభిచారులా?', price: 90.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 12, title: 'భావము-భాష', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 13, title: 'బ్రహ్మ-రావణబ్రహ్మ- భగవాన్ రావణ బ్రహ్మ', price: 90.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 14, title: 'చెట్టుముందా! విత్తుముందా?', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 15, title: 'దేవాలయ రహస్యములు', price: 150.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 16, title: 'దేవుని చిహ్నము', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 17, title: 'దేవుని గుర్తు- 963', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 18, title: 'దేవుని జ్ఞానము కబ్జా అయ్యింది', price: 50.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 19, title: 'దేవుని రాకకు ఇది సమయముకాదా!', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 20, title: 'దేవునిముద్ర', price: 110.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 21, title: 'దైవగ్రంథములో సత్యాసత్య విచక్షణ', price: 50.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 22, title: 'దయ్యాల-భూతాల యథార్థ సంఘటనలు', price: 300.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 23, title: 'ధర్మచక్రము', price: 120.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 24, title: 'ధర్మము-అధర్మము', price: 100.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 25, title: 'ధర్మశాస్త్రము ఏది?', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 26, title: 'ధ్యానము-ప్రార్ధన -నమాజ్', price: 65.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 27, title: 'ద్రావిడ బ్రాహ్మణ', price: 100.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 28, title: 'ద్వితీయ దైవగ్రంథములో రత్న వాక్యములు', price: 280.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 29, title: 'గీతా పరిచయము', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 30, title: 'గీతం గీత (పాటల జ్ఞానము)', price: 200.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 31, title: 'గీటురాయి', price: 140.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 32, title: 'గురు ప్రార్థనార్థ మంజరి', price: 110.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 33, title: 'గుత్తా', price: 50.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 34, title: 'హేతువాద ప్రశ్నలు-సత్యవాద జవాబులు', price: 115.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 35, title: 'హేతువాదము-ప్రతివాదము', price: 220.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 36, title: 'హిందూధర్మమునకు రక్షణ అవసరమా?', price: 75.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 37, title: 'హిందూమతములో కులవివక్ష', price: 75.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 38, title: 'హిందూమతములో సిద్ధాంతకర్తలు', price: 210.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 39, title: 'ఇందూసాంప్రదాయాలు', price: 120.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 40, title: 'ఇందుత్వమును కాపాడుదాం', price: 50.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 41, title: 'ఇందువు క్రైస్తవుడా?', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 42, title: 'జీహాద్ అంటే యుద్దమా?', price: 55.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 43, title: 'జనన మరణ సిద్ధాంతము', price: 100.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 44, title: 'జ్యోతిష్య శాస్త్రం', price: 280.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 45, title: 'కలియుగము(ఎప్పటికీయుగాంతముకాదు)', price: 50.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 46, title: 'కర్మ పత్రము', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 47, title: 'కృష్ణమూస (శ్రీ కృష్ణ మరణము తర్వాత జీవితము)', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 48, title: 'కథల జ్ఞానము', price: 140.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 49, title: 'ఖురాన్ హదీస్ ఏది ముఖ్యము?', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 50, title: 'లు అంటే ఏమిటి ? (తెలుగు)', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 51, title: 'మంత్రము-మహిమ (నిజమా-అబద్దమా?)', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 52, title: 'మన పండుగలు (ఎలా చేయాలో తెలుసా?)', price: 100.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 53, title: 'మూడు దైవ గ్రంథములు-మూడు ప్రథమ వాక్యములు', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 54, title: 'మూడు గ్రంథములు, ఇద్దరు గురువులు', price: 65.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 55, title: 'మరణ రహస్యము', price: 80.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 56, title: 'మరణము తర్వాత జీవితము', price: 65.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 57, title: 'మతమార్పిడి దైవ ద్రోహము', price: 90.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 58, title: 'మతము-పథము', price: 45.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 59, title: 'మతాతీత దేవుని మార్గము', price: 90.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 60, title: 'నాది ఆలోచన - నీది ఆలోచన', price: 50.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 61, title: 'నీకు నా లేఖ', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 62, title: 'నిగూఢ తత్వార్థ బోధిని', price: 130.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 63, title: 'నాస్తికులు-ఆస్తికులు', price: 50.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 64, title: 'ఒక మాట మూడు గ్రంథములు', price: 50.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 65, title: 'ఒక వ్యక్తి రెండు కోణములు', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 66, title: 'ఒక్కడే ఇద్దరు', price: 90.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 67, title: 'పొడుపు కథల జ్ఞానము', price: 100.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 68, title: 'పునర్జన్మ రహస్యము', price: 110.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 69, title: 'ప్రబోధ', price: 200.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 70, title: 'ప్రబోధ తరంగాలు', price: 100.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 71, title: 'ప్రబోధానందం నాటికలు', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 72, title: 'ప్రసిద్ధి బోధ', price: 500.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 73, title: 'ప్రతిమ X విగ్రహ - దైవము X దైయ్యము', price: 120.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 74, title: 'ప్రథమ దైవ గ్రంథము భగవద్గీత', price: 130.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 75, title: 'ప్రాథమిక జ్ఞానము', price: 65.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 76, title: 'ప్రవక్తలు ఎవరు?', price: 50.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 77, title: 'సిద్ధిబోధ', price: 500.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 78, title: 'సిలువ దేవుడా?', price: 50.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 79, title: 'సమాధి', price: 90.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 80, title: 'సామెతల జ్ఞానము', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 81, title: 'సత్యాన్వేషి కథ', price: 220.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 82, title: 'సుబోధ', price: 230.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 83, title: 'సుప్రసిద్ధి బోధ', price: 700.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 84, title: 'సాయిబాబా దేవుడా! కాదా?', price: 75.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 85, title: 'శతము100', price: 80.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 86, title: 'శ్రీ కృష్ణుడు దేవుడా! భగవంతుడా!!', price: 250.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 87, title: 'స్వర్గము ఇంద్రలోకమా! నరకము యమరాజ్యమా!!', price: 80.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 88, title: 'తీర్పు-దేవుని తీర్పు', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 89, title: 'తిట్ల జ్ఞానము- దీవెనల అజ్ఞానము', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 90, title: 'తల్లి - తండ్రి', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 91, title: 'తత్వముల జ్ఞానము', price: 90.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 92, title: 'త్రైత సిద్ధాంత ఆధ్యాత్మిక ఘంటు', price: 90.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 93, title: 'త్రైత సిద్ధాంత భగవద్గీత', price: 500.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 94, title: 'త్రైత సిద్ధాంతము', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 95, title: 'త్రైతాకార రహస్యము(త్రైతాకార బెర్ముడా )', price: 130.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 96, title: 'త్రైతారాధన', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 97, title: 'ఉపనిషత్తులలో లోపాలు', price: 80.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 98, title: 'వేదములు మనిషికి అవసరమా?', price: 80.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 99, title: 'విశ్వ విద్యాలయము', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 100, title: 'వార్తకుడు-వర్తకుడు', price: 60.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 101, title: 'యజ్ఞములు (నిజమా-అబద్దమా?)', price: 70.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 102, title: 'గీతా రత్నములు', price: 25.0, language: 'Telugu', langCode: 'TE'),
    IgvBookEntry(serialNo: 103, title: 'వేమన రత్నములు', price: 25.0, language: 'Telugu', langCode: 'TE'),
    // Kannada (94 Books)
    IgvBookEntry(serialNo: 1, title: 'ఆదిత్య', price: 60.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 2, title: 'ఆధ్యాత్మిక ప్రశ్నలు జవాబులు', price: 380.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 3, title: 'ఆత్మలింగార్థం', price: 115.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 4, title: 'ఏ మతంలో ఎంత మతద్వేషము', price: 80.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 5, title: 'ఏది నిజమైన జ్ఞానము', price: 85.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 6, title: 'ఏది సత్యం ఏది అసత్యం', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 7, title: 'అజ్ఞానంలో ఉగ్రవాద బీజాలు', price: 110.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 8, title: 'భగవాన్ రావణబ్రహ్మ', price: 80.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 9, title: 'భక్తిలో సంసారుల వ్యభిచారుల', price: 100.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 10, title: 'భావము భాష', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 11, title: 'చెట్టు ముందా విత్తు ముందా', price: 45.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 12, title: 'దేవాలయ రహస్యములు', price: 120.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 13, title: 'దేవుని చిహ్నము', price: 80.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 14, title: 'దేవుని గుర్తు 963', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 15, title: 'దేవుని జ్ఞానం కబ్జా అయింది', price: 60.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 16, title: 'దేవుని ముద్ర', price: 120.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 17, title: 'దేవుని రాకకు ఇది సమయం కాదా', price: 60.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 18, title: 'దైవ గ్రంథములో సత్యాసత్య విచక్షణ', price: 50.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 19, title: 'దయ్యాల భూతాల యదార్థ సంఘటనలు', price: 270.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 20, title: 'ధర్మ చక్రం', price: 125.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 21, title: 'ధర్మము ఆ ధర్మము', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 22, title: 'ధర్మశాస్త్రము ఏది?', price: 50.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 23, title: 'ధ్యానము నమాజ్ ప్రార్ధన', price: 55.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 24, title: 'ద్రావిడ బ్రాహ్మణ', price: 110.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 25, title: 'ద్వితీయ దైవ గ్రంథంలో రత్న వాక్యములు', price: 300.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 26, title: 'గీతా పరిచయం', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 27, title: 'గీటు రాయి', price: 170.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 28, title: 'గురువు', price: 90.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 29, title: 'గుత్తా', price: 45.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 30, title: 'హేతువాద ప్రశ్నలు సత్యవాద జవాబులు', price: 135.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 31, title: 'హేతువాదం ప్రతివాదం', price: 280.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 32, title: 'హిందూ ధర్మమునకు రక్షణ అవసరమా', price: 75.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 33, title: 'హిందూ క్రైస్తవుడా', price: 100.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 34, title: 'హిందూ సాంప్రదాయంలు', price: 120.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 35, title: 'హిందూమతంలో కులవివక్ష', price: 65.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 36, title: 'హిందూమతంలో సిద్ధాంతకర్తలు', price: 210.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 37, title: 'హిందుత్వమును కాపాడుదాం', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 38, title: 'జిహాద్ అంటే యుద్ధమా?', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 39, title: 'జనన మరణ సిద్ధాంతం', price: 80.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 40, title: 'జ్యోతిష్య శాస్త్రము', price: 300.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 41, title: 'కలియుగము', price: 80.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 42, title: 'కర్మ పత్రము', price: 65.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 43, title: 'కృష్ణ మూస', price: 65.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 44, title: 'కథల జ్ఞానము', price: 100.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 45, title: 'ఖురాన్ హదీసులు ఏది ముఖ్యం', price: 90.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 46, title: 'లు అంటే ఏమిటి', price: 45.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 47, title: 'మంత్రము మహిమ', price: 50.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 48, title: 'మన పండుగలు', price: 90.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 49, title: 'మూడు దైవ గ్రంథంలో మూడు ప్రథమ వాక్యములు', price: 60.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 50, title: 'మూడు గ్రంథములు ఇద్దరు గురువులు ఒక బోధకుడు', price: 90.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 51, title: 'మరణ రహస్యం', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 52, title: 'మరణం తర్వాత జీవితం', price: 50.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 53, title: 'మతమార్పిడి దైవ ద్రోహం', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 54, title: 'మతము పథము', price: 45.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 55, title: 'మతాతీత దేవుని మార్గము', price: 90.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 56, title: 'నీకు నా లేఖ', price: 60.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 57, title: 'నిగూఢ తత్వార్థ బోధిని', price: 115.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 58, title: 'నాస్తికులు ఆస్తికులు', price: 45.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 59, title: 'ఒక మాట మూడు గ్రంథములు', price: 45.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 60, title: 'ఒక వ్యక్తి రెండు కోణములు', price: 80.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 61, title: 'ఒక్కడే ఇద్దరు', price: 90.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 62, title: 'పొడుపు కథల జ్ఞానం', price: 90.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 63, title: 'పునర్జన్మ రహస్యం', price: 80.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 64, title: 'ప్రబోధ', price: 200.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 65, title: 'ప్రబోధ తరంగాలు', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 66, title: 'ప్రబోధానందం నాటికలు', price: 60.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 67, title: 'ప్రతిమ విగ్రహ', price: 100.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 68, title: 'ప్రథమ దైవ గ్రంథం భగవద్గీత', price: 110.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 69, title: 'ప్రాథమిక జ్ఞానం', price: 65.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 70, title: 'ప్రవక్తలు ఎవరు', price: 45.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 71, title: 'సమాధి', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 72, title: 'సామెతల జ్ఞానము', price: 85.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 73, title: 'సత్యాన్వేషి కథ', price: 380.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 74, title: 'సుబోధ', price: 180.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 75, title: 'సాయిబాబా దేవుడా కాదా', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 76, title: 'శిలువ దేవుడా', price: 45.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 77, title: 'శతము', price: 90.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 78, title: 'శ్రీకృష్ణుడు దేవుడా భగవంతుడా', price: 250.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 79, title: 'స్వర్గము ఇంద్రలోకమా నరకము యమ రాజ్యమా', price: 110.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 80, title: 'తీర్పు', price: 70.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 81, title: 'తిట్ల జ్ఞానము దీవెనల అజ్ఞానము', price: 50.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 82, title: 'తల్లి తండ్రి', price: 60.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 83, title: 'తత్వముల వివరము', price: 75.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 84, title: 'త్రైత సిద్ధాంత భగవద్గీత', price: 500.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 85, title: 'త్రైత సిద్ధాంతము', price: 110.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 86, title: 'త్రైతాకార రహస్యము', price: 90.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 87, title: 'త్రైతారాధన', price: 60.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 88, title: 'ఉపనిషత్తులలో లోపములు', price: 90.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 89, title: 'వేదములు మనిషికి అవసరమా', price: 75.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 90, title: 'విశ్వవిద్యాలయం', price: 50.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 91, title: 'వార్తకుడు వర్తకుడు', price: 45.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 92, title: 'యేసు చనిపోయాడా చంపబడ్డాడా', price: 45.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 93, title: 'యజ్ఞములు', price: 50.0, language: 'Kannada', langCode: 'KN'),
    IgvBookEntry(serialNo: 94, title: 'గీతా రత్నములు', price: 25.0, language: 'Kannada', langCode: 'KN'),
    // Odia (13 Books)
    IgvBookEntry(serialNo: 1, title: 'భగవద్గీత', price: 500.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 2, title: 'దేవాలయ రహస్యములు', price: 160.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 3, title: 'గీతా పరిచయం', price: 70.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 4, title: 'గురు ప్రార్థనా మంజరి', price: 110.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 5, title: 'జనన మరణ సిద్ధాంతం', price: 100.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 6, title: 'మంత్రము మహిమ', price: 60.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 7, title: 'మన పండుగలు', price: 100.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 8, title: 'మరణ రహస్యం', price: 90.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 9, title: 'పునర్జన్మ రహస్యం', price: 110.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 10, title: 'ప్రబోధ', price: 200.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 11, title: 'ప్రబోధ తరంగమూ', price: 100.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 12, title: 'తల్లిదండ్రి', price: 70.0, language: 'Odia', langCode: 'OD'),
    IgvBookEntry(serialNo: 13, title: 'యజ్ఞములు', price: 60.0, language: 'Odia', langCode: 'OD'),
    // Urdu (9 Books)
    IgvBookEntry(serialNo: 1, title: 'ఏది సత్యం ఏది అసత్యం', price: 70.0, language: 'Urdu', langCode: 'UR'),
    IgvBookEntry(serialNo: 2, title: 'అంతిమ దైవ గ్రంధం వజ్రవాక్యములు', price: 500.0, language: 'Urdu', langCode: 'UR'),
    IgvBookEntry(serialNo: 3, title: 'అంతిమ దైవ గ్రంథం జ్ఞాన వాక్యములు', price: 500.0, language: 'Urdu', langCode: 'UR'),
    IgvBookEntry(serialNo: 4, title: 'దేవుని చిహ్నం', price: 85.0, language: 'Urdu', langCode: 'UR'),
    IgvBookEntry(serialNo: 5, title: 'దేవుని ముద్ర', price: 105.0, language: 'Urdu', langCode: 'UR'),
    IgvBookEntry(serialNo: 6, title: 'ధర్మచక్రం', price: 125.0, language: 'Urdu', langCode: 'UR'),
    IgvBookEntry(serialNo: 7, title: 'గీటు రాయి', price: 120.0, language: 'Urdu', langCode: 'UR'),
    IgvBookEntry(serialNo: 8, title: 'జ్ఞాన రత్నములు', price: 40.0, language: 'Urdu', langCode: 'UR'),
    IgvBookEntry(serialNo: 9, title: 'సమాధి', price: 60.0, language: 'Urdu', langCode: 'UR'),
    // Hindi (4 Books)
    IgvBookEntry(serialNo: 1, title: 'దేవాలయ రహస్యములు', price: 115.0, language: 'Hindi', langCode: 'HI'),
    IgvBookEntry(serialNo: 2, title: 'ఇందూసాంప్రదాయాలు', price: 100.0, language: 'Hindi', langCode: 'HI'),
    IgvBookEntry(serialNo: 3, title: 'మన పండుగలు', price: 90.0, language: 'Hindi', langCode: 'HI'),
    IgvBookEntry(serialNo: 4, title: 'ప్రబోధ', price: 200.0, language: 'Hindi', langCode: 'HI'),
  ];

  static String godownIdForLang(String langCode) {
    switch (langCode) {
      case 'TE':
        return 'gd_te';
      case 'KN':
        return 'gd_kn';
      case 'OD':
      case 'UR':
      case 'HI':
        return 'gd_other';
      default:
        return 'gd_te';
    }
  }

  static List<InventoryItem> buildInventoryItems(String firmId) {
    final langIdx = {'TE': 1, 'KN': 2, 'OD': 3, 'UR': 4, 'HI': 5};
    return allBooks.map((b) {
      final sr = b.serialNo.toString().padLeft(3, '0');
      final lNum = langIdx[b.langCode] ?? 9;
      final wholesale = (b.price * 0.85).roundToDouble();
      final vip = (b.price * 0.80).roundToDouble();
      final purchase = (b.price * 0.70).roundToDouble();
      final gdId = godownIdForLang(b.langCode);
      return InventoryItem(
        id: 'igv_${b.langCode.toLowerCase()}_${b.serialNo}',
        firmId: firmId,
        name: b.title,
        itemCode: 'IGV-${b.langCode}-$sr',
        barcode: '978819$lNum${b.serialNo.toString().padLeft(5, '0')}',
        hsnSac: '4901',
        isService: false,
        category: 'Books - ${b.language}',
        baseUnit: 'PCS',
        secondaryUnit: 'BOX',
        conversionFactor: 10,
        salePrice: b.price,
        salePriceIncludesTax: false,
        purchasePrice: purchase,
        purchasePriceIncludesTax: false,
        mrp: b.price,
        wholesalePrice: wholesale,
        wholesaleMinQty: 5,
        vipPrice: vip,
        gstRate: 0.0,
        cessRate: 0.0,
        openingStock: 25.0,
        currentStock: 25.0,
        minStockAlert: 5.0,
        godownStock: {gdId: 25.0},
        locationRack: '${b.langCode}-Rack-${((b.serialNo - 1) ~/ 20) + 1}',
        description: '${b.language} Edition • IGV Book Stall Publication',
      );
    }).toList();
  }
}
