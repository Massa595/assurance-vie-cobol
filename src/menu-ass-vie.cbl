*>=============================================================
*> Programme : menu-ass-vie.cbl
*> But : Afficher le menu principal pour l'utilisateur et
*> permettre l'accès aux différentes fonctionnalités de
*> gestion des contrats d'assurance vie (création, consultation,
*> réactivation, rachat, archivage, valorisation, clôture, etc.).
*> Les modules sont volontairement monolithiques (IHM + métier) afin de rester auto-portant
*> En environnement réel, l'IHM serait séparée de la logique métier.
*>
*> Options disponibles :
*>  0. Quitter l'application
*>  1. Créer un contrat (vie-contrat-creer)
*>  2. Consulter un contrat (vie-contrat-consulter)
*>     2.1 Consulter la liste des contrats  (vie-contrat-lister)
*>     2.2 Consulter les contrats d'un client par id client (vie-contrat-consulter-client)
*>  -> Celui-ci était prévu ici, mais sera indépendant : Consulter un contrat par numéro de contrat (vie-contrat-consulter-num)
*>  3. Opérations sur un contrat (vie-contrat-operation)
*>     3.1 Valoriser (vie-contrat-valoriser)
*>     3.2 Rachater  (vie-contrat-rachat)
*>  4. Gérer un contrat  (vie-contrat-gestion)
*>     4.1 Clôturer un contrat  (vie-contrat-cloturer)
*>     4.2 Réactiver un contrat clôturé  (vie-contrat-reactiver)
*>     4.3 Archiver un contrat clôturé   (vie-contrat-archiver)
*>  5. Consulter un contrat clôturé      (vie-contrat-consulter-cloture)
*>
*> L'utilisateur peut choisir une option en entrant le chiffre
*> correspondant. Le programme appelle ensuite le module correspondant.
*>=============================================================

      identification division.
      program-id. menu-ass-vie.
      
      environment division.
      configuration section.
      input-output section.
      
      data division.
      
      working-storage section.
      01 ws-choice        pic x(1).

      *> Modules appelés
      01 vie-contrat-creer                pic x(17) value "vie-contrat-creer".
      01 vie-contrat-consulter            pic x(24) value "vie-contrat-consulter".
      01 vie-contrat-operation            pic x(26) value "vie-contrat-operation".
      01 vie-contrat-gestion              pic x(24) value "vie-contrat-gestion".
      01 vie-contrat-consulter-cloture    pic x(29) value "vie-contrat-consulter-cloture".
      

      linkage section.
      
      procedure division.
      
      *> Je compte jouter un une variable de code retour d'éxecution des modules
      *> appelés afin de savoir si tout s'est déroulé comme prévue. Si ok J'ajouterai
      *> un message du type "Merci d'avoir utilisé l'application." à la fin.
      menu-principal.
          display "=============================="
          display " Menu Principal Assurance Vie "
          display "=============================="
          display "1. Créer un contrat"
          display "2. Consulter un contrat"
          *> Options en cours de développement
          *>display "3. Opérations sur un contrat"
          *>display "4. Gérer un contrat"
          *>display "5. Consulter un contrat clôturé"
          display "0. Quitter l'application"
          display "Choisissez une option (0-2) : " with no advancing
          accept ws-choice
      
          evaluate ws-choice
              when "1"
                  *> Créer un contrat
                  call vie-contrat-creer
              when "2"
           *>       *> Consulter un contrat
                  call vie-contrat-consulter
           *>   when "3"
           *>       *> Opérations sur un contrat
           *>       call 
           *>   when "4"
           *>       *> Gérer un contrat
           *>       call 
           *>   when "5"
           *>       *> Consulter un contrat clôturé
           *>       call 
              when "0"
                  *> Quitter
                  display "Merci d'avoir utilisé l'application."
                  stop run
              when other
                  display "Option invalide, veuillez entrer une option entre 0 et 2."
                  perform menu-principal
          end-evaluate.
      
      end program menu-ass-vie.
