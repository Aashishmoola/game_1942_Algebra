function game = updateWorld(game, in, cfg)
% Move the player, the bullets and the enemies with respect to 1 frame.
% NOTE: Check for collision after each bullet movement, then enemy movement, collision removes stale entities
% Logic order:
%   0. Difficulty: updateLevel, then d = levelSettings(game.level, cfg)  (TODO)
%   1. Player movement
%   2. Player fire
%   3. Move bullets (parallel vector)
%   4. Collison pass 1  (after bullets move, before enemies move)
%   5. Enemy spawning
%   6. Enemy movement and fire
%   7. Collision pass 2 (after enemies move)

    %% Move player
    p = game.player;

    % Move player then consider bounds check
    if p.penalty > 0
        p.penalty = p.penalty - 1;  % no movement this frame
    else 
        p.col = p.col + cfg.SPEED.playerStep * (in.right - in.left); % Ensure that movement cancells out if both right and left arrow is pressed
    end
    
    % Consider the edge of the shape instead of the anchor (top left)
    cells = cellsOf(p);
    left_edge_col = min(cells(:, 2));
    right_edge_col = max(cells(:, 2));

    % Bound player between left wall + 1 and right divider wall -1 , retain subunit precision
    left_offset = 2 - left_edge_col;
    right_offset = right_edge_col - (cfg.DIVIDER_COL - 1);
    p.col = p.col + max(0, left_offset);
    p.col = p.col - max(0, right_offset);

    p.invuln = max(0, p.invuln - 1);

    %% Player fire

    % Decrement the fire cooldown, lower bound 0
    p.fireCooldown = max(0, p.fireCooldown - 1);

    % Fire if the cooldown has ended and the player inputs fire
    if in.fire && p.fireCooldown == 0
        player_w = size(p.shape, 2);
        
        % Add the bullet with correct middle positioning
        game.bullets = addBullet( ...
            game.bullets, ...
            p.row - 1, ...
            p.col + floor(player_w / 2), ...
            -1, ...
            1, ...
            false);

        % Reset the cooldown once fired
        p.fireCooldown = cfg.FIRE_DELAY;
    end

    % Write the player back only after every change to p (move, invuln, cooldown)
    game.player = p;

    %% Move bullets
    b = game.bullets;

    % Assign bullet speed based on whether the player or the enemy is firing
    b_up_mask = b.owner == 1;
    b_down_mask = b.owner == 2;
    b_speed = (cfg.SPEED.bulletUp * b_up_mask) + (cfg.SPEED.bulletDown * b_down_mask); % Assign speeds element wise 

    % Move the row the bullet is in
    b.row = b.row + b.dir .* b_speed;

    % Only keep the bullets that are within the playfield
    keep_b_mask = b.row >= cfg.FIELD_ROW0 & b.row <= cfg.NUM_ROWS - 1;

    b.row = b.row(keep_b_mask);
    b.col = b.col(keep_b_mask);
    b.dir = b.dir(keep_b_mask);
    b.owner = b.owner(keep_b_mask);
    b.decoy = b.decoy(keep_b_mask);

    % Write the bullet changes back
    game.bullets = b;

    %% Collision pass 1 - after bullets move, before enemies move
    game = resolveHits(game, cfg);


    %% Spawn emeny wave

    % Checks if frameCount is a maultiple of spawn cadence
    if mod(game.frameCount, cfg.CADENCE.spawn) == 0

        enemy_width = size(cfg.SHAPE.enemy, 2);
        max_spawn_col = cfg.DIVIDER_COL - 1 - (enemy_width - 1);

        % Spawn slots one enemy-width apart (2, 4, 6, ...), so two enemies in a
        % wave can never overlap. Distinct columns alone are not enough for a
        % 2-wide enemy: cols 10 and 11 share column 11.
        spawn_slots = 2:enemy_width:max_spawn_col;
        spawn_cols = spawn_slots(randperm(numel(spawn_slots), cfg.ENEMY.WAVE_SIZE));

        % Set some movement patterns
        patterns = {'dive', 'sweep'};

        % Append new enemies in a loop
        for enemy_index = 1:numel(spawn_cols)
            game.enemies(end + 1) = struct( ...
                'row', cfg.FIELD_ROW0, ...
                'col', spawn_cols(enemy_index), ...
                'hp', cfg.ENEMY.HP, ...
                'shape', cfg.SHAPE.enemy, ...
                'pattern', patterns{randi(2)}, ...
                'phase', 0, ...
                'fireAt', game.frameCount + cfg.ENEMY.FIRE_GAP + randi( cfg.ENEMY.FIRE_JITTER), ...
                'isBoss', false);
        end 
    end

    %% Move and fire each enemy
    
    % Initailse a mask for the enemies with all the true values 
    keep_e_mask = true(1, numel(game.enemies));

    for enemy_index = 1:numel(game.enemies)
        enemy = game.enemies(enemy_index);
        [enemy_h, enemy_w] = size(enemy.shape);

        % Set up different movement 
        switch enemy.pattern
            % Only forward movement
            case 'dive'
                enemy.row = enemy.row + cfg.SPEED.enemyDrift;
            
            % forward movement and sweep in sinosoidal function
            case 'sweep'
                enemy.row = enemy.row + cfg.SPEED.enemyDrift;
                enemy.phase = enemy.phase + cfg.ENEMY.SWEEP_RATE;
                enemy.col = enemy.col + cfg.ENEMY.SWEEP_STEP * sin(enemy.phase);
                
                % Bound as col pos is being changed
                lower_col_bound = max(enemy.col, 2);
                enemy.col = min(lower_col_bound, cfg.DIVIDER_COL - 1 - (enemy_w - 1)); % Note anchor is 1-indexed
        end

        % Tracking fireAt time relative to frames of the game
        % Not using mod as you want the firing to not be at set intervals
        if game.frameCount >= enemy.fireAt
            % Assign decoy if rand (0 - 1)  < chance (0 - 1)
            decoy = rand() < cfg.ENEMY.DECOY_CHANCE; 

            % Add a bullet
            game.bullets = addBullet( ...
                game.bullets, ...
                enemy.row + enemy_h, ...
                enemy.col + floor(enemy_w / 2), ...
                1, ...
                2, ...
                decoy);
            
            % Assigning the next firing frame
            enemy.fireAt = game.frameCount + cfg.ENEMY.FIRE_GAP + randi(cfg.ENEMY.FIRE_JITTER);
        end

        % Update the mask accordinging if the enemy fell past the bottom wall
        % enemies can only in the dir towards the player
        keep_e_mask(enemy_index) = round(enemy.row) <= cfg.NUM_ROWS - 1;

        % Write the changes to enemy back
        game.enemies(enemy_index) = enemy;
    end

    % Update the enemies based on the mask
    game.enemies = game.enemies(keep_e_mask);

    %% Collision pass 2 - after enemies move (tunneling fix)
    game = resolveHits(game, cfg);
end


function game = resolveHits(game, cfg)
%     Function: One collision pass over the current positions.
%     Note:  Build one keep-mask per list and apply it once at the end, rather
%     than deleting inside the loop and invalidating the indexes

    bullets = game.bullets;
    player = game.player;

    % Mask to keep bullets
    keep_bullet = true(1, numel(bullets.row));

    % Bullet cells as N x 2 as what cellsOf returns.
    
    % Bug 
    % .row syntax, 0x0 (no bullets) -> 0x0
    % .row(:) syntax 0x1 (no bullets) -> 0x2 (in correct arg format for cellsOf())
    bullet_cells = [round(bullets.row(:)), round(bullets.col(:))];

    % Player cells from the hitbox, not the drawn shape, so the tail row is
    % forgiven. A copy, so game.player.shape stays the drawn sprite.
    player_hitbox = player;
    player_hitbox.shape = cfg.HITBOX.player;
    player_cells = cellsOf(player_hitbox);

    %% 1. Player bullets against enemies
    for enemy_index = 1:numel(game.enemies)
        enemy_cells = cellsOf(game.enemies(enemy_index));

        % Bullet must be player-owned, exists, and on one of this enemy's cells.
        % ismember returns a column, so transpose it to match the 1xN vectors.
        hits_enemy = bullets.owner == 1 & keep_bullet & ismember(bullet_cells, enemy_cells, 'rows')';
        n_hits = sum(hits_enemy);    % more than 1 bullet can hit the enemy in a frame

        % Update the enemy health, score and keep_bullet mask
        if n_hits > 0
            game.enemies(enemy_index).hp = max(0, game.enemies(enemy_index).hp - n_hits);
            game.score = game.score + n_hits * cfg.GAME_SCORE_INC;
            keep_bullet(hits_enemy) = false;
        end
    end

    % Update the keep enemy mask 
    keep_enemy = [game.enemies.hp] > 0; % [s.field] collects one field from every struct to form a vector

    %% 2. Enemy bullets against the player, check for decoy
    bullet_hit = (bullets.owner == 2 & keep_bullet & ismember(bullet_cells, player_cells, 'rows')');
    bullet_reg_hit = any(bullet_hit & ~bullets.decoy);
    
    % Update the keep bullet maks
    keep_bullet(bullet_hit) = false;

    %% 3. Enemy bodies against the player
    rammed = false;
    for enemy_index = 1:numel(game.enemies)
        if keep_enemy(enemy_index) && any(ismember(player_cells, cellsOf(game.enemies(enemy_index)), 'rows'))
            rammed = true;
            keep_enemy(enemy_index) = false;
        end
    end

    %% 4. Update player health and sheild if hit is valid (bullet, enemy, non invulnerable)
    if (bullet_reg_hit || rammed) && player.invuln == 0
        if player.shield > 0
            player.shield = player.shield - 1;
        else
            player.hp = max(0, player.hp - 1);
        end
        player.invuln = cfg.INVULN_FRAMES;
    end

    %% 5. Apply the masks 
    bullets.row   = bullets.row(keep_bullet);
    bullets.col   = bullets.col(keep_bullet);
    bullets.dir   = bullets.dir(keep_bullet);
    bullets.owner = bullets.owner(keep_bullet);
    bullets.decoy = bullets.decoy(keep_bullet);

    game.bullets = bullets;
    game.enemies = game.enemies(keep_enemy);
    game.player  = player;
end


function b =  addBullet(b, row, col, dir, owner, decoy)
    b.row(end + 1) = row;
    b.col(end + 1) = col;
    b.dir(end + 1) = dir;
    b.owner(end + 1) = owner;
    b.decoy(end + 1) = decoy;
end


function game = updateLevel(game, cfg)
% Set game.level from the quiz band, so the difficulty
% TODO: implement
end


function d = levelSettings(level, cfg)
% The difficulty numbers for one level, set and outputted as a struct
% TODO: implement
end
