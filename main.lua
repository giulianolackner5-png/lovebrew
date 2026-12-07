function love.load()
    x = 180
    y = 100
end

function love.update(dt)
    -- Déplacement simple avec la croix directionnelle
    if love.joystick.getJoysticks()[1] then
        local joy = love.joystick.getJoysticks()[1]
        if joy:isGamepadDown("dpright") then x = x + 100 * dt end
        if joy:isGamepadDown("dpleft") then x = x - 100 * dt end
    end
end

function love.draw(screen)
    if screen == "top" then
        love.graphics.setColor(1, 1, 1)
        love.graphics.rectangle("fill", x, y, 40, 40)
    elseif screen == "bottom" then
        love.graphics.print("Ecran tactile (320x240)", 10, 10)
    end
end
