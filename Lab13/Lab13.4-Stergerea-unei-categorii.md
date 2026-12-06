# 4. Ștergerea unei categorii

**Obiectiv:** decideți ce se întâmplă cu produsele atunci când li se șterge categoria și încercați cele trei variante pe care le oferă MySQL.

## 1. Experiment: ștergeți deserturile

Proprietarul nu mai vrea secțiunea de deserturi:

```sql
DELETE FROM categorii WHERE nume = 'Deserturi';
```

**Predicție:** ce se întâmplă cu cele trei deserturi din `produse`?

<details>
<summary>Ce se întâmplă</summary>

```text
ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key constraint fails
(`cafenea`.`produse`, CONSTRAINT `fk_produse_categorie` FOREIGN KEY (`categorie_id`) REFERENCES `categorii` (`id`))
```

Serverul refuză. După ștergere, deserturile ar arăta spre categoria 2, care nu ar mai exista. Asta e exact ce interzice cheia străină. Mesajul spune acum *parent row*: încercați să ștergeți „părintele” unor rânduri.

</details>

Acesta e comportamentul implicit, numit `RESTRICT`. Există încă două variante. Le încercați pe rând.

## 2. `CASCADE`: se șterg și produsele

O regulă de cheie străină nu se modifică, ci se șterge și se adaugă din nou, cu altă variantă:

```sql
ALTER TABLE produse DROP FOREIGN KEY fk_produse_categorie;

ALTER TABLE produse ADD CONSTRAINT fk_produse_categorie
    FOREIGN KEY (categorie_id) REFERENCES categorii (id) ON DELETE CASCADE;
```

`ON DELETE CASCADE`: când se șterge categoria, se șterg **și produsele ei**.

Încercați ștergerea, într-o tranzacție ([Lab 13.1](Lab13.1-Modificare-si-stergere)):

```sql
START TRANSACTION;
DELETE FROM categorii WHERE nume = 'Deserturi';
SELECT nume FROM produse;
```

<details>
<summary>Ce se întâmplă</summary>

Ștergerea reușește, iar cheesecake-ul, brioșa și tarta au dispărut din `produse`. Ați cerut ștergerea unui singur rând, iar serverul a șters patru. `Query OK, 1 row affected` nu spune nimic despre celelalte trei.

</details>

Anulați:

```sql
ROLLBACK;
SELECT COUNT(*) FROM produse;
```

Produsele sunt la loc.

## 3. `SET NULL`: produsele rămân fără categorie

```sql
ALTER TABLE produse DROP FOREIGN KEY fk_produse_categorie;

ALTER TABLE produse ADD CONSTRAINT fk_produse_categorie
    FOREIGN KEY (categorie_id) REFERENCES categorii (id) ON DELETE SET NULL;

START TRANSACTION;
DELETE FROM categorii WHERE nume = 'Deserturi';
SELECT nume, categorie_id FROM produse;
```

<details>
<summary>Ce se întâmplă</summary>

Deserturile rămân în `produse`, cu `categorie_id` = `NULL`. Gândiți-vă la [pagina 3](Lab13.3-JOIN): meniul se face cu `JOIN`, deci ele dispar de pe site, deși sunt încă în tabel.

`SET NULL` merge doar dacă `categorie_id` poate fi `NULL`. Dacă ați fi scris `categorie_id INT NOT NULL`, serverul ar fi refuzat regula.

</details>

```sql
ROLLBACK;
```

## 4. Ce alegeți?

| Variantă | La ștergerea categoriei | Potrivit când |
| -------- | ----------------------- | ------------- |
| `RESTRICT` (implicit) | refuză, cât timp are produse | rândurile „copil” au valoare proprie. Utilizatorul le mută sau le șterge întâi, conștient |
| `CASCADE` | șterge și produsele | „copiii” nu au sens fără „părinte”. De exemplu, rândurile unei comenzi, fără comandă |
| `SET NULL` | produsele rămân fără categorie | legătura e opțională, iar rândurile trebuie păstrate |

> **Întrebare:** ce alegeți pentru cafenea? Gândiți-vă la un angajat care șterge din greșeală o categorie din panoul de administrare.

<details>
<summary>Răspuns</summary>

`RESTRICT`. Produsele au prețuri și istoric. O ștergere din greșeală, cu `CASCADE`, ar lua cu ea jumătate din meniu, fără nicio întrebare. Cu `RESTRICT`, site-ul afișează un mesaj ca „Categoria mai are 3 produse. Mutați-le sau ștergeți-le întâi.”, iar decizia rămâne la om.

Alt exemplu, aceeași bază de date: o rezervare legată de un client. Dacă clientul își șterge contul, rezervările lui viitoare ar putea fi șterse și ele (`CASCADE`), dar cele trecute sunt contabilitate și ar trebui păstrate. Nu există o variantă bună pentru orice: alegerea depinde de ce înseamnă datele.

</details>

Puneți regula înapoi la `RESTRICT`:

```sql
ALTER TABLE produse DROP FOREIGN KEY fk_produse_categorie;

ALTER TABLE produse ADD CONSTRAINT fk_produse_categorie
    FOREIGN KEY (categorie_id) REFERENCES categorii (id) ON DELETE RESTRICT;
```

Și verificați că o categorie **fără** produse se poate șterge:

```sql
DELETE FROM categorii WHERE nume = 'Sandvișuri';
SELECT * FROM categorii ORDER BY id;
```

> [!IMPORTANT]
> În Tema 2, cerința D1 vă cere să alegeți ce se întâmplă cu înregistrările când se șterge o categorie și să explicați alegerea în raport, la „Trei decizii”. Răspunsul bun nu e o anumită variantă, ci motivul pentru care se potrivește cu datele voastre.

## Checkpoint

* Ce face implicit MySQL când ștergeți o categorie care are produse?
* Ce face `ON DELETE CASCADE`? De ce e periculos?
* Ce face `ON DELETE SET NULL`? Ce condiție trebuie să respecte coloana?
* Cum schimbați varianta unei chei străine?
* Ce variantă ați alege pentru subiectul vostru din Tema 2? De ce?

**Pasul următor:** [Provocări opționale](Lab13-Provocari)

**Laboratorul următor:** [Laborator 14: Pregătire](Lab14.0-Pregatire)
