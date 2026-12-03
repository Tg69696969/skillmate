# SkillMate V3.2 — Swipe & Vibe / Flutter

Figma V3.1 болон өмнө төлөвлөсөн Swipe & Vibe чиглэлд тулгуурласан Flutter шинэчлэл. Нэг үндсэн Flutter project: `skillmate/`.

## 1. Windows / Chrome дээр ажиллуулах

ZIP-г хуучин төслөөс тусдаа газар задлаад `skillmate` хавтсыг VS Code дээр Open Folder хийнэ. Terminal нь `pubspec.yaml` байгаа хавтас дээр байх ёстой.

```powershell
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run -d chrome
```

Хуучин ажиллаж байсан төслийн `lib/config.dart` дахь **publishable** key болон URL хадгалагдсан. Service-role/secret key-ийг клиентэд оруулж болохгүй. Хүсвэл өөрийн URL/key-г `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` гэж өгч ажиллуулна.

## 2. Шинэ модуль идэвхжүүлэх

Нэвтрэх, хуучин профайл, matching, хүсэлт, чат, swipe үндсэн schema дээрээ ажиллана. Feed, portfolio, room, session, badge/XP, media upload-д нэмэлт schema хэрэгтэй.

1. Supabase Dashboard → одоогийн project → SQL Editor → New query.
2. `supabase/additions.sql` файлын агуулгыг оруул. Эхлээд database-аа нөөцөлж тестийн орчинд шалгана. Хуучин 9 v3_ хүснэгт байвал өгөгдлийг нь хадгалан нэр солино; байхгүй бол шинээр үүсгэнэ. Хэсэгчилсэн эсвэл нэр давхардсан schema байвал бүх transaction буцна. Нэг удаа ажиллуулна.
3. Run. Энэ нь нэмэлт хүснэгт/функц/бодлого үүсгэнэ. **Хуучин `schema.sql`-ийг дахин ажиллуулахгүй.**
4. Flutter app-аа restart хийнэ.

Media storage public: зураг, видео нийтэд URL-аар нээгдэж болно. Нууц медиа оруулахгүй. Image ≤5 MB client limit, video ≤20 MB; bucket ≤20 MB. MP4/WEBM тоглуулах боломж нь төхөөрөмж, codec, CORS болон Flutter plugin-оос хамаарна. Хаяг оруулах үед HTTPS шаардлагатай. Upload нь нийтлэхээс өмнө хийгддэг; цуцалсан/устгасан нийтлэлийн хадгалалтын файлыг storage дээр цэвэрлэх нэмэлт хэрэгжилт шаардлагатай.

## 3. Хийсэн ажил
- Login/register шинэ editorial hero, Manrope, violet/lime, responsive layout.
- Bento dashboard, 5 tab navigation, animated routes, swipe/MBTI choice, existing match reveal.
- Profile, avatar upload, portfolio, photo/video feed, like/comment/save.
- Skill Rooms үүсгэх, нэгдэх, энгийн мессеж (refresh), calendar, accepted request-д суурилсан session booking, guest approval, хоёр талын completion, session review.
- XP = 100 × хоёр тал баталсан дууссан уулзалтын тоо; level thresholds, 1/5/50 session badge, local date streak. Skill Tree нь төлөвлөгөө; баталгаажсан milestone progress хараахан байхгүй.
- Theme mode болон accent preference төхөөрөмж дээр хадгалагдана; swipe тусдаа dark identity-тай.
- Notification center нь одоогоор ирсэн pending requests. Push notification, review aggregate, MBTI matching persisted preferences, custom cover upload, camera, video/voice calls, audio chat, full milestone workflow, group moderation, full Figma animation library хэрэгжээгүй.

## 4. Төслийн зохион байгуулалт
- `lib/screens/` : өмнөх auth, matching, requests, profile, chat, swipe
- `lib/features/` : шинэ dashboard, posts, rooms, sessions, growth, appearance, media, data
- `lib/ui/` : reusable UI components, editorial graphics
- `lib/data.dart`, `models.dart`, `matching.dart` : өмнөх өгөгдөл болон алгоритм
- `supabase/schema.sql` : эх схем (хадгалсан)
- `supabase/additions.sql` : нэмэлт migration (ажиллуулаагүй)
- `test/matching_test.dart` : өмнөх тест (хадгалсан)

## 5. Шалгалтын статус
Flutter/Dart SDK энэ боловсруулах орчинд байхгүй. Compile, analyze, test, runtime болон SQL migration бодитоор ажиллуулж баталгаажуулаагүй. Source delimiter / relative import, ZIP integrity болон бүтэц шалгасан. `flutter pub get` шинэ dependency-г resolve хийнэ. Figma MCP лимитээс болж одоогийн дизайныг дахин screenshot-аар тулгаж шалгаагүй, өмнөх баталгаажуулсан дизайны бүтэц, өнгө, UI шийдлийг ашигласан. Pixel-perfect гэж үзэхгүй.
