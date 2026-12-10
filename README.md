# Аяыг таа | Guess the Tune

F.ITM309 — Мобайл технологи, сэдэв №22. Flutter/Dart болон Firebase ашиглан хөгжүүлсэн Монгол хэл дээрх дуу таах тоглоом. Хэрэглэгч уран бүтээлч эсвэл ангилал сонгон ая сонсож, дууг тааж оноо цуглуулна.

## Үндсэн боломжууд

- Firebase Authentication: бүртгүүлэх, нэвтрэх, нууц үг сэргээх, гарах.
- Firestore-оос дуу, уран бүтээлч, ангиллын өгөгдөл унших; хайлт, олон сонголт.
- **Quick Play** — 5 түвшин, 4 хариултын сонголт (хангалттай ялгаатай дуу байгаа үед), хугацаатай оноо.
- **Six Clues** — 6 урттай сэжүүр, нэрээр хайж таах, нээгдсэн аяыг дахин сонсох.
- Round: 3, 5, 7, 10, 15, 20 эсвэл бүх дуу; сангаас давхардалгүй санамсаргүй сонгоно. Хүрэлцэхгүй сонголт идэвхгүй.
- Чансаа (Leaderboard), профайл, тоглолтын түүх, үр дүн хадгалах.
- Нэгдсэн харанхуй UI, ягаан–улбар шар gradient, аудионы тойрог хэмжигч.

Daily Challenge болон олон тоглогчийн шууд өрсөлдөөн нь энэ хувилбарын хамрах хүрээнд ороогүй.

## Тоглоомын дүрэм

### Quick Play — Хурдан хариулт

| Түвшин | Ая сонсох | Хариулах |
|---|---:|---:|
| 1 | 16 сек | 10 сек |
| 2 | 12 сек | 10 сек |
| 3 | 8 сек | 10 сек |
| 4 | 5 сек | 10 сек |
| 5 | 3 сек | 10 сек |

Ая бүрэн дуусаж зогссоны дараа хариулах тоолуур эхэлнэ. Зөв таавал `floor((10000 - elapsedMs) / 10)` оноо (0–1000), буруу эсвэл хугацаа дуусвал 0. Нэг дууны хариуг нэг удаа баталгаажуулна. Аудио алдаа гарвал дахин ачаалах боломжтой.

### Six Clues — Зургаан сэжүүр

| Сэжүүр | Аяны урт | Зөв хариултын оноо |
|---|---:|---:|
| 1 | 1 сек | 1000 |
| 2 | 3 сек | 800 |
| 3 | 5 сек | 600 |
| 4 | 8 сек | 400 |
| 5 | 12 сек | 200 |
| 6 | 16 сек | 100 |

Аяыг ижил эхлэлээс сунгаж сонсоно. Буруу таах эсвэл илүү сонсох үед дараагийн сэжүүр нээгдэнэ. Нээгдсэн сэжүүрийг дахин сонсоход оноо хасахгүй. Эцсийн сэжүүрт таахгүй бол 0 оноо. Тоглолт дуусахад үр дүн хадгалах хүсэлт илгээнэ.

## Технологи ба архитектур

| Хэсэг | Технологи |
|---|---|
| UI | Flutter, Dart, Material 3 |
| Нэвтрэлт | Firebase Authentication |
| NoSQL өгөгдөл | Cloud Firestore |
| Аудио | just_audio, Firebase Storage/HTTPS эсвэл локал asset |
| Загвар | Figma |
| Хувилбарын удирдлага | Git, GitHub |

```mermaid
flowchart LR
  U[Тоглогч] --> UI[Flutter UI]
  UI --> Q[Quick Play / Six Clues логик]
  UI --> A[AuthService]
  UI --> C[MemberOneCatalog]
  Q --> AU[AudioService]
  Q --> S[ScoreService]
  A --> FA[Firebase Auth]
  C --> F[(Cloud Firestore)]
  S --> F
  AU --> ST[Storage / HTTPS / assets]
```

### Өгөгдлийн сан (Firestore)

| Collection | Үндсэн талбар |
|---|---|
| `users` | `userId`, `username`, `email`, `profileImage`, `createdAt` |
| `artists` | `artistId`, `name`, `imageUrl` |
| `categories` | `categoryId`, `name` |
| `songs` | `songId`, `title`, `artistId`, `artistName`, `categoryId`, `audioUrl`, `clipStartMs`, `durationMs`, `imageUrl` |
| `scores` | `userId`, `username`, `mode`, `score`, `rounds`, `level`, `correctCount`, `songCount`, `details`, `createdAt` |

Дууны баримт `artistId`, `categoryId`-аар лавлах collection-той логик холбоотой. Онооны баримт `userId`-аар хэрэглэгчтэй холбогдоно. Firestore нь relational JOIN ашигладаггүй; каталогийн сервис өгөгдлийг клиент талд нэгтгэнэ. Дууны `audioUrl` заавал зөв байх бөгөөд `durationMs >= clipStartMs + 16000` нөхцөл хангана. Зарим хуучин баримтын хугацааны секундээр өгсөн талбарыг мөн дэмждэг. `rounds = 0` нь бүх дууг илэрхийлнэ; Six Clues-д `level = null`.

Security Rules нь каталогийн бичилтийг клиентэд хориглож, хэрэглэгчийн мэдээллийг тухайн UID-д хязгаарлан, онооны талбар ба хязгаарыг шалгана. Оноог клиент боддог тул хуурамч онооноос бүрэн хамгаалсан серверийн баталгаажуулалт биш. Үйлдвэрлэлийн түвшинд серверийн баталгаажуулалт нэмж хэрэгжүүлэх боломжтой.

## Төслийн бүтэц

```text
lib/
  main.dart                     # Firebase эхлүүлэх, authentication gate
  firebase_options.dart          # FlutterFire тохиргоо
  member_one/                    # Home, Quick Play, онооны логик
  logic/six_clues_engine.dart     # Six Clues дүрэм
  screens/                       # Login, Register, Six Clues, Profile, Leaderboard
  services/                      # Auth, каталог, аудио, оноо, Firestore
  theme/app_theme.dart           # Нэгдсэн UI стандарт
  widgets/artist_card.dart        # Уран бүтээлчийн карт
assets/audio/                    # Локал demo аудио
assets/images/                   # Зургийн asset
test/                           # Unit ба widget тестүүд
firestore.rules                  # Security Rules-ийн эх код
firestore.indexes.json           # Firestore индексийн тохиргоо
```

## Ажиллуулах заавар (Windows)

Шаардлага: Flutter SDK (Dart SDK-ийн `pubspec.yaml` дахь шаардлага `^3.13.4`), Git, Python шаардлагагүй, Chrome/Edge. Android ажиллуулах бол Android SDK ба төхөөрөмж/эмулятор хэрэгтэй. Firebase-ийн төслийн өгөгдөлд хандах зөвшөөрөл болон бүртгэл шаардлагатай.

```powershell
git clone https://github.com/tsogtjargal25-star/ayyg-taa.git
cd ayyg-taa
git switch develop
flutter pub get
flutter analyze
flutter test
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8090
```

Терминал ажиллаж байх үед браузераар `http://127.0.0.1:8090` нээнэ. Chrome автоматаар нээгдэх орчинд `flutter run -d chrome` ашиглаж болно. Chrome launch алдаа гарвал web-server арга ашиглана.

Android дээр:

```powershell
flutter devices
flutter run -d <device-id>
flutter build apk --release
```

`<device-id>`-г `flutter devices`-ийн бодит ID-аар солино. Android release build болон төхөөрөмжийн ажиллагааг эцэслэн баталгаажуулах шаардлагатай. APK амжилттай үүсвэл `build/app/outputs/flutter-apk/app-release.apk` байна.

### Firebase тохиргоо

Төсөл одоо `ayiig-taa-25282` Firebase төслийн тохиргоотой. Багийн гишүүн ижил backend ашиглана. Шинэ Firebase төсөл ашиглах бол эзэмшигчийн зөвшөөрлөөр `flutterfire configure` хийж, Email/Password authentication, Firestore, шаардлагатай Storage, rules/indexes-ийг тохируулна. Зөвшөөрөлгүйгээр production rules deploy хийхгүй. Service account key, нууц үг, хувийн өгөгдлийг GitHub-д commit хийхгүй.

`assets/audio/` дахь synthetic demo WAV файлуудыг туршилтад ашиглаж болно. Нэгдсэн branch-д бусад branch-ийн MP3 файлууд автоматаар ороогүй. Firebase дахь `audioUrl`-д тохирох, ашиглах эрхтэй аудио л хэрэглэнэ; лицензгүй хөгжим, зураг нийтлэхгүй.

## Тестийн үр дүн

| Шалгалт | Баталгаажсан үр дүн |
|---|---|
| `flutter analyze` (анхны нэгтгэлийн дараах шалгалт) | No issues found |
| `flutter test` (анхны нэгтгэлийн дараах шалгалт) | 33/33 тест амжилттай |
| Quick Play аудио (хэрэглэгчийн дараагийн бодит тест) | 16, 12, 8, 5, 3 сек — 5/5 зөв |
| Нэгдсэн UI | Хэрэглэгч ажиллагаа хэвийн гэж мэдээлсэн |
| Six Clues-ийн бодит сэжүүр бүр, Firestore хадгалалт, Leaderboard, Profile | Эцсийн бодит тестийн үр дүнг тэмдэглэх |
| Android build/device | Баталгаажуулах |

Дээрх автомат тестийн тоо нь UI шинэчлэлийн өмнөх баталгаатай үр дүн. Эцсийн хувилбар дээр `flutter analyze`, `flutter test`-ийг дахин ажиллуулж үр дүнг шинэчилнэ.

## Багийн хуваарилалт

- 1-р гишүүн: Home, Quick Play, аудио/хугацааны логик, UI нэгтгэл.
- 2-р гишүүн: Firebase Authentication, Firestore, Six Clues, Leaderboard, Profile.
- Хамтын ажил: интеграц, тест, Figma, хамгаалалтын материал.

Хөгжүүлэлтийн салбар: `feature/firebase-integration`; нэгдсэн салбар: `develop`. `main` руу шилжүүлэхээс өмнө багийн хоёр гишүүн эцсийн туршилт хийнэ.

## Дизайн ба судалгааны эх сурвалж

- [Figma — FINAL · Flutter UI](https://www.figma.com/design/fF0IMzqHLpzgeX0acQdwkJ?node-id=21-110)
- [GitHub — develop](https://github.com/tsogtjargal25-star/ayyg-taa/tree/develop)
- [Flutter документаци](https://docs.flutter.dev/)
- [Firebase for Flutter](https://firebase.google.com/docs/flutter)
- [Firestore data model](https://firebase.google.com/docs/firestore/data-model)
- [just_audio](https://pub.dev/packages/just_audio)
- [SongPop — Google Play](https://play.google.com/store/apps/details?id=com.freshplanet.games.SongPop3)
- [Songlio](https://songl.io/)
- [DuuTaa — Монгол дуу таах тоглоом](https://duutaa.com/)
- F.ITM309 «Бие даалтын ажил» удирдамж, сэдэв №22.

Судалгааны эх сурвалжийг 2026-12-11-нд шалгасан. SongPop нь хурдтай хөгжмийн асуулт, Songlio нь богино клиптэй хөгжмийн таавар, DuuTaa нь Монгол дууны тааврын жишээ. Манай төслийн онцлог нь түвшин ба round сонголт, хоёр өөр онооны механизм, Монгол интерфэйс, Firebase дээрх түүх, чансааг нэг дор хэрэгжүүлсэн явдал юм.
