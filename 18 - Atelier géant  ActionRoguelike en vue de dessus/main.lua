-- Cette ligne permet d'afficher des traces dans la console pendant l'éxécution
io.stdout:setvbuf('no')

-- Empèche Love de filtrer les contours des images quand elles sont redimentionnées
-- Indispensable pour du pixel art
love.graphics.setDefaultFilter("nearest")

-- Cette ligne permet de déboguer pas à pas dans ZeroBraneStudio
if arg[#arg] == "-debug" then require("mobdebug").start() end

-- Constantes
LARGEURTILE = 16
HAUTEURTILE = 16

require("util")

local spriteManager = require("spritemanager")
local bulletManager = require("bulletmanager")
local particleManager = require("particlemanager")
local mobManager = require("mobmanager")
local interfaceManager = require("interfacemanager")


-- Globales utiles
local largeurEcran
local hauteurEcran
local hauteurSalle = HAUTEURTILE * 12

-- Cam shake
local camera = {}
camera.shake = false    -- Cam shake actif ou pas
camera.shakeTimer = 0   -- Durée restante du cam shake
camera.shakeoffset = 2  -- Amplitude du tremblement

-- Le game state
local gameState = require("gamestate")

-- Le donjon
local donjon = require("donjon")

local salleFond = {}

local salleCourante = {}
salleCourante.portes = {}

function TestePorte(pX,pY)
  local n
  
  for n=1,#salleCourante.portes do
    local c = salleCourante.portes[n]

    if pX > c.x and pX < c.x + c.largeur and
       pY > c.y and pY < c.y + c.hauteur then
       return c.type
    end

  end

  return ""
end

function CreePorte(pType, pX, pY, pLargeur, pHauteur)
  
  print("Ajoute une porte de type",pType)
  
  local newPorte = {}
  
  newPorte.x = pX
  newPorte.y = pY
  newPorte.largeur = pLargeur
  newPorte.hauteur = pHauteur
  
  newPorte.type = pType
  
  return newPorte
end

function ChargeSalle(pSalle)
  
  bulletManager.Reset()
  mobManager.Reset()
  
  salleCourante.portes = {}
    
  if pSalle.porteHaut == true then
    local porte = CreePorte("porteHaut", (largeurEcran / 2 )-LARGEURTILE, (HAUTEURTILE * 3), LARGEURTILE * 2, HAUTEURTILE * 2)
    if donjon.map[pSalle.ligne - 1][pSalle.colonne] == donjon.salleBoss then
      porte.boss = true
    end
    table.insert(salleCourante.portes, porte)
  end
  if pSalle.porteDroite == true then
    local porte = CreePorte("porteDroite", largeurEcran - (LARGEURTILE * 2), (hauteurSalle / 2) + (HAUTEURTILE * 2), 
      LARGEURTILE * 2, HAUTEURTILE * 2)
    if donjon.map[pSalle.ligne][pSalle.colonne + 1] == donjon.salleBoss then
      porte.boss = true
    end
    table.insert(salleCourante.portes, porte)
  end
  if pSalle.porteBas == true then
    local porte = CreePorte("porteBas", (largeurEcran / 2)-LARGEURTILE, hauteurEcran-(HAUTEURTILE * 2), 
      LARGEURTILE * 2, HAUTEURTILE * 2)
    if donjon.map[pSalle.ligne + 1][pSalle.colonne] == donjon.salleBoss then
      porte.boss = true
    end
    table.insert(salleCourante.portes, porte)
  end
  if pSalle.porteGauche == true then
    local porte = CreePorte("porteGauche", 0, (hauteurSalle / 2) + (HAUTEURTILE * 2), LARGEURTILE * 2, HAUTEURTILE * 2)
    if donjon.map[pSalle.ligne][pSalle.colonne - 1] == donjon.salleBoss then
      porte.boss = true
    end
    table.insert(salleCourante.portes, porte)
  end
  
  -- Spawn des monstres dans la salle
  if pSalle.mobPattern == 0 then
    -- La salle est vide
  elseif pSalle.mobPattern == 1 then
    -- Les mouches
    mobManager.CreeMob(1, (LARGEURTILE * 2) + 10, (HAUTEURTILE * 5) + 10, 0, 0)
    mobManager.CreeMob(1, (largeurEcran - (LARGEURTILE * 2)) - 10, (HAUTEURTILE * 5) + 10, 0, 0)
    mobManager.CreeMob(1, (LARGEURTILE * 2) + 10, (hauteurEcran - (HAUTEURTILE * 2)) - 10, 0, 0)
    mobManager.CreeMob(1, (largeurEcran - (LARGEURTILE * 2)) - 10, (hauteurEcran - (HAUTEURTILE * 2)) - 10, 0, 0)
  elseif pSalle.mobPattern == 2 then
    -- Les rats
    mobManager.CreeMob(2, (LARGEURTILE * 2) + 10, (HAUTEURTILE * 5) + 10, 0, 0)
    mobManager.CreeMob(2, (largeurEcran - (LARGEURTILE * 2)) - 10, (HAUTEURTILE * 5) + 10, 0, 0)
    mobManager.CreeMob(2, (LARGEURTILE * 2) + 10, (hauteurEcran - (HAUTEURTILE * 2)) - 10, 0, 0)
    mobManager.CreeMob(2, (largeurEcran - (LARGEURTILE * 2)) - 10, (hauteurEcran - (HAUTEURTILE * 2)) - 10, 0, 0)
  elseif pSalle.mobPattern == 4 then
    -- Les rats
    mobManager.CreeMob(4, (largeurEcran / 2), (HAUTEURTILE * 3) + (hauteurSalle / 2), 0, 0)
  end

  salleCourante.salle = pSalle
  
end

function DemarreJeu()
  
  spriteManager.Reset()
  
  gameState.samVies = 22
  
  gameState.samSprite = spriteManager.CreeSprite("sam_", 8, 0, 0)
  gameState.samSprite.offsetY = (gameState.samSprite.h / 2) - 3
  
  gameState.samSprite.x = largeurEcran/2
  gameState.samSprite.y = (HAUTEURTILE * 3) + (hauteurSalle / 2)
  
  gameState.samTete = spriteManager.CreeSprite("sam_tete_", 4, 0, 0)
  gameState.samTete.x = gameState.samSprite.x
  gameState.samTete.y = gameState.samSprite.y
  gameState.samTete.offsetY = 15
  
  -- =================== GENERER LE DONJON =======================
  donjon.GenereDonjon()
  
  local salleLaPlusLoin = donjon.salleLaPlusLoin()
  while donjon.nombreDePortes(salleLaPlusLoin) > 1 do
    print("********** Donjon invalide, on génère un nouveau")
    donjon.GenereDonjon()
    salleLaPlusLoin = donjon.salleLaPlusLoin()
  end
  donjon.salleBoss = salleLaPlusLoin
  donjon.salleBoss.mobPattern = 4
  
  -- ================== REPARTIR LES MONSTRES ===================
  local nbSalle = #donjon.listeSalles
  -- Moins la salle du boss
  nbSalle = nbSalle - 1
  -- Moins la salle de départ
  nbSalle = nbSalle - 1
  
  -- Choisir la salle de la clé
  local nSalleCle = math.random(1,#donjon.listeSalles)
  while donjon.listeSalles[nSalleCle] == donjon.salleDepart or donjon.listeSalles[nSalleCle] == donjon.salleBoss do
    nSalleCle = math.random(1,#donjon.listeSalles)
  end
  donjon.listeSalles[nSalleCle].dropCle = true
  donjon.listeSalles[nSalleCle].mobPattern = 3
  
  -- Répartir les patterns sur les salles restantes
  local listePattern = {}
  listePattern[0] = math.floor(nbSalle/3)
  listePattern[1] = math.floor(nbSalle/3)
  listePattern[2] = math.floor(nbSalle/3)
  
  local nPattern
  -- Pour chaque pattern
  for nPattern=0,#listePattern do
    local nSalle
    -- Pour chaque salle du pattern
    for nSalle=1,listePattern[nPattern] do
      local n = donjon.retourneSallePourMob()
      donjon.listeSalles[n].mobPattern = nPattern
    end
  end
  
  -- ================== CHARGER LA SALLE =========================
  ChargeSalle(donjon.salleDepart)
  
end

function love.load()
  
  love.window.setTitle( "Redemption of Sam (c) 2015 David Mekersa from Gamecodeur.fr" )
  love.window.setMode(320*3, 240*3, {fullscreen=false, vsync=true}) --, minwidth=1024, minheight=768})
  
  largeurEcran = love.graphics.getWidth() / 3
  hauteurEcran = love.graphics.getHeight() / 3
  
  salleFond = love.graphics.newImage("images/room.png")
  porteOuverte = love.graphics.newImage("images/door_open.png")
  porteFermee = love.graphics.newImage("images/door_closed.png")
  porteBoss = love.graphics.newImage("images/door_boss.png")

  
  DemarreJeu()
  
end

function love.update(dt)
  
  -- Cam shake actif, on calcule le temps qu'il reste
  if camera.shake == true then
    camera.shakeTimer = camera.shakeTimer - 1 * dt
    -- Terminé, on stoppe
    if camera.shakeTimer <= 0 then
      camera.shake = false
    end
  end
  
  particleManager.update(dt)
  
  local ancienX = gameState.samSprite.x
  local ancienY = gameState.samSprite.y
  
  spriteManager.update(dt)
  bulletManager.update(dt)
  mobManager.update(dt)
  
  -- Mouvement de Sam
  if math.abs(gameState.samSprite.vx) <= 0 and math.abs(gameState.samSprite.vy) <= 0 then
    gameState.samSprite.frame = 4
  end
  
  if love.keyboard.isDown("d") then
    gameState.samSprite.vx = gameState.samSprite.vx + 20 * dt
    gameState.samSprite.flip = 1
  end
  
  if love.keyboard.isDown("q") then
    gameState.samSprite.vx = gameState.samSprite.vx - 20 * dt
    gameState.samSprite.flip = -1
  end
  
  if love.keyboard.isDown("z") then
    gameState.samSprite.vy = gameState.samSprite.vy - 20 * dt
    gameState.samSprite.flip = 1
  end
  
  if love.keyboard.isDown("s") then
    gameState.samSprite.vy = gameState.samSprite.vy + 20 * dt
    gameState.samSprite.flip = 1
  end
  
  -- collision avec les portes
  local nouvelleSalle = nil
  local typePorte = TestePorte(gameState.samSprite.x,gameState.samSprite.y)
  if typePorte ~= "" then
    print("Collision avec",typePorte)
    local newX, newY
    newX = gameState.samSprite.x
    newY = gameState.samSprite.y
    if typePorte == "porteHaut" then
      nouvelleSalle = donjon.map[salleCourante.salle.ligne - 1][salleCourante.salle.colonne]
      newX = gameState.samSprite.x
      newY = (3*HAUTEURTILE) + (hauteurSalle) - (2 * HAUTEURTILE) - 2
    elseif typePorte == "porteDroite" then
      nouvelleSalle = donjon.map[salleCourante.salle.ligne][salleCourante.salle.colonne + 1]
      newX = 0 + (LARGEURTILE * 2) + 2
      newY = gameState.samSprite.y
    elseif typePorte == "porteBas" then
      nouvelleSalle = donjon.map[salleCourante.salle.ligne + 1][salleCourante.salle.colonne]
      newX = gameState.samSprite.x
      newY = (3*HAUTEURTILE) + (2 * HAUTEURTILE) + 2
    elseif typePorte == "porteGauche" then
      nouvelleSalle = donjon.map[salleCourante.salle.ligne][salleCourante.salle.colonne - 1]
      newX = largeurEcran - (LARGEURTILE * 2) - 2
      newY = gameState.samSprite.y
    end
    if nouvelleSalle ~= nil then
      ChargeSalle(nouvelleSalle)
      gameState.samSprite.x = newX
      gameState.samSprite.y = newY
    end
  end
  
  -- Traitement des mobs
  local nMob
  -- Collision avec Sam
  for nMob=1, #mobManager.liste_mobs do
    local mob = mobManager.liste_mobs[nMob]
    if collide(gameState.samSprite, mob) or collide(gameState.samTete, mob) then
--      print("Collision avec un mob !")
      if gameState.samSprite.hitCounter == 0 then
        gameState.samVies = gameState.samVies - 1
        -- Fais trembler l'écran
        camera.shake = true
        camera.shakeTimer = 0.2
      end
      gameState.samSprite.Hit()
      gameState.samTete.Hit()
    end
    -- Collision avec un projectile
--    local nBullet
--    for nBullet=1, #bulletManager.liste_bullets do
--      local bullet = bulletManager.liste_bullets[nBullet]
--      if bullet.type == "sam" and collide(bullet, mob) then
--        local mobMort = mob.Hit()
--        print("Mob touché")
--        bullet.supprime = true
--        particleManager.CreeExplosion("touchemur", bullet.x, bullet.y)
--        print("Reste mob:",#mobManager.liste_mobs)
--        -- plus de mobs, on clean et on ouvre
--        if mobMort and #mobManager.liste_mobs <= 1 then
--          print("Ouverture des portes !")
--          -- Test si salle clean
--          if salleCourante.salle.mobPattern == 1 then
--            OuvrePortes()
--          end
--          salleCourante.salle.mobPattern = 0
--        end
--      end
--    end
    
  end
  
  -- collision avec les murs
  if nouvelleSalle == nil then
    local nColonneCollision
    local nLigneCollision
    local bHorizontal = false
    local bVertical = false
  
    -- Dabord test horizontal
    nColonneCollision = math.floor((gameState.samSprite.x / LARGEURTILE) + 1)
    nLigneCollision = math.floor((ancienY / HAUTEURTILE) + 1)
    if gameState.mapMurs[nLigneCollision][nColonneCollision] > 0 then
      bHorizontal = true
    end
    
    -- Ensuite test verticalement
    nColonneCollision = math.floor((ancienX / LARGEURTILE) + 1)
    nLigneCollision = math.floor((gameState.samSprite.y / HAUTEURTILE) + 1)
    if gameState.mapMurs[nLigneCollision][nColonneCollision] > 0 then
      bVertical = true
    end
    
    if bHorizontal then
      gameState.samSprite.x = ancienX
      gameState.samSprite.vx = 0
    end
    
    if bVertical then
      gameState.samSprite.y = ancienY
      gameState.samSprite.vy = 0
    end
    
  end
  
  -- La tête de Sam
  gameState.samTete.x = gameState.samSprite.x
  gameState.samTete.y = gameState.samSprite.y
  -- Bouton de la souris enfoncé
  if love.mouse.isDown(1) then
    if gameState.samSprite.timerTir <= 0 then
      SamTire(love.mouse.getX(),love.mouse.getY())
      -- Cadence de tir en secondes
      gameState.samSprite.timerTir = 0.3
    else
      gameState.samSprite.timerTir = gameState.samSprite.timerTir - dt
    end
    gameState.samTete.frame = 4
    if gameState.samSprite.dernierTir == "gauche" then
      gameState.samTete.flip = -1
    else
      gameState.samTete.flip = 1
    end
  -- Sam à l'arrêt
  elseif math.abs(gameState.samSprite.vx) < 1 and math.abs(gameState.samSprite.vy) < 1 then
    gameState.samTete.frame = 1
  -- Sam se déplace horizontalement
  elseif math.abs(gameState.samSprite.vx) > math.abs(gameState.samSprite.vy) then
    gameState.samTete.frame = 2
    if gameState.samSprite.vx < 0 then
      gameState.samTete.flip = -1
    else
      gameState.samTete.flip = 1
    end
  else
    gameState.samTete.frame = 1
  end
  
  if love.mouse.isDown(1) == false then
    gameState.samSprite.timerTir = 0
  end
end

function love.draw()
  
  love.graphics.scale(3, 3)
  
  -- Décalage d'affichage aléatoire pour faire trembler l'écran
  if camera.shake == true then
    love.graphics.translate(math.random(-camera.shakeoffset,camera.shakeoffset), math.random(-camera.shakeoffset,camera.shakeoffset))
  end
  
  love.graphics.draw(salleFond, 0, 3 * HAUTEURTILE)
  
  local nPorte
  for nPorte = 1, #salleCourante.portes do
    local p = salleCourante.portes[nPorte]
    local rotation = 0
    if p.type == "porteGauche" then
      rotation = 0 - ((math.pi * 2) / 4)
    elseif p.type == "porteDroite" then
      rotation = ((math.pi * 2) / 4)
    elseif p.type == "porteBas" then
      rotation = ((math.pi * 2) / 4)*2
    end
--    love.graphics.rectangle("line",p.x,p.y,p.largeur,p.hauteur)
    love.graphics.draw(porteOuverte, p.x + 16, p.y + 16, rotation, 1, 1, 16, 16)
    if p.boss == true then
      love.graphics.print("BOSS INSIDE !", p.x, p.y)
    end
  end
  
  donjon.DessineMapDonjon(salleCourante.salle)
    
  spriteManager.draw()
  mobManager.draw()
  bulletManager.draw()
  particleManager.draw()
  
  if gameState.samSprite.hitCounter > 0 then
    love.graphics.print(tostring(gameState.samSprite.hitCounter), gameState.samSprite.x, gameState.samSprite.y)
  end
  
--  love.graphics.circle("fill", gameState.samSprite.x, gameState.samSprite.y, 1)
--love.graphics.rectangle("line", gameState.samSprite.x, gameState.samSprite.y, 10, 10)
  
  -- Affiche des infos de debug sur la salle
  local sDebug = "Infos:"
  if salleCourante.salle.dropCle then
    sDebug = sDebug .. " (Salle de la clé) "
  end
  sDebug = sDebug .. " (Type de pattern="..tostring(salleCourante.salle.mobPattern)..") "
  
  love.graphics.print(sDebug, 5, 2 * HAUTEURTILE)
      
      
  love.graphics.print(gameState.samSprite.vx, 10, 0)
  love.graphics.print(gameState.samSprite.vy, 10, 10)
  love.graphics.print(math.floor(gameState.samSprite.frame), 10, 20)
  
  interfaceManager.draw()
  
end

function love.keypressed(key)
  if key == "space" or key == " " then
    DemarreJeu()
  end
  
  if key == "escape" then
    love.event.quit()
  end
  
end

function SamTire(x, y)
  local dx = x / 3 - gameState.samSprite.x
  local dy = y / 3 - gameState.samSprite.y
  
  if math.abs(dx) > math.abs(dy) then
    print("Tir horizontal")
    if dx < 0 then
      print("gauche")
      gameState.samSprite.dernierTir = "gauche"
      bulletManager.CreeBullet("sam", gameState.samSprite.x, gameState.samTete.y - gameState.samTete.h / 2, -10, 0)
    else
      print("droite")
      gameState.samSprite.dernierTir = "droite"
      bulletManager.CreeBullet("sam", gameState.samSprite.x, gameState.samTete.y - gameState.samTete.h / 2, 10, 0)
    end
  else
    print("Tir vertical")
    if dy < 0 then
      print("haut")
      gameState.samSprite.dernierTir = "haut"
      bulletManager.CreeBullet("sam", gameState.samSprite.x, gameState.samTete.y - gameState.samTete.h / 2, 0, -10)
    else
      print("bas")
      gameState.samSprite.dernierTir = "bas"
      bulletManager.CreeBullet("sam", gameState.samSprite.x, gameState.samTete.y - gameState.samTete.h / 2, 0, 10)
    end
  end
end