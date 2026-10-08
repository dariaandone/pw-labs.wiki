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

## Atacați-vă propriul server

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

Găsiți în documentația Nginx modulul care limitează **rata cererilor** (nu numărul de conexiuni). Citiți acolo:

* unde se definește regula (și în ce context este permisă directiva);
* cum se aplică regula într-un bloc `location`;
* ce cod de răspuns trimite Nginx implicit pentru cererile respinse.

> [!NOTE]
> Fișierele din `/etc/nginx/conf.d/` sunt citite automat de Nginx, în contextul `http`. Sunt locul potrivit pentru reguli folosite de mai multe site-uri.

### Ajutor

Blocați? Deschideți indiciile pe rând și încercați din nou după fiecare. Soluția completă este ultima variantă, nu prima.

<details>
<summary>Indiciul 1: modulul</summary>

Modulul este `ngx_http_limit_req_module`. Are două directive principale: una care **definește** regula (o zonă de memorie, cheia după care se numără și rata) și una care o **aplică** într-un `location`.

</details>

<details>
<summary>Indiciul 2: unde se pun directivele</summary>

`limit_req_zone` este permisă doar în contextul `http`, deci nu într-un bloc `server`. Puneți-o într-un fișier nou din `/etc/nginx/conf.d/`. `limit_req` se pune în `location /cautare/`. Cheia pentru „un client” este adresa lui: `$binary_remote_addr`.

</details>

<details>
<summary>Indiciul 3: codul de răspuns</summary>

Implicit, Nginx respinge cererile peste limită cu `503 Service Unavailable`. Codul se schimbă cu directiva `limit_req_status`.

</details>

<details>
<summary>Arată soluția completă</summary>

`/etc/nginx/conf.d/limitare.conf`:

```nginx
limit_req_zone $binary_remote_addr zone=lent:10m rate=2r/s;
```

În site-ul implicit:

```nginx
	location /cautare/ {
		limit_req zone=lent;
		limit_req_status 429;
	}
```

```bash
sudo nginx -t && sudo service nginx reload
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/cautare/; done; echo
```

| Parte                 | Ce înseamnă                                                 |
| --------------------- | ----------------------------------------------------------- |
| `$binary_remote_addr` | Limita se aplică separat pentru fiecare adresă IP           |
| `zone=lent:10m`       | Numele regulii (`lent`) și memoria folosită pentru evidență |
| `rate=2r/s`           | Cel mult 2 cereri pe secundă                                |

Nginx măsoară rata la nivel de milisecunde: `2r/s` înseamnă o cerere la fiecare 500 ms. De aceea, într-o rafală trimisă cât de repede posibil, trece de obicei doar prima cerere, nu două.

Fără `limit_req_status`, Nginx răspunde `503`, ceea ce sugerează greșit că serverul e defect. În jurnalul de erori apare `limiting requests, excess: ... by zone "lent"`. În jurnalul de acces, cererile respinse apar cu `429` și un răspuns mic: Nginx le oprește înainte să citească fișierul. Limita pe adresă IP îi tratează ca pe un singur client pe toți cei care ies prin aceeași adresă.

</details>

## Verificare

**Predicție:** din 20 de cereri trimise în rafală, câte vor trece? Ce cod vor primi celelalte?

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/cautare/; done; echo
```

Ați primit codul cerut? Dacă nu, comparați cu ce ați citit în documentație despre codul implicit și reparați.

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

## Checkpoint

* Câte cereri din rafală au trecut? Era ce ați prezis? Dacă nu, care a fost cauza?
* Ce altă zonă a unui site ați proteja la fel? Gândiți-vă la pagina 2.
* De ce `429` este un cod mai potrivit decât `503` pentru această situație?
* Limita este pe adresă IP. Ce problemă ar apărea dacă toți studenții unei facultăți ies pe internet prin aceeași adresă IP?

## Ce ați construit în acest laborator

```text
Browser ─┬─ http://IP:PORT_SITE    → Nginx :80
         │     ├─ /documente/  → listare dezactivată
         │     ├─ /admin/      → parolă (vizibilă pe drum!)
         │     └─ /cautare/     → maximum 2 cereri/secundă de la un client
         │
         └─ https://IP:PORT_HTTPS → Nginx :443, conexiune criptată
               └─ /admin/      → parolă, protejată pe drum
```

**Pasul următor:** [5. Ce nu poate face un server static](Lab3.5-Server-static)
