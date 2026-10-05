# 2. Autentificare Basic

**Obiectiv:** protejați o zonă a site-ului cu utilizator și parolă și descoperiți cât de protejată este, de fapt, parola.

**Autentificarea Basic** este cea mai simplă metodă de protejare a unei pagini prin HTTP. Browserul afișează o fereastră în care cere utilizatorul și parola.

## 1. Creați zona de administrare

```bash
sudo mkdir -p /var/www/html/admin
echo '<h1>Panou de administrare</h1>' | sudo tee /var/www/html/admin/index.html
```

Verificați că, deocamdată, oricine o poate accesa:

```bash
curl localhost/admin/
```

## 2. Creați un utilizator

Utilizatorii și parolele se păstrează într-un fișier, creat cu comanda `htpasswd`:

```bash
sudo htpasswd -c /etc/nginx/.htpasswd admin
```

Introduceți de două ori o parolă aleasă de voi. Ca și la `sudo`, parola nu este afișată în timp ce o scrieți.

> [!NOTE]
> Comanda `htpasswd` a fost instalată odată cu Apache, în Laboratorul 2. Nginx folosește același format de fișier.

> [!WARNING]
> Opțiunea `-c` **creează** fișierul și îl suprascrie dacă există deja. Pentru a adăuga un al doilea utilizator, rulați comanda fără `-c`.

Priviți fișierul:

```bash
sudo cat /etc/nginx/.htpasswd
```

```text
admin:$apr1$/YMJLEjy$233XWylqjSIbO33hvLX2s0
```

Parola nu este păstrată în clar, ci sub forma unui **hash**: un rezultat calculat din parolă, din care parola nu poate fi recuperată.

## 3. Protejați zona

Deschideți configurația:

```bash
sudo nano /etc/nginx/sites-available/default
```

Adăugați un bloc nou:

```nginx
	location /admin/ {
		auth_basic "Zona de administrare";
		auth_basic_user_file /etc/nginx/.htpasswd;
	}
```

| Directivă              | Rol                                                         |
| ---------------------- | ----------------------------------------------------------- |
| `auth_basic`           | Activează autentificarea și stabilește textul de prezentare |
| `auth_basic_user_file` | Fișierul cu utilizatori și parole                           |

```bash
sudo nginx -t
sudo service nginx reload
```

## 4. Încercați fără parolă

```bash
curl -I localhost/admin/
```

```text
HTTP/1.1 401 Unauthorized
WWW-Authenticate: Basic realm="Zona de administrare"
```

| Cod   | Semnificație                                                      |
| ----- | ----------------------------------------------------------------- |
| `401` | Nu știu cine sunteți. Autentificați-vă.                           |
| `403` | Știu cine sunteți (sau nu contează), dar nu aveți voie.          |

Antetul `WWW-Authenticate` îi spune clientului ce fel de autentificare se așteaptă.

## 5. Încercați din browser

Accesați `http://IP:PORT_SITE/admin/`.

Browserul a primit `401` și antetul `WWW-Authenticate`, așa că vă afișează fereastra de autentificare. Introduceți utilizatorul și parola.

## 6. Încercați cu `curl`

```bash
curl -u admin:PAROLA localhost/admin/
```

Înlocuiți `PAROLA` cu parola voastră.

Priviți acum jurnalul:

```bash
sudo tail -n 1 /var/log/nginx/access.log
```

Pe a treia coloană, unde până acum era `-`, apare numele utilizatorului.

## 7. Cum ajunge parola la server?

Afișați și cererea trimisă:

```bash
curl -v -u admin:PAROLA localhost/admin/
```

Căutați linia:

```text
> Authorization: Basic YWRtaW46cGFyb2xhMTIz
```

Textul de după `Basic` pare criptat. Copiați-l și rulați:

```bash
echo YWRtaW46cGFyb2xhMTIz | base64 -d
```

Înlocuiți textul cu cel din cererea voastră.

Pe ecran apar utilizatorul și parola, în clar.

**Base64 nu este criptare.** Este doar o altă scriere a acelorași caractere, pe care oricine o poate decodifica, fără nicio cheie.

> **Întrebare:** Cererea trece prin rețeaua Wi-Fi, prin routerul facultății, prin furnizorul de internet. Cine o poate citi pe drum?

În pasul următor veți vedea exact acest lucru, apoi îl veți rezolva.

## Întrebări

1. În fișierul `.htpasswd`, parola este protejată printr-un hash. În cerere, nu. Unde este, de fapt, punctul slab?
2. Browserul nu vă mai cere parola la reîncărcarea paginii. De unde o știe?

<details>
<summary>Indiciu pentru întrebarea 2</summary>

Browserul ține minte utilizatorul și parola și le trimite automat, în antetul `Authorization`, la fiecare cerere către acel site.

</details>

**Pasul următor:** [3. HTTPS](Lab3.3-HTTPS)
