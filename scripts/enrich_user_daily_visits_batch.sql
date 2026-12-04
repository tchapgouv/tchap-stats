DO $$
DECLARE
    batch_size INT := 10000;        -- Taille de chaque batch
    rows_affected INT := 0;      -- Nombre de lignes affectées par batch
    total_rows_updated INT := 0; -- Compteur de lignes mises à jour au total
    max_row INT := 10000000;          -- Nombre maximum de lignes à traiter
    start_time TIMESTAMP;        -- Heure de début de l'exécution
    end_time TIMESTAMP;          -- Heure de fin de l'exécution
    elapsed_time INTERVAL;       -- Intervalle du temps écoulé
BEGIN
    -- Démarrer la mesure du temps
    start_time := clock_timestamp();

    -- Boucle pour mettre à jour par batch
    LOOP
        -- Met à jour par lot de batch_size lignes à la fois
        WITH batch AS (
            SELECT ctid
            FROM user_daily_visits
            WHERE platform IS NULL -- Ne sélectionne que les lignes qui ne sont pas encore mises à jour
            LIMIT batch_size
        )
        UPDATE user_daily_visits
        SET platform = CASE
                -- Tchap X iOS (le plus spécifique d'abord)
                WHEN user_agent LIKE 'TchapX-Production%' THEN 'Mobile'
                WHEN user_agent LIKE 'Tchap X%iOS%' THEN 'Mobile'
                WHEN user_agent LIKE 'Tchap/__.%iOS%' THEN 'Mobile'
                -- Tchap iOS classique
                WHEN user_agent LIKE 'RiotNSE/2%iOS%' THEN 'Mobile'
                WHEN user_agent LIKE 'RiotSharedExtension/2%iOS%' THEN 'Mobile'
                WHEN user_agent LIKE 'Tchap%iOS%' THEN 'Mobile'
                WHEN user_agent LIKE 'Riot%iOS%' THEN 'Mobile'
                -- Element X (iOS, Android, puis Desktop Mac)
                WHEN user_agent LIKE 'Element X%iOS%' THEN 'Mobile'
                WHEN user_agent LIKE 'Element X%Android%' THEN 'Mobile'
                WHEN user_agent LIKE 'Element X%macOS%' OR user_agent LIKE 'Element X%Mac%' THEN 'Desktop'
                WHEN user_agent LIKE '%Element X%' THEN 'Mobile'
                -- Element Classic
                WHEN user_agent LIKE '%Element Classic%iOS%' THEN 'Mobile'
                WHEN user_agent LIKE '%Element Classic%Android%' THEN 'Mobile'
                WHEN user_agent LIKE '%Element Classic%' THEN 'Mobile'
                -- Element Pro
                WHEN user_agent LIKE 'Element Pro%' THEN 'Mobile'
                -- Autres clients Element mobile
                WHEN user_agent LIKE 'Sable%Android%' THEN 'Mobile'
                WHEN user_agent LIKE 'Sable%iOS%' THEN 'Mobile'
                -- Tchap Android (toutes variantes : X, NEO, beta, classique)
                WHEN user_agent LIKE 'Tchap X%Android%' THEN 'Mobile'
                WHEN user_agent LIKE 'Tchap/__.%Android%' THEN 'Mobile'
                WHEN user_agent LIKE 'Tchap beta%Android%' THEN 'Mobile'
                WHEN user_agent LIKE 'Tchap%NEO%' THEN 'Mobile'
                WHEN user_agent LIKE 'Tchap%Android%' THEN 'Mobile'
                WHEN user_agent LIKE 'Riot%Android%' THEN 'Mobile'
                -- Element générique mobile
                WHEN user_agent LIKE 'Element%Android%' THEN 'Mobile'
                WHEN user_agent LIKE 'Element%iOS%' THEN 'Mobile'
                -- Desktop Tchap
                WHEN user_agent LIKE 'tchap-windows%' THEN 'Desktop'
                WHEN user_agent LIKE 'tchap-macos%' THEN 'Desktop'
                WHEN user_agent LIKE 'tchap-linux%' THEN 'Desktop'
                WHEN user_agent LIKE 'Tchap/%macOS%' OR user_agent LIKE 'Tchap/%Mac%' THEN 'Desktop'
                WHEN user_agent LIKE 'Tchap%macOS%' THEN 'Desktop'
                -- Sable desktop
                WHEN user_agent LIKE 'Sable%Linux%' THEN 'Desktop'
                -- Web
                WHEN user_agent LIKE 'Mozilla%' THEN 'Web'
                -- TODO : clear matrix-media-repo from user_daily_visits, it hides real user UA 
                WHEN user_agent LIKE 'matrix-media-repo' THEN 'matrix-media-repo'
                ELSE 'Autre'
            END,
            device_type = CASE
                -- Navigateurs (du plus spécifique au plus générique)
                WHEN user_agent LIKE 'Mozilla%Windows%Firefox%' THEN 'Firefox Windows'
                WHEN user_agent LIKE 'Mozilla%Windows%Chrome%' THEN 'Chrome Windows'
                WHEN user_agent LIKE 'Mozilla%Windows%Trident%' THEN 'Internet Explorer Windows'
                WHEN user_agent LIKE 'Mozilla%Mac OS%Firefox%' THEN 'Firefox Mac OS'
                WHEN user_agent LIKE 'Mozilla%Mac OS%Chrome%' THEN 'Chrome Mac OS'
                WHEN user_agent LIKE 'Mozilla%Mac OS%Safari%' THEN 'Safari Mac OS'
                WHEN user_agent LIKE 'Mozilla%Android%Firefox%' THEN 'Firefox Android'
                WHEN user_agent LIKE 'Mozilla%Android%Chrome%' THEN 'Chrome Android'
                WHEN user_agent LIKE 'Mozilla%Linux%Firefox%' THEN 'Firefox Linux'
                WHEN user_agent LIKE 'Mozilla%Linux%Chrome%' THEN 'Chrome Linux'
                WHEN user_agent LIKE 'Mozilla%CrOS%Chrome%' THEN 'Chrome OS'
                WHEN user_agent LIKE 'Mozilla%Mobile%' THEN 'Navigateur Mobile'
                WHEN user_agent LIKE 'Mozilla%' THEN 'Autre Navigateur'
                -- Tchap X iOS
                WHEN user_agent LIKE 'TchapX-Production%' THEN 'Tchap iOS X'
                WHEN user_agent LIKE 'Tchap X%iOS%' THEN 'Tchap iOS X'
                WHEN user_agent LIKE 'Tchap/__.%iOS%' THEN 'Tchap iOS X'
                -- Tchap iOS classique
                WHEN user_agent LIKE 'RiotNSE/2%iOS%' THEN 'Tchap iOS'
                WHEN user_agent LIKE 'RiotSharedExtension/2%iOS%' THEN 'Tchap iOS'
                WHEN user_agent LIKE 'Tchap%iOS%' THEN 'Tchap iOS'
                -- Tchap Android X / NEO
                WHEN user_agent LIKE 'Tchap/__.%NEO%' THEN 'Tchap Android X NEO'
                WHEN user_agent LIKE 'Tchap%NEO%' THEN 'Tchap Android NEO'
                WHEN user_agent LIKE 'Tchap X%Android%' THEN 'Tchap Android X'
                WHEN user_agent LIKE 'Tchap/__.%Android%' THEN 'Tchap Android X'
                WHEN user_agent LIKE 'Tchap beta%Android%' THEN 'Tchap Android X'
                WHEN user_agent LIKE 'Tchap%Android%' THEN 'Tchap Android'
                -- Element / Riot
                WHEN user_agent LIKE 'Element X%iOS%' THEN 'Element iOS X'
                WHEN user_agent LIKE 'Element X%Android%' THEN 'Element Android X'
                WHEN user_agent LIKE 'Element X%macOS%' OR user_agent LIKE 'Element X%Mac%' THEN 'Element Mac X'
                WHEN user_agent LIKE 'Element Pro%' THEN 'Element Pro'
                WHEN user_agent LIKE '%Element Classic%iOS%' THEN 'Element iOS Classic'
                WHEN user_agent LIKE '%Element Classic%Android%' THEN 'Element Android Classic'
                WHEN user_agent LIKE 'SchildiChat%' THEN 'SchildiChat'
                WHEN user_agent LIKE 'Sable%' THEN 'Sable'
                WHEN user_agent LIKE 'Riot%' THEN 'Element'
                WHEN user_agent LIKE 'Element%' THEN 'Element'
                -- Desktop Tchap
                WHEN user_agent LIKE 'tchap-windows%' THEN 'Tchap Windows'
                WHEN user_agent LIKE 'tchap-macos%' THEN 'Tchap MacOS'
                WHEN user_agent LIKE 'tchap-linux%' THEN 'Tchap Linux'
                WHEN user_agent LIKE 'Tchap/%macOS%' OR user_agent LIKE 'Tchap/%Mac%' THEN 'Tchap MacOS'
                -- TODO : clear matrix-media-repo from user_daily_visits, it hides real user UA 
                WHEN user_agent LIKE 'matrix-media-repo' THEN 'matrix-media-repo'
                ELSE 'Autre'
            END
        WHERE ctid IN (SELECT ctid FROM batch);

        -- Récupérer le nombre de lignes affectées par cette mise à jour
        GET DIAGNOSTICS rows_affected = ROW_COUNT;

        -- Augmenter le compteur total avec le nombre de lignes mises à jour
        total_rows_updated := total_rows_updated + rows_affected;

        RAISE NOTICE 'rows updated: %/%', total_rows_updated, max_row;

        -- Sortir de la boucle si aucune ligne n'a été affectée (c'est-à-dire, tout a été mis à jour)
        EXIT WHEN rows_affected = 0;

        -- Sortir de la boucle si nous avons atteint ou dépassé le max_row
        EXIT WHEN total_rows_updated >= max_row;
    END LOOP;

    -- Finir la mesure du temps
    end_time := clock_timestamp();

    -- Calcul du temps écoulé
    elapsed_time := end_time - start_time;

    -- Optionnel : Affiche le nombre de lignes traitées dans l'exécution
    RAISE NOTICE 'Total rows updated: %', total_rows_updated;

    -- Afficher le temps pris pour l'exécution
    RAISE NOTICE 'Elapsed time: %', elapsed_time;
END $$