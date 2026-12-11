---
description: >-
  Pisz lub recenzuj dokumenty techniczne oparte na faktach: pliki README,
  specyfikacje projektowe, notatki badawcze i instrukcje operacyjne. Używaj do
  tworzenia lub recenzowania dokumentów, nie do zwykłej rozmowy, tekstów
  interfejsu ani instrukcji dla agentów.
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - docs
sidebar:
  label: /docs
title: /docs
type: skill
---
![Diagram umiejętności /docs](/diagrams/skills/docs.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/docs.excalidraw)

Pisząc tekst w zakresie zadania, przeczytaj [adaptację Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#writing).

Pisz dokumenty, które czytelnicy mogą zrozumieć, zweryfikować i wykorzystać.

## Wczytaj wskazówki [#load-guidance]

1. Najpierw przeczytaj [zasady zgodności z mechanizmem](https://github.com/malinskibeniamin/skills/blob/main/shared/FLIGHTRULES-COMPATIBILITY.md).
2. Przeczytaj całą [umiejętność docs z przypiętej wersji upstream](https://github.com/malinskibeniamin/skills/blob/main/vendor/flightrules/skills/docs/SKILL.md).
3. Stosuj zasady zgodności wszędzie tam, gdzie różnią się od upstream. Przeczytaj
   [zasady komunikacji](https://github.com/malinskibeniamin/skills/blob/main/shared/communication.md), aby zachować strukturę pierwszej lektury i intencję autora.

Pracując nad witryną dokumentacji biblioteki lub używając `/matt-perfect-docs`, przeczytaj [Perfect Docs](https://github.com/malinskibeniamin/skills/blob/main/vendor/mattpocock/upstream/skills/in-progress/perfect-docs/SKILL.md) w przypiętej wersji. Wybierz cel czytelnika: uruchomienie pierwszego przykładu, poznanie pojęcia, wykonanie zadania albo sprawdzenie API. Każdy fakt opisz w jednym miejscu. Zmienione szybkie starty sprawdź w czystym projekcie używającym biblioteki, nazwy API porównaj z publicznymi eksportami, a przy przenoszeniu adresów sprawdź przekierowania. Korzystaj z istniejących sekcji i kontroli; nie zamieniaj lokalnej zmiany w migrację witryny.

## Pisz lub recenzuj [#write-or-review]

1. Określ odbiorców, żądany dokument, materiały źródłowe i punkt końcowy. Wykorzystaj
   istniejącą ścieżkę, szablon i terminologię. Prośby wyłącznie o recenzję prowadzą do wniosków, nie zmian.
2. Zacznij od rezultatu istotnego dla czytelnika. Rozróżniaj obecne działanie, propozycje,
   szacunki i niewiadome. Podawaj źródła twierdzeń liczbowych i powtarzalne polecenia dla deklarowanych wyników.
3. Zachowaj intencję autora oraz dokładny kod, polecenia, identyfikatory, cytowane błędy i fakty.
   Upraszczaj tekst bez usuwania istotnych zastrzeżeń. Przedstawiaj ważne struktury na diagramach
   w formacie obsługiwanym przez repozytorium; oznaczaj proponowane ścieżki jako propozycje.
4. Zweryfikuj każde zmienione twierdzenie względem źródła. Uruchom kontrole dokumentów i linków w repozytorium;
   jeśli nie ma narzędzia do kontroli, sprawdź za pomocą narzędzia zmienione wewnętrzne linki do plików
   i powiązane odsyłacze. Sprawdzaj fragmenty, gdy jest to obsługiwane. Nigdy nie twierdź, że niewykonane polecenia zakończyły się powodzeniem.
5. Podaj wynik, zaobserwowaną weryfikację i nierozstrzygnięte braki w dowodach. Przestrzegaj
   żądanego punktu końcowego; ta umiejętność nie upoważnia do niezwiązanego publikowania ani konfiguracji.

Dla publicznego API TypeScript, jego JSDoc, wykonywalnych przykładów i odsyłaczy wczytaj [wskazówki JSDoc](https://github.com/malinskibeniamin/skills/blob/main/t3code-skills/jsdocs/SKILL.md). Ogólna dokumentacja techniczna pozostaje tutaj.
