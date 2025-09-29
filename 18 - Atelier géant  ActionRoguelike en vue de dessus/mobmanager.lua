local mobManager = {}

local gameState = require("gamestate")

local imgMouche = love.graphics.newImage("images/mob1.png")
local imgRat = love.graphics.newImage("images/mob2.png")
local imgBoss = love.graphics.newImage("images/mobBoss.png")


mobManager.liste_mobs = {}

mobManager.Reset = function()
  mobManager.liste_mobs = {}
end

-- Choix d'une nouvelle direction
mobManager.ChoixDirection = function(pMob)

  local vitesse = 0
  local angle = 0
  
  if pMob.type == 1 then
    -- Mouche direction aléatoire
    angle = math.random() * (2 * math.pi)
    vitesse = 2
  elseif pMob.type == 2 then
    -- Rat, direction Sam !
    angle = math.angle(pMob.x, pMob.y, gameState.samSprite.x, gameState.samSprite.y)
    vitesse = 2
  elseif pMob.type == 4 then
    -- Boss, direction Sam !
    angle = math.angle(pMob.x, pMob.y, gameState.samSprite.x, gameState.samSprite.y)
    vitesse = 2.5
  end
  
  pMob.vx = vitesse * math.cos(angle)
  pMob.vy = vitesse * math.sin(angle)

end

mobManager.CreeMob = function(pType, pX, pY, pVx, pVy)
  
  local mob = {}
  mob.type = pType
  mob.x = pX
  mob.y = pY
  mob.vx = pVx
  mob.vy = pVy
  
  -- TODO : passer le mob en sprite
  if pType == 1 then 
    mob.l = imgMouche:getWidth()
    mob.h = imgMouche:getHeight()
  elseif pType == 2 then
    mob.l = imgRat:getWidth()
    mob.h = imgRat:getHeight()
  elseif pType == 4 then
    mob.l = imgBoss:getWidth()
    mob.h = imgBoss:getHeight()
  end
  
  mob.supprime = false
  table.insert(mobManager.liste_mobs, mob)
  
  mobManager.ChoixDirection(mob)
  
  mob.Anime = function(dt)
  end
  
  mob.Deplace = function(dt)
    -- Application de la vélocité
    mob.x = mob.x + (mob.vx * (dt * 25))
    mob.y = mob.y + (mob.vy * (dt * 25))
  end
  
  return mob
  
end

mobManager.update = function(dt)
  local n
  for n=#mobManager.liste_mobs, 1, -1 do
    local mob = mobManager.liste_mobs[n]
    
    local ancienX, ancienY
    ancienX = mob.x
    ancienY = mob.y
    mob.Deplace(dt)
    
    
    local nColonneCollision
    local nLigneCollision
    nColonneCollision = math.floor((mob.x / LARGEURTILE) + 1)
    nLigneCollision = math.floor((mob.y / HAUTEURTILE) + 1)
    
    if mob.type == 2 or mob.type == 4 then
      mobManager.ChoixDirection(mob)
    end
    
    if gameState.mapMurs[nLigneCollision][nColonneCollision] > 0 then
      print("Collision avec un mur")
      mob.x = ancienX
      mob.y = ancienY
      mobManager.ChoixDirection(mob)
    end
    mob.Anime(dt)
  end
end

mobManager.draw = function()
  local n
  for n=1,#mobManager.liste_mobs do
    local mob = mobManager.liste_mobs[n]
    if mob.type == 1 then
      local flip = 1
      love.graphics.draw(imgMouche, mob.x, mob.y, 0, flip, 1, imgMouche:getWidth() / 2, imgMouche:getHeight() / 2)
    elseif mob.type == 2 then
      local flip = 1
      if mob.vx < 0 then
        flip = - 1
      end
      love.graphics.draw(imgRat, mob.x, mob.y, 0, flip, 1, imgRat:getWidth() / 2, imgRat:getHeight() / 2)
    elseif mob.type == 4 then
      local flip = 1
      love.graphics.draw(imgBoss, mob.x, mob.y, 0, flip, 1, imgBoss:getWidth() / 2, imgBoss:getHeight() / 2)
    end
    love.graphics.rectangle("line", mob.x - (mob.l/2), mob.y - (mob.h/2), mob.l, mob.h)
  end
end

return mobManager