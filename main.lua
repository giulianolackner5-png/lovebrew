local https = require("https")

-- TES LIENS RAW GITHUB COMPLETS
local URL_VERSION = "https://githubusercontent.com"
local URL_JEU     = "https://raw.githubusercontent.com/giulianolackner5-png/lovebrew/refs/heads/main/game.lua"

local DOSSIER_SAVE    = "sdmc:/3ds/mon_jeu/"
local FICHIER_VERSION = DOSSIER_SAVE .. "version.txt"
local FICHIER_JEU     = DOSSIER_SAVE .. "game.lua"

local statut = "Verification des mises a jour..."

-- Crée les dossiers sur la carte SD s'ils n'existent pas
os.execute("mkdir -p sdmc:/3ds")
os.execute("mkdir -p sdmc:/3ds/mon_jeu")

function lireFichier(chemin)
    local f = io.open(chemin, "r")
    if not f then return nil end
    local contenu = f:read("*a")
    f:close()
    return contenu
end

function ecrireFichier(chemin, contenu)
    local f = io.open(chemin, "wb")
    if not f then return false end
    f:write(contenu)
    f:close()
    return true
end

function verifierEtMettreAJour()
    local versionLocale = lireFichier(FICHIER_VERSION) or "0"
    versionLocale = versionLocale:gsub("%s+", "")

    -- 1. Vérifier la version en ligne
    local code, versionEnLigne = https.request(URL_VERSION)
    
    if code == 200 and versionEnLigne then
        versionEnLigne = versionEnLigne:gsub("%s+", "")
        
        -- 2. Si une nouvelle version existe, on télécharge game.lua
        if versionEnLigne ~= versionLocale then
            statut = "Telechargement de la version " .. versionEnLigne .. "..."
            local codeJeu, codeSourceJeu = https.request(URL_JEU)
            
            if codeJeu == 200 and codeSourceJeu then
                ecrireFichier(FICHIER_JEU, codeSourceJeu)
                ecrireFichier(FICHIER_VERSION, versionEnLigne)
                statut = "Mise a jour terminee !"
            else
                statut = "Erreur telechargement jeu (Code: " .. tostring(codeJeu) .. ")"
            end
        else
            statut = "Jeu a jour (v" .. versionLocale .. ")"
        end
    else
        statut = "Hors-ligne ou version.txt introuvable (Code: " .. tostring(code) .. ")"
    end

    -- 3. Charger et démarrer le jeu téléchargé
    local chunk, err = loadfile(FICHIER_JEU)
    if chunk then
        chunk()
        if love.load then love.load() end
    else
        statut = statut .. "\nErreur lancement : " .. tostring(err)
    end
end

function love.load()
    verifierEtMettreAJour()
end

function love.draw(screen)
    if screen == "top" then
        love.graphics.print(statut, 20, 100)
    end
end
