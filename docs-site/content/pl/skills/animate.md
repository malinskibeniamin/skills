---
description: >-
  Twórz, oceniaj lub planuj animacje interfejsów WWW: przejścia, krzywe tempa, sprężyny,
  choreografię, kaskady i zmiany widoków. Naprawiaj przeskoki, ponowne uruchamianie animacji i
  ignorowanie interakcji podczas ruchu. Bezpośrednią manipulację obsługuje gestures.
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - animate
sidebar:
  label: /animate
title: /animate
type: skill
---
![Diagram umiejętności /animate](/diagrams/skills/animate.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/animate.excalidraw)

Przepisy na animację powierzchni i ikon: przeczytaj [zgodność interfejsów](https://github.com/malinskibeniamin/skills/blob/main/shared/INTERFACES.md#better-ui), a potem [better-ui](https://github.com/malinskibeniamin/skills/blob/main/jakubkrehel-skills/better-ui/SKILL.md). Stałe wartości źródła nie zastępują tokenów projektu ani natychmiastowej informacji zwrotnej.

Wybieraj ruch, który wyjaśnia zmianę stanu, nie opóźniając zadania użytkownika.
Adaptacja umiejętności Emila Kowalskiego; [źródło i wybór](https://github.com/malinskibeniamin/skills/blob/main/shared/EMIL-SKILLS-CREDITS.md).
Nagrywane prezentacje produktu korzystają ze [stosu nagrywania demo](https://github.com/malinskibeniamin/skills/blob/main/demo/RECORDING.md),
nie z animacji UI. `/demo` nadal wymaga wywołania przez użytkownika; ten odnośnik nie upoważnia do publikacji.

## Zakres działania [#endpoint]

- Tworzenie/poprawka: wdrażaj żądany ruch przez TDD i bramki dostarczania projektu.
- Przegląd: zgłoś usterki poparte dowodami; pozostaw źródła bez zmian.
- Audyt/plan/okazje: uszereguj ulepszenia lub uzasadnione dodatki; pozostaw źródła bez zmian.
  Zapisuj plany tylko na żądanie. Audyt nie rozpoczyna fali wdrożeń.

## Wybierz właściwy obszar ruchu [#choose-the-motion-lane]

Wybierz następny krok na podstawie objawu, nie samego słowa „wolno”. Sprawdź interakcję,
zanim zalecisz usunięcie ruchu, skrócenie czasu lub poprawkę wydajności.

| Prośba / zaobserwowany objaw | Lokalny właściciel |
|---|---|
| „Aplikacja działa wolno”, bo animacje każą czekać | [remove-animations](https://github.com/malinskibeniamin/skills/blob/main/remove-animations/SKILL.md) do usuwania; ten skill do dostrajania czasu zachowanych animacji |
| „Panel boczny się zacina” / widoczne zacięcia klatek | [animation-performance](https://github.com/malinskibeniamin/skills/blob/main/animation-performance/SKILL.md): zarejestruj ślad przed optymalizacją |
| „Menu przeskakuje, gdy zamykam je w trakcie otwierania” / kliknięcia są ignorowane do końca animacji | [Sprawdź przerwanie animacji](https://github.com/malinskibeniamin/skills/blob/main/animate/REFERENCE.md#interruption) według procedury zaadaptowanej z `interrupt-ui` |
| „Panel podskakuje po puszczeniu” / szybkie przesunięcie ignoruje kierunek | [gestures](https://github.com/malinskibeniamin/skills/blob/main/gestures/SKILL.md): śledzenie, puszczenie i przerwanie |
| „Dwa widoki kolidują podczas zmiany rozmiaru karty” | [Choreografia](https://github.com/malinskibeniamin/skills/blob/main/animate/REFERENCE.md#choreography) tego skilla, nie dodatkowa komenda |
| „Przejrzyj aplikację i zaplanuj poprawki ruchu” | [improve-animations](https://github.com/malinskibeniamin/skills/blob/main/improve-animations/SKILL.md); audyt/plan pozostaje tylko do odczytu |
| „Co powinno się tu animować, a co nie?” / „oceń ten popover” | Poniższy tryb przeglądu/okazji tego skilla; ustalenia, nie wdrożenie |
| „Jak nazywa się efekt, gdy popover rozwija się od przycisku?” | [animation-vocabulary](https://github.com/malinskibeniamin/skills/blob/main/animation-vocabulary/SKILL.md); samo nazwanie nie upoważnia do implementacji |

Przy ograniczaniu ruchu lub pracy z warstwą najwyższą wczytaj [modern web guidance](https://github.com/malinskibeniamin/skills/blob/main/modern-web-guidance/SKILL.md) przed wyborem API. Zachowaj tokeny projektu i reguły celu oraz przerywania animacji tego właściciela; sprawdź obie preferencje.

## Kolejność decyzji [#decision-sequence]

1. Sprawdź komponent, istniejące tokeny ruchu, zainstalowaną bibliotekę i wersję, sposoby obsługi wejścia
   oraz kontekst produktu. Użyj obecnych elementów UI, zanim wymyślisz nowy komponent.
2. Nazwij cel: informacja zwrotna, ciągłość przestrzenna, sygnalizacja stanu, wyjaśnienie
   lub rzadki element przyjemności. Powtarzana nawigacja, palety poleceń i ekrany odczytu danych
   przemawiają za natychmiastowymi zmianami. Częstotliwość to heurystyka, nie wymyślony wskaźnik dziennego użycia.
   Osoby korzystające z klawiatury otrzymują równoważną informację zwrotną bez oczekiwania.
3. Wybierz najtańszy mechanizm zachowujący znaczenie: przejścia CSS dla zmian stanu;
   `@starting-style` dla obsługiwanych przejść wejścia; WAAPI do sterowania imperatywnego;
   zainstalowaną bibliotekę sprężyn/ruchu do gestów, układu lub cykli wyjścia.
   Przed użyciem API biblioteki przeczytaj zainstalowane typy i aktualną oficjalną dokumentację.
   Dla fizyki przeciągania, przesuwania i arkuszy wczytaj [gestures](https://github.com/malinskibeniamin/skills/blob/main/gestures/SKILL.md); ten skill odpowiada za śledzenie,
   prędkość puszczenia, opór, rozstrzyganie przewijania i ciągłość ponownego chwytania.
4. Preferuj jawne przejścia `transform`/`opacity`. Reaguj od razu na prawidłową interakcję,
   a po zmianie celu zaczynaj od wartości aktualnie widocznej na ekranie. Oddziel obecność
   elementu podczas animacji wyjścia od jego stanu logicznego. Gdy ruch zmienia kierunek,
   unieważnij poprzednie operacje wyjścia, a przy odmontowaniu anuluj oczekujące operacje.
   Skaluj zakotwiczone powierzchnie względem ich wyzwalacza; wyśrodkowane dialogi pozostają wyśrodkowane.
5. Wykorzystuj tokeny ponownie. Dla nowych tokenów i punktów wyjścia właściwych komponentom przeczytaj
   [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/animate/REFERENCE.md); profiluj zamiast zakładać akcelerację sprzętową.
6. Od początku uwzględniaj ograniczony ruch, obsługę hover, fokus i anulowanie.
   Usuń nieistotny ruch; natychmiastowa zmiana stanu jest poprawnym rozwiązaniem. Zachowaj istotne
   znaczenie bez animacji. Ogranicz hover przez `(hover: hover) and (pointer: fine)`.
7. Przy odwracalnym ruchu [sprawdź przerwanie animacji](https://github.com/malinskibeniamin/skills/blob/main/animate/REFERENCE.md#interruption).
   W rzeczywistym punkcie wejścia sprawdź animacje wejścia i wyjścia, klawiaturę,
   ograniczenie ruchu i dotyk. Zapisz obserwacje i to, co wymaga urządzenia.

Gdy wiele elementów reaguje na jedno zdarzenie, przeczytaj
[choreografię](https://github.com/malinskibeniamin/skills/blob/main/animate/REFERENCE.md#choreography): wybierz, co pozostaje nieruchome, uruchamiaj powiązane części razem
i ustawiaj sekwencję tylko dla znaczących zależności. Interakcja pozostaje natychmiastowa;
zabezpiecz anulowaną sekwencję przed ponownym uruchomieniem przez nieaktualne kontynuacje asynchroniczne.

## Przegląd i planowanie [#review-and-planning]

Aby wyłącznie usuwać zbędny ruch, wczytaj [remove-animations](https://github.com/malinskibeniamin/skills/blob/main/remove-animations/SKILL.md).
Dla audytu całego kodu lub planu ulepszeń według priorytetów wczytaj
[improve-animations](https://github.com/malinskibeniamin/skills/blob/main/improve-animations/SKILL.md); ten skill nadal odpowiada za jakość wykonania.

Sprawdź cel/częstotliwość, krzywą/czas, punkt początkowy, przerwania, koszt klatek, dostępność
oraz spójność. Przytocz `plik:wiersz` i dowód wizualny lub ślad; odróżniaj sugestie jakościowe
od odtwarzalnych usterek. Istniejące świadome kompromisy stanowią kontekst, nie automatyczne zgłoszenia.
Opisuj ustalenie jako zaobserwowane zachowanie -> proponowane zachowanie -> dlaczego pomaga.
Porównuj ten sam stan i dane wejściowe przy normalnej prędkości; demonstracja źródłowa jest
punktem odniesienia, a nie dowodem wyniku tej aplikacji.

Szukając okazji, pokaż odpowiednie miejsce, cel, oczekiwaną częstotliwość, przepis i odrzucone
kandydatury. Brak uzasadnionych okazji jest poprawnym wynikiem.
W planie rozwoju uszereguj potwierdzone ustalenia według wpływu na użytkownika i nakładu pracy;
każdy zamówiony plan ma dokładne wartości docelowe, istniejące tokeny, zakres, sposób wycofania
oraz rzeczywistą ocenę odczuwalnego efektu.

Krótko przedstaw decyzję, składniki, weryfikację i ograniczenia. Przegląd samego kodu
nie potwierdza odczuwalnego efektu ani zmierzonej płynności. Przy zmierzonych problemach z klatkami
wczytaj [animation-performance](https://github.com/malinskibeniamin/skills/blob/main/animation-performance/SKILL.md); przy ogólnej krytyce wizualnej
wczytaj [visual-review](https://github.com/malinskibeniamin/skills/blob/main/visual-review/SKILL.md) zgodnie z
[zasadami ładowania zależności](https://github.com/malinskibeniamin/skills/blob/main/writing-for-agents/SKILL-MECHANICS.md#loading-dependencies).
