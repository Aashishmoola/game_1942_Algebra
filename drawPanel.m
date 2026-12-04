function [bg, fg] = drawPanel(bg, fg, game, cfg)
% Draw the HUD strip, the right-hand panel, and any other menu buttons onto fg/bg
%   Implementation logic:
%   1. HUD strip, across the top of the playfield, while 'playing' or 'paused'.
%   2. Question block in the right-hand panel, when game.quiz.active
%   3. Feedback Implementation (possibly using a chatbot)
%   4. Buttons for game state

    %% HUD strip
    if game.state == "playing" || game.state == "paused"
        fg = drawHearts(fg, game.player, cfg);
        % TODO: Implement the menu buttons
    end

% TODO: implement sections 2 - 4
end


function fg = drawHearts(fg, player, cfg)
% HP as red hearts, then shield as blue hearts, at the left
    n_red  = player.hp;
    n_blue = player.shield;

    for red_h_index = 1:n_red
        fg(cfg.HUD_ROW0, cfg.HUD_COL0 - 1 + red_h_index) = cfg.SPR.heartHp;
    end

    % Blue hearts carry on from the slot after the last red one
    for blue_h_index = 1:n_blue
        fg(cfg.HUD_ROW0, cfg.HUD_COL0 - 1 + n_red + blue_h_index) = cfg.SPR.heartShield;
    end
end
