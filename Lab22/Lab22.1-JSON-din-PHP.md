# 1. JSON din PHP

**Obiectiv:** faceți o pagină PHP care nu răspunde cu HTML, ci cu date în format JSON: câte locuri sunt libere într-o zi, înăuntru și pe terasă.

## 1. Ce vrea formularul

Clientul alege o dată în formularul de rezervare. Ar fi util să vadă imediat dacă mai sunt locuri, fără să trimită formularul și fără să reîncarce pagina.

JavaScript-ul nu poate întreba direct MySQL: baza de date ascultă doar în container ([Lab 11.1](Lab11.1-Serverul-MySQL)). Întreabă serverul web, printr-o adresă specială, care răspunde doar cu datele:

```text
GET /api/ocupare.php?zi=2026-12-24

{
    "zi": "2026-12-24",
    "interior": { "rezervate": 9, "libere": 21 },
    "terasa": { "rezervate": 6, "libere": 14 }
}
```

O astfel de adresă, făcută pentru programe și nu pentru oameni, se numește **API**.

## 2. JSON

**JSON** (*JavaScript Object Notation*) e un format de text pentru date, cu aceleași forme ca obiectele și tablourile din JavaScript:

| JSON | PHP | JavaScript |
| ---- | --- | ---------- |
| `{"zi": "2026-12-24"}` | `['zi' => '2026-12-24']` | `{ zi: '2026-12-24' }` |
| `[1, 2, 3]` | `[1, 2, 3]` | `[1, 2, 3]` |
| `"text"`, `12`, `true`, `null` | `'text'`, `12`, `true`, `null` | la fel |

Cheile sunt **mereu** între ghilimele duble. PHP transformă un tablou în JSON cu `json_encode`, iar JavaScript îl citește direct.

## 3. Pagina

Creați folderul `api` și fișierul `api/ocupare.php`:

```php
<?php
// Lab 22: cate locuri sunt ocupate si cate libere intr-o zi, ca JSON.
// Folosire: /api/ocupare.php?zi=2026-12-24
require '../parti/functii.php';

// Cate persoane incap in fiecare zona
const LOCURI = ['interior' => 30, 'terasa' => 20];

header('Content-Type: application/json; charset=utf-8');

$zi = $_GET['zi'] ?? '';
if (!preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/', $zi)) {
    http_response_code(400);
    echo json_encode(['eroare' => 'Parametrul zi trebuie să fie o dată, de exemplu 2026-12-24.'], JSON_UNESCAPED_UNICODE);
    exit;
}

$cerere = db()->prepare(
    'SELECT zona, SUM(persoane) AS persoane FROM rezervari WHERE data = :zi GROUP BY zona'
);
$cerere->execute(['zi' => $zi]);
$ocupate = $cerere->fetchAll(PDO::FETCH_KEY_PAIR);

$raspuns = ['zi' => $zi];
foreach (LOCURI as $zona => $total) {
    $rezervate = (int) ($ocupate[$zona] ?? 0);
    $raspuns[$zona] = [
        'rezervate' => $rezervate,
        'libere'    => max(0, $total - $rezervate),
    ];
}

echo json_encode($raspuns, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
```

| Cod | Ce face |
| --- | ------- |
| `header('Content-Type: application/json; ...')` | spune browserului că răspunsul e JSON, nu HTML ([Lab 1.4](Lab1.4-Cerere-si-raspuns)) |
| `400` | *Bad Request*: cererea e greșită. Răspunsul de eroare e tot JSON, ca programul care întreabă să-l poată citi |
| `GROUP BY zona` + `FETCH_KEY_PAIR` | `['interior' => '9', 'terasa' => '6']` ([Lab 12.4](Lab12.4-Totaluri), [Lab 17.2](Lab17.2-Adaugarea)) |
| `$ocupate[$zona] ?? 0` | o zonă fără rezervări nu apare în rezultat |
| `(int)` | `SUM` vine din MySQL ca text. În JSON trebuie să fie număr |
| `max(0, ...)` | nu afișați „-2 locuri libere” dacă ați primit prea multe rezervări |
| `JSON_UNESCAPED_UNICODE` | diacriticele rămân diacritice, nu `ă` |
| `JSON_PRETTY_PRINT` | pe mai multe rânduri, ca să se citească ușor. Un program nu are nevoie de asta |

Nu există HTML, nici `antet.php`, nici `e()`: răspunsul nu e o pagină. `json_encode` se ocupă singur de ghilimelele și caracterele speciale din valori.

## 4. Încercați

În browser:

```text
http://IP:PORT_SITE/api/ocupare.php?zi=2026-12-24
```

Folosiți ziua de mâine. Firefox afișează JSON-ul frumos, cu un buton **Raw Data** pentru textul brut. Chrome îl afișează ca text.

Din terminal, cu antetele:

```bash
curl -i "localhost/api/ocupare.php?zi=$(date -d tomorrow +%F)"
curl -i "localhost/api/ocupare.php?zi=abc"
```

`$(date -d tomorrow +%F)` e data de mâine, scrisă de terminal. A doua comandă primește `400` și mesajul de eroare.

## 5. Experiment: ce date expuneți?

Pagina e publică: oricine o poate apela, pentru orice zi.

> **Întrebare:** de ce răspunde doar cu numere, fără numele clienților sau orele rezervărilor?

<details>
<summary>Răspuns</summary>

Pentru că oricine o poate citi. Formularul are nevoie doar de numărul de locuri libere. Dacă API-ul ar trimite și numele, telefoanele sau orele, oricine ar putea afla cine vine la cafenea și când, cerând fiecare zi pe rând, cu un program.

Un API trimite **exact** ce îi trebuie celui care îl folosește. E aceeași regulă ca la `SELECT` ([Lab 15.3](Lab15.3-Panoul-din-baza-de-date)): nu trimiteți date „pentru orice eventualitate”.

</details>

## Checkpoint

* Ce e un API? Cu ce diferă de o pagină obișnuită?
* Ce face `json_encode`? Ce face `JSON_UNESCAPED_UNICODE`?
* De ce trimite pagina antetul `Content-Type: application/json`?
* De ce răspunde și eroarea tot cu JSON?
* De ce nu trimite API-ul numele clienților?

**Pasul următor:** [2. fetch](Lab22.2-fetch)
