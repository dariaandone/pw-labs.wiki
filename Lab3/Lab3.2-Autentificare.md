# 2. Autentificare Basic

**Obiectiv:** protejați o zonă a site-ului cu utilizator și parolă și descoperiți cât de protejată este, de fapt, parola pe drum.

## Problema

Site-ul are nevoie de o zonă de administrare, `/admin/`, accesibilă doar cu utilizator și parolă. Creați-o:

```bash
sudo mkdir -p /var/www/html/admin
echo '<h1>Panou de administrare</h1>' | sudo tee /var/www/html/admin/index.html
```

Deocamdată, oricine o poate accesa.

## Instrumentele

**Autentificarea Basic** este cea mai simplă metodă de protejare a unei pagini prin HTTP.

Utilizatorii și parolele se păstrează într-un fișier creat cu `htpasswd` (instalat la [Pregătire](Lab3/Lab3.0-Pregatire), cu pachetul `apache2-utils`):

```bash
sudo htpasswd -c -B /etc/nginx/.htpasswd admin
```

| Opțiune | Rol                                                                |
| ------- | ------------------------------------------------------------------ |
| `-c`    | Creează fișierul. Atenție: îl suprascrie dacă există deja          |
| `-B`    | Folosește algoritmul **bcrypt**, recomandat pentru parole   |

Priviți fișierul:

```bash
sudo cat /etc/nginx/.htpasswd
```

Parola nu este păstrată în clar, ci drept **hash**: un rezultat calculat din parolă. Un hash criptografic bun nu este conceput pentru a fi inversat direct, dar parolele slabe pot fi ghicite și verificate prin hash: un atacator calculează hash-ul pentru milioane de parole probabile și le compară cu cel din fișier. Bcrypt e făcut intenționat lent, ca acest lucru să dureze mult.

În Nginx, zona protejată se configurează cu două directive:

| Directivă              | Rol                                                     |
| ---------------------- | ------------------------------------------------------- |
| `auth_basic "Text";`   | Activează autentificarea, cu un text de prezentare      |
| `auth_basic_user_file` | Calea către fișierul cu utilizatori și parole           |

## Rezolvare

Protejați `/admin/` în site-ul implicit, în patru pași.

**1. Deschideți fișierul site-ului implicit:**

```bash
sudo nano /etc/nginx/sites-available/default
```

**2. Adăugați blocul `location /admin/` în interiorul blocului `server`, lângă `location /`:**

```nginx
    location /admin/ {
        auth_basic "Zona de administrare";
        auth_basic_user_file /etc/nginx/.htpasswd;
    }
```

`auth_basic` primește, între ghilimele, textul afișat de browser în fereastra de autentificare. `auth_basic_user_file` primește calea completă către fișierul creat cu `htpasswd`. Salvați cu `Ctrl+O`, `Enter`, apoi ieșiți cu `Ctrl+X`.

**3. Testați configurația:**

```bash
sudo nginx -t
```

Dacă `nginx -t` afișează o eroare, corectați fișierul înainte de pasul următor.

**4. Aplicați configurația:**

```bash
sudo service nginx reload
```

Zona `/admin/` cere acum utilizator și parolă. Verificați-o în secțiunea următoare.

## Verificare

**Predicție:** ce cod va primi o cerere fără parolă? Va fi `403`?

```bash
curl -v localhost/admin/
```

Căutați codul și antetul `WWW-Authenticate`. Apoi încercați din browser: `http://IP:PORT_SITE/admin/`. De ce afișează browserul o fereastră de autentificare?

Cu parolă:

```bash
curl -u admin:PAROLA localhost/admin/
sudo tail -n 1 /var/log/nginx/access.log
```

Ce a apărut în jurnal pe a treia coloană, unde până acum era `-`?

## Investigație: cum ajunge parola la server?

```bash
curl -v -u admin:PAROLA localhost/admin/
```

Liniile care încep cu `>` sunt trimise de `curl`. Găsiți antetul prin care ajung la server utilizatorul și parola. Ce cuvânt apare la începutul valorii lui? Textul de după acest cuvânt pare criptat.

> **Întrebare:** Este Base64 criptare? Formulați un răspuns înainte de experiment.

Copiați textul și decodificați-l:

```bash
echo TEXTUL_COPIAT | base64 -d
```

Ce apare? Ați avut nevoie de vreo cheie sau parolă ca să-l decodificați?

<details>
<summary>Verificați răspunsul</summary>

**Nu. Base64 este encoding, nu encryption.** Este doar altă scriere a acelorași caractere, pe care oricine o poate inversa, fără nicio cheie. Antetul este `Authorization: Basic ...`, iar textul codificat este `utilizator:parola`.

</details>

## Checkpoint

* Care este diferența dintre `401` și `403`?
* În fișierul `.htpasswd`, parola e protejată de un hash. În cerere, nu. Unde e, de fapt, punctul slab?
* Browserul nu vă mai cere parola la reîncărcarea paginii. De unde o știe?
* Cererea trece prin Wi-Fi, prin routerul facultății, prin furnizorul de internet. Cine o poate citi pe drum?

<details>
<summary>Verificați răspunsurile</summary>

**1. `401` și `403`.** `401` înseamnă „nu știu cine sunteți": serverul cere autentificare și trimite antetul `WWW-Authenticate: Basic realm="..."`. Cu credențiale corecte, cererea poate reuși. `403` înseamnă „nu aveți voie, oricine ați fi": serverul a înțeles cererea și refuză, iar autentificarea nu ajută.

**2. Punctul slab.** Hash-ul protejează parola doar pe disc, la server. În cerere, parola circulă în antetul `Authorization: Basic ...`, codificată Base64, care nu este criptare. Punctul slab este transportul: o conexiune HTTP necriptată. Soluția este HTTPS, în laboratorul următor.

**3. De unde știe browserul parola.** O ține minte după prima autentificare și o retrimite automat, în `Authorization`, la fiecare cerere către acel site. Serverul nu păstrează nicio sesiune, deci parola călătorește cu fiecare cerere.

**4. Cine poate citi cererea.** Orice nod de pe traseu: cineva conectat la același Wi-Fi, routerul facultății, furnizorul de internet. Cu HTTP simplu, antetul `Authorization` este vizibil, iar Base64 se decodifică fără cheie. Cu HTTPS, conținutul cererii este criptat.

</details>

**Pasul următor:** [3. HTTPS](Lab3/Lab3.3-HTTPS)
