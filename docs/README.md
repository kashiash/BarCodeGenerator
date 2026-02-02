# BarCodeGenerator

Aplikacja iOS/macOS (SwiftUI) do **automatycznego generowania unikalnych kodów kreskowych** w zadanym interwale.

## Co robi aplikacja

- **Generuje kod kreskowy co N sekund** – każdy kod jest unikalny, bo zawiera aktualną datę i czas z dokładnością do **1/1000 sekundy** (milisekundy).
- **Payload** to sama liczba: `yyyyMMddHHmmssSSS` (bez separatorów), np. `20250202143045123` (rok, miesiąc, dzień, godzina, minuta, sekunda, 3 cyfry ms).
- **Typ kodu** wybierasz w menu:
  - **Code 128** – kod 1D (paski),
  - **QR Code** – kod 2D (kwadrat),
  - **Aztec** – kod 2D (kwadrat, inny układ niż QR).
- **Interwał** ustawiasz suwakiem (skokowo): **0,2 s**, **0,5 s**, **1 s**, **5 s**, **10 s**. Kropka suwaka jest w osobnym kolorze (pomarańczowa).
- **Obraz kodu** jest rysowany **prawie na pełną szerokość ekranu** (minimalny margines), żeby kod był jak największy i czytelny. Po obrocie urządzenia rozmiar dostosowuje się do nowej orientacji.

## Technologie

- **SwiftUI**, **Combine** (timer),
- **Core Image** (`CIFilter`) – Code 128, QR Code, Aztec,
- Generowany obraz ma białą strefę spokoju (quiet zone) i jest skalowany z zachowaniem ostrych krawędzi (nearest-neighbor).

## Uruchomienie

1. Otwórz `BarCodeGenerator.xcodeproj` w Xcode.
2. Wybierz symulator lub urządzenie i uruchom (⌘R).

Po uruchomieniu od razu zaczyna się generowanie kodów; interwał i typ kodu możesz zmieniać w trakcie działania.
