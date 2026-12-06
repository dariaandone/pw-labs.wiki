# Laborator 20: Provocări opționale

## 1. Butonul care așteaptă

După ce formularul de rezervare a trecut de validare, până la răspunsul serverului poate trece o secundă. Un vizitator grăbit apasă de mai multe ori, iar rezervarea se trimite de mai multe ori. Faceți ca butonul să devină inactiv și să scrie „Se trimite...” imediat ce formularul pleacă.

<details>
<summary>Indiciu</summary>

În funcția pentru `submit`, după verificare, dacă nu există erori: `formular.querySelector('button[type="submit"]').disabled = true;`. Atenție: dacă dezactivați butonul **înainte** de verificare și există erori, vizitatorul nu mai poate trimite deloc.

</details>

## 2. Ora, după ziua aleasă

Sâmbăta și duminica, cafeneaua e deschisă între 9:00 și 18:00, nu între 7:30 și 20:00. Faceți regula pentru oră să țină cont de data aleasă: o rezervare sâmbătă la 8:00 e greșită.

<details>
<summary>Indiciu</summary>

Regula pentru `ora` primește doar valoarea orei, dar poate citi și alt câmp: `formularRezervare.querySelector('#data').value`. Ziua săptămânii unei date scrise ca text: `new Date(data + 'T12:00').getDay()`. Ora 12:00 evită problemele cu fusul orar la miezul nopții.

**Întrebare:** când se schimbă data, mesajul de la oră ar trebui actualizat și el. Cum faceți asta?

</details>

## 3. Lungimea, în același loc

`maxlength="100"` stă în HTML, iar `100` apare și în regula pentru nume, și în PHP. Faceți ca regula din JavaScript să citească limita din atributul câmpului, ca la contor.

<details>
<summary>Soluție</summary>

```js
        nume: function (valoare) {
            const limita = formularProdus.querySelector('#nume').maxLength;
            const nume = valoare.trim();
            return nume === '' || nume.length > limita ? `Scrieți numele (cel mult ${limita} de caractere).` : '';
        },
```

Rămân două locuri: HTML-ul și PHP-ul. Serverul nu se poate baza pe HTML: oricine îl modifică ([Lab 19.1](Lab19.1-Consola)).

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 21: Pregătire](Lab21.0-Pregatire)
