# TSU RunBlox

แอปพลิเคชันเกมวิ่งสะสมแต้มสำหรับนิสิตมหาวิทยาลัยทักษิณ วิทยาเขตพัทลุง — เดิน/วิ่งเก็บก้าว ผ่านฐานกิจกรรมทั้ง 5 จุด ตอบคำถามประจำคณะ แลกของรางวัลด้วยแต้ม และไต่ขึ้นอันดับ พัฒนาด้วย **Flutter** รองรับ Android, iOS, Web, Windows, macOS และ Linux

## ฟีเจอร์หลัก

- **Onboarding** — หน้าเริ่มต้นธีมสว่าง, เข้าสู่ระบบด้วยรหัสนิสิต 10 หลัก หรือ Guest Mode, สร้างอวาตาร์ Voxel (5 ชุด), ตั้งเป้าหมายรายวัน (2,000 / 5,000 / 8,000 ก้าว) และหน้า Tutorial 3 ขั้นตอน
- **แผนที่วิทยาเขต** — แผนที่วาดด้วย CustomPainter พร้อมหมุดฐานกิจกรรม 5 จุด (ล็อก/พร้อมทำ/ผ่านแล้ว), ตัวละครนักวิ่งเคลื่อนตามแคลอรีสะสม, ปุ่ม START/PAUSE และแถบความคืบหน้าเป้าหมายวันนี้
- **แบบทดสอบประจำฐาน** — ปลดล็อกเมื่อเผาผลาญแคลอรีสะสมถึงเกณฑ์ (30 / 100 / 180 / 280 / 400 kcal) รับแต้ม 50 / 50 / 100 / 100 / 150 PTS
- **เส้นทางกิจกรรม** — ไทม์ไลน์ฐานทั้ง 5 พร้อมสถานะและรางวัลเส้นทาง +100 PTS เมื่อผ่านครบ
- **อันดับ & เหรียญตรา** — อันดับคณะ/สาขา/กลุ่มเพื่อน (รวมผู้เล่นปัจจุบัน) และเหรียญความสำเร็จ 6 แบบ (+25 PTS ต่อเหรียญ)
- **ร้านค้าแลกรางวัล** — แลกของรางวัล 4 รายการด้วยแต้ม รับคูปองพร้อม QR/บาร์โค้ดจำลอง และดูคูปองย้อนหลังได้
- **โปรไฟล์ & ความปลอดภัย** — สถิติรวม, สถานะการตรวจ GPS, สวิตช์แจ้งเตือนแคลอรี/แชร์อันดับ/ข้อความฉุกเฉิน, ลิงก์ร้านค้า/Tutorial/About และออกจากระบบ
- **บันทึกอัตโนมัติ** — เก็บโปรไฟล์และความคืบหน้าในเครื่องด้วย `SharedPreferences`

## ค่าความสมดุลของเกม

| รายการ | ค่า |
| --- | --- |
| 1 ก้าว | 0.05 kcal · 0.72 เมตร |
| แต้มจากก้าว | 20 ก้าว = 1 PTS |
| เป้าหมายรายวัน | 100 / 250 / 400 kcal (2,000 / 5,000 / 8,000 ก้าว) |
| โบนัสครบเป้าหมายวันนี้ | +50 PTS (ต่อเนื่องนับ streak) |
| โบนัสต้อนรับครั้งแรก | +100 PTS |
| รางวัลเส้นทางครบ 5 ฐาน | +100 PTS |
| คูปอง | อายุ 30 วัน นับจากวันที่แลก |

## โครงสร้างโค้ด

```
assets/
  config/app_config.json   # เนื้อหาเกมทั้งหมด (คณะ, ฐาน, คำถาม, ร้านค้า, เหรียญ, อันดับ)
  images/                  # ภาพวิทยาเขตและตรามหาวิทยาลัย
lib/
  main.dart                # MaterialApp + ธีม
  models/app_config.dart   # ตัวแบบ config (อ่านแบบ tolerant)
  services/
    config_service.dart    # โหลด/แคช app_config.json
    game_store.dart        # สถานะเกมทั้งหมด (ChangeNotifier) + ลอจิกแต้ม/ฐาน/รางวัล/คูปอง
  pages/
    splash_screen.dart  welcome_screen.dart  login_screen.dart
    character_setup_screen.dart  tutorial_screen.dart  home_shell.dart
    map_screen.dart  quiz_sheet.dart  route_screen.dart
    leaderboard_screen.dart  shop_screen.dart  profile_screen.dart
  widgets/                 # ปุ่ม/การ์ด/แผนที่/อวาตาร์/คูปอง/โลโก้ ฯลฯ
  utils/app_colors.dart    # ชุดสีกลางคืน/กลางวัน/สถานะ
test/
  game_store_test.dart     # ทดสอบ config และลอจิกเกม
  widget_test.dart         # ทดสอบ flow onboarding → tabs และการแลกรางวัล
```

## การทำงาน

```powershell
# ต้องเปิด Developer Mode ของ Windows ก่อน build เดสก์ท็อป (plugin ใช้ symlink)
& "D:\flutter_sdk\flutter\bin\flutter.bat" pub get

& "D:\flutter_sdk\flutter\bin\flutter.bat" run -d chrome      # เว็บ
& "D:\flutter_sdk\flutter\bin\flutter.bat" run -d windows     # เดสก์ท็อป
& "D:\flutter_sdk\flutter\bin\flutter.bat" run                # อุปกรณ์ Android/iOS ที่เชื่อมต่อ

& "D:\flutter_sdk\flutter\bin\flutter.bat" analyze
& "D:\flutter_sdk\flutter\bin\flutter.bat" test
& "D:\flutter_sdk\flutter\bin\flutter.bat" build web
```

## Deploy ขึ้น GitHub Pages

เว็บไซต์: <https://puwadonsri.github.io/tsu-runblox/>

ทุกครั้งที่ push ขึ้น branch `main` (หรือสั่ง Run workflow ในแท็บ Actions) ไฟล์ `.github/workflows/pages.yml` จะทำงานอัตโนมัติ:

1. ติดตั้ง Flutter 3.47.2 (`subosito/flutter-action`)
2. `flutter pub get` → `flutter analyze` → `flutter test` (ถ้าเทสไม่ผ่านจะไม่ deploy)
3. `flutter build web --release --base-href "/<ชื่อ repo>/"` — ตั้ง base href ตามชื่อ repo อัตโนมัติ จึงเปลี่ยนชื่อ repo ได้โดยไม่ต้องแก้โค้ด
4. อัปโหลด `build/web` เป็น artifact แล้ว deploy ผ่าน GitHub Pages (Settings → Pages → Source ต้องเป็น **GitHub Actions**)

build เว็บเองในเครื่อง:

```powershell
& "D:\flutter_sdk\flutter\bin\flutter.bat" build web --release --base-href "/tsu-runblox/"
```

## หมายเหตุ

- **ระยะทางจริงด้วย GPS** (`lib/services/location_service.dart`): กด START RUN แล้วแอปขอสิทธิ์ตำแหน่ง วัดระยะระหว่างจุด GPS (haversine) แปลงเป็นก้าว (1 ก้าว = 0.72 ม.) แล้วคำนวณแคลอรี/แต้มตามปกติ ตัวกรอง: ความแม่นยำเกิน 30 ม. ไม่นับ, ความเร็วเกิน 20 กม./ชม. ไม่นับ, ขยับน้อยกว่า 3 ม. ถือเป็นสัญญาณสั่น, ตำแหน่งจากแอปจำลอง (`isMocked`, Android) ไม่นับ
- **โหมดจำลอง (DEMO)**: ปุ่มเล็กใต้ START RUN ใช้ตัวนับก้าวสุ่ม (7–11 ก้าวทุก 600 มิลลิวินาที) สำหรับทดสอบเกมโดยไม่ต้องเดินจริง; เทสต์อัตโนมัติก็ใช้โหมดนี้
- ยังไม่ได้ทำ: ตรวจว่าอยู่ในพื้นที่มหาวิทยาลัย (geofence), วัดต่อเมื่อปิดหน้าจอ/แอปอยู่เบื้องหลัง, Health API และระบบหลังบ้านจริง; QR บนคูปองสร้างจากรหัสแบบ deterministic เพื่อการสาธิต
- แก้ไขเนื้อหาเกมทั้งหมดได้ที่ `assets/config/app_config.json` โดยไม่ต้องแก้โค้ด
- ข้อมูลผู้ใช้เก็บในเครื่องเท่านั้น ออกจากระบบแล้วเข้าด้วยรหัสนิสิตเดิมจะได้แต้ม/คูปองคืน แต่ถ้าเปลี่ยนรหัสนิสิตหรือเข้าเป็น Guest ความคืบหน้าจะเริ่มใหม่
- Calorie Alert: เมื่อเปิดสวิตช์ จะมี toast ทุก 25 kcal ของวันนี้ พร้อมเทียบกับข้าวผัด (400 kcal/จาน) และแถบความคืบหน้าเป้าหมาย; toast ที่เกิดพร้อมกันจะเข้าคิวแสดงทีละอัน
- Quiz จับเวลา 12 นาที หมดเวลาแล้วจะล็อกคำตอบและต้องกด "ลองใหม่"
- Anti-Spoofing, Share และ Safety Alert เป็นเพียงตัวอย่างหน้าจอ (ติดป้าย DEMO) ยังไม่ทำงานจริง
