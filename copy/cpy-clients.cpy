*> fichiers des clients 
        01 client-record.
             05 client-numero      pic x(6). *> clé primaire
             05 client-id          pic x(14).*> identifiant client (numero + date de création)
             05 client-prenom-nom.
                10 client-prenom   pic x(30).
                10 client-nom      pic x(30).   
             05 client-date-naiss  pic 9(8).
             05 client-sexe        pic x.
                88 sexe-masculin    value "M".
                88 sexe-feminin     value "F".
                88 sexe-autre       value "A".
             05 client-situation-matr pic x.
                88 situation-celib   value "C".
                88 situation-marie  value "M".
             05 client-adresse      pic x(50).
             05 client-nationalite   pic x(30).
             05 client-residence-fiscale pic x(30).
             05 client-statut        pic x(5).
                88 client-statut-creer  value  "creer".
                88 client-statut-actif  value  "actif".
                88 client-statut-inactif value "inact".
             05 client-date-creation     pic 9(8).
               