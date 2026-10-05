# 4. Limitarea cererilor

**Obiectiv:** protejați serverele din spate împotriva unui număr prea mare de cereri venite de la același client.

Un client care trimite sute de cereri pe secundă poate bloca un server: un program scris greșit, un robot care copiază site-ul sau un atac. Nginx poate limita câte cereri primește de la fiecare adresă.

Vom proteja grupul de servere `echipa` din Laboratorul 2. Pe un site real, serverele din spate fac de obicei munca grea (baze de date, calcule), deci ele trebuie protejate cel mai mult.

## 1. Atacați-vă propriul server

Trimiteți 20 de cereri cât de repede posibil:

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/echipa/; done; echo
```

| Parte                 | Ce face                                     |
| --------------------- | ------------------------------------------- |
| `seq 1 20`            | Generează numerele de la 1 la 20            |
| `-o /dev/null`        | Aruncă conținutul răspunsului               |
| `-w "%{http_code} "`  | Afișează doar codul de răspuns              |

Toate cererile primesc `200`. Serverul răspunde oricât de des îl întrebați.

## 2. Definiți regula de limitare

Regula se definește o singură dată, pentru tot Nginx. Creați fișierul:

```bash
sudo nano /etc/nginx/conf.d/limitare.conf
```

Introduceți o singură linie:

```nginx
limit_req_zone $binary_remote_addr zone=lent:10m rate=2r/s;
```

| Parte                 | Ce înseamnă                                                    |
| --------------------- | -------------------------------------------------------------- |
| `$binary_remote_addr` | Limita se aplică separat pentru fiecare adresă IP             |
| `zone=lent:10m`       | Numele regulii (`lent`) și memoria folosită pentru evidență    |
| `rate=2r/s`           | Cel mult 2 cereri pe secundă (r/s = requests per second)       |

> [!NOTE]
> Fișierele din `/etc/nginx/conf.d/` sunt citite automat de Nginx. Sunt locul potrivit pentru reguli folosite de mai multe site-uri.

## 3. Aplicați regula

Deschideți configurația site-ului implicit:

```bash
sudo nano /etc/nginx/sites-available/default
```

Modificați blocul `location /echipa/` din Laboratorul 2:

```nginx
	location /echipa/ {
		limit_req zone=lent;
		proxy_pass http://echipa/;
	}
```

```bash
sudo nginx -t
sudo service nginx reload
```

## 4. Atacați din nou

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/echipa/; done; echo
```

Acum o parte din cereri primesc `503 Service Unavailable`. Ele au fost respinse de Nginx și nu au mai ajuns la serverele din spate.

Verificați jurnalul de erori:

```bash
sudo tail -n 3 /var/log/nginx/error.log
```

```text
limiting requests, excess: 0.934 by zone "lent", client: 127.0.0.1
```

## 5. Un utilizator obișnuit observă ceva?

Accesați din browser `http://IP:PORT_SITE/echipa/` și apăsați **F5** în ritm normal.

Totul funcționează. Apăsați acum **F5** foarte repede, de mai multe ori la rând.

Un om care navighează normal nu atinge limita. Un program care trimite cereri în rafală o atinge imediat.

## 6. Restul site-ului nu este afectat

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/; done; echo
```

Pagina principală răspunde mereu cu `200`. Limita se aplică doar unde ați pus `limit_req`.

## Întrebări

1. Cererile respinse au ajuns la Apache și la Server B? Cum puteți verifica?
2. Limita este pe adresă IP. Ce problemă ar apărea dacă toți studenții dintr-o facultate ies pe internet prin aceeași adresă IP?
3. `503 Service Unavailable` sugerează că serverul nu funcționează. Ar fi existat un cod mai potrivit? Căutați codul HTTP `429`.

<details>
<summary>Indiciu pentru întrebarea 1</summary>

Urmăriți jurnalul Apache cu `sudo tail -f /var/log/apache2/access.log` în timp ce rulați bucla. Câte cereri apar?

</details>

## Ce ați construit în acest laborator

```text
Browser ─┬─ http://IP:PORT_SITE   → Nginx :80
         │     ├─ /documente/  → listare dezactivată
         │     ├─ /admin/      → utilizator și parolă (vizibile pe drum!)
         │     └─ /echipa/     → maximum 2 cereri/secundă
         │
         └─ https://IP:PORT_HTTPS → Nginx :443, conexiune criptată
               └─ /admin/      → utilizator și parolă, protejate
```

**Pasul următor:** [Provocări opționale](Lab3-Provocari)

**Laboratorul următor:** [Laborator 4: Cache și compresie](Lab4.1-Cache-si-compresie)
