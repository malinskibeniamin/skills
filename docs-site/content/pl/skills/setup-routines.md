---
title: /setup-routines
description: >-
  Skonfiguruj procedury Claude Code do przeglądu PR-ów, monitorowania kondycji
  bazy kodu, klasyfikowania zgłoszeń i wykrywania nieaktualnej dokumentacji.
type: skill
sidebar:
  label: /setup-routines
---
![Diagram umiejętności /setup-routines](/diagrams/skills/setup-routines.svg)

[Otwórz edytowalny plik źródłowy Excalidraw](/diagrams/skills/setup-routines.excalidraw)

Przy wyraźnie zażądanej konfiguracji lub triage pstack, Benny albo webhooka przeczytaj [adaptację Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#setup-and-automation).

Jeśli użytkownik wyraźnie prosi o trwałą automatyzację w T3 Code, poleć [/t3-workflows](https://github.com/malinskibeniamin/skills/blob/main/t3code-skills/t3-workflows/SKILL.md) zamiast konfigurować procedurę Claude i zakończ tę ścieżkę konfiguracji. Jednorazowe zadanie z harmonogramu i istniejące monitorowanie PR-a pozostaw w ich dotychczasowych mechanizmach. Opracowanie przepływu nie oznacza zgody na jego aktywację.

Skonfiguruj [procedury Claude Code](https://claude.ai/code/routines): sesje w chmurze uruchamiane przez harmonogram, zdarzenie GitHub albo API. **Zasady:** hooki i CLAUDE.md egzekwują standardy, a prompt definiuje zadanie. Dodaj `/agent-watchdog` do sprawdzania wyników; `/visual-recap` tylko na prośbę.

## Szablony [#templates]

| Szablon | Wyzwalacz | Wynik |
|---|---|---|
| [pr-review](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/pr-review.md) | `pull_request.opened` | Przegląd i komentarze w kodzie |
| [pr-feedback-resolve](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/pr-feedback-resolve.md) | `pull_request.review_submitted` | Poprawki, odpowiedzi i zamykanie wątków |
| [issue-triage](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/issue-triage.md) | `issues.opened` | Klasyfikacja, etykietowanie i analiza |
| [weekly-health](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/weekly-health.md) | co tydzień | Zgłoszenie z raportem o kondycji |
| [docs-drift](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/routines/docs-drift.md) | co tydzień | PR lub zgłoszenie dotyczące nieaktualnej dokumentacji |

## Konfiguracja [#setup]

1. **Wymagania:** dostęp do Claude Code w przeglądarce, GitHub połączony przez `/web-setup` i odpowiedni plan.
2. **Wybór:** hooki → pr-review; obsługa uwag → pr-feedback-resolve; klasyfikacja → issue-triage; bramki jakości → weekly-health; dokumentacja referencyjna → docs-drift.
3. **Przeglądarka:** w [procedurach](https://claude.ai/code/routines) utwórz i nazwij procedurę; wklej `routines/*.md`, uzupełnij `OWNER` i `REPO`, wybierz repozytorium oraz środowisko, ustaw zdarzenie, harmonogram lub wyzwalacz API, usuń zbędne integracje i zapisz.
4. **CLI obsługuje tylko harmonogram:** `/schedule daily codebase health check at 9am`. Wyzwalacze GitHub i API konfiguruj w przeglądarce.
5. **Dostosowanie:** kontrole projektu, etykiety, zakres i działania integracji. Prompt pozostaje stabilny; zasady repozytorium mogą się zmieniać. Przykłady i konfigurację API opisuje [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/setup-routines/REFERENCE.md).
6. **Jeden test ręczny:** wybierz **Run now** w przeglądarce albo użyj `/schedule run`. Obserwuj uruchomioną sesję, sprawdź jej wyniki i ogranicz wykryte rozbieżności. Odnośnik opisuje także egzekwowanie zasad, wyzwalacze i rozwiązywanie problemów.

Procedury muszą działać po zamknięciu laptopa i przechodzić te same bramki PostToolUse/Stop co sesje interaktywne.
