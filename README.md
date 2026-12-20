# Ticket Booking App

App Flutter ah oo loogu talagalay raadinta iyo dalbashada tigidhada safarka: Flights, Train, Buses, iyo Cars.

## Astaamaha

- **Bottom Navigation Bar:** U kala guur Home, My Tickets, iyo Profile iyadoo xaaladda shaashaduhu (state) sii jirto.
- **Raadin ku salaysan qaybta:** Dooro Flights, Train, Buses, ama Cars si goobta raadinta iyo natiijooyinku ula jaanqaadaan.
- **Bogag safar oo gaar ah:** Flights, Train, Buses, iyo Cars waxay leeyihiin From/To ama pick-up/drop-off, beddelidda goobaha, date picker, validation, iyo natiijooyin tusaale ah.
- **Meelaha safarka iyo booking:** Fiiri meelaha caanka ah sida Dubai iyo Istanbul, fur liiska See All, kadibna Book Now ku dar tigidh.
- **My Tickets:** Arag tigidhada la dalbaday, taariikhaha, qiimaha, iyo tixraaca booking-ka; safarka maanta si sax ah ayuu ugu muuqdaa Upcoming, cilad stream-kana dib ayaa loo tijaabin karaa.
- **Astaanta app-ka:** Logo ticket ah oo vector ahaan Flutter loogu sameeyay, mana u baahna sawirro dibadda ah.
- **Drawer iyo ogeysiisyo:** Ka fur menu-ga dhinaca bidix ama eeg ogeysiisyada.
- **Profile iyo dejimaha:** Eeg xogta Muna, tirada bookings-ka, iyo doorbidyada ogeysiisyada.

## Teknoolojiyada

- Flutter iyo Dart
- VS Code
- Git iyo GitHub

## Firebase

Mashruucan waxaa FlutterFire loogu xidhay Firebase project-ka
`booking-flight-9e090` ee Web, Android, iyo iOS. Faylka
`lib/firebase_options.dart` iyo `android/app/google-services.json` waa
qaabeynta client-ka ee Firebase; API keys-koodu waa aqoonsiyo client-side ah,
mana aha service-account private keys. Adeegso Firebase Auth iyo Firestore
security rules si aad xogta u ilaaliso.

Si aad u dhamaystirto dejinta Firebase:

1. Firebase Console-ka ka daar **Authentication → Email/Password**.
2. Hubi in Cloud Firestore database-ka `(default)` uu jiro; waxaa loo sameeyay
   mashruucan markii rules-ka la daabacay.
3. Hubi in FlutterFire CLI rakiban yahay, kadibna dib u samee config haddii app IDs la beddelo:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=booking-flight-9e090 --platforms=web,android,ios
   ```

4. Ku daabac Firestore security rules-ka mashruuca:

   ```bash
   firebase deploy --only firestore:rules --project booking-flight-9e090
   ```

Rules-ku waxay akhris/qoris u oggolaanayaan oo keliya qofka leh user ID-ga
iyo tickets-ka ku jira `users/{uid}/tickets`. Waligaa ha ku darin GitHub
service-account JSON, private keys, ama Android signing credentials.

## Sida loo bilaabo

### Shuruudaha

- Flutter SDK
- Chrome (haddii aad ku tijaabinayso web-ka)

### Soo dejinta mashruuca

Ku beddel `USERNAME` iyo `REPOSITORY` magacaaga GitHub iyo repo-gaaga:

```bash
git clone https://github.com/USERNAME/REPOSITORY.git
cd projectexam
flutter pub get
```

### Ku socodsiinta Chrome

```bash
flutter run -d chrome
```

### Tijaabooyinka

```bash
flutter analyze
flutter test
```
