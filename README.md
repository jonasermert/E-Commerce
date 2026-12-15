# E-Commerce

Eine englischsprachige Flutter-Demo mit Produktkatalog, Kategorien, Warenkorb und Beispielprofilen.
Die App verwendet die [Fake Store API](https://fakestoreapi.com/). Es werden keine Bestellungen oder Zahlungen ausgelöst.

## Downloads für v1.0.0

| Plattform | Paket | Nutzung |
| --- | --- | --- |
| Android | [Test-APK](https://github.com/jonasermert/E-Commerce/releases/download/v1.0.0/E-Commerce-v1.0.0-demo.apk) | Auf einem Android-Gerät öffnen und installieren |
| Web | [Web-ZIP](https://github.com/jonasermert/E-Commerce/releases/download/v1.0.0/E-Commerce-v1.0.0-web.zip) | Entpacken und über einen HTTP-Server bereitstellen |

Die [Versionshinweise](https://github.com/jonasermert/E-Commerce/releases/tag/v1.0.0) enthalten die Prüfsummen beider Pakete.
Das Repository enthält außerdem das iOS-Projekt. Dieser Release liefert kein signiertes iOS-Paket.

### Android

Die APK nutzt die separate Paket-ID `de.jonasermert.ecommerce.demo` und kann neben der Entwicklungsfassung installiert werden.
Sie wurde im Release-Modus gebaut und mit dem temporären Debug-Schlüssel des CI-Runners signiert.
Bei einem Schlüsselwechsel kann eine Neuinstallation erforderlich sein. Eine Deinstallation löscht den lokalen Warenkorb.

### Web

Öffne im entpackten Ordner mit der Datei `index.html` ein Terminal und starte den lokalen Server.

```bash
python3 -m http.server 8080 --bind 127.0.0.1
```

Rufe anschließend [localhost:8080](http://localhost:8080) auf. Der Web-Build erwartet das Stammverzeichnis des Servers.

## Demo ausprobieren

1. Wähle unter **Home** eine Kategorie aus und öffne ein Produkt.
2. Stelle die Menge ein und tippe auf **Add to Cart**. Die Auswahl wird lokal gespeichert.
3. Ändere unter **Cart** die Menge oder lösche ein Produkt.
4. Öffne unter **Users** eines der Beispielprofile.

Für Produkte, Bilder und Profile ist eine Internetverbindung erforderlich. Der Warenkorb speichert Produkt-IDs und Mengen.
Die App lädt die Artikeldaten beim Start erneut. Nicht mehr verfügbare Produkte blendet sie aus.

## Entwicklung

Für die CI sind Flutter 3.47.7 und JDK 17 konfiguriert.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Die Release-Pakete lassen sich unter macOS oder Linux mit den folgenden Befehlen bauen.

```bash
flutter build web --release
ORG_GRADLE_PROJECT_ecommerceDemo=true flutter build apk --release
```

Weitere Details stehen im [Changelog](CHANGELOG.md) und im [GitHub-Actions-Workflow](.github/workflows/flutter.yml).
