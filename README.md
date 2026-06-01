# Prometea

<p align="center">
  <img src="logo.svg" width="160" alt="Prometea — la gallina semantica con la cresta di ℳ, τ e ⊢"/>
</p>

> *La gallina che sa cosa significa una metrica — prima ancora che qualcuno faccia una domanda.*

Abstract semantic framework for Prometheus metrics — `Model`, `PromType`, `Denote`. Nessuna sintassi. Solo significato.

---

## Il problema

Un DSL senza fondamenta semantiche è una gallina che canta a caso: produce suoni corretti ma non sa cosa stanno dicendo. PromQL non definisce formalmente cos'è uno scalare o un vettore — lo implica. Prometea rende esplicito il contratto che ogni linguaggio di query su Prometheus deve rispettare.

---

## Come funziona

Prometea definisce un modello astratto parametrico:

```agda
record Model : Set₁ where
  field
    Time   : Set   -- il tipo dei timestamp
    Val    : Set   -- il tipo dei valori (es. Float, ℚ)
    Series : Set   -- il tipo delle serie etichettate (astratto)
```

I tre tipi fondamentali di Prometheus:

```agda
data PromType : Set where
  Scalar        : PromType
  InstantVector : PromType
  RangeVector   : PromType
```

La denotazione: la funzione che mappa ogni `PromType` al tipo Agda corrispondente sotto il modello `M`:

```agda
Denote : (M : Model) → PromType → Set
Denote M Scalar        = Model.Val M
Denote M InstantVector = List (Model.Series M)
Denote M RangeVector   = List (RangeSample M)
```

dove `RangeSample M = Series × List (Time × Val)` — una serie con la sua storia campionata.

---

## La metafora

La gallina di Prometea non chioccia, non scrive query e non genera YAML. **Pensa**. Sa cos'è il tempo, cos'è un valore, cos'è una serie. È il vocabolario condiviso senza cui ogni altra gallina parlerebbe una lingua diversa.

| Prometea          | Semantica / Prometheus                      |
|-------------------|---------------------------------------------|
| `Model`           | il contratto del backend                    |
| `Time`            | il dominio dei timestamp                    |
| `Val`             | il codominio dei valori campionati          |
| `Series`          | una time series con le sue etichette        |
| `PromType`        | la grammatica dei tipi di risposta          |
| `Denote M τ`      | il tipo Agda del risultato di una query     |
| la cresta         | `τ : PromType` — la forma della domanda     |
| senza Prometea    | DSL che inventano la semantica caso per caso|

---

## Come libreria

```nix
# flake.nix del tuo progetto
inputs.prometea.url = "github:avit-io/prometea";
inputs.prometea.inputs.nixpkgs.follows = "nixpkgs";

devShells.x86_64-linux.default =
  inputs.prometea.lib.mkShell {
    pkgs = nixpkgs.legacyPackages.x86_64-linux;
  };
```

```
# mio-progetto.agda-lib
name: mio-progetto
include: .
depend: standard-library prometea
```

```agda
open import Prometea.Core

-- Istanzia il modello con tipi concreti
concreto : Model
concreto = record
  { Time   = ℕ
  ; Val    = Float
  ; Series = String  -- nome metrica + etichette, semplificato
  }

-- Il tipo di una instant vector sotto questo modello
_ : Denote concreto InstantVector
_ = {!!}  -- List String, cioè lista di nomi di serie
```

### Come sviluppatore di Prometea

```bash
git clone https://github.com/avit-io/prometea
cd prometea
nix develop
agda Prometea/Core.agda   # typecheck immediato
```

---

## Struttura del progetto

```
prometea/
├── Prometea/
│   └── Core.agda        # Model · PromType · RangeSample · Denote
├── prometea.agda-lib
└── flake.nix            # packages.lib · lib.mkShell · devShells.default
```

Il flake espone:

| Output | Contenuto |
|---|---|
| `packages.lib` | la libreria Agda come derivazione Nix |
| `packages.default` | stesso di `lib` |
| `lib.mkShell` | devShell per i consumer con Agda + prometea in scope |
| `devShells.default` | devShell per sviluppare Prometea stessa |

---

## Relazione con l'ecosistema

```
Prometea.Core          ← semantica astratta (questo repo)
     │
     │  dipende da
     ▼
HenQL                  ← DSL tipata → prettyExpr : Expr M τ → String
     │
     │  dipende da
     ▼
agdovana               ← regole SRE verificate → YAML Prometheus
```

Prometea non importa nulla dall'ecosistema: dipende solo da `standard-library`. È la base della catena.

---

## Garanzie

- **`PromType` è chiuso** — `Scalar`, `InstantVector`, `RangeVector` sono gli unici tipi possibili. Nessuna query può restituire qualcosa di diverso.
- **`Denote` è totale** — ogni `PromType` ha una denotazione. Non ci sono casi non gestiti.
- **`Model` è parametrico** — nessun dettaglio di implementazione è sepolto nella semantica. La stessa definizione funziona su backend reali e su modelli di test.

---

## Contribuire

Se trovi un PromType che non è rappresentato, o una denotazione che non regge, apri una issue con il titolo: *"la gallina non conosce questo tipo"*.

---

## Licenza

MIT — il significato è libero.

---

*Prometea è la gallina che portò il modello semantico agli altri uccelli del pollaio.*
*Non chioccia. Contempla.*

> *«Prima di chiedere cosa fa una query, chiediti cosa significa il risultato.»*
