# Laborator 3: Provocări opționale

> [!TIP]
> Pentru fiecare provocare: formulați o predicție, faceți modificarea, demonstrați rezultatul cu o comandă. Puteți folosi un AI pentru explicații, dar verificați comenzile înainte de a le executa.

## 1. Prea multe cereri

Un program trimite sute de cereri pe secundă către grupul `echipa` din Lab 2 și poate bloca serverele din spate.

Limitați cererile către `/echipa/` la **2 pe secundă de la fiecare adresă IP**. Cererile peste limită trebuie respinse cu codul `429 Too Many Requests`.

Directivele de care aveți nevoie: `limit_req_zone`, `limit_req` și `limit_req_status`. Atenție: prima se pune într-un fișier din `/etc/nginx/conf.d/`, nu într-un bloc `server`.

Demonstrați cu:

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/echipa/; done; echo
```

**Întrebări:** cererile respinse au ajuns la Apache? Demonstrați cu jurnalul lui. Ce problemă ar apărea dacă toți studenții unei facultăți ies pe internet prin aceeași adresă IP?

## 2. Parola doar prin HTTPS

Zona `/admin/` e încă accesibilă prin HTTP, unde parola circulă în clar. Faceți ca orice cerere HTTP către `/admin/` să fie redirecționată permanent spre varianta HTTPS.

Atenție la port: browserul trebuie trimis pe `PORT_HTTPS`, nu pe 443. Revedeți problema cu `/apache` din [Probleme frecvente](Probleme-frecvente).

**Întrebare:** browserul a trimis parola înainte să fie redirecționat?

## 3. Zona de administrare doar din interior

Faceți ca `/admin/` de pe HTTPS să fie accesibilă doar de la `127.0.0.1`, pe lângă parolă. Căutați directivele `allow` și `deny`.

**Predicție:** din browser, vi se va mai cere parola? Verificați. În ce ordine verifică Nginx adresa și parola?

## 4. Fișierele ascunse

Multe aplicații păstrează parole în fișiere care încep cu punct, de exemplu `.env`.

```bash
echo 'PAROLA_BAZA_DE_DATE=secret' | sudo tee /var/www/html/.env
curl localhost/.env
```

Blocați accesul la **orice** fișier sau folder al cărui nume începe cu punct. Aveți nevoie de un `location` cu expresie regulată (`location ~ ...`).

**Întrebare:** cereți `/.nu-exista`. Primiți `403` sau `404`? De ce?

La final: `sudo rm /var/www/html/.env`

## 5. Colecția de coduri

Demonstrați, fiecare cu o singură comandă `curl`, câte un răspuns `401`, `403`, `404`, `429` și `502`. Pentru fiecare, explicați într-o propoziție cine l-a generat și de ce.

Soluțiile sunt în [Indicii pentru Lab 3](Indicii-Lab3), la finalul paginii.

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 4: Cache și compresie](Lab4.1-Cache-si-compresie)
