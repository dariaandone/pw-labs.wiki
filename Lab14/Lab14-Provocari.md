# Laborator 14: Provocări opționale

## 1. Căutarea după telefon

Când sună un client, angajatul îi caută rezervările după numărul de telefon. Verificați cu `EXPLAIN` cum caută serverul acum, apoi faceți căutarea rapidă.

<details>
<summary>Soluție</summary>

```sql
EXPLAIN SELECT * FROM rezervari WHERE telefon = '0744555666'\G
CREATE INDEX idx_telefon ON rezervari (telefon);
EXPLAIN SELECT * FROM rezervari WHERE telefon = '0744555666'\G
```

Înainte: `type: ALL`. După: `type: ref`, `key: idx_telefon`. Cu doar câteva zeci de rezervări, diferența de timp nu se vede. Se vede în `rows`.

**Întrebare suplimentară:** încercați `WHERE telefon = 744555666`, fără ghilimele. Mai folosește serverul indexul? De ce?

<details>
<summary>Răspuns</summary>

Nu. Ați comparat un text cu un număr, deci serverul transformă fiecare telefon din tabel în număr înainte să-l compare. Indexul e ordonat după text, nu după număr, deci nu ajută. Încă un motiv ca tipul valorii căutate să fie același cu tipul coloanei.

</details>

</details>

## 2. Un utilizator doar pentru citire

Contabilul cafenelei face rapoarte despre rezervări. Are nevoie să le citească, nimic altceva. Creați utilizatorul `boabe_raport`, care poate doar citi și doar tabelul `rezervari`. Verificați că nu poate citi `produse` și nu poate șterge nimic.

<details>
<summary>Soluție</summary>

```sql
CREATE USER 'boabe_raport'@'localhost' IDENTIFIED BY 'Rapoarte-2026';
GRANT SELECT ON cafenea.rezervari TO 'boabe_raport'@'localhost';
SHOW GRANTS FOR 'boabe_raport'@'localhost';
```

`cafenea.rezervari`, nu `cafenea.*`: dreptul se poate da pe un singur tabel.

Ca să ștergeți utilizatorul, după ce ați terminat:

```sql
DROP USER 'boabe_raport'@'localhost';
```

</details>

## 3. Refacerea într-o bază separată

Înainte să refaceți o copie peste baza reală, e mai sigur să o încercați într-o bază separată. Refaceți `~/cafenea.sql` într-o bază nouă, `cafenea_test`, comparați numărul de rezervări din cele două baze, apoi ștergeți `cafenea_test`.

<details>
<summary>Soluție</summary>

```bash
sudo mysql -e "CREATE DATABASE cafenea_test"
sudo mysql cafenea_test < ~/cafenea.sql
sudo mysql -e "SELECT COUNT(*) FROM cafenea.rezervari; SELECT COUNT(*) FROM cafenea_test.rezervari;"
sudo mysql -e "DROP DATABASE cafenea_test"
```

`cafenea_test.rezervari` înseamnă tabelul `rezervari` din baza `cafenea_test`: așa folosiți tabele din mai multe baze în aceeași comandă, fără `USE`.

Fișierul nu conține numele bazei: `mysqldump cafenea` scrie doar tabelele. De aceea îl puteți reface în orice bază.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 15: Pregătire](Lab15.0-Pregatire)
