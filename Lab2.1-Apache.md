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

4. Cum verificați, înainte de modificare, că portul pe care vreți să-l folosiți este liber?

**Ipoteză:** formulați într-o propoziție de ce nu pornește Apache și ce trebuie schimbat.

> [!NOTE]
> Un port poate fi ocupat de un singur program pentru aceeași combinație **adresă IP + port**. Adresa `0.0.0.0` înseamnă „toate adresele serverului”, deci un program care ascultă pe `0.0.0.0:80` ocupă portul 80 pe toate adresele.

## Rezolvare

Alegeți un port liber și configurați Apache astfel încât să nu mai intre în conflict cu Nginx. În plus, site-ul lui implicit trebuie să-și ia fișierele din folderul nou `/var/www/apache`, care conține o pagină `index.html` cu textul **Răspuns de la Apache**.

> [!NOTE]
> Exemplele din paginile următoare folosesc portul **8080** pentru Apache. Dacă alegeți alt port, înlocuiți-l peste tot. Evitați 8081, pe care îl veți folosi în Lab 2.4.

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

`PORT_APACHE` este portul ales de voi.

```bash
curl -I localhost
curl -I localhost:PORT_APACHE
curl localhost:PORT_APACHE
sudo ss -tlnp
```

Ar trebui să aveți:

```text
localhost:80           → Nginx  → /var/www/html
localhost:PORT_APACHE  → Apache → /var/www/apache
```

Verificați că pagina voastră din Lab 1 este tot pe portul 80.

## Experiment

**Predicție:** dacă accesați `http://IP:PORT_APACHE` din browser, ce se va întâmpla?

Încercați. Explicați rezultatul folosind schema din [Mediul de lucru](Lab1.0-Mediul-de-lucru).

<details>
<summary>Comparați explicația voastră</summary>

Docker redirecționează spre container doar porturile stabilite la crearea containerului (de exemplu `PORT_SITE` → 80). Faptul că Apache ascultă pe un port **în container** nu face acel port accesibil din exterior: pe laptopul laboratorului nu există nicio regulă care să trimită cereri către el.

</details>

## Checkpoint

* Explicați de ce Apache nu putea porni înainte de modificarea portului.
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
