# SkillMate V3.3 — Personality Lab

V3.2 Full Clean ZIP дээр хийсэн нэмэлт. Хуучин төслийн файлуудыг солихгүйгээр тусдаа хавтаст задлан ажиллуулж болно. V3.2 дээр түүнээс хойш хийсэн өөрчлөлтүүд энэ ZIP-д ороогүй.

## Ажиллуулах
`flutter pub get` → `dart format lib test` → `flutter analyze` → `flutter test test/personality_test.dart` → `flutter run -d chrome`.

Нүүр → Personality Lab, эсвэл Профайл → Personality Lab. Профайл засах хэсгээс сонгосон төрөл нь түр хадгалагдах бөгөөд профайлын Хадгалах товчоор серверт бичигдэнэ. Personality Lab-ийг шууд нээвэл баталгаажуулах товч серверт хадгална. MBTI харуулах тохиргоо хуучнаараа. Тестийн хариулт, оноог серверт бичихгүй. Swipe preference нь төхөөрөмж дээр хэрэглэгч тус бүрээр хадгалагдана.

MBTI-д зориулж шинэ SQL шаардахгүй. Бусад модульд supabase/additions.sql ашиглана. Хуучин v3_ хүснэгтүүд байгаа бол нэрийг өгөгдөл устгахгүйгээр солих migration багтсан. URL launcher dependency-г шууд нэмсэн.

## Эх сурвалж
- https://www.myersbriggs.org/my-mbti-personality-type/the-mbti-preferences/
- https://www.myersbriggs.org/my-mbti-personality-type/myers-briggs-overview/
- https://www.myersbriggs.org/my-mbti-personality-type/take-the-mbti-instrument/home.htm

Асуултууд SkillMate-д зориулж шинээр бичсэн; албан ёсны MBTI instrument биш. Хариултын хувь нь зохиогчийн шугаман тооцоо, баталгаажсан хэмжилт биш. Үр дүнг хэрэглэгч өөрөө баталгаажуулна. Бүх төрлийг адил үнэ цэнтэй гэж үзнэ. Төрлөөр чадвар, найдвартай байдал, амжилтыг дүгнэхгүй.

Flutter SDK энэ бэлтгэлийн орчинд байхгүй тул build болон Flutter unit test-ийг ажиллуулаагүй. Figma-ийн пикселийн тулгалт хийгдээгүй.
