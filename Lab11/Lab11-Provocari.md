# Laborator 11: Provocări opționale

## 1. Comanda `CREATE TABLE` a tabelului

Ați creat `rezervari` cu o comandă scrisă de voi. Cereți-i serverului comanda, așa cum o vede el:

```sql
SHOW CREATE TABLE rezervari\G
```

**Întrebări:**

* Ce a adăugat serverul față de comanda voastră?
* Ce înseamnă `ENGINE=InnoDB`, `CHARSET=utf8mb4` și `COLLATE=utf8mb4_0900_ai_ci`?

<details>
<summary>Răspuns</summary>

* Ghilimele întoarse în jurul numelor (`` `nume` ``), `DEFAULT NULL` la coloanele opționale, valoarea următoare a lui `AUTO_INCREMENT`.
* **InnoDB** e partea din MySQL care păstrează datele pe disc. Ea se ocupă de cheile străine și de tranzacții, pe care le veți folosi în Laboratorul 13.
* **utf8mb4** e codificarea textului: UTF-8 complet, cu diacritice și emoji.
* **utf8mb4_0900_ai_ci** e regula de comparare a textului: `ci` (*case insensitive*) înseamnă că `'Ana' = 'ana'`, iar `ai` (*accent insensitive*) înseamnă că `'ă' = 'a'`. Veți vedea efectul în [Lab 12.2](Lab12.2-Filtrare).

`SHOW CREATE TABLE` vă dă exact comenzile `CREATE TABLE` cu care ați crea din nou tabelul.

</details>

## 2. Câți octeți are un caracter?

```sql
SELECT LENGTH('a'), LENGTH('ă'), LENGTH('🍰'), CHAR_LENGTH('🍰');
```

`LENGTH` numără octeții, `CHAR_LENGTH` numără caracterele.

**Întrebări:**

* De ce `ă` are 2 octeți, iar `a` doar unul?
* Ce înseamnă `mb4` din `utf8mb4`?
* În Lab 9, ați verificat lungimea numelui cu `mb_strlen`, nu cu `strlen`. Ce legătură are?

<details>
<summary>Răspuns</summary>

În UTF-8, literele din alfabetul englez ocupă un octet, diacriticele românești doi, iar emoji-urile patru. `mb4` înseamnă *multi-byte, 4*: până la 4 octeți pe caracter.

Vechea codificare a MySQL, `utf8` (numită acum `utf8mb3`), primea cel mult 3 octeți pe caracter, deci niciun emoji. Încercați `SELECT CONVERT('🍰' USING utf8mb3);`: apare `?`. De aceea folosiți mereu `utf8mb4`.

`strlen('ă')` dă 2, ca `LENGTH`. `mb_strlen('ă')` dă 1, ca `CHAR_LENGTH`. `VARCHAR(100)` numără caractere, deci regula din PHP și cea din tabel se potrivesc doar cu `mb_strlen`.

</details>

## 3. Tabelul pentru recenzii

Cafeneaua vrea să primească recenzii: produsul, o notă de la 1 la 5, un text opțional și momentul în care a fost scrisă recenzia.

Creați tabelul `recenzii`. Încercați apoi să adăugați o recenzie cu nota 7.

<details>
<summary>Indiciu</summary>

Niciun tip de date nu primește doar numerele de la 1 la 5. Căutați ce face `CHECK` în MySQL.

</details>

<details>
<summary>Soluție</summary>

```sql
CREATE TABLE recenzii (
    id INT AUTO_INCREMENT PRIMARY KEY,
    produs_id INT NOT NULL,
    nota TINYINT UNSIGNED NOT NULL CHECK (nota BETWEEN 1 AND 5),
    text VARCHAR(1000) NULL,
    creata_la DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO recenzii (produs_id, nota) VALUES (1, 7);
```

```text
ERROR 3819 (HY000): Check constraint 'recenzii_chk_1' is violated.
```

`CHECK` adaugă o regulă proprie coloanei. Încercați și `INSERT INTO recenzii (produs_id, nota) VALUES (99, 5);`. Intră, deși produsul 99 nu există. Cum legați recenzia de un produs care există cu adevărat aflați în [Lab 13.2](Lab13.2-Categorii-si-cheia-straina).

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 12: Pregătire](Lab12.0-Pregatire)
