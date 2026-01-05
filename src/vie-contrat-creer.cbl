*>==========================================================================
*> Module : vie-contrat-creer
*> Le module permet de créer un nouveau contrat d'assurance vie. Il applique
*> les règles métiers de premier niveau, positionne le contrat dans un statut
*> initial "cree" et il enregistre le contrat dans le fichier des contrats.
*> Il prépare le contrat pour les modules suivants (règles, consultation, gestion etc.).
*>  fichiers d'entrée :  - clients.idx (clients)  --- géneré par le module ref-client-creer.cbl ---
*>  fichiers de sortie : - vie-contrats.idx (contrats)
*>          
*>==========================================================================

        identification division.
        program-id. vie-contrat-creer.
        
        environment division.
        configuration section.
        input-output section.
        file-control.
            select f-contrats
                assign to "data/vie-contrats.idx"
                organization is indexed
                access mode  is dynamic
                record key   is contrat-num
                alternate record key is contrat-clt-id
                       with duplicates
                file status  is ws-fs-contrat.

            select f-clients
                assign to "data/clients.idx"
                organization is indexed
                access mode  is dynamic
                record key   is client-numero
                       file status  is ws-fs-clients.           
    
            select f-compteur
                assign to "data/compteur.idx"
                organization is indexed
                access mode  is dynamic
                record key   is compteur-cle
                       file status  is ws-fs-compteur.
        
        data division.
        file section.
          fd f-contrats.     *> fichier des contrats d'assurance vie   
          copy cpy-contrats.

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
              88 ws-debug-flag-oui value "oui".
              88 ws-debug-flag-non value "non".

           01 ws-fs-contrat      pic xx.
              88 ws-fs-contrat-ok     value "00".
              88 ws-fs-contrat-eof    value "10".
              88 ws-fs-contrat-absent value "35".

           01 ws-fs-clients      pic xx.
              88 ws-fs-clients-ok     value "00".
              88 ws-fs-clients-eof    value "10".
              88 ws-fs-clients-absent value "35".   
            
           01 ws-fs-compteur         pic xx.
              88 ws-fs-compteur-ok     value "00".
              88 ws-fs-compteur-eof    value "10".
              88 ws-fs-compteur-absent value "35". 
               
           01 ws-versement-brut   pic x(15).
           01 ws-versement-statut pic x(2).
              88 ws-versement-statut-ok value "ok".
              88 ws-versement-statut-ko value "ko".
           01 ws-versement-min    pic 9(6)v99 value 100.
           01 ws-versement-max    pic 9(6)v99 value 10000.

           01 ws-champ.
              05 ws-champ-libelle    pic x(50).
              05 ws-champ-saisie     pic x(50).
              05 ws-champ-long-min   pic 9(02).

           01 ws-date-statut          pic x(2).
              88 ws-date-statut-ok value "ok".
              88 ws-date-statut-ko value "ko".           
           01 ws-current-date-time  pic x(21).

           01 ws-contrat-type       pic x(7) value "ass-vie".             

           01 ws-creation-choix-saisie pic x.
           01 ws-creation-choix        pic x(2).
                88 ws-creation-choix-ok  value "ok".
                88 ws-creation-choix-ko  value "ko".

           01 ws-client-existe     pic x(3).
                88 ws-client-existe-oui value "oui".
                88 ws-client-existe-non value "non".
           01 ws-client-cree    pic x(3).
                88 ws-client-cree-ok  value "oui".
                88 ws-client-cree-ko  value "non".

           01 ws-creation-date      pic 9(8).
           01 ws-creation-heure     pic x(6).
           01 ws-dt-jour            pic 9(2).
           01 ws-dt-mois            pic 9(2).
           01 ws-dt-annee           pic 9(4).
           01 ws-dt-heure           pic 9(2).

           01 ws-compteur-cle-contrat pic x(7) value "contrat".        

           01 ref-client-creer  pic x(20) value "ref-client-creer".
           01 ws-ref-client-creer-params.
               05 ws-ref-client-numero-in     pic x(6).
               05 ws-ref-client-statut-in     pic x(5).
                  88 ws-ref-client-statut-creer  value  "creer".
                  88 ws-ref-client-statut-actif  value  "actif".
                  88 ws-ref-client-statut-inactif value "inact".
               05 ws-ref-client-return-code   pic x(2).
                   88 ws-ref-client-creer-ok    value "ok".
                   88 ws-ref-client-creer-ko    value "ko".  
             *> 05 ws-ref-client-return-message pic x(100).    
               
        
           *> infos contrat
           01  ws-num-contrat-detail.
               05  ws-prefixe           pic x(3) value "ctr".
               05  filler               pic x value "-".
               05  ws-type              pic x(7).
               05  filler               pic x value "-".
               05  ws-date              pic 9(8).
               05  filler               pic x value "-".
               05  ws-numero            pic 9(6).
        
        
        procedure division.

           main-process.

                perform initialisation

                perform recuperer-infos-souscripteur

                perform saisie-support-invest
        
                perform saisie-versement
        
                perform generation-contrat-num
        
                perform enregistrement-contrat
        
                perform confirmation-creation

                goback.

           initialisation.
        
               set ws-debug-flag-non to true.
               *> set ws-debug-flag-oui to true.
               move spaces to contrat-record.
        
        
           *>-------------------------------------------------

           recuperer-infos-souscripteur.
               *> Ici, nous avons trois possibilités :
               *> - soit le client existe déjà dans le fichier des clients,
               *>   et on récupère ses infos à partir de son numéro.
               *> - soit le client n'existe pas, et on crée un nouveau client
               *>   via le module ref-client-creer.cbl
               *> - soit le client n'existe pas encore, et on ne souhaite pas le créer 
               *>      immédiatement, donc on annule la création du contrat.

               set ws-creation-choix-ko to true
               move spaces to ws-creation-choix-saisie

       
                perform until ws-creation-choix-ok
                    display "Entrer une option afin de souscrire au contrat :"
                    display "1 - Client existant"
                    display "2 - Créer un nouveau client"
                    display "3 - Annuler la création"
                    display "Votre choix : " with no advancing

                    accept ws-creation-choix-saisie
                    evaluate ws-creation-choix-saisie
                        when "1"
                            perform ref-client-recherche
                            if ws-client-existe-oui
                                set ws-creation-choix-ok to true
                            else
                                display "Erreur : ce numero client n'existe pas."
                            end-if
                        when "2"
                            perform appel-ref-client-creer
                            if ws-client-cree-ok
                                set ws-creation-choix-ok to true
                            else
                                display "Erreur : la création du client a échoué."
                            end-if
                        when "3"
                            set ws-creation-choix-ok to true
                            display "Création de contrat annulée."
                            goback
                        when other
                            set ws-creation-choix-ko to true
                            display "Erreur : veuillez choisir une option valide."
                    end-evaluate
                end-perform.    

           ref-client-recherche.
               *> recherche du client dans le fichier f-clients
               set ws-client-existe-non to true
               open input f-clients

               if not ws-fs-clients-ok
                   display "erreur technique : impossible d'ouvrir le fichier des clients (status=" ws-fs-clients ")"
                   goback
               end-if
        
               move zeroes to client-numero
               display "Saisir le numéro du client souscripteur : " with no advancing
               accept client-numero

               read f-clients
                   invalid key
                       set ws-client-existe-non to true
                   not invalid key
                       set ws-client-existe-oui to true
                       move client-prenom            to contrat-clt-prenom
                       move client-nom               to contrat-clt-nom
                       move client-id                to contrat-clt-id
                       move client-numero            to contrat-clt-numero
                       move client-date-naiss        to contrat-clt-date-naiss
                       move client-sexe              to contrat-clt-sexe
                       move client-situation-matr    to contrat-clt-situation-matr
                       move client-adresse           to contrat-clt-adresse
                       move client-nationalite       to contrat-clt-nationalite
                       move client-residence-fiscale to contrat-clt-residence-fiscale                   
               end-read

               close f-clients
               .

           appel-ref-client-creer.
             *> Appel du module de création de client
             set ws-client-cree-ko to true
             initialize ws-ref-client-creer-params
             call ref-client-creer using ws-ref-client-creer-params
                  on exception
                     display "erreur technique : module ref-client-creer introuvable."
                     goback
             end-call

             if ws-debug-flag-oui
                 display "[DEBUG] return-code   = [" ws-ref-client-return-code "]"
                 display "[DEBUG] client-numero = [" ws-ref-client-numero-in "]"
                 display "[DEBUG] client-statut = [" ws-ref-client-statut-in "]"
             end-if

             if ws-ref-client-creer-ok
                 move ws-ref-client-numero-in   to client-numero
                 move ws-ref-client-statut-in   to client-statut
             else
                 *> En environnement réel, ces messages seraient journalisés (log) et non affichés (on mets ça dans la todolist)
                 display "erreur technique : l'appel au module de création de client a échoué."
                 display "DEBUG return-code = [" ws-ref-client-return-code "]"
                 goback
             end-if


             if  ws-ref-client-statut-creer
                 open input f-clients
                        read f-clients
                            invalid key
                                display "erreur technique : le client créé n'a pas été retrouvé (status=" ws-fs-clients ")"
                                goback
                            not invalid key
                                set ws-client-cree-ok to true
                                move client-numero            to contrat-clt-numero
                                move client-prenom            to contrat-clt-prenom
                                move client-nom               to contrat-clt-nom
                                move client-date-naiss        to contrat-clt-date-naiss
                                move client-sexe              to contrat-clt-sexe
                                move client-situation-matr    to contrat-clt-situation-matr
                                move client-adresse           to contrat-clt-adresse
                                move client-nationalite       to contrat-clt-nationalite
                                move client-residence-fiscale to contrat-clt-residence-fiscale  
                        end-read
                 close f-clients  
             end-if      
             .    
              
              
           *> saisie-beneficiaire. 
              *>La gestion des autres assurés potentiels (bénéficiaires) sera 
              *> faite dans un autre module ou plus tard ici même.  
              *> Pour l'instant le souscripteur est également le bénéficiaire.
           saisie-support-invest.
        
               perform until support-fonds-euro or support-unites-compte or support-mixte
                   display "Type de support d'investissement : choisissez entre : (1/2/3)
                   1 pour fonds-euro 
                   2 pour unites-compte
                   3 pour mixte 
                    " with no advancing

                   display " Votre choix : " with no advancing 
                   accept support-invest-type 
                   evaluate support-invest-type
                       when "1"
                           set support-fonds-euro to true
                       when "2"
                           set support-unites-compte to true
                       when "3"
                           set support-mixte to true
                       when other
                           display "Erreur : veuillez choisir un suuport d'investissement."
                           move spaces to support-invest-type
                   end-evaluate
               end-perform.      
             
           saisie-versement.
           
               set ws-versement-statut-ko to true
               move zeroes to versement
               move zeroes to ws-versement-brut
        
               perform until ws-versement-statut-ok
                   display "Versement initial (minimum " ws-versement-min " euros) : " with no advancing
                   accept ws-versement-brut
        
                   if function trim(ws-versement-brut) is NUMERIC
                      compute versement = function NUMVAL(ws-versement-brut)
        
                      evaluate true
                          when versement < 0
                              display "Erreur : le versement ne peut pas être négatif."
                              set ws-versement-statut-ko to true
                          when versement < ws-versement-min
                              display "Erreur : premier versement minimum autorisé " ws-versement-min " euros."
                              set ws-versement-statut-ko to true
                          when versement > ws-versement-max
                              display "Erreur : le versement ne peut dépasser 10000 euros."
                              set ws-versement-statut-ko to true
                          when other
                              set ws-versement-statut-ok to true
                      end-evaluate
                   else
                       display "Erreur : veuillez saisir un montant numérique."
                   end-if
               end-perform.    
        
           generation-contrat-num.
        
               open i-o f-compteur

               move ws-compteur-cle-contrat    to compteur-cle
               
               read f-compteur
                   invalid key  *> premier contrat pour ce type
                       move  1 to compteur-valeur
                       write compteur-record
                          invalid key
                              display "erreur technique : impossible d'initialiser le compteur des contrats (status=" ws-fs-compteur ")"
                              close f-compteur
                              goback
                       end-write
                   not invalid key *> compteur existant
                       add 1 to compteur-valeur
                       rewrite compteur-record
                           invalid key
                               display "erreur technique : impossible de mettre à jour le compteur des contrats (status=" ws-fs-compteur ")"
                               close f-compteur
                               goback
                       end-rewrite
               end-read
                
               close f-compteur

               perform composer-numero-contrat

               .
            
           composer-numero-contrat.
               perform recuperation-date-heure
               move ws-contrat-type            to contrat-type
               move contrat-type               to ws-type
               move ws-creation-date           to ws-date
               move compteur-valeur            to ws-numero
        
               move ws-num-contrat-detail      to contrat-num
               .
        
               
           recuperation-date-heure.
               move function current-date      to ws-current-date-time
               move ws-current-date-time(1:8)  to ws-creation-date
               move ws-current-date-time(9:6)  to ws-creation-heure.
        
           enregistrement-contrat.
        
            *> ouverture du fichier contrats
            open i-o f-contrats

            *> si le fichier des contrats n'existe pas, création du fichier et message d'alerte
            if ws-fs-contrat-absent
                display "Le fichier des contrats d'assurance vie n'existe pas. Création en cours..."
                open output f-contrats
                close f-contrats
                open i-o f-contrats
            end-if

            if not ws-fs-contrat-ok
                display "erreur technique : impossible d'ouvrir le fichier des contrats (status=" ws-fs-contrat ")"
                goback
            end-if
        
           *> alimentation des champs clés et techniques
            move ws-creation-date         to contrat-clt-date-souscription
            move ws-creation-date         to contrat-date-effet
            move contrat-clt-numero             to contrat-clt-id(1:6)
            move contrat-clt-date-souscription  to contrat-clt-id(7:8)
            set  contrat-statut-cree      to true  *> statut initial du contrat
            move versement                to contrat-montant
            move versement                to contrat-montant-dispo

            move contrat-clt-prenom-nom        to contrat-assure-nom-prenom
            move contrat-clt-date-naiss        to contrat-assure-date-naiss
            move contrat-clt-sexe              to contrat-assure-sexe

        
            *> alimentation de la date détaillée
            move ws-creation-date(7:2) to ws-dt-jour
            move ws-creation-date(5:2) to ws-dt-mois
            move ws-creation-date(1:4) to ws-dt-annee
            move ws-creation-heure     to ws-dt-heure
        
            *> écriture du contrat dans le fichier

            write contrat-record
                invalid key
                    display "erreur métier : le contrat existe déjà (numero = "
                            contrat-num ")"
                    close f-contrats
                    goback        
            end-write
        
            *> fermeture du fichier
            close f-contrats
        
            .
        
        
           confirmation-creation.
        
            *> affichage du message principal
            display " "
            display "Félicitations ! Le contrat d'assurance vie '" ws-num-contrat-detail "' a été créé avec succès le "
                    ws-dt-jour "/" ws-dt-mois "/" ws-dt-annee " à "
                    ws-creation-heure(1:2) ":" ws-creation-heure(3:2) ":" ws-creation-heure(5:2) "."
            display "La date d'effet du contrat est la date du jour."
        
            *> affichage du récapitulatif détaillé
            display " "
            display "Confirmation de création de contrat avec les infos importantes :"
            display " "
            display "Numéro de contrat : " ws-num-contrat-detail
            display "Souscripteur      : " contrat-clt-prenom-nom
            display "Assuré            : " contrat-assure-nom-prenom
            display "Créé le           : " ws-dt-jour "/" ws-dt-mois "/" ws-dt-annee " à "
                    ws-creation-heure(1:2) ":" ws-creation-heure(3:2) ":" ws-creation-heure(5:2)
            display "Date d'effet      : " ws-dt-jour "/" ws-dt-mois "/" ws-dt-annee
            display "Type de support d'investissement : " support-invest-type
            display "Versement initial: " versement " euros"
            display " "
            display "Bienvenue chez EasyAssur, et merci pour votre confiance !"
            display " ".
