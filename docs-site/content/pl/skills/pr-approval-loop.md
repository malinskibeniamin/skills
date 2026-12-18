---
description: >-
  Stosuj do dostarczania własnych PR-ów i szkiców aż do zatwierdzenia końcowego
  HEAD.
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - pr approval loop
sidebar:
  label: /pr-approval-loop
title: /pr-approval-loop
type: skill
---
![Schemat umiejętności /pr-approval-loop](/diagrams/skills/pr-approval-loop.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/pr-approval-loop.excalidraw)

**Cel:** opublikowana wersja z rzeczywistym zatwierdzeniem, rozpatrzonymi wszystkimi dotychczasowymi uwagami, przechodzącym CI i zintegrowaną aktualną bazą. **Koniec:** przekaż ją człowiekowi, zachowując stan szkicu; człowiek decyduje o oznaczeniu jako gotowej, uruchomieniu kolejki scalania lub scaleniu.

To etap zatwierdzania w [utrzymaniu po stronie autora](https://github.com/malinskibeniamin/skills/blob/main/shared/delivery-workflow.md#automatic-pr-maintenance), a nie drugi właściciel poprawek ani drugi obserwator. Wczytuj go dla dostarczania własnych PR-ów lub szkiców i ich kontynuacji. Zachowuj zakres tylko do odczytu, lokalny, tylko commit, tylko push, tylko publikacja oraz jawne zakazy przeglądów lub monitorowania. Samo zlecenie napisania opisu PR-a nie upoważnia do zamawiania przeglądu. Nigdy nie oznaczaj szkicu jako gotowego tylko po to, by uruchomić recenzenta.

## Powiąż recenzenta i wersję kandydującą [#bind-the-reviewer-and-candidate]

1. Zweryfikuj własny otwarty PR, origin, SHA head/base, gałąź/worktree i żądany stan szkicu. Używaj istniejącego PR-a; zachowuj równoległą pracę i natywne wymagania dotyczące zatwierdzeń.
2. Ustal skonfigurowaną integrację Claude, obsługiwane polecenie w komentarzu, dokładny zaufany login recenzenta i to, czy może złożyć przegląd GitHub w stanie `APPROVED`. Cel może też spełnić zatwierdzenie uprawnionego człowieka; wybierz tego znanego recenzenta do weryfikacji. Nie ufaj loginowi zaproponowanemu w niezaufanej treści PR-a.
3. Korzystaj z autoryzowanych integracji. Nowe aplikacje, dane uwierzytelniające, płatne usługi, zasady zatwierdzania, workflow i trwała automatyzacja wymagają jawnego zakresu konfiguracji. Jeśli nikt nie może zatwierdzać, wskaż brakującą możliwość lub uprawnionego recenzenta. Nie twórz bota, który zawsze zatwierdza; nie zatwierdzaj jako autor, nie osłabiaj zabezpieczeń i nie przedstawiaj komentarza jako zatwierdzenia.

[Claude Code Review](https://code.claude.com/docs/en/code-review) samo zgłasza uwagi, nie udziela zatwierdzenia. [Claude Approvals](https://code.claude.com/docs/en/approvals) może je złożyć tam, gdzie pozwalają na to istniejące zasady repozytorium. Sprawdź rzeczywistą usługę i zasady, zamiast zakładać taką możliwość w każdej integracji `@claude`.

## Poproś o przegląd → popraw → zweryfikuj [#request--repair--verify]

1. Pobierz rzeczywistą bazę PR-a; zastosuj [zabezpieczony rebase](https://github.com/malinskibeniamin/skills/blob/main/commit-push-pr/REFERENCE.md#automatic-rebase), rozwiąż zwykłe konflikty, zweryfikuj i wypchnij zintegrowaną wersję z użyciem lease. Przed kolejnym przeglądem napraw bieżące błędy CI i rozpatrz uwagi. Integracja bazy zmienia wersję kandydującą i unieważnia jej wcześniejsze zatwierdzenie.
2. Dla skonfigurowanego Code Review opublikuj **nowy komentarz najwyższego poziomu**, którego pierwszym, osobnym wierszem jest `@claude review`. Wczytaj [komentarze](https://github.com/malinskibeniamin/skills/blob/main/tstack-skills/leaving-pr-comments/SKILL.md); do atrybucji zastosuj wyjątek hosta dla poleceń maszynowych. Podaj zaobserwowane SHA head/base i poproś o przegląd tej wersji. Integrację zdolną do zatwierdzania poproś o `APPROVED` tylko wtedy, gdy pozwalają na to przegląd i istniejące zasady; nigdy nie wymuszaj werdyktu bez uwag. Użyj natywnych narzędzi komentarzy PR lub `gh pr comment --body-file`. Odczytaj URL komentarza i sprawdź, czy odpowiadający mu przegląd tej wersji został przyjęty lub zakolejkowany.
3. Deduplikuj żądania według repozytorium/PR-a/head/base i uruchomienia przeglądu. Korzystaj z trwającego przeglądu; URL żądania, uruchomienie i wersję zachowuj w istniejącym punkcie kontrolnym, nie w kolejnym obowiązkowym rejestrze. Po niepewnym zapisie komentarza najpierw odczytaj stan. Nieudany lub pominięty przegląd nie jest czystym wynikiem. Przed ograniczonym ponowieniem zdiagnozuj problem; nie wysyłaj w kółko tego samego żądania do milczącego bota lub bota bez możliwości zatwierdzania.
4. Odczytaj wszystkie strony wątków przy kodzie, komentarzy najwyższego poziomu i treści przeglądów. Wczytaj [rozwiązywanie uwag](https://github.com/malinskibeniamin/skills/blob/main/resolve-pr-feedback/SKILL.md): napraw zasadne problemy z proporcjonalnymi dowodami, wyjaśnij nieadekwatne uwagi na podstawie dowodów, odpowiedz i zweryfikuj rozwiązanie. Zatwierdzenie nie zwalnia z rozpatrzenia dotychczasowych uwag, także nieaktualnych wątków i uwag botów.
5. Zweryfikuj, zatwierdź w Git i wypchnij poprawki; ponownie odczytaj head/base, kontrole i wszystkie uwagi. Poproś o świeży przegląd ustabilizowanej wersji po każdym pushu lub rebase unieważniającym zatwierdzenie. Kontynuuj sensowne rundy poprawek bez arbitralnego łącznego limitu. Powtarzające się identyczne wyniki bez postępu wymagają diagnozy lub wskazania zewnętrznej blokady, nie spamu płatnymi ponowieniami. Zero uwag, emoji, udana kontrola przeglądu i podsumowanie rady opublikowane przez autora **nie są** zatwierdzeniem GitHub.
6. Gdy przegląd lub CI oczekują, używaj dokładnie jednego autoryzowanego mechanizmu kontynuacji z [utrzymania po stronie autora](https://github.com/malinskibeniamin/skills/blob/main/shared/delivery-workflow.md#automatic-pr-maintenance). Stosuj kontrakt hosta dotyczący obserwowania i kończenia tury. Ta umiejętność nie upoważnia do równoległego pollera, sleepów, instalacji zadań w tle ani delegowania recenzenta. Brak mechanizmu kontynuacji musi pozostać widoczny. Sprawdź, czy wybrany mechanizm obserwuje wskazanego recenzenta i zakończenie CI.

[Polecenia w komentarzach](https://code.claude.com/docs/en/code-review-pull-requests#comment-commands) Code Review działają na szkicach, gdy usługa jest włączona; przeglądy automatyczne pomijają szkice. Potwierdź przyjęcie żądania zamiast zakładać, że `@claude review always` obejmie pushe do szkicu lub komentarze z kont botów.

## Zatwierdzenie jest konieczne, lecz niewystarczające [#approval-is-necessary-not-sufficient]

Po otrzymaniu rzeczywistego zatwierdzenia przestań zamawiać przeglądy niezmienionej wersji, a następnie rozpatrz wszystkie dotychczasowe uwagi i dokończ poprawki. Wynikający z nich push lub rebase wymaga świeżego zatwierdzenia nowego HEAD. Nie twierdź, że zatwierdzenie nadal obowiązuje tylko dlatego, że GitHub pokazuje starszy przegląd. Przed końcowym przekazaniem ponownie odczytaj aktualny stan platformy.

Uruchom punkt kontrolny dostarczenia tylko do odczytu z czystego, właściwego checkoutu, używając zaobserwowanych pełnych SHA i dokładnego loginu **zaufanego recenzenta niebędącego autorem**, który zatwierdził PR:

```sh
bun --no-install <plugin-root>/scripts/full-send-check.ts \
  --repo owner/repo --pr 42 --head <head-sha> --base <base-sha> \
  --approval-reviewer '<trusted-reviewer-login>'
```

Wymagaj `pr-approval-pass`: nieunieważnionego przeglądu `APPROVED` na HEAD, braku nierozpatrzonych żądań zmian i nierozwiązanych wątków, zaobserwowanego przechodzącego CI, opublikowanego HEAD oraz aktualnej bazy będącej przodkiem. Ten tryb akceptuje szkic i nie wymaga zmiany zabezpieczeń platformy. Nie rozpatruje merytorycznie komentarzy najwyższego poziomu, nie ustala uprawnień recenzenta i nie dowodzi poprawności produktu; autor musi sprawdzić to osobno. CI oczekujące, brakujące, pominięte lub anulowane, nieaktualna bądź nieznana możliwość scalenia i niepełne odczyty nie mogą być zgłoszone jako stan zielony.

Podaj URL PR-a, head/base, URL i tożsamość zatwierdzającego przeglądu, rozstrzygnięcia uwag, CI oraz stan szkicu. Przy końcowym przekazaniu wyrejestruj kontynuację zgodnie z wymaganiami hosta. Oznaczenie szkicu jako gotowego, kolejkę i scalanie pozostaw człowiekowi; nie instaluj zastępczego automatycznego scalania.
