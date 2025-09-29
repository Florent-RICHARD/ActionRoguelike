local spriteManager = {}

spriteManager.liste_sprites = {}

spriteManager.Reset = function()
  spriteManager.liste_sprites = {}
end

spriteManager.CreeSprite = function(pNomImage, pNbImages, pX, pY)
  
  local sprite = {}
  sprite.x = pX
  sprite.y = pY
  sprite.frame = 1
  sprite.vx = 0
  sprite.vy = 0
  sprite.flip = 1
  sprite.hitCounter = 0
  sprite.offsetY = 0
  sprite.images = {}
  local imgNum
  if pNbImages > 0 then
    for imgNum = 1, pNbImages do
      sprite.images[imgNum] = love.graphics.newImage("images/"..pNomImage..imgNum..".png")
    end
  else
    sprite.images[1] = love.graphics.newImage("images/"..pNomImage..".png")
  end
  sprite.l = sprite.images[1]:getWidth()
  sprite.h = sprite.images[1]:getHeight()
  
  table.insert(spriteManager.liste_sprites, sprite)
  
  sprite.Anime = function(dt)
    sprite.frame = sprite.frame + 24 * dt
    if sprite.frame >= #sprite.images then
      sprite.frame = 1
    end
  end
  
  function sprite.Deplace(dt)
    -- Réduction de la vélocité (=friction)
    sprite.vx = sprite.vx * 0.9
    sprite.vy = sprite.vy * 0.9
    if math.abs(sprite.vx) < 0.01 then sprite.vx = 0 end
    if math.abs(sprite.vy) < 0.01 then sprite.vy = 0 end
    
    -- Application de la vélocité
    sprite.x = sprite.x + sprite.vx
    sprite.y = sprite.y + sprite.vy
  end
  
  function sprite.Hit()
    -- TODO : Lui enlever de la vie
    if sprite.hitCounter == 0 then
      sprite.hitCounter  = 1
--       Inverser sa vélocité
--      sprite.vx = 0 - sprite.vx
--      sprite.vy = 0 - sprite.vy
    end
  end
  
  return sprite
  
end

spriteManager.update = function(dt)
  local n
  for n = 1, #spriteManager.liste_sprites do
    local sprite = spriteManager.liste_sprites[n]
    sprite:Deplace(dt)
    sprite.Anime(dt)
    
    -- Update du hitCounter
    if sprite.hitCounter > 0 then
      sprite.hitCounter = sprite.hitCounter - dt
      if sprite.hitCounter < 0 then
        sprite.hitCounter = 0
      end
    end
  end
end

spriteManager.draw = function()
  local n
  for n = 1, #spriteManager.liste_sprites do
    local sprite = spriteManager.liste_sprites[n]
    local frame = sprite.images[math.floor(sprite.frame)]
    if sprite.hitCounter > 0 then
      love.graphics.setColor(1, 0, 0)
    end
      love.graphics.draw(frame, sprite.x, sprite.y, 0, sprite.flip, 1, sprite.l/2, (sprite.h/2) + sprite.offsetY)
      love.graphics.setColor(1, 1, 1)
      love.graphics.rectangle("line", sprite.x - (sprite.l/2), (sprite.y - (sprite.h/2)) - sprite.offsetY, sprite.l, sprite.h)
  end
end

return spriteManager