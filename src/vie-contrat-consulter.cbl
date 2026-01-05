*>==========================================================================
*> Module : vie-contrat-consulter
*> Ce module permet de : 
*>              - consulter la liste des contrats 
*>              - rechercher (par id) et afficher le/les contrats d'un client.
*>  fichiers d'entrée :  - vie-contrats.idx (contrats)
*>          
*>==========================================================================

        identification division.
        program-id. vie-contrat-consulter.
        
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
        
        data division.
        file section.
          fd f-contrats.     *> fichier des contrats d'assurance vie   
          copy cpy-contrats.cpy.      
        
        working-storage section.
        
           01 ws-debug-flag       pic x(3).
              88 ws-debug-flag-oui value "oui".
              88 ws-debug-flag-non value "non".

           01 ws-fs-contrat      pic xx.
              88 ws-fs-contrat-ok     value "00".
              88 ws-fs-contrat-eof    value "10".
              88 ws-fs-contrat-absent value "35".

           01 ws-champ pic x.
           01 ws-champ-validiter        pic x(2).
                88 ws-champ-validiter-ok  value "ok".
                88 ws-champ-validiter-ko  value "ko".                    
           
           01 ws-contrat-clt-id   pic x(14) value spaces.
           01 ws-contrats-nombre  pic 9(6) value 0.

           01 ws-support-libelle  pic x(20).
                88 ws-support-libelle-fonds-euro    value "Fonds en euros".
                88 ws-support-libelle-unites-compte value "Unités de compte".
                88 ws-support-libelle-mixte         value "Mixte".
        
        
        procedure division.

           main-process.
                
                set ws-champ-validiter-ko to true
                perform until ws-champ-validiter-ok

                   perform afficher-menu 
                   
                   evaluate ws-champ 
                       when "1"
                            set ws-champ-validiter-ok to true
                            perform lister-les-contrats

                       when "2"
                            set ws-champ-validiter-ok to true
                            perform rechercher-contrats-par-id

                       when "0"
                            set ws-champ-validiter-ok to true

                       when other
                            set ws-champ-validiter-ko to true
                            display "Choix invalide, veuillez choisir parmi 0/1/2."

                   end-evaluate
                end-perform                         

                goback

                .

           afficher-menu.

           display "=================================="
           display "1 - Consulter la liste des contrats."
           display "2 - Lister les contrats d'un client par id client."
           display "0 - Retour au menu précédent."
           display "Votre choix : " with no advancing

           accept ws-champ
           .

           lister-les-contrats.  
                move spaces to contrat-record
                move 0 to ws-contrats-nombre

                open input f-contrats
                
                if not ws-fs-contrat-ok
                   evaluate true
                       when ws-fs-contrat-absent
                          display "Erreur :Le fichier des contrats est absent."
                          goback
                       when other
                          display "Erreur ouverture fichier contrat."   
                          display "ws-fs-contrat  : " ws-fs-contrat
                          goback
                    end-evaluate      
                end-if        
                perform until ws-fs-contrat-eof
                    read f-contrats
                         at end 
                            set ws-fs-contrat-eof to true
                         not at end
                            add 1 to ws-contrats-nombre
                            perform afficher-contrat   
                    end-read
                end-perform
                close f-contrats

                display "------------------------------------------------------" 
                display "Nombre total de contrats d'assurance vie : " ws-contrats-nombre
                goback
                .

           afficher-contrat.
                evaluate true
                    when support-fonds-euro
                         set ws-support-libelle-fonds-euro    to true
                    when support-unites-compte
                         set ws-support-libelle-unites-compte to true
                    when support-mixte
                         set ws-support-libelle-mixte         to true
                 end-evaluate                  
                display "------------------------------------------------------" 
                display "Contrat numero           : " contrat-num
                display "Identification du client : " contrat-clt-id
                display "Prénom et nom            : " contrat-clt-prenom-nom
                display "Contrat créé le          : " contrat-clt-date-souscription(7:2) "/" contrat-clt-date-souscription(5:2) "/" contrat-clt-date-souscription(1:4)
                display "Support d'investissement : " ws-support-libelle
                display "Montant du contrat       : " contrat-montant
                display "------------------------------------------------------"

           .

           rechercher-contrats-par-id. *> Consulter les contrats d’un client
           *> Ici, on recherche dans le fichier des contrats actifs
           *> et affiche les informations du/des contrats correspondant à l'ID.
           *> Si aucun contrat n'est trouvé, un message est affiché.
                move spaces to contrat-record
                move 0 to ws-contrats-nombre
                set ws-champ-validiter-ko to true

                perform until ws-champ-validiter-ok
                   display "id client à rechercher : " with no advancing
                   accept ws-contrat-clt-id

                   if ws-contrat-clt-id is numeric and function length(function trim(ws-contrat-clt-id)) = 14
                      move ws-contrat-clt-id to contrat-clt-id
                      set ws-champ-validiter-ok to true
                   else 
                      display "id client invalide. Veuillez saisir un id client numérique de 14 chiffres."
                      set ws-champ-validiter-ko to true
                   end-if  

                end-perform       


                open input f-contrats
                
                if not ws-fs-contrat-ok
                   evaluate true
                       when ws-fs-contrat-absent
                          display "Erreur :Le fichier des contrats est absent."
                          goback
                       when other
                          display "Erreur ouverture fichier contrat."   
                          display "ws-fs-contrat  : " ws-fs-contrat
                          goback
                    end-evaluate      
                end-if 

                start f-contrats 
                    key >= contrat-clt-id
                    invalid key 
                         display "Aucun contrat pour ce client."
                    not invalid key     
                      perform until ws-fs-contrat-eof
                          read f-contrats next record
                               at end 
                                  set ws-fs-contrat-eof to true
                               not at end
                                  if contrat-clt-id = ws-contrat-clt-id
                                     add 1 to ws-contrats-nombre
                                     perform afficher-contrat-client-id
                                  else
                                      set ws-fs-contrat-eof to true
                                  end-if
                          end-read
                      end-perform
                end-start      
                close f-contrats

                display "------------------------------------------------------" 
                if ws-contrats-nombre > 0
                   display "Contrats ouverts pour ce client : " ws-contrats-nombre
                end-if   
                
                goback
                .    

           afficher-contrat-client-id.
                move spaces to ws-support-libelle
                evaluate support-invest-type
                    when "euros"
                         set ws-support-libelle-fonds-euro    to true
                    when "unite"
                         set ws-support-libelle-unites-compte to true
                    when "mixte"
                         set ws-support-libelle-mixte         to true
                end-evaluate         
                display "------------------------------------------------------" 
                display "Contrat numero           : " contrat-num
                display "Identification du client : " contrat-clt-id
                display "Prénom et nom            : " contrat-clt-prenom-nom
                display "Contrat créé le          : " contrat-clt-date-souscription(7:2) "/" contrat-clt-date-souscription(5:2) "/" contrat-clt-date-souscription(1:4)
                display "Support d'investissement : " ws-support-libelle
                display "Montant du contrat       : " contrat-montant
                display "------------------------------------------------------"
              .
