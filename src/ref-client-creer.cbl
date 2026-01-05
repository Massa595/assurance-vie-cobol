*>==========================================================================
*> Module : ref-client-creer
*> Le module permet de créer un nouveau client dans le fichier des clients.
*> Le fichier des clients est un fichier indexé avec comme clé primaire : numéro de client.
*> Le numéro de client est généré automatiquement.
*> Le fichier client sera utilisé par d'autres modules pour la gestion des contrats, des sinistres, etc.
*>
*> Ce module est volontairement monolithique (IHM + métier) afin de rester auto-portant
*> En environnement réel, l'IHM serait séparée de la logique métier.
*> Le module peut être utilisé :
*> - en mode interactif (IHM)
*> - appelé par un programme tiers via LINKAGE SECTION
*>==========================================================================

        identification division.
        program-id. ref-client-creer.
        
        environment division.
        configuration section.
        input-output section.
        file-control.
            select f-clients
                assign to "data/clients.idx"
                organization is indexed
                access mode  is dynamic
                record key   is client-numero
                file status  is ws-file-status.

             select f-compteur
                assign to "data/compteur.idx"
                organization is indexed
                access mode  is dynamic
                record key   is compteur-cle
                file status  is ws-fs-compteur.          
        
        data division.
        file section.
          fd f-clients.     *> fichier clients
          copy cpy-clients. 

           fd f-compteur.  *> compteur
           01 compteur-record.
                05 compteur-cle         pic x(7).
                   88 compteur-cle-clients  value "clients".
                   88 compteur-cle-contrat  value "contrat".
                05 compteur-valeur      pic 9(6). 
        working-storage section.
        
           01 ws-debug-flag       pic x(3).
              88 ws-debug-flag-oui    value "oui".
              88 ws-debug-flag-non    value "non".
           01 ws-file-status      pic xx.
              88 ws-fs-clients-ok     value "00".
              88 ws-fs-clients-eof    value "10".
              88 ws-fs-clients-absent value "35".
           01 ws-champ.
              05 ws-champ-libelle    pic x(50).
              05 ws-champ-saisie     pic x(50).
              05 ws-champ-long-min   pic 9(02).
           01 ws-date-statut         pic x(2).
              88 ws-date-statut-ok value "ok".
              88 ws-date-statut-ko value "ko".
           01 ws-current-date-time   pic x(21).
           01 ws-creation-date       pic 9(8).
           01 ws-creation-heure      pic x(6).
           01 ws-dt-jour             pic 9(2).
           01 ws-dt-mois             pic 9(2).
           01 ws-dt-annee            pic 9(4).
           01 ws-dt-heure            pic 9(2).

           01 ws-fs-compteur         pic xx.
              88 ws-fs-compteur-ok     value "00".
              88 ws-fs-compteur-eof    value "10".
              88 ws-fs-compteur-absent value "35".

           01 ws-compteur-cle-clients  pic x(7) value "clients".   

        linkage section.
           01 lk-client-creer-params.
              05 lk-client-numero        pic x(6).
              05 lk-client-statut        pic x(5).
                 88 lk-client-statut-creer  value  "creer".
                 88 lk-client-statut-actif  value  "actif".
                 88 lk-client-statut-inactif value "inact".
              05 lk-client-return-code   pic x(2).
                 88 lk-client-return-code-ok  value "ok".
                 88 lk-client-return-code-ko  value "ko". 
             *> Pour l'instant, j'envoie juste ko.    
             *> 05 lk-client-return-message pic x(100). *> les messages remontés à l'appelant.    
        
        
        procedure division using lk-client-creer-params.

           main-process.

                perform initialisation

                perform saisie-infos-client

                perform generation-client-numero
        
                perform enregistrement-client
        
                perform confirmation-creation

                goback.

           initialisation.
        
               set ws-debug-flag-non to true.
               *> set ws-debug-flag-oui to true.  
               move spaces to client-record.
        
           saisie-infos-client.
            
               display "Création d'un nouveau client : "
               
               *> saisie du nom obligatoire avec au moins 2 caractères
               move spaces to ws-champ
               move "Nom : " to ws-champ-libelle
               move 2 to ws-champ-long-min
               perform saisie-infos-obligatoires
               move ws-champ-saisie to client-nom
        
                *> saisie du prénom obligatoire avec au moins 2 caractères
               move spaces to ws-champ
               move "Prénom : " to ws-champ-libelle
               move 2 to ws-champ-long-min
               perform saisie-infos-obligatoires
               move ws-champ-saisie to client-prenom
        
               *> saisie de la date de naissance obligatoire
               perform saisie-date-naissance.  

               perform until sexe-masculin or sexe-feminin or sexe-autre
                   display "Sexe (M/F/A) : " with no advancing
                   accept client-sexe
                   if not (sexe-masculin or sexe-feminin or sexe-autre)
                       display "Erreur : veuillez saisir M, F ou A."
                   end-if
               end-perform
        
               move spaces to ws-champ
               move "Nationalité : " to ws-champ-libelle
               move 2 to ws-champ-long-min
               perform saisie-infos-obligatoires
               move ws-champ-saisie to client-nationalite
        
               move spaces to ws-champ
               move "Adresse : " to ws-champ-libelle
               move 5 to ws-champ-long-min
               perform saisie-infos-obligatoires
               move ws-champ-saisie to client-adresse
               
               move spaces to ws-champ
               move "Résidence fiscale : " to ws-champ-libelle
               move 2 to ws-champ-long-min
               perform saisie-infos-obligatoires
               move ws-champ-saisie to client-residence-fiscale
               .
        
               saisie-infos-obligatoires.
                   
                   perform until function length(function trim(ws-champ-saisie)) >= ws-champ-long-min
                       display ws-champ-libelle with no advancing
                       accept ws-champ-saisie
        
                       if function length(function trim(ws-champ-saisie)) < ws-champ-long-min
                           display "Erreur : ce champ doit contenir au moins " ws-champ-long-min " caractères."
                       end-if
                   end-perform.
        
               saisie-date-naissance.
        
                  set ws-date-statut-ko to true
                  perform until ws-date-statut-ok
                    display "Date de naissance (AAAAMMJJ) : " with no advancing
                    accept client-date-naiss
                    
                    if client-date-naiss is numeric and function length(function trim(client-date-naiss)) = 8
                       if client-date-naiss >= 19000101 and client-date-naiss <= function current-date(1:8)
                          set ws-date-statut-ok to true
                       else
                          display "Erreur : la date de naissance doit être comprise entre 19000101 et aujourd'hui."
                       end-if
                    else
                       display "Erreur : la date de naissance doit être numérique (format AAAAMMJJ) et sur 8 chiffres."
                    end-if    
                  end-perform.    
               
        
               
           recuperation-date-heure.
               move function current-date     to ws-current-date-time
               move ws-current-date-time(1:8) to ws-creation-date
               move ws-current-date-time(9:6) to ws-creation-heure.

           generation-client-numero.
                                       
               *> ouverture du fichier compteur
               open i-o f-compteur
          
               *> si fichier compteur n'existe pas, création du fichier et messaage d'alerte
               if ws-fs-compteur-absent
                  display "Le fichier des compteurs n'existe pas. Création du fichier en cours..."
                  open output f-compteur
                  close f-compteur
                  open i-o f-compteur
               end-if 
   
               if not ws-fs-compteur-ok
                  set lk-client-return-code-ko to true
                  display "erreur technique : impossible d'ouvrir le fichier des compteurs (status=" ws-fs-compteur ")"
                  goback
               end-if

               move ws-compteur-cle-clients to compteur-cle
                 
               read f-compteur
                      invalid key *> compteur inexistant                      
                         move  1 to compteur-valeur
                         write compteur-record
                           invalid key
                                 set lk-client-return-code-ko to true
                                 display "erreur technique : impossible d'initialiser le compteur des clients (status=" ws-fs-compteur ")"
                                 close f-compteur
                                 goback
                         end-write
                      not invalid key *> compteur existant
                         add 1 to compteur-valeur
                         rewrite compteur-record
                            invalid key
                                  set lk-client-return-code-ko to true
                                  display "erreur technique : impossible de mettre à jour le compteur des clients (status=" ws-fs-compteur ")"
                                  close f-compteur
                                  goback
                         end-rewrite
                end-read
                  
                close f-compteur
   
                move compteur-valeur to client-numero
                *>display "compteur-valeur : " compteur-valeur
                *>display "client-numero   : "  client-numero
         
               . 


           enregistrement-client.

            perform recuperation-date-heure

            *> ouverture du fichier clients
            open i-o f-clients
         
            *> si fichier clients n'existe pas, création du fichier et messaage d'alerte
            if ws-fs-clients-absent
                display "Le fichier des clients n'existe pas. Création du fichier en cours..."
                open output f-clients
                close f-clients
                open i-o f-clients
            end-if 

            if not ws-fs-clients-ok
                set lk-client-return-code-ko to true
                display "erreur technique : impossible d'ouvrir le fichier des clients (status=" ws-file-status ")"
                goback
            end-if
            
            move ws-creation-date to client-date-creation
            move client-numero           to client-id(1:6)
            move client-date-creation    to client-id(7:8)
            set client-statut-creer to true
            
            *> display "client-record : " client-record
            *> enregistrement du nouveau client
            write client-record
               invalid key
                   set lk-client-return-code-ko to true
                   display "erreur technique : impossible d'enregistrer le nouveau client (status=" ws-file-status ")"
                   close f-clients
                   *>display " client-numero : " client-numero " créé à " ws-creation-heure
                   *>display "client-statut : " client-statut
                   goback
            end-write
            
            move client-numero to lk-client-numero
            move client-statut to lk-client-statut
            set lk-client-return-code-ok to true  
                
            close f-clients
        
            *> alimentation de la date détaillée
            move ws-creation-date(7:2) to ws-dt-jour
            move ws-creation-date(5:2) to ws-dt-mois
            move ws-creation-date(1:4) to ws-dt-annee
            move ws-creation-heure     to ws-dt-heure
        
            .
        
           confirmation-creation.
        
            *> affichage du message principal
            display " "
            display "Félicitations ! Création terminée avec succès le "
                    ws-dt-jour "/" ws-dt-mois "/" ws-dt-annee " à "
                    ws-creation-heure(1:2) ":" ws-creation-heure(3:2) ":" ws-creation-heure(5:2) "."
            display "L'identifiant de votre client est : " client-id
            display "Il vous servira pour toutes vos démarches chez EasyAssur."
            display " "
            display "Merci et au plaisir de vous revoir !"
            display " ".
