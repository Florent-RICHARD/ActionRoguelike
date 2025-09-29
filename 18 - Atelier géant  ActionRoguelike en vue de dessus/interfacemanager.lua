local interface = {}

local gameState = require("gamestate")

local imgLife = love.graphics.newImage("images/life.png")

interface.update = function(dt)
  
end

interface.draw = function()
  -- Dessin des vies
  local n
  local x, y
  -- Position de la liste des vies
  x = 450 / 3
  y = 30 / 3
  for n = 1, gameState.samVies do
    love.graphics.draw(imgLife, x, y)
    x = x + imgLife:getWidth() + 1
    -- On arrive à droite de l'écran, on revient à la ligne
    if x > 890 / 3 then
      x = 450 / 3
      y = y + imgLife:getHeight() + 3
    end
  end
end

return interface