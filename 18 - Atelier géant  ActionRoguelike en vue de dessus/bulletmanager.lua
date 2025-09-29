local bulletManager = {}

local gameState = require("gamestate")
local particleManager = require("particlemanager")

bulletManager.liste_bullets = {}

bulletManager.Reset = function()
  bulletManager.liste_bullets = {}
end

bulletManager.CreeBullet = function(pType, pX, pY, pVx, pVy, pLife)
  
  if pLife == nil then
    pLife = 35
  end
  
  local bullet = {}
  bullet.type = pType
  bullet.x = pX
  bullet.y = pY
  bullet.vx = pVx
  bullet.vy = pVy
  bullet.life = pLife
  bullet.l = 2
  bullet.h = 2
  bullet.endLife = pLife * 0.5
  bullet.fall = false
  bullet.supprime = false
  table.insert(bulletManager.liste_bullets, bullet)
  
  bullet.Anime = function(dt)
  end
  
  bullet.Deplace = function(dt)
    
    -- Application de la vélocité
    bullet.x = bullet.x + (bullet.vx * (dt * 20))
    bullet.y = bullet.y + (bullet.vy * (dt * 20))
    -- Fin de course pour un projectile horizontal
    if bullet.life < bullet.endLife and bullet.vy == 0 and bullet.fall == false then
      print("Bullet fall !")
      bullet.fall = true
      bullet.vy = 1
    end
    bullet.life = bullet.life - (60 * dt)
    if bullet.fall == true then
      bullet.vy = bullet.vy + (2 * dt)
    end
    if bullet.life <= 0 then
      bullet.supprime = true
    end
    
  end
--  bullet.Deplace = function(dt)
--    -- Application de la vélocité
--    bullet.x = bullet.x + (bullet.vx * (dt * 25))
--    bullet.y = bullet.y + (bullet.vy * (dt * 25))
--    bullet.life = bullet.life - 1
--    if bullet.life < 0 then
--      bullet.supprime = true
--    end
--  end
  
  return bullet
  
end

bulletManager.update = function(dt)
  local n
  for n=#bulletManager.liste_bullets, 1, -1 do
    local bullet = bulletManager.liste_bullets[n]
    
    local nColonneCollision
    local nLigneCollision
    nColonneCollision = math.floor((bullet.x / LARGEURTILE) + 1)
    nLigneCollision = math.floor((bullet.y / HAUTEURTILE) + 1)
    
    local bSupprimeDeLaListe = false
    if gameState.mapMurs[nLigneCollision][nColonneCollision] > 0 then
      print("Collision avec un mur")
      bSupprimeDeLaListe = true
      particleManager.CreeExplosion("touchemur", bullet.x, bullet.y)
    end
    if bullet.supprime == true then
      print("Collision avec le sol")
      bSupprimeDeLaListe = true
      particleManager.CreeExplosion("touchesol", bullet.x, bullet.y)
    end

    if bSupprimeDeLaListe == true then
      table.remove(bulletManager.liste_bullets, n)
    end
    
    bullet.Deplace(dt)
    bullet.Anime(dt)
  end
end

bulletManager.draw = function()
  local n
  for n=1,#bulletManager.liste_bullets do
    local bullet = bulletManager.liste_bullets[n]
    --love.graphics.draw(frame, s.x, s.y, 0, s.flip, 1, s.l/2, s.h/2)
    love.graphics.circle("fill", bullet.x, bullet.y, 2)
    love.graphics.print(bullet.life, 10, 70)
  end
end

return bulletManager