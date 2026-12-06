# Laborator 13: Provocări opționale

## 1. Prețul mediu pe categorie

Afișați, pentru fiecare categorie, numărul de produse, prețul cel mai mic, cel mai mare și prețul mediu, rotunjit la o zecimală.

<details>
<summary>Soluție</summary>

```sql
SELECT c.nume AS categorie,
       COUNT(p.id) AS produse,
       MIN(p.pret) AS minim,
       MAX(p.pret) AS maxim,
       ROUND(AVG(p.pret), 1) AS mediu
FROM categorii c
LEFT JOIN produse p ON p.categorie_id = c.id
GROUP BY c.id, c.nume
ORDER BY c.nume;
```

</details>

## 2. Redenumirea unei categorii

Proprietarul vrea „Dulciuri” în loc de „Deserturi”. Faceți schimbarea, apoi afișați meniul cu `JOIN`.

**Întrebare:** câte rânduri ați modificat? Câte ar fi trebuit modificate dacă numele categoriei era scris în fiecare produs?

<details>
<summary>Soluție</summary>

```sql
UPDATE categorii SET nume = 'Dulciuri' WHERE nume = 'Deserturi';
```

Un singur rând. Cu o coloană de text în `produse`, ar fi fost trei, câte unul pentru fiecare desert, iar unul uitat ar fi rămas singur în „Deserturi”.

</details>

## 3. Recenziile, legate de produse

Dacă ați făcut provocarea 3 din [Lab 11](Lab11-Provocari), tabelul `recenzii` primea și recenzii pentru produse inexistente. Adăugați o cheie străină de la `recenzii.produs_id` la `produse.id`.

**Întrebări:**

* Ce se întâmplă cu recenzia pentru produsul 99, deja în tabel, când adăugați cheia?
* Ce variantă alegeți la ștergerea unui produs: `RESTRICT`, `CASCADE` sau `SET NULL`? De ce?

<details>
<summary>Soluție</summary>

```sql
DELETE FROM recenzii WHERE produs_id NOT IN (SELECT id FROM produse);

ALTER TABLE recenzii ADD CONSTRAINT fk_recenzii_produs
    FOREIGN KEY (produs_id) REFERENCES produse (id) ON DELETE CASCADE;
```

Cât timp există o recenzie pentru un produs inexistent, serverul refuză cheia: regula trebuie să fie respectată de toate rândurile existente. Prima comandă le șterge pe cele fără pereche. `NOT IN (SELECT ...)` înseamnă „nu se află în lista de `id`-uri din `produse`”.

`CASCADE` e o alegere bună: o recenzie despre un produs care nu mai există nu mai are sens. `RESTRICT` ar împiedica ștergerea oricărui produs cu recenzii. `SET NULL` nu merge, pentru că `produs_id` e `NOT NULL`.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 14: Pregătire](Lab14.0-Pregatire)
