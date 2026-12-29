---
description: >-
  Używaj przy pisaniu opisu PR lub aktualizowaniu zakresu, wartości biznesowej i
  dowodów w otwartym PR-ze tej sesji.
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - pr
sidebar:
  label: /pr
title: /pr
type: skill
---
![Diagram umiejętności /pr](/diagrams/skills/pr.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/pr.excalidraw)

Pełne [źródło Matta Pococka](https://github.com/malinskibeniamin/skills/blob/main/vendor/mattpocock/upstream/skills/engineering/pr/SKILL.md) i [oryginalne podziękowania](https://github.com/malinskibeniamin/skills/blob/main/vendor/mattpocock/upstream/skills/engineering/pr/CREDITS.md) są przypięte wraz z całym zestawem umiejętności. Lokalna adaptacja zachowuje poniższe reguły opisu PR, dowodów i własności PR-a bieżącej sesji.


Przeczytaj [kontrakt ochrony uwagi czytelnika](https://github.com/malinskibeniamin/skills/blob/main/shared/communication.md).

## Istniejący PR [#existing-pr]

Na początku lub po wznowieniu sesji, po istotnych zmianach zakresu, implementacji lub dowodów i przed przekazaniem pracy:

1. Znajdź otwarty PR tej sesji za pomocą narzędzi hosta (lub `gh pr view`, jeśli dozwolone). Sprawdź repozytorium, gałęzie źródłową i docelową oraz właściciela. Błąd wyszukiwania nie oznacza braku PR-a. Nie wybieraj niezwiązanego PR-a ani nie twórz automatycznie zastępstwa.
2. Porównaj opublikowany opis z **pełną różnicą PR-a**, pierwotnym celem i aktualną weryfikacją, nie tylko ostatnią turą lub commitem. W stosach oceniaj każdą zmienioną warstwę względem jej rodzica. Sprawdź [podgląd wdrożenia](#deploy-previews) dla bieżącego commita PR-a. Sprawdź aktualność zrzutów, oznaczeń i legendy zgodnie z [adnotacjami wizualnymi](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#visual-annotations).
3. Osobno załaduj [quantify-impact](https://github.com/malinskibeniamin/skills/blob/main/quantify-impact/SKILL.md). Ponownie oceń wartość biznesową i wpływ na produkt lub bazę kodu; wykorzystaj nadal aktualne dowody, powtórz unieważnione porównania i usuń niepoparte twierdzenia. Gdy wartość jest nieznana, napisz `not established`.
4. Przy autoryzowanych zmianach odświeżaj razem zrzuty, oznaczenia i legendę. Zachowaj pierwsze zdanie człowieka (zgłoś nieaktualną intencję do edycji przez autora); aktualizuj otwarcia napisane przez agenta i zastępuj jego nieaktualne punkty zwięzłą informacją o odbiorcy, wartości, dowodach i istotnych ryzykach. Odśwież [materiał do przeglądu przez człowieka](https://github.com/malinskibeniamin/skills/blob/main/shared/review-contract.md#human-review-handoff), w tym dobór recenzentów, odzyskiwanie i luki wykrywania. Zachowaj intencję człowieka i wymagane dowody; podlinkuj szczegóły, pomiń poprawne opisy i dziennik sesji.
5. Po edycji ponownie odczytaj opis z serwera i sprawdź, czy opisuje opublikowany stan gałęzi źródłowej. Żądania tylko do odczytu zgłaszają rozbieżności bez edycji. Wyraźny zakaz wypychania lub zakres lokalny odracza publikację; nie opisuj nieopublikowanej pracy jako dostarczonej.

## Podglądy wdrożeń [#deploy-previews]

Przy tworzeniu i aktualizacji PR-a oraz przed przekazaniem pracy podaj najpierw [zweryfikowany link bezpośrednio do zmienionego ekranu](https://github.com/malinskibeniamin/skills/blob/main/pr/SUMMARY-VIEWS.md#deploy-preview-entry-points) w podglądzie bieżącego commita. Użyj nagłówka `**Deploy preview (<app/provider>):**` i linku `[Zacznij testowanie tutaj: <scenariusz>](<zweryfikowany-URL-podglądu>)`.

Jeśli oczekiwany podgląd nadal się wdraża, wdrożenie nie powiodło się lub jest niedostępne, podaj jego stan i przyczynę. Jeśli nie można zweryfikować docelowego ekranu, oznacz wejście zastępcze i podaj kroki albo wyjaśnij, co uniemożliwiło weryfikację. Po wypchnięciu zmian, po wdrożeniu i przed przekazaniem pracy sprawdź ponownie i zastąp nieaktualne wpisy zamiast dodawać duplikaty. Pomiń podgląd tylko wtedy, gdy go nie ma i nie jest oczekiwany.

## Szablon opisu [#body-template]

Użyj zwięzłego tytułu opisującego rezultat, zgodnego z konwencjami repozytorium. Tytuł i zdanie o zmianie oraz jej celu należą do autora-człowieka: zachowaj dostarczone brzmienie. Jeśli tworzy je agent, oznacz je jako szkic do edycji przez człowieka; nie przypisuj mu autorstwa ani akceptacji. Autoryzowany szkic PR można opublikować. Przy aktualizacji zachowaj tekst człowieka i zgłoś zmianę intencji zamiast po cichu go przepisywać.

Zarówno w szkicu, jak i w gotowym PR-ze początek opisu powinien być przydatny bez rozwijania szczegółów. [Dobierz dowód do zmiany](https://github.com/malinskibeniamin/skills/blob/main/package-my-work/PACKAGING.md#per-pr-delivery). Dla UI użyj natywnego adresu załącznika w osobnym wierszu, odtwarzacza poniżej lub `<video src="...">`. Dla zmian poza UI zastąp odtwarzacz i tabelę diagramem i wynikiem. Jeśli nie zmienia się zachowanie ani kontrakt, wystarczy widoczny wiersz `Evidence: <przykład lub zaobserwowany wynik>`. Pomiń zbędne pola; w szczegółach zachowaj jedną deklarację dotyczącą nagrania. Wzór:

```markdown
**Deploy preview (<app/provider>):** <verified deep link, labeled fallback, or explicit state/reason; omit when inapplicable>

<one human-authored line about the change and why, or an explicitly labeled agent draft>

![](<hosted-recording-url>)

| Before | After |
| --- | --- |
| ![Previous state](<hosted-before-image>) | ![New state](<hosted-after-image>) |

[Try the prototype](<reviewer-accessible-url>) - <states/variants; access requirement>

<details>
<summary>Agent-generated description</summary>

- Lane / Review: <beneficiary, scope, closest-review paths and owner routing/gaps>
UI packaging: <ten sam adres opublikowanego nagrania, konkretny powód braku zmian UI lub zgoda właściciela na wyjątek zgodnie z package-my-work>

- Testing: <commands, observed results, real-entrypoint evidence and gaps>
- Risk / Rollback: <failure modes, blast radius, recovery, detection and gaps>

<verified model/harness attribution when required>

</details>
```

Przed szczegółami umieść krótkie **widoczne ostrzeżenie** o nieudanej lub zablokowanej weryfikacji, istotnych ryzykach, kosztownym wycofaniu lub lukach wykrywania. Zwijaj rutynowe dowody, nie blokery. W opisie agenta oceń wszystkie pięć kryteriów [przekazania do przeglądu](https://github.com/malinskibeniamin/skills/blob/main/shared/review-contract.md#human-review-handoff), bez pięciu szablonowych nagłówków. Zachowaj wymagane odnośniki, kryteria akceptacji i pola repozytorium.

Użyj porównywalnych [rzeczywistych zrzutów z wersji bazowej i proponowanej](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#frontendcustomer-facing-detection--screenshot-table-phase-5). Wyjaśnij brak porównania; nigdy nie wymyślaj stanu początkowego. Prototyp uzupełnia dowody, nie zastępuje ich. W dłuższym nagraniu krótkie znaczniki czasu pomagają znaleźć przypadki brzegowe.

### Klikalne prototypy do przeglądu [#clickable-review-prototypes]

Jeśli interakcje, trudno dostępne stany lub alternatywy warto wypróbować, postępuj zgodnie z [zasadami hostingu i weryfikacji prototypów](https://github.com/malinskibeniamin/skills/blob/main/pr/SUMMARY-VIEWS.md#prototype-hosting-and-verification).

## Opis i ryzyko [#description-and-risk]

Przed pisaniem lub aktualizacją opisu przeczytaj [wskazówki do opisu](https://github.com/malinskibeniamin/skills/blob/main/pr/SUMMARY-VIEWS.md#supporting-description): dowody, zmiany decyzji i ryzyko.
W przypadku istotnych wyborów agenta nierozstrzygniętych w żądaniu lub planie zastosuj [audyt nowych decyzji](https://github.com/malinskibeniamin/skills/blob/main/shared/decision-deltas.md), również przy bezpośrednim wywołaniu tworzenia PR.
Opis PR-a jest zwięzłym podsumowaniem operacyjnym; osobne artefakty podsumowujące wymagają wyraźnego żądania.
Gdy istnieje `BRANCH.md`, wykorzystaj jego sekcje `Goal`, `Decisions`, `Status`, `Known gaps` i `Verify` w opisie PR-a i nie dołączaj `BRANCH.md` do różnicy scalania, chyba że użyto `--track`.
Odpowiednie kontrakty poza UI wymagają [diagramów backendowych](https://github.com/malinskibeniamin/skills/blob/main/excalidraw-diagram/PR-WORKFLOW.md); nagrania UI pozostają obowiązkowe według `package-my-work`.
Wskaż sposób wycofania zmiany oraz określ, czy decyzja jest jedno- czy dwukierunkowa.
Nazwij dotkniętych użytkowników, wywołujących, kontrakty i wiarygodne awarie, także u współdzielonych odbiorców.
