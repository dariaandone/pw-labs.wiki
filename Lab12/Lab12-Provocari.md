# Laborator 12: Provocări opționale

## 1. Ora de vârf

La ce oră se fac cele mai multe rezervări? Socotiți după ora fixă: 18:00 și 18:30 intră amândouă la ora 18.

<details>
<summary>Indiciu</summary>

`HOUR(ora)` dă doar ora: `HOUR('18:30')` e `18`. Grupați după ea.

</details>

<details>
<summary>Soluție</summary>

```sql
SELECT HOUR(ora) AS ora, COUNT(*) AS rezervari
FROM rezervari
GROUP BY HOUR(ora)
ORDER BY rezervari DESC
LIMIT 1;
```

Pentru tot programul, pe ore, scoateți `LIMIT 1` și ordonați după `ora`.

</details>

## 2. Clienții care revin

Găsiți telefoanele care apar în mai multe rezervări și numărul de rezervări al fiecăruia.

**Întrebare:** de ce grupați după telefon și nu după nume?

<details>
<summary>Soluție</summary>

```sql
SELECT telefon, COUNT(*) AS rezervari
FROM rezervari
GROUP BY telefon
HAVING COUNT(*) > 1;
```

Două persoane diferite pot avea același nume. Uitați-vă după „Sorin Dinu”: apare cu două telefoane diferite. Iar același client poate scrie numele o dată cu diacritice, o dată fără. Telefonul identifică mai sigur o persoană.

Pentru a vedea și numele: `SELECT telefon, MIN(nume), COUNT(*) ...`. `MIN(nume)` alege un nume din grup, deci e permis lângă `GROUP BY`.

</details>

## 3. Lista pentru newsletter

Cafeneaua trimite oferta săptămânii pe e-mail. Faceți lista adreselor: doar clienții care au bifat newsletterul, fiecare adresă o singură dată, în ordine alfabetică.

<details>
<summary>Soluție</summary>

```sql
SELECT DISTINCT email
FROM rezervari
WHERE newsletter = TRUE AND email IS NOT NULL
ORDER BY email;
```

`newsletter = TRUE` e același lucru cu `newsletter = 1`. Condiția `email IS NOT NULL` e necesară: formularul din `rezervare.php` lasă bifat newsletterul și fără e-mail, iar `rezerva.php` nu verifică asta.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 13: Pregătire](Lab13.0-Pregatire)
