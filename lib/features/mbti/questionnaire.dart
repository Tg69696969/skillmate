/// Original SkillMate self-reflection questions. Not official MBTI items.
/// Framework: https://www.myersbriggs.org/my-mbti-personality-type/the-mbti-preferences/
class PersonalityQuestion {
  final int axis;
  final bool firstPole;
  final String text;
  const PersonalityQuestion(this.axis, this.firstPole, this.text);
}

const axisPairs = ['EI', 'SN', 'TF', 'JP'];
const axisTitles = ['Эрч хүч', 'Мэдээлэл', 'Шийдвэр', 'Зохион байгуулалт'];

// Interleaved axes, four statements in each direction per axis.
const personalityQuestions = <PersonalityQuestion>[
  PersonalityQuestion(0, true,
      'Хичээл тарсны дараа найзуудтайгаа ярилцах нь надад эрч хүч өгдөг.'),
  PersonalityQuestion(1, true,
      'Шинэ програм сурахдаа бодит жишээг дагаж хийх нь надад илүү ойлгомжтой.'),
  PersonalityQuestion(2, true,
      'Багийн шийдвэр гаргахдаа хүн бүрд ижил шалгуур хэрэглэхийг илүүд үздэг.'),
  PersonalityQuestion(
      3, true, 'Даалгавраа эхлэхээс өмнө хийх ажлын дарааллаа гаргах дуртай.'),
  PersonalityQuestion(
      0, false, 'Завгүй өдрийн дараа ганцаараа байх нь намайг илүү сэргээдэг.'),
  PersonalityQuestion(
      1, false, 'Шинэ сэдвийн цаадах боломж, холбоосыг эрэлхийлэх дуртай.'),
  PersonalityQuestion(2, false,
      'Санал зөрөх үед шийдвэр нь бусдад хэрхэн нөлөөлөхийг түрүүлж боддог.'),
  PersonalityQuestion(3, false,
      'Ажлын явцад шинэ боломж гарвал төлөвлөгөөгөө чөлөөтэй өөрчлөх дуртай.'),
  PersonalityQuestion(
      0, true, 'Шинэ санаагаа бусадтай ярьж байж илүү сайн боловсруулдаг.'),
  PersonalityQuestion(1, true,
      'Тайлбар сонсохдоо яг юу болсон, ямар баримт байгааг мэдэхийг хүсдэг.'),
  PersonalityQuestion(2, true,
      'Санал хүсэлт өгөхдөө дүгнэлтийнхээ үндэслэлийг тодорхой тайлбарлах нь чухал санагддаг.'),
  PersonalityQuestion(
      3, true, 'Хугацаатай ажлаа урьдчилж хуваарилахад сэтгэл амар байдаг.'),
  PersonalityQuestion(0, false,
      'Багийн уулзалтад санаагаа хэлэхээс өмнө дотроо тунгаах дуртай.'),
  PersonalityQuestion(1, false,
      'Төслийн нарийн мэдээллээс өмнө ерөнхий чиглэл, утгыг нь ойлгох дуртай.'),
  PersonalityQuestion(2, false,
      'Хамтрагчдаа зөвлөгөө өгөхдөө түүний нөхцөл байдал, үнэт зүйлийг онцгой анхаардаг.'),
  PersonalityQuestion(3, false,
      'Шийдвэр гаргахаасаа өмнө хэд хэдэн сонголтоо нээлттэй үлдээх дуртай.'),
  PersonalityQuestion(0, true,
      'Шинэ орчинд танихгүй хүмүүстэй өөрөө яриа эхлүүлэх нь надад тухтай.'),
  PersonalityQuestion(
      1, true, 'Өмнө нь туршиж үзсэн арга барилаас эхлэх нь надад эвтэйхэн.'),
  PersonalityQuestion(2, true,
      'Хоёр саналын аль нь илүү үндэслэлтэйг харьцуулж сонгох дуртай.'),
  PersonalityQuestion(
      3, true, 'Уулзалтын цаг, хийх зүйлсийг эрт тохирчихвол тухтай байдаг.'),
  PersonalityQuestion(0, false,
      'Олон хүнтэй арга хэмжээнээс илүү цөөн хүнтэй тайван ярилцахыг сонгодог.'),
  PersonalityQuestion(1, false,
      'Танил аргыг шинэ санаатай холбож өөрөөр турших нь сонирхол татдаг.'),
  PersonalityQuestion(2, false,
      'Багийн дүрэм хэрэглэхдээ хүний онцгой нөхцөл байдлыг харгалзах нь чухал санагддаг.'),
  PersonalityQuestion(
      3, false, 'Чөлөөт өдрөө нарийн төлөвлөлгүй тухайн үедээ шийдэх дуртай.'),
  PersonalityQuestion(
      0, true, 'Суралцахдаа хамтдаа хэлэлцүүлэг хийх нь надад урам өгдөг.'),
  PersonalityQuestion(1, true,
      'Сурсан зүйлээ яг ямар бодит ажилд ашиглаж болохыг мэдэх дуртай.'),
  PersonalityQuestion(2, true,
      'Багийн санал зөрөлдөөнийг шийдэхдээ логик холбоо, үр дагаврыг эхэлж нягталдаг.'),
  PersonalityQuestion(
      3, true, 'Эхэлсэн ажлаа дуусгаж, жагсаалтаас хасах нь надад таатай.'),
  PersonalityQuestion(0, false,
      'Шинэ сэдэв сурахдаа эхлээд өөрөө тайван судлах нь надад тохирдог.'),
  PersonalityQuestion(1, false,
      'Сурсан ойлголт маань ирээдүйд юунд хүргэж болохыг төсөөлөх дуртай.'),
  PersonalityQuestion(2, false,
      'Хамтын шийдвэрт хүний хэрэгцээ, харилцан ойлголцлыг түлхүү авч үздэг.'),
  PersonalityQuestion(
      3, false, 'Төслөө хийхдээ явцын дунд туршиж, чиглэлээ олж авах дуртай.'),
];

const responseLabels = [
  'Огт санал нийлэхгүй',
  'Санал нийлэхгүй',
  'Дунд зэрэг / аль аль нь',
  'Санал нийлнэ',
  'Бүрэн санал нийлнэ'
];

class PersonalityResult {
  final List<int> scores;
  const PersonalityResult(this.scores);
  String get suggested => List.generate(
          4, (i) => scores[i] == 0 ? '?' : axisPairs[i][scores[i] > 0 ? 0 : 1])
      .join();
  int firstShare(int axis) => ((scores[axis] + 16) * 100 / 32).round();
  bool close(int axis) => scores[axis].abs() <= 2;
}

/// Answer values 0..4, neutral 2; reverse-worded questions invert sign.
PersonalityResult scorePersonality(List<int?> answers) {
  if (answers.length != personalityQuestions.length ||
      answers.any((a) => a == null || a < 0 || a > 4)) {
    throw ArgumentError('Answer every question with a value from 0 to 4.');
  }
  final scores = List<int>.filled(4, 0);
  for (var i = 0; i < answers.length; i++) {
    final q = personalityQuestions[i];
    scores[q.axis] += (answers[i]! - 2) * (q.firstPole ? 1 : -1);
  }
  return PersonalityResult(List.unmodifiable(scores));
}

class PersonalityType {
  final String code, label, group, prompt;
  const PersonalityType(this.code, this.label, this.group, this.prompt);
}

// Labels and study prompts are SkillMate editorial suggestions, not diagnoses.
const personalityTypes = <PersonalityType>[
  PersonalityType('INTJ', 'Стратеги', 'NT',
      'Зорилго, бүтцээ тодорхойлоод суралцах аргаа туршаарай.'),
  PersonalityType('INTP', 'Судлаач', 'NT',
      'Сонирхсон санаагаа задлан шинжилж, жижиг туршилт хийгээрэй.'),
  PersonalityType('ENTJ', 'Зохион байгуулагч', 'NT',
      'Хамтын зорилго тогтоож, ажлын ахицаа ярилцаарай.'),
  PersonalityType('ENTP', 'Санаачлагч', 'NT',
      'Олон хувилбар туршиж, санаагаа хэлэлцээрэй.'),
  PersonalityType('INFJ', 'Чиглүүлэгч', 'NF',
      'Суралцах зорилгоо өөрийн үнэт зүйлтэй холбож үзээрэй.'),
  PersonalityType('INFP', 'Төсөөлөгч', 'NF',
      'Сонирхолтой бүтээлээр дамжуулан өөрийн хэмнэлээр сураарай.'),
  PersonalityType('ENFJ', 'Дэмжигч', 'NF',
      'Хамтрагчтайгаа зорилгоо ярьж, бие биедээ дэмжлэг үзүүлээрэй.'),
  PersonalityType(
      'ENFP', 'Нээлт хийгч', 'NF', 'Шинэ сэдэв, хамтын бүтээл туршиж үзээрэй.'),
  PersonalityType('ISTJ', 'Төлөвлөгч', 'SJ',
      'Алхамчилсан дасгал, тодорхой хугацаа ашиглаж үзээрэй.'),
  PersonalityType('ISFJ', 'Халамжлагч', 'SJ',
      'Тайван орчинд бодит жишээгээр хамтран сураарай.'),
  PersonalityType('ESTJ', 'Удирдан зохион байгуулагч', 'SJ',
      'Үүрэг, хуваарь, үр дүнгээ хамтдаа тохироорой.'),
  PersonalityType('ESFJ', 'Холбогч', 'SJ',
      'Хамтын дасгал, тогтмол санал хүсэлт туршаарай.'),
  PersonalityType('ISTP', 'Туршигч', 'SP',
      'Хэрэглэж үзэнгээ асуудлыг жижиг алхмаар шийдээрэй.'),
  PersonalityType(
      'ISFP', 'Бүтээлч', 'SP', 'Өөрийн сонгосон бодит бүтээл дээр туршаарай.'),
  PersonalityType('ESTP', 'Үйлдэгч', 'SP',
      'Богино, идэвхтэй дасгал болон бодит сорил туршаарай.'),
  PersonalityType('ESFP', 'Эрч хүчтэй оролцогч', 'SP',
      'Хамтын идэвхтэй дасгалаар суралцаж үзээрэй.'),
];

PersonalityType? findPersonality(String? code) {
  for (final type in personalityTypes) {
    if (type.code == code) return type;
  }
  return null;
}
