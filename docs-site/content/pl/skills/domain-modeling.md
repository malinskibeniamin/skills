---
title: /domain-modeling
description: Opisz cel własnymi słowami, doprecyzuj niejasne prośby i wyjaśnij terminologię używaną w kodzie. Modeluj pojęcia, edytuj GLOSSARY.md lub zapisuj decyzje w ADR-ach.
type: skill
sidebar:
  label: /domain-modeling
---
![Diagram umiejętności /domain-modeling](/diagrams/skills/domain-modeling.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/domain-modeling.excalidraw)

Gdy użytkownik pyta „Jaki problem próbuję rozwiązać?” lub „Jak to się nazywa?” albo prośba jest niejasna, [doprecyzuj problem](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#framing). Jeśli chodzi tylko o odpowiedź lub poprawiony opis, zwróć go bez edytowania plików. Przy projektowaniu sprawdź wybrane znaczenie na rzeczywistym użyciu, zanim nazwiesz abstrakcję.

Przy zmianach interfejsów, typów lub współdzielonego stanu przeczytaj [adaptację Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#design).

Podczas projektowania sprawdzaj i uzgadniaj znaczenie pojęć. Zapisuj je tylko wtedy, gdy upoważnienie do edycji obejmuje te pliki. W planach i przeglądach proponuj sformułowania w odpowiedzi, bez zapisywania plików.

## Struktura plików

Większość repozytoriów ma jeden kontekst:

```
/
├── GLOSSARY.md
├── docs/
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

Jeśli w katalogu głównym istnieje plik `GLOSSARY-MAP.md`, repozytorium ma wiele kontekstów. Mapa wskazuje lokalizację każdego z nich:

```
/
├── GLOSSARY-MAP.md
├── docs/
│   └── adr/                          <- system-wide decisions
├── src/
│   ├── ordering/
│   │   ├── GLOSSARY.md
│   │   └── docs/adr/                 <- context-specific decisions
│   └── billing/
│       ├── GLOSSARY.md
│       └── docs/adr/
```

Twórz pliki dopiero wtedy, gdy są potrzebne — tylko gdy masz coś do zapisania. Jeśli `GLOSSARY.md` nie istnieje, utwórz go po uzgodnieniu pierwszego terminu. Jeśli `docs/adr/` nie istnieje, utwórz ten katalog, gdy potrzebny będzie pierwszy ADR.

## Podczas sesji

### Konfrontuj z glosariuszem

Gdy użytkownik używa terminu sprzecznego z językiem zapisanym w `GLOSSARY.md`, od razu zwróć na to uwagę. „Glosariusz definiuje «anulowanie» jako X, ale wygląda na to, że masz na myśli Y — o które znaczenie chodzi?”

### Precyzuj niejasny język

Gdy użytkownik używa niejasnych lub wieloznacznych terminów, zaproponuj precyzyjny termin kanoniczny. „Mówisz «konto» — masz na myśli Klienta czy Użytkownika? To dwa różne pojęcia.”

### Omawiaj konkretne scenariusze

Podczas omawiania relacji w domenie sprawdzaj je za pomocą konkretnych scenariuszy. Twórz scenariusze badające przypadki brzegowe i wymagające od użytkownika precyzyjnego określenia granic między pojęciami.

### Porównuj z kodem

Gdy użytkownik opisuje sposób działania czegoś, sprawdź, czy kod jest z tym zgodny. Jeśli znajdziesz sprzeczność, wskaż ją: „Kod anuluje całe Zamówienia, ale przed chwilą była mowa o możliwości częściowego anulowania — która wersja jest prawidłowa?”

### Aktualizuj GLOSSARY.md na bieżąco

Jeśli zadanie obejmuje edycję słownika, po uzgodnieniu terminu od razu zaktualizuj `GLOSSARY.md`. Nie odkładaj takich zmian na później — zapisuj je na bieżąco. Użyj formatu opisanego w [GLOSSARY-FORMAT.md](https://github.com/malinskibeniamin/skills/blob/main/domain-modeling/GLOSSARY-FORMAT.md).

Plik `GLOSSARY.md` nie powinien zawierać żadnych szczegółów implementacyjnych. Nie traktuj `GLOSSARY.md` jako specyfikacji, notatnika roboczego ani miejsca do przechowywania decyzji implementacyjnych. To wyłącznie glosariusz.

### Proponuj ADR-y oszczędnie

Zaproponuj utworzenie ADR-u tylko wtedy, gdy spełnione są wszystkie trzy warunki:

1. **Trudna do odwrócenia** — koszt późniejszej zmiany decyzji jest znaczący
2. **Zaskakująca bez kontekstu** — przyszły czytelnik będzie się zastanawiać: „dlaczego zrobiono to w ten sposób?”
3. **Wynika z rzeczywistego kompromisu** — istniały realne alternatywy, a jedną z nich wybrano z konkretnych powodów

Jeśli którykolwiek z tych warunków nie jest spełniony, pomiń ADR. Użyj formatu opisanego w [ADR-FORMAT.md](https://github.com/malinskibeniamin/skills/blob/main/domain-modeling/ADR-FORMAT.md).
