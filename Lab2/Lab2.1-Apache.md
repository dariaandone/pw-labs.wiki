# 1. Apache lângă Nginx

**Obiectiv:** instalați un al doilea server web, Apache.

Nginx și Apache sunt cele mai folosite servere web. În acest laborator, Apache va fi serverul „din spate”, la care Nginx trimite cererile. Mai întâi trebuie să-l faceți să pornească.

## Problema

Instalați Apache și încercați să-l porniți:

```bash
sudo apt install -y apache2
sudo service apache2 start
```

> [!NOTE]
> La instalare pot apărea mesaje de eroare legate de pornirea serviciului. Le veți înțelege imediat.

## Predicție

Înainte să citiți mesajele afișate, răspundeți: ce credeți că împiedică pornirea? Ce știți deja despre portul 80?

## Investigație

1. Citiți mesajul afișat de `service apache2 start`. Ce adresă și ce port încearcă Apache să folosească?
2. Aflați cine folosește deja acel port. Ați văzut comanda în Lab 1.3.
3. Găsiți în configurația Apache unde este stabilit portul. Toate fișierele lui sunt în `/etc/apache2`. Căutați cuvântul `Listen`:

   ```bash
   grep -rn "Listen" /etc/apache2/
   ```

   Căutați și unde apare portul în configurația site-ului implicit:

   ```bash
   grep -rn ":80" /etc/apache2/sites-available/
   ```

4. Cum verificați, înainte de modificare, că portul 8080 este liber?

**Ipoteză:** formulați într-o propoziție de ce nu pornește Apache și ce trebuie schimbat.

> [!NOTE]
> Un port poate fi ocupat de un singur program pentru aceeași combinație **adresă IP + port**. Adresa `0.0.0.0` înseamnă „toate adresele serverului”, deci un program care ascultă pe `0.0.0.0:80` ocupă portul 80 pe toate adresele.

## Rezolvare

Mutați Apache pe portul **8080**, astfel încât să nu mai intre în conflict cu Nginx. În plus, site-ul lui implicit trebuie să-și ia fișierele din folderul nou `/var/www/apache`, care conține o pagină `index.html` cu textul **Raspuns de la Apache**.

> [!NOTE]
> Paginile următoare folosesc portul 8080 pentru Apache. Docker nu expune acest port, deci browserul nu poate ajunge direct la Apache. Restul laboratorului se bazează pe asta.

| Ce vreți                 | Directiva Apache | Echivalentul Nginx |
| ------------------------ | ---------------- | ------------------ |
| Portul de ascultare      | `Listen`         | `listen`           |
| Site-ul pe un anumit port | `<VirtualHost *:PORT>` | `server { listen PORT; }` |
| Folderul cu fișiere      | `DocumentRoot`   | `root`             |

După modificări, verificați configurația, apoi porniți serverul:

```bash
sudo apache2ctl configtest
sudo service apache2 start
```

Un avertisment `AH00558` despre `ServerName` nu împiedică pornirea.

Blocați? Deschideți indiciile pe rând și încercați din nou după fiecare. Soluția completă este ultima variantă, nu prima.

<details>
<summary>Indiciul 1: portul ocupat</summary>

Mesajul `could not bind to address 0.0.0.0:80` înseamnă că portul 80 este ocupat. `sudo ss -tlnp` vă arată de cine.

</details>

<details>
<summary>Indiciul 2: unde se schimbă portul</summary>

Portul apare în **două** fișiere: `/etc/apache2/ports.conf` (directiva `Listen`) și `/etc/apache2/sites-available/000-default.conf` (în `<VirtualHost *:80>`). Trebuie modificat în ambele.

</details>

<details>
<summary>Indiciul 3: folderul site-ului</summary>

Folderul `/var/www/apache` nu există. Creați-l, puneți în el `index.html`, apoi schimbați `DocumentRoot` în `000-default.conf`.

</details>

<details>
<summary>Arată soluția completă</summary>

```bash
sudo mkdir -p /var/www/apache
echo '<h1>Raspuns de la Apache</h1>' | sudo tee /var/www/apache/index.html
sudo nano /etc/apache2/ports.conf
```

`Listen 80` → `Listen 8080`

```bash
sudo nano /etc/apache2/sites-available/000-default.conf
```

`<VirtualHost *:80>` → `<VirtualHost *:8080>`
`DocumentRoot /var/www/html` → `DocumentRoot /var/www/apache`

```bash
sudo apache2ctl configtest
sudo service apache2 start
curl localhost:8080
```

Apache nu putea porni pentru că încerca să asculte pe `0.0.0.0:80`, combinație deja ocupată de Nginx.

</details>

## Verificare

```bash
curl -I localhost
curl -I localhost:8080
curl localhost:8080
sudo ss -tlnp
```

Ar trebui să aveți:

```text
localhost:80    → Nginx  → /var/www/html
localhost:8080  → Apache → /var/www/apache
```

Verificați că pagina voastră din Lab 1 este tot pe portul 80.

## Experiment

**Predicție:** dacă accesați `http://IP:8080` din browser, ce se va întâmpla?

Încercați și explicați rezultatul.

## Checkpoint

* Explicați de ce Apache nu putea porni înainte de modificarea portului.
* De ce nu pot două programe să asculte simultan pe aceeași adresă și același port?
* Cum ați demonstra cuiva, cu o singură comandă, ce server răspunde pe un port?

Completați tabelul:

|                                    | Nginx | Apache |
| ---------------------------------- | ----- | ------ |
| Portul folosit acum                |       |        |
| Folderul de configurare            |       |        |
| Jurnalul de cereri                 |       |        |
| Comanda de testare a configurației |       |        |

**Pasul următor:** [2. Reverse proxy](Lab2/Lab2.2-Reverse-proxy)
