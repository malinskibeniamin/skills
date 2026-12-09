---
description: "Wskazuj uzasadnione uproszczenia, które zachowują efekt dla użytkownika, poprawność i wydajność PR-a. Używaj przed otwarciem PR-a w sesji autora lub na prośbę o audyt zbędnych zmian."
related: ["/skills/development-lifecycle","/skills/tdd","/skills/review"]
search: {"boost":1,"keywords":["bloat detector"]}
sidebar: {"label":"/bloat-detector"}
title: "/bloat-detector"
type: "skill"
---
![Diagram umiejętności /bloat-detector](/diagrams/skills/bloat-detector.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/bloat-detector.excalidraw)

Znajdź najmniejszą zmianę, dla której da się wykazać, że zapewnia zamierzony efekt. Zbędny rozrost to koszt, którego można uniknąć. Nie świadczy o nim sam rozmiar diffu ani to, kto go napisał.

1. **Ustal zakres.** Przeczytaj pierwotną prośbę i sprawdź cały proponowany PR względem rzeczywistej bazy porównania (warstwy nadrzędnej w stosie). Uwzględnij przeznaczone do publikacji zmiany przygotowane do commitu i nieprzygotowane oraz istotne pliki nieśledzone. Wskaż odbiorcę, osiągalny efekt i kontrakty, które muszą pozostać spełnione. Wykorzystaj aktualne dowody z oceny produktu, przeglądu i testów.
2. **Wskaż dokładne uproszczenie.** Podaj zmieniony `plik:wiersz` i opisz konkretną edycję: usuń nieużywaną opcję, wstaw w miejscu wywołania kod funkcji pośredniczącej, która nie wnosi nowego zachowania, albo wskaż istniejące zapytanie zastępujące powtórne pobieranie danych. Prześledź wywołania i wskaż, co się zmieni oraz jaki koszt wykonania lub utrzymania zniknie. Zachowaj zmiany wymagane przez testy, kompatybilność, wdrożenie, zabezpieczenia lub generowane wyniki. Naruszenia reguł pozostaw istniejącym kontrolom.
3. **Sprawdź kompromis.** Wybierz najtańszy rozstrzygający sposób weryfikacji: prześledź właściwy kontrakt lub wykonaj ukierunkowany test zachowania. Jeśli wydajność uzasadnia dodatkową złożoność albo może ucierpieć po uproszczeniu, porównaj warianty na tym samym reprezentatywnym obciążeniu z [quantify-impact](https://github.com/malinskibeniamin/skills/blob/main/quantify-impact/SKILL.md) lub wykaż rozstrzygającą granicę wynikającą ze struktury rozwiązania. Zostaw złożoność, której wartość można wykazać. Brak pomiaru to brak weryfikacji, nie dowód wartości ani zbędności. Nie optymalizuj tego, co nie służy celowi.

Zgłaszaj tylko istotne uproszczenia poparte dowodem, że efekt i ograniczenia zostają zachowane. Jeśli dowód jest niepełny, wskaż brak zamiast zalecać usunięcie. Jeśli nie ma uzasadnionych cięć, napisz `no supported cut`, a nie `optimal`. Zachowaj wynik w bieżącym kontekście; istotne kompromisy dopisz do istniejących dowodów PR-a zamiast tworzyć osobny raport.

## Kontrola autora PR-a [#pr-author-pass]

Sesja, w której powstaje nowy PR, również w wersji roboczej, przeprowadza kontrolę przed publikacją. W stosie porównaj każdy nowy PR z jego warstwą nadrzędną. W ramach istniejącego upoważnienia wprowadź uzasadnione uproszczenia objęte zakresem i powtórz odpowiednie kontrole. Ponów ocenę, jeśli przed utworzeniem PR-a jego diff lub baza zmienią się istotnie. To zalecenie, nie warunek scalenia. Nie deleguj kontroli, nie otwieraj nowej sesji, nie publikuj osobnego komentarza i nie powtarzaj jej tylko z powodu aktualizacji otwartego PR-a. Samodzielny audyt zgłasza wyniki bez edycji i publikowania.
