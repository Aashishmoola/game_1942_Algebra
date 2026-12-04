function [bg, fg] = renderFrame(game, cfg)
% Build the two sprite grids for this frame's playfield and HUD

    %% Fill the playfield and HUD bg with resp sprites
    bg = cfg.SPR.ocean * ones(cfg.NUM_ROWS, cfg.NUM_COLS); % Fill with bg sprite
    bg(cfg.HUD_ROW0:cfg.HUD_DIVIDER_ROW - 1, 1:cfg.DIVIDER_COL) = cfg.SPR.hudBg; % HUD strip backdrop

    % Scrolling bg consts
    map_h      = size(cfg.BG_MAP, 1);                 % 224 map rows
    field_rows = cfg.FIELD_ROW0:cfg.NUM_ROWS - 1;     % screen rows 5 - 29
    field_cols = 2:cfg.DIVIDER_COL - 1;               % screen cols 2 - 39, BG_MAP's width

    % Scroll speed in frames/sec
    scroll_speed = floor(game.frameCount / cfg.CADENCE.bgScroll); % Floor to use in mod

    % Number of rows scrolled, use mod to loop back
    scroll = mod(scroll_speed, map_h);

    % Map row shown (0 - 24) screen rows
    % Subtracting scroll moves the window up the map; mod -> neg numbers start backwards
    %  +1 for 1-based indexing.
    map_rows = mod((0:numel(field_rows) - 1) - scroll, map_h) + 1;

    % Index bg mat with map_rows, get all cols
    bg(field_rows, field_cols) = cfg.BG_MAP(map_rows, :);

    % Build all the walls
    bg([1 end], :) = cfg.SPR.wall; % Top and bottom
    bg(:, [1 end]) = cfg.SPR.wall; % Left and right wall
    bg(:, cfg.DIVIDER_COL) = cfg.SPR.wall; % Divider wall
    bg(cfg.HUD_DIVIDER_ROW, 1:cfg.DIVIDER_COL) = cfg.SPR.wall; % Wall under the HUD strip

    %% Render foreground Order: enemies -> bullets -> player 

    % Create the blank sprite fg
    fg = cfg.SPR.blank * ones(cfg.NUM_ROWS, cfg.NUM_COLS);

    % Render the enemies
    for enemy_index = 1:numel(game.enemies)
        fg = stamp(fg, game.enemies(enemy_index), cfg);
    end

    % Render all the bullets (Parallel vectors)
    for b_index = 1:numel(game.bullets.row)

        % Get the row and col, round as they have subunit precision and not using cellsOf
        row = round(game.bullets.row(b_index));
        col = round(game.bullets.col(b_index));

        % Check within the playfield interior, so nothing is drawn over a wall
        % (bug: incase enemy fires when at last row, updateWorld bounds check only next frame)
        if row < cfg.FIELD_ROW0 || row > cfg.NUM_ROWS - 1 || col < 2 || col > cfg.DIVIDER_COL - 1
            continue;
        end

        % Assign the correct sprite based on bullet owner
        if game.bullets.owner(b_index) == 1
            id = cfg.SPR.bulletUp;
        else 
            id = cfg.SPR.bulletDown;
        end

        % Render to fg without stanmp as it is only 1 tile
        fg(row, col) = id;
    end

    % Set player drawn to the correct sprite reference
    player_drawn = game.player;
    if game.player.shield > 0
        player_drawn.shape = cfg.SHAPE.playerShield;
    end

    % Render the player 
    fg = stamp(fg, player_drawn, cfg);

end


function fg = stamp(fg, ent ,cfg)
    % Get the position of the enitity
    cells = cellsOf(ent);

    % Get the sprite ID's that matches the cells N X 2 output by row for its intended pos vals -> 1 X N
    % AKA index with mask for non-zero vals gets all the vals as col v
    spr_ids = ent.shape(ent.shape ~= 0); 
    
    for index = 1:size(cells, 1) % from 1 to N
        r = cells(index, 1);
        c = cells(index, 2);

        % Bounds check
        if r < cfg.FIELD_ROW0 || r > cfg.NUM_ROWS - 1 || c < 2 || c > cfg.DIVIDER_COL - 1
            continue;
        end

        % Output the code so that the 
        fg(r,c) = spr_ids(index);
    end
end