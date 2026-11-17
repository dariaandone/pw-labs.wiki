# 4. Limitarea cererilor

**Obiectiv:** protejați serverele din spate împotriva unui număr prea mare de cereri venite de la același client și observați ce primește clientul când depășește limita.

## Problema

Un client care trimite sute de cereri pe secundă poate bloca un server: un program scris greșit, un robot care copiază site-ul sau un atac care încearcă parole una după alta.

Unele pagini costă mai mult decât altele. O căutare, de exemplu, cere serverului să parcurgă multe date la fiecare cerere. Ea trebuie protejată prima.

Creați zona de căutare:

```bash
sudo mkdir -p /var/www/html/cautare
echo '<h1>Rezultatele cautarii</h1>' | sudo tee /var/www/html/cautare/index.html
```

## Trimiteți multe cereri deodată

**Predicție:** dacă trimiteți 20 de cereri cât de repede posibil către `/cautare/`, câte vor primi `200`?

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/cautare/; done; echo
```

| Parte                 | Ce face                                     |
| --------------------- | ------------------------------------------- |
| `seq 1 20`            | Generează numerele de la 1 la 20            |
| `-o /dev/null`        | Aruncă conținutul răspunsului               |
| `-w "%{http_code} "`  | Afișează doar codul de răspuns              |

## Cerința

Permiteți maximum **2 cereri pe secundă de la un client** (de la o adresă IP) către `/cautare/` și observați ce se întâmplă când limita este depășită. Cererile peste limită trebuie respinse cu codul `429 Too Many Requests`. Restul site-ului nu trebuie afectat.

## Rezolvare

Limitarea ratei cererilor se face cu modulul `ngx_http_limit_req_module`, în patru pași. Are două directive: una **definește** regula, alta o **aplică** într-un `location`.

**1. Definiți regula într-un fișier din `conf.d`:**

```bash
sudo nano /etc/nginx/conf.d/limitare.conf
```

Scrieți în el o singură linie:

```nginx
limit_req_zone $binary_remote_addr zone=lent:10m rate=2r/s;
```

| Parte                 | Ce înseamnă                                                 |
| --------------------- | ----------------------------------------------------------- |
| `$binary_remote_addr` | Limita se aplică separat pentru fiecare adresă IP           |
| `zone=lent:10m`       | Numele regulii (`lent`) și memoria folosită pentru evidență |
| `rate=2r/s`           | Cel mult 2 cereri pe secundă                                |

`limit_req_zone` este permisă doar în contextul `http`, deci nu poate sta într-un bloc `server`. Fișierele din `/etc/nginx/conf.d/` sunt citite automat în contextul `http`, de aceea regula se definește aici.

**2. Aplicați regula pe `/cautare/`.** Deschideți site-ul implicit:

```bash
sudo nano /etc/nginx/sites-available/default
```

Adăugați în blocul `server`, lângă celelalte `location`:

```nginx
    location /cautare/ {
        limit_req zone=lent;
        limit_req_status 429;
    }
```

`limit_req` aplică regula `lent` doar pe `/cautare/`, deci restul site-ului nu este afectat. Fără `limit_req_status 429;`, Nginx respinge cererile cu `503 Service Unavailable`, care sugerează greșit că serverul e defect.

**3. Testați configurația:**

```bash
sudo nginx -t
```

Dacă `nginx -t` afișează o eroare, corectați fișierul înainte de pasul următor.

**4. Aplicați configurația:**

```bash
sudo service nginx reload
```

Repetați acum rafala de 20 de cereri de la „Trimiteți multe cereri deodată" și comparați cu predicția voastră.

Nginx măsoară rata la nivel de milisecunde: `2r/s` înseamnă o cerere la fiecare 500 ms. De aceea, într-o rafală trimisă cât de repede posibil, trece de obicei doar prima cerere, nu două.

## Verificare

**Predicție:** din 20 de cereri trimise în rafală, câte vor trece? Ce cod vor primi celelalte?

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/cautare/; done; echo
```

Ați primit codul cerut? Dacă nu, verificați că ați adăugat `limit_req_status 429;` în `location /cautare/`: fără el, Nginx răspunde cu `503`.

**Investigație:**

1. Ce scrie în jurnalul de erori Nginx despre cererile respinse?

   ```bash
   sudo tail -n 3 /var/log/nginx/error.log
   ```

2. Ce coduri apar pentru aceste cereri în `/var/log/nginx/access.log`?
3. Ce cod au cererile respinse în jurnalul de acces? Comparați dimensiunea răspunsului (coloana de după cod) cu cea a unei cereri reușite.

   ```bash
   sudo grep cautare /var/log/nginx/access.log | tail -n 5
   ```

**Restul site-ului:**

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/; done; echo
```

**Din browser:** accesați `http://IP:PORT_SITE/cautare/` și apăsați **F5** în ritm normal, apoi foarte repede, de mai multe ori la rând. Ce observați?


## Ce ați construit în acest laborator

```mermaid
flowchart LR
    B([Browser])

    B -->|"HTTP · IP:PORT_SITE"| N80["Nginx :80"]
    B ==>|"HTTPS · IP:PORT_HTTPS<br/>conexiune criptată"| N443["Nginx :443"]

    N80 --> D1["/documente/<br/>listare dezactivată"]
    N80 --> A1["/admin/<br/>parolă<br/>vizibilă pe drum!"]
    N80 --> C["/cautare/<br/>max. 2 cereri/s per client"]

    N443 --> A2["/admin/<br/>parolă<br/>protejată pe drum"]

    classDef ok fill:#d4edda,stroke:#28a745,color:#000
    classDef warn fill:#fff3cd,stroke:#e0a800,color:#000
    classDef lim fill:#d1ecf1,stroke:#17a2b8,color:#000

    class A2,N443 ok
    class A1 warn
    class C lim
```

**Pasul următor:** [5. Ce nu poate face un server static](Lab3.5-Server-static)
