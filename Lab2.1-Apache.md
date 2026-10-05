# 1. Apache lângă Nginx

**Obiectiv:** instalați un al doilea server web, Apache, și găsiți singuri cum îl faceți să funcționeze lângă Nginx.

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

## Rezolvare

Faceți modificările astfel încât:

* Apache să asculte pe portul **8080**;
* site-ul lui implicit să-și ia fișierele din folderul nou `/var/www/apache`, care conține o pagină `index.html` cu textul **Răspuns de la Apache**.

> [!NOTE]
> 8080 este o alegere pentru acest laborator, nu o regulă. Orice port liber ar funcționa.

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

Blocați? Vedeți [indiciile pentru 2.1](Indicii-Lab2#lab-21).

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

Încercați. Explicați rezultatul folosind schema din [Mediul de lucru](Lab1-0-Mediul-de-lucru).

## Checkpoint

* De ce nu pot două programe să asculte simultan pe aceeași adresă și același port?
* Cum ați demonstra cuiva, cu o singură comandă, ce server răspunde pe un port?
* Apache rulează, dar nu poate fi accesat din browser. Este o problemă sau un avantaj? În pasul următor veți vedea de ce.

Completați tabelul:

|                                    | Nginx | Apache |
| ---------------------------------- | ----- | ------ |
| Portul folosit acum                |       |        |
| Folderul de configurare            |       |        |
| Jurnalul de cereri                 |       |        |
| Comanda de testare a configurației |       |        |

**Pasul următor:** [2. Reverse proxy](Lab2.2-Reverse-proxy)
