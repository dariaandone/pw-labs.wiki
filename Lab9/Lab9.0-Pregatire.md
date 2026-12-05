# Laborator 9: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 9 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **Prelucrarea formularelor în PHP**. Programul PHP citește datele trimise de vizitator, le verifică și salvează rezervarea.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab9.sh | bash
```

Scriptul:

1. instalează Nginx și PHP;
2. pornește PHP-FPM;
3. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 8, scris în PHP;
4. configurează Nginx să trimită fișierele `.php` la PHP-FPM, ca în [Lab 8.1](Lab8.1-PHP-pe-server);
5. verifică dacă serverul răspunde.

La final trebuie să vedeți:

```text
Gata! Serverul raspunde cu 200.
```

> [!TIP]
> Dacă rulați scriptul a doua oară, site-ul existent nu se pierde: e mutat într-un folder `site-vechi-...`, lângă `site`.

<details>
<summary>Configurația Nginx scrisă de script</summary>

```nginx
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    root /home/student/site;
    index index.php index.html;

    location / {
        try_files $uri $uri/ =404;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.3-fpm.sock;
    }
}
```

Explicația fiecărei linii e în [Lab 8.1](Lab8.1-PHP-pe-server).

</details>

## 3. Verificați

Deschideți `http://IP:PORT_SITE`. Pe pagina principală trebuie să apară „Acum suntem deschiși” sau „Acum suntem închiși”, după ora la care lucrați.

Dacă primiți `502 Bad Gateway`, PHP-FPM nu rulează:

```bash
sudo service php8.3-fpm start
```

## 4. Pregătiți-vă locul de lucru

1. În VS Code: **Remote-SSH**, apoi **File → Open Folder...** → `/home/student/site`.
2. Deschideți un terminal și lăsați în el jurnalul de erori, tot laboratorul:

```bash
sudo tail -f /var/log/nginx/error.log
```

3. Pentru celelalte comenzi, deschideți un al doilea terminal (**+** în panoul de terminale din VS Code).

Ce găsiți în folder:

| Fișier | Ce conține |
| ------ | ---------- |
| `index.php` | pagina principală, cu „deschis / închis” |
| `meniu.php` | meniul, generat din tablourile `$cafea` și `$deserturi` |
| `contact.php`, `multumim.php` | paginile simple |
| `rezervare.php` | formularul de rezervare, trimis cu POST la `multumim.php` |
| `parti/functii.php` | funcțiile `pret()` și `esteDeschis()` |
| `parti/antet.php`, `parti/subsol.php` | începutul și sfârșitul fiecărei pagini |
| `css/stil.css`, `imagini/` | stilul și imaginile |

Fiecare pagină are aceeași formă:

```php
<?php
require 'parti/functii.php';
$titlu = 'Meniu | Boabe';
$pagina = 'meniu.php';
require 'parti/antet.php';
?>
    <main>
        ...
    </main>

<?php require 'parti/subsol.php'; ?>
```

**Pasul următor:** [1. Datele formularului](Lab9.1-Datele-formularului)
