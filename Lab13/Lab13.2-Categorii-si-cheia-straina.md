# 2. Categorii și cheia străină

**Obiectiv:** împărțiți meniul în categorii, păstrate într-un tabel separat, și legați produsele de ele printr-o cheie străină, pe care serverul o verifică singur.

## 1. De ce un tabel separat?

Pe site, meniul are secțiuni: Cafea, Deserturi. Cea mai simplă idee ar fi o coloană de text în `produse`:

| id | nume | categorie |
| -- | ---- | --------- |
| 1 | Espresso | Cafea |
| 2 | Cappuccino | cafea |
| 5 | Cheesecake cu vișine | Deserturi |
| 6 | Brioșă cu afine | Desert |

> **Întrebare:** ce probleme vedeți? Ce se întâmplă când proprietarul redenumește „Deserturi” în „Dulciuri”?

<details>
<summary>Răspuns</summary>

* **Greșelile de scriere** creează categorii noi: „Desert” e o categorie diferită de „Deserturi”, cu un singur produs. `GROUP BY categorie` ar arăta două grupuri.
* **Redenumirea** înseamnă modificarea fiecărui produs din categorie. Dacă uitați unul, rămâne singur, într-o categorie veche.
* **Nu se poate face o listă de categorii** fără produse: o categorie nouă, încă goală, nu apare nicăieri.

Soluția: fiecare categorie e scrisă **o singură dată**, într-un tabel al ei. Produsul păstrează doar numărul categoriei.

</details>

```text
categorii                 produse
+----+-----------+        +----+----------------------+--------------+
| id | nume      |        | id | nume                 | categorie_id |
+----+-----------+        +----+----------------------+--------------+
|  1 | Cafea     | ◀──────|  1 | Espresso             |            1 |
|  2 | Deserturi | ◀──┐   |  2 | Cappuccino           |            1 |
+----+-----------+    └───|  5 | Cheesecake cu vișine |            2 |
                          +----+----------------------+--------------+
```

Redenumirea categoriei înseamnă acum un singur `UPDATE`, pe un singur rând din `categorii`.

## 2. Tabelul `categorii`

```sql
CREATE TABLE categorii (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nume VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO categorii (nume) VALUES ('Cafea'), ('Deserturi'), ('Băuturi reci');

SELECT * FROM categorii ORDER BY id;
```

`UNIQUE`: două categorii nu pot avea același nume.

**Experiment.** Încercați să adăugați categoria „cafea”, cu literă mică:

```sql
INSERT INTO categorii (nume) VALUES ('cafea');
```

<details>
<summary>Ce se întâmplă</summary>

```text
ERROR 1062 (23000): Duplicate entry 'cafea' for key 'categorii.nume'
```

Regula de comparare din [Lab 12.2](Lab12.2-Filtrare) se aplică și aici: `'cafea'` și `'Cafea'` sunt același nume. Nici „Băuturi reci” și „Bauturi reci” nu pot exista împreună.

</details>

## 3. Legătura

Adăugați în `produse` coloana care păstrează numărul categoriei:

```sql
ALTER TABLE produse ADD categorie_id INT NULL;
```

`ALTER TABLE` schimbă structura unui tabel care există deja, fără să piardă rândurile. Coloana nouă e `NULL` la toate produsele.

Acum regula care face din ea o legătură:

```sql
ALTER TABLE produse ADD CONSTRAINT fk_produse_categorie
    FOREIGN KEY (categorie_id) REFERENCES categorii (id);
```

| Parte | Ce înseamnă |
| ----- | ----------- |
| `ADD CONSTRAINT fk_produse_categorie` | adaugă o regulă, cu numele `fk_produse_categorie`. `fk` vine de la *foreign key* |
| `FOREIGN KEY (categorie_id)` | coloana `categorie_id` e o **cheie străină** |
| `REFERENCES categorii (id)` | valoarea ei trebuie să existe în coloana `id` a tabelului `categorii` |

Tipul coloanei trebuie să fie același de ambele părți: `INT` și `INT`.

## 4. Fiecare produs în categoria lui

```sql
UPDATE produse SET categorie_id = 1 WHERE id IN (1, 2, 3, 4);
UPDATE produse SET categorie_id = 2 WHERE id IN (5, 6, 7);
UPDATE produse SET categorie_id = 3 WHERE id = 8;

SELECT id, nume, categorie_id FROM produse;
```

Verificați: cafelele au 1, deserturile 2, limonada 3. Dacă `id`-urile produselor voastre sunt altele (de exemplu, ați rulat de două ori fișierul cu meniul), ajustați listele.

## 5. Experiment: o categorie care nu există

```sql
UPDATE produse SET categorie_id = 99 WHERE id = 1;
```

**Predicție:** reușește?

<details>
<summary>Ce se întâmplă</summary>

```text
ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails
(`cafenea`.`produse`, CONSTRAINT `fk_produse_categorie` FOREIGN KEY (`categorie_id`) REFERENCES `categorii` (`id`))
```

Nu există categoria 99, deci serverul refuză. La fel ar refuza un `INSERT` cu o categorie inexistentă.

Mesajul spune *child row*: produsul e „copilul”, categoria e „părintele”. Un copil nu poate arăta spre un părinte care nu există.

</details>

Cheia străină vă apără de greșelile din cod: chiar dacă un formular de pe site trimite o categorie greșită, în baza de date nu ajunge un produs fără categorie existentă.

```sql
DESCRIBE produse;
```

La `categorie_id`, coloana `Key` arată `MUL`: serverul a creat singur un index pe ea. Despre indexuri, în [Lab 14.1](Lab14.1-Indexuri).

## Checkpoint

* De ce categoriile stau într-un tabel separat și nu ca text în `produse`?
* Ce face `UNIQUE`? De ce `'cafea'` și `'Cafea'` sunt considerate același nume?
* Ce face `ALTER TABLE`?
* Ce verifică o cheie străină?
* Ce eroare primiți când un produs arată spre o categorie inexistentă?

**Pasul următor:** [3. Interogări pe mai multe tabele](Lab13.3-JOIN)
