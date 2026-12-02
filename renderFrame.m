function [bg, fg] = renderFrame(game, cfg)
% RENDERFRAME  Build the two sprite grids for this frame's playfield.
%
% INPUT
%   - game : struct, READ ONLY       (see state.txt section 2)
%   - cfg  : struct of constants     (see state.txt section 1)
%
% OUTPUT
%   - bg : NUM_ROWS x NUM_COLS sprite ids, the static world and the ocean
%   - fg : NUM_ROWS x NUM_COLS sprite ids, every moving thing,
%          cfg.SPR.blank wherever nothing is drawn
%
% WHAT THIS FILE MAY NOT DO
%   - No assignment into game. Not one field. If a value is needed and is
%     not already in game, it belongs in the logic layer, not here.
%   - No keyboard, no pause, no call to drawScene. main calls that, once,
%     after drawPanel has had its turn.
%
% LOGIC
%   1. Background
%      - Start bg as cfg.SPR.ocean everywhere.
%      - Scroll it: offset = mod(floor(game.frameCount / cfg.CADENCE.bgScroll), cfg.NUM_ROWS)
%        and roll the rows by that offset. The scroll is a pure function of
%        frameCount, so there is no scroll state to keep anywhere.
%      - Draw the perimeter wall and the divider column over the ocean.

    bg = cfg.SPR.ocean * ones(cfg.NUM_ROWS, cfg.NUM_COLS); % Fill with bg sprite
    bg([1 end], :) = cfg.SPR.wall; % Top and bottom
    bg(:, [1 end]) = cfg.SPR.wall; % Left and right wall
    bg(:, cfg.DIVIDER_COL) = cfg.SPR.wall; % Divider wall

%   2. Foreground, cleared then painted in PAINTER'S ORDER
%        power-ups -> enemies -> bullets -> player -> explosions
%      - Clear first: fg = cfg.SPR.blank everywhere. Nothing is ever erased
%        by writing a blank over one tile; the whole grid is rebuilt.
%      - Order is what stops a bullet vanishing behind the plane that fired
%        it, and what keeps an explosion on top of everything.

    fg = cfg.SPR.blank * ones(cfg.NUM_ROWS, cfg.NUM_COLS);


    fg = stamp(fg, game.player, cfg);
%   3. Stamping an entity
%      - cells = cellsOf(ent) gives the occupied cells.
%      - For each cell, write the matching non-zero value of ent.shape.
%      - Skip any cell outside the playfield rather than clipping with an
%        error; an enemy half off the top edge is normal.
%      - Flash the player while game.player.invuln > 0: stamp it only on
%        alternate frames, mod(game.frameCount, 6) < 3. That is how the
%        player sees that the hit registered.
%
% CONSTRAINTS
%   - Write only to columns 1 .. cfg.DIVIDER_COL. The panel belongs to
%     drawPanel and this function must not touch it.
%   - Both grids must come back full of valid sprite ids. A zero anywhere
%     makes drawScene index the sprite cell array with 0 and error.

% TODO: implement

end


function fg = stamp(fg, ent ,cfg)
    cells = cellsOf(ent);

    % Get the sprite ID's that matches the cells N X 2 output by row for its intended pos
    spr_ids = ent.shape(ent.shape ~= 0); % vals -> 1 X N
    
    for index = 1:size(cells, 1) % from 1 to N
        r = cells(index : 1);
        c = cells(index : 2);

        if r < 1 || r > cfg.NUM_ROWS || c < 1 || c > cfg.DIVIDER_COL
            break;
        end

        fg(r,c) = spr_ids(index);
    end
end