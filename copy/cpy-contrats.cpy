*> fichier des contrats d'assurance vie   
        01 contrat-record.
             05 contrat-num        pic x(30).  *> clé primaire du contrat
             05 contrat-clt-id     pic x(14).      
             05 contrat-clt-numero                 pic x(6).
             05 contrat-clt-prenom-nom.
                10 contrat-clt-prenom   pic x(30).
                10 contrat-clt-nom      pic x(30).   
             05 contrat-clt-date-naiss  pic 9(8).
             05 contrat-clt-sexe        pic x.
                88 contrat-clt-sexe-masculin    value "M".
                88 contrat-clt-sexe-feminin     value "F".
                88 contrat-clt-sexe-autre       value "A".
             05 contrat-clt-situation-matr pic x.
                88 situation-celib   value "C".
                88 situation-marie   value "M".
             05 contrat-clt-adresse      pic x(50).
             05 contrat-clt-nationalite   pic x(30).
             05 contrat-clt-residence-fiscale pic x(30).
             05 contrat-clt-date-souscription      pic 9(8).
             05 contrat-clt-adresse-assure    pic x(50). *> Le souscripteur est aussi l'assuré.
             05 contrat-assure-nom-prenom.
                  15 contrat-assure-prenom pic x(30).
                  15 contrat-assure-nom    pic x(30).
             05 contrat-assure-date-naiss  pic 9(8).
             05 contrat-assure-sexe        pic x. 
                  88 assure-sexe-masculin  value "M".
                  88 assure-sexe-feminin   value "F".
                  88 assure-sexe-autre     value "A".
             *> La gestion avancée des assurés sera faite dans un autre module.
             05 contrat-beneficiaire   pic x(30).
             05 contrat-date-effet          pic 9(8).
             05 contrat-statut      pic x(5).
                88 contrat-statut-cree       value "creer".
                88 contrat-statut-actif      value "actif".
                88 contrat-statut-resilie    value "resil".
             05 contrat-montant        pic 9(10)v99.
             05 contrat-montant-dispo  pic 9(10)v99.
             05 support-invest-type    pic x(10).
                88 support-fonds-euro    value "euros".
                88 support-unites-compte value "unite".
                88 support-mixte         value "mixte".
             05 contrat-type       pic x(10).
             05 versement          pic 9(6)v99.
             