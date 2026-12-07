function love.load()
    math.randomseed(os.time())

    -- État du jeu : "menu", "jeu", "gameover"
    etat = "menu"
    score = 0
    meilleurScore = 0

    -- Joueur (Écran du haut : 400x240)
    joueur = {
        x = 50,
        y = 110,
        taille = 18,
        vitesse = 180
    }

    -- Listes des obstacles et étoiles
    asteroides = {}
    etoiles = {}
    timerSpawn = 0
    difficulte = 1

    -- Génère le fond étoilé
    for i = 1, 40 do
        table.insert(etoiles, {
            x = math.random(0, 400),
            y = math.random(0, 240),
            vitesse = math.random(20, 80)
        })
    end
end

function demarrerPartie()
    etat = "jeu"
    score = 0
    difficulte = 1
    joueur.x = 50
    joueur.y = 110
    asteroides = {}
    timerSpawn = 0
end

function love.update(dt)
    -- Animation du fond étoilé en permanence
    for _, e in ipairs(etoiles) do
        e.x = e.x - e.vitesse * dt
        if e.x < 0 then
            e.x = 400
            e.y = math.random(0, 240)
        end
    end

    if etat ~= "jeu" then return end

    -- Augmentation du score et de la difficulté
    score = score + dt * 10
    difficulte = 1 + (score / 200)

    -- Contrôles à la manette / croix directionnelle
    local joy = love.joystick.getJoysticks()[1]
    if joy then
        if joy:isGamepadDown("dpup") then joueur.y = joueur.y - joueur.vitesse * dt end
        if joy:isGamepadDown("dpdown") then joueur.y = joueur.y + joueur.vitesse * dt end
        if joy:isGamepadDown("dpleft") then joueur.x = joueur.x - joueur.vitesse * dt end
        if joy:isGamepadDown("dpright") then joueur.x = joueur.x + joueur.vitesse * dt end
    end

    -- Empêche le vaisseau de sortir de l'écran du haut (400x240)
    joueur.x = math.max(10, math.min(390 - joueur.taille, joueur.x))
    joueur.y = math.max(10, math.min(230 - joueur.taille, joueur.y))

    -- Apparition des astéroïdes
    timerSpawn = timerSpawn + dt
    if timerSpawn > (0.6 / difficulte) then
        timerSpawn = 0
        local taille = math.random(12, 28)
        table.insert(asteroides, {
            x = 410,
            y = math.random(0, 240 - taille),
            taille = taille,
            vitesse = math.random(120, 220) * difficulte
        })
    end

    -- Déplacement des astéroïdes et collisions
    for i = #asteroides, 1, -1 do
        local a = asteroides[i]
        a.x = a.x - a.vitesse * dt

        -- Collision (boîte simplifiée)
        if joueur.x < a.x + a.taille and
           joueur.x + joueur.taille > a.x and
           joueur.y < a.y + a.taille and
           joueur.y + joueur.taille > a.y then
            etat = "gameover"
            if math.floor(score) > meilleurScore then
                meilleurScore = math.floor(score)
            end
        end

        -- Supprime les astéroïdes sortis de l'écran
        if a.x < -50 then
            table.remove(asteroides, i)
        end
    end
end

-- Contrôle au stylet sur l'écran tactile du bas (320x240 -> adapté à 400x240)
function love.touchmoved(id, x, y, dx, dy)
    if etat == "jeu" then
        joueur.x = (x / 320) * 400 - (joueur.taille / 2)
        joueur.y = y - (joueur.taille / 2)
    end
end

function love.touchpressed(id, x, y)
    if etat ~= "jeu" then
        demarrerPartie()
    else
        joueur.x = (x / 320) * 400 - (joueur.taille / 2)
        joueur.y = y - (joueur.taille / 2)
    end
end

function love.gamepadpressed(joystick, button)
    if button == "a" or button == "start" then
        if etat ~= "jeu" then
            demarrerPartie()
        end
    end
end

function love.draw(screen)
    if screen == "top" then
        -- Fond spatial noir/bleu nuit
        love.graphics.clear(0.05, 0.05, 0.12)

        -- Étoiles
        love.graphics.setColor(0.8, 0.8, 1)
        for _, e in ipairs(etoiles) do
            love.graphics.rectangle("fill", e.x, e.y, 2, 2)
        end

        if etat == "menu" then
            love.graphics.setColor(1, 1, 1)
            love.graphics.print("ESQUIVE SPATIALE 3DS", 130, 80)
            love.graphics.print("Appuie sur A ou touche l'ecran pour jouer", 80, 120)

        elseif etat == "jeu" then
            -- Vaisseau (triangle cyan)
            love.graphics.setColor(0, 0.9, 1)
            love.graphics.polygon("fill",
                joueur.x, joueur.y,
                joueur.x, joueur.y + joueur.taille,
                joueur.x + joueur.taille + 6, joueur.y + (joueur.taille / 2)
            )

            -- Astéroïdes (carrés rouges/orangés)
            love.graphics.setColor(1, 0.35, 0.2)
            for _, a in ipairs(asteroides) do
                love.graphics.rectangle("fill", a.x, a.y, a.taille, a.taille)
            end

            -- Score en haut à gauche
            love.graphics.setColor(1, 1, 1)
            love.graphics.print("Score : " .. math.floor(score), 10, 10)

        elseif etat == "gameover" then
            love.graphics.setColor(1, 0.3, 0.3)
            love.graphics.print("GAME OVER !", 160, 70)
            love.graphics.setColor(1, 1, 1)
            love.graphics.print("Score final : " .. math.floor(score), 150, 105)
            love.graphics.print("Record : " .. meilleurScore, 165, 130)
            love.graphics.print("Appuie sur A pour rejouer", 125, 170)
        end

    elseif screen == "bottom" then
        -- Interface tactile sur l'écran du bas (320x240)
        love.graphics.clear(0.08, 0.1, 0.18)
        love.graphics.setColor(0.3, 0.5, 0.8)
        love.graphics.rectangle("line", 10, 10, 300, 220)

        love.graphics.setColor(1, 1, 1)
        if etat == "jeu" then
            love.graphics.print("ZONE TACTILE", 115, 100)
            love.graphics.print("Glisse ton stylet pour diriger le vaisseau", 45, 125)
        else
            love.graphics.print("TOUCHE L'ECRAN POUR DEMARRER", 60, 110)
        end
    end
end
