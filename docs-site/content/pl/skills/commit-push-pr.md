---
description: >-
  Zatwierdzaj zmiany, wypychaj i publikuj PR-y; scalaj tylko z wyraźną zgodą.
  --no-pr kończy po wypchnięciu.
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - commit push pr
sidebar:
  label: /commit-push-pr
title: /commit-push-pr
type: skill
---
![Diagram umiejętności /commit-push-pr](/diagrams/skills/commit-push-pr.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/commit-push-pr.excalidraw)

Przeczytaj [Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#execution).

Wczytaj raz tylko potrzebne [sekcje podręcznika](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md) i [zależności](https://github.com/malinskibeniamin/skills/blob/main/writing-for-agents/SKILL-MECHANICS.md#loading-dependencies). Preferuj narzędzia hosta.

Scalaj tylko na wyraźne żądanie: [kontrakt scalania](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/references/merge.md).

## Kontrola wstępna [#preflight]

1. Najpierw ustal, gdzie się zatrzymać. Przy samym commicie pomiń weryfikację zdalnego repozytorium i `gh`.
2. Sprawdź stan, różnice, gałąź i historię. Przed wysłaniem zmian lub utworzeniem PR-a zweryfikuj istniejący PR. Jeśli własna gałąź PR-a jest w tyle, zastosuj [automatyczny rebase](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#automatic-rebase).
3. Wypchnięcie/PR: [automatycznie skonfiguruj zabezpieczenia](https://github.com/malinskibeniamin/skills/blob/main/shared/review-enforcement.md); zachowaj węższe punkty końcowe.
4. Dla PR-a sprawdź stos (`gh stack view --json`, jeśli dozwolone). Zajmij się jedną warstwą; nigdy nie uruchamiaj domyślnie `gh stack submit`.
5. Przeprowadź przegląd zgodnie z właściwymi umiejętnościami; autoryzowana rada recenzentów zachowuje wymagany zakres oceny. Samo wywołanie umiejętności nie jest bramką zatwierdzania.
6. Dla uruchamialnych zmian w PR-ze załaduj [dogfood](https://github.com/malinskibeniamin/skills/blob/main/dogfood/SKILL.md); wymagaj aktualnego wyniku PASS. BLOCKED wymaga zgody użytkownika na odstępstwo.
7. Dodawaj zmiany do poczekalni według celu; zapytaj, jeśli ich własność jest niejasna.

## Commit

Jeśli repozytorium używa Changesets, po weryfikacji załaduj [changesets](https://github.com/malinskibeniamin/skills/blob/main/t3code-skills/changesets/SKILL.md).

1. Pozostań na gałęzi funkcji. Na gałęzi domyślnej użyj schematu nazw właściciela, a jeśli go nie ma, `type/description`.
2. Dla każdej spójnej grupy wykonaj `git add <explicit paths>`, a następnie utwórz commit `type(scope): description`: małymi literami, 5–72 znaki, bez kropki.
3. Wyraźne żądanie samego commita kończy pracę tutaj, po sprawdzeniu czystości drzewa.
4. Wypchnięcie/PR, każda poprawka CI lub rebase: pokaż `origin/<branch>..HEAD`, a następnie wypchnij gałąź z ustawieniem śledzenia.
5. Po przepisaniu gałęzi funkcji należącej do użytkownika użyj `--force-with-lease` bez ponownego pytania o zgodę. Nigdy nie używaj zwykłego wymuszenia; przepisanie gałęzi domyślnej, współdzielonej, cudzej lub równolegle używanej wymaga wyraźnej zgody.

## Pull request

`--no-pr` nigdy nie tworzy PR-a. Po wypchnięciu zadbaj o [istniejący PR](https://github.com/malinskibeniamin/skills/blob/main/pr/SKILL.md#existing-pr), następnie sprawdź drzewo.

1. Baza: `"${CLAUDE_PLUGIN_ROOT:-.}/scripts/resolve-pr-base.sh"`. Kontynuuj pracę w bieżącym PR-ze i zachowaj [metadane](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/references/metadata.md), w tym stan szkicu. Tworzenie szkiców PR nie wymaga zatwierdzenia; stosy: `/stacked-prs`.
2. Wczytaj raz [ocenę wpływu](https://github.com/malinskibeniamin/skills/blob/main/quantify-impact/SKILL.md) i [opis](https://github.com/malinskibeniamin/skills/blob/main/pr/SKILL.md). [file-pr](https://github.com/malinskibeniamin/skills/blob/main/tstack-skills/file-pr/SKILL.md) to alternatywny punkt wejścia, nie warunek wstępny.
3. Wymagaj [dowodów wizualnych](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#frontendcustomer-facing-detection--screenshot-table-phase-5) albo uzasadnionego wyjątku zgodnego z zakresem.
4. Sprawdź widoczność. Przed publicznym wysłaniem usuń z commitów, tytułu, opisu i dowodów nazwy wewnętrznych organizacji, repozytoriów i produktów, dane osób oraz prywatne odnośniki.
5. Podsumuj w opisie kontrole, ograniczenia i wyniki prób w praktyce. Sprawdź opublikowany opis i dostępność multimediów; odśwież nieaktualne dowody.

Utrzymanie: [właściciel pętli utrzymania](https://github.com/malinskibeniamin/skills/blob/main/shared/delivery-workflow.md#automatic-pr-maintenance).
Przed monitorowaniem wybierz natywny mechanizm wznowień; nie uruchamiaj drugiego dispatchera.

Nie uruchamiaj `/visual-recap` ani `/make-pr-easy-to-review`, chyba że użytkownik wyraźnie o to poprosi.

## Zakończenie [#completion]

PR/szkic: wczytaj [pętlę zatwierdzania](https://github.com/malinskibeniamin/skills/blob/main/pr-approval-loop/SKILL.md).

1. Sprawdź CI. Brakujące, oczekujące lub pominięte kontrole nie oznaczają sukcesu.
2. Automatycznie naprawiaj zasadne uwagi, CI i konflikty; zweryfikuj i wypchnij zmiany. Kontynuuj przez jeden autoryzowany mechanizm wznowień.
3. Podaj head, PR, kontrole, luki w przeglądzie oraz sposób kontynuacji lub blokadę; zachowaj węższe punkty zatrzymania.
4. Stosuj CLAUDE.md: cel/wpływ/stan oraz pełny adres URL PR-a w ostatnim wierszu stanu, także przy aktualizacjach.

Zachowaj niezwiązaną pracę; ujawniaj niepowodzenia i sposób odzyskania poprawnego stanu.
