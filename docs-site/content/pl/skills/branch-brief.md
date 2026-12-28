---
description: Przygotuj i zredaguj oparty na repozytorium kontrakt BRANCH.md przed pisaniem kodu.
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - branch brief
sidebar:
  label: /branch-brief
title: /branch-brief
type: skill
---
![Diagram umiejętności /branch-brief](/diagrams/skills/branch-brief.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/branch-brief.excalidraw)

Zastąp wstępną serię pytań i odpowiedzi opartym na repozytorium kontraktem `BRANCH.md`, który człowiek może przejrzeć i skorygować w kilka sekund. Rozpoznawanie wygrywa z przypominaniem: najpierw pokaż, co pakiet już robi, a następnie zaproponuj konkretne decyzje tak/nie zamiast otwartych pytań.

Zaadaptowane na podstawie przepływu pracy `BRANCH.md` Sebastiana McKenziego w
`sebmck/react` (`sebmck/one-update-path`). Wczytaj [TEMPLATE.md](https://github.com/malinskibeniamin/skills/blob/main/branch-brief/TEMPLATE.md), aby zobaczyć pełną strukturę sekcji i zasady skalowania.

## 1. Ciche rozpoznanie pakietu [#1-silent-package-recon]

Przyswój wskazówki, ograniczenia i warunki brzegowe użytkownika. Zanim o cokolwiek zapytasz, zbadaj bezpośrednio docelowy pakiet:

- Pliki właścicielskie, wywołujących, publiczne eksporty i właścicieli współdzielonego stanu.
- Istniejące testy, sprawdzanie typów, linting, skrypty budowania i benchmarki (wraz ze znanymi wcześniej błędami).
- Ukryte powiązania lub niezmienniki, których użytkownik może nie mieć w pamięci.

Oddziel zaobserwowane fakty z repozytorium (`plik:linia` i rzeczywiste wyniki poleceń) od wywnioskowanych propozycji. Nigdy nie zmyślaj pomiarów, wyników benchmarków ani podjętych przez człowieka decyzji.

## 2. Szkic `BRANCH.md` [#2-draft-branch-md]

Napisz zwięzły, prosty dokument `BRANCH.md` w katalogu głównym drzewa roboczego, korzystając z [TEMPLATE.md](https://github.com/malinskibeniamin/skills/blob/main/branch-brief/TEMPLATE.md). Dopasuj objętość do zadania (~40 linii dla zwykłej gałęzi funkcyjnej; pełne tabele dla wieloetapowych prac). Usuń nieadekwatne sekcje.

Wyraźnie rozdziel trzy warstwy w szkicu:

1. **Co już jest prawdą w tym pakiecie (zaobserwowane):** konkretne pliki, wywołujący, właściciele stanu oraz aktualny wynik testów i kontroli, które wypełniają luki w wiedzy przed podjęciem decyzji.
2. **Proponowany kontrakt (`[proposed: yes/no]`):** Wyrocznia („co decyduje”), Cel, Poza zakresem, ścisła kolejność priorytetów, kluczowe niezmienniki oraz 2–4 binarne kompromisy z jednowierszowym uzasadnieniem.
3. **Rzetelny Status i Weryfikacja:** dokładne uruchamialne polecenia, `Not measured yet` dla niezmierzonych metryk oraz znane wcześniejsze błędy.

### Tryb śledzenia [#tracking-mode]

- **Domyślny (zwykłe PR-y funkcyjne):** dodaj `BRANCH.md` do `.git/info/exclude` (wyznaczanego przez `git rev-parse --git-path info/exclude`, aby działało także w powiązanych worktree), dzięki czemu kontrakt nigdy przypadkiem nie trafi na `main`.
- **`--track` (długowieczne gałęzie):** trzymaj `BRANCH.md` w Gicie i aktualizuj go w tym samym commicie co zmiany kodu.

## 3. Bramka korekty [#3-redline-gate]

Przedstaw zwięzły szkic (lub podsumowanie `BRANCH.md`) wraz z krótką listą **Skoryguj mnie (tak/nie)** obejmującą wyłącznie kluczowe propozycje `[proposed]`. Nie edytuj kodu produkcyjnego, dopóki istotna proponowana decyzja pozostaje niepotwierdzona.

Jeśli użytkownik poda sygnał startu („go”, „wygląda dobrze”, „tak dla wszystkich”), zatwierdź wszystkie otwarte propozycje i przejdź do realizacji.

## 4. Zablokuj i utrzymuj [#4-lock-and-maintain]

Zastosuj korekty użytkownika natychmiast:

- Przenieś potwierdzone lub zmienione wybory do `## Decisions` (`Decision | Why`) i usuń znaczniki `[proposed]`.
- Podczas implementacji aktualizuj `BRANCH.md` za każdym razem, gdy zmienia się stan prac:
  - `## Status`: zapisuj rzeczywiste liczby z kolumną `Measured on latest code? (Yes / No)`.
  - `## Dead ends`: odnotuj nieudane podejścia wraz z przyczyną lub liczbami, aby wznowione sesje i subagenci nigdy ich nie powtarzali.
  - `## Known gaps`: uczciwie zapisuj niezweryfikowane przeglądarki, środowiska i przypadki brzegowe.

Gdy `BRANCH.md` istnieje, hooki startu sesji i po kompresji automatycznie kierują kolejne tury i worktree z powrotem do niego.

## 5. Czysta wysyłka [#5-ship-cleanly]

Podczas tworzenia lub aktualizacji PR przez `/commit-push-pr` lub `/pr` pobierz `Goal`, `Decisions`, `Status`, `Known gaps` oraz `Verify` z `BRANCH.md` do opisu PR. Nie dołączaj `BRANCH.md` do różnicy scalania, chyba że użyto `--track`.
