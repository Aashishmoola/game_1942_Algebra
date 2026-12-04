% 1942 Style Algebra Game (Aashish & Ryan) 

% Clear all
clc;
clear;
close all;

% Assigning sprites 
BLANK_SPRITE        = 1;          
WALL_SPRITE         = 555;
PLAYER_SPRITE       = 243;
PROJ_SPRITE         = 12 * 32 + 13;
ENEMY_SPRITE        = 23 * 32 + 16;
HEALTH_FULL_SPRITE  = 27 * 32 + 24; 
HEALTH_EMPTY_SPRITE = 26 * 32 + 24; 
SCREEN = get(0, "ScreenSize");
SCREEN_W_PX = SCREEN(3);
SCREEN_H_PX = SCREEN(4);

% Size of the game
NUM_ROWS = 60;
NUM_COLS = round(NUM_ROWS * 16/9);  % Using 16 by 9 screen ratio
DIVIDER_COL = round(0.75 * NUM_COLS);

% These sizes are limited by the supplied dimensions of the reference sheet
SPRITE_W_PX = 16;
SPRITE_H_PX = 16;

BG_COLOR = [45, 45, 45];

% Calcutaing appropriate zoom
ZOOM = max(1, floor(0.9 * min(SCREEN_W_PX, SCREEN_H_PX) / max(NUM_ROWS * SPRITE_H_PX, NUM_COLS * SPRITE_W_PX)));

% Create the game scene
game_scene = simpleGameEngine("../resources/retro_pack.png", SPRITE_H_PX, SPRITE_W_PX, ZOOM, BG_COLOR);

% Playfield limits: column 1 and the divider are wall
COL_MIN = 2;
COL_MAX = DIVIDER_COL - 1;

% Player state
PLAYER_ROW = NUM_ROWS - 2;                   % just above the bottom wall
player_col = round((COL_MIN + COL_MAX) / 2); % start in the middle

MAX_HEALTH    = 10;
HIT_DAMAGE    = 1;
player_health = MAX_HEALTH;

% Health bar: the filled length is proportional, so each hit takes two tiles off the twenty
HEALTH_BAR_ROW = 2;
HEALTH_BAR_COL = 3;
HEALTH_BAR_LEN = 20;

% Enemy state: a random row near the top, a random column, a random direction
NUM_ENEMIES   = 2;
ENEMY_ROW_MIN = 3;
ENEMY_ROW_MAX = 8;

enemy_rows = randi([ENEMY_ROW_MIN, ENEMY_ROW_MAX], 1, NUM_ENEMIES);
enemy_cols = randi([COL_MIN, COL_MAX], 1, NUM_ENEMIES);
enemy_dirs = 2 * randi([0, 1], 1, NUM_ENEMIES) - 1;   % either -1 or +1

% How often an enemy turns toward the player; without this, fire almost never lands
ENEMY_TRACK_CHANCE = 0.6;

% Projectile state: parallel vectors, one entry each, empty is zeros(1,0) and not []
proj_rows = zeros(1, 0);
proj_cols = zeros(1, 0);

% Timing: one master clock, and each event stores the time it is next due
FRAME_SECONDS      = 0.05;
PROJ_STEP_SECONDS  = 0.12;   % how often every projectile steps down
ENEMY_STEP_SECONDS = 0.30;   % how often the enemies step sideways
FIRE_MIN_SECONDS   = 0.8;    % each enemy waits a random time in this
FIRE_MAX_SECONDS   = 1.8;    % range before firing again
INVULN_SECONDS     = 0.8;    % immunity after a hit

game_clock      = tic;
next_proj_step  = PROJ_STEP_SECONDS;
next_enemy_step = ENEMY_STEP_SECONDS;
next_fire       = FIRE_MIN_SECONDS + rand(1, NUM_ENEMIES) * (FIRE_MAX_SECONDS - FIRE_MIN_SECONDS);
invuln_until    = 0;

% The static part of the scene is built once; everything that moves goes in a second matrix
world = addPerimeterWall(BLANK_SPRITE * ones(NUM_ROWS, NUM_COLS), ...
                         WALL_SPRITE, NUM_ROWS, NUM_COLS, DIVIDER_COL);

% Draw the opening frame: drawScene is what creates the figure that guidata reads from
drawScene(game_scene, world, BLANK_SPRITE * ones(NUM_ROWS, NUM_COLS));

while true

    now_s = toc(game_clock);

    % Stop if the window has been closed, rather than erroring on the guidata call
    if isempty(game_scene.my_figure) || ~isvalid(game_scene.my_figure)
        disp('Game window closed.');
        break;
    end

    % Non-blocking read: guidata holds the key currently pressed, or 0 when none is down
    key = guidata(game_scene.my_figure);

    % Player movement logic
    if ischar(key) && strcmp(key, 'leftarrow')
        player_col = move_player(-1, player_col, COL_MIN, COL_MAX);
    elseif ischar(key) && strcmp(key, 'rightarrow')
        player_col = move_player(1, player_col, COL_MIN, COL_MAX);
    elseif ischar(key) && strcmp(key, 'escape')
        break;
    end

    % Enemy movement logic
    if now_s >= next_enemy_step
        next_enemy_step = now_s + ENEMY_STEP_SECONDS;
        [enemy_cols, enemy_dirs] = move_enemies(enemy_cols, enemy_dirs, player_col, ...
                                                ENEMY_TRACK_CHANCE, COL_MIN, COL_MAX);
    end

    % Enemy firing logic: each enemy has its own next-fire time, randomized after every shot
    for k = 1:NUM_ENEMIES
        if now_s >= next_fire(k)
            next_fire(k) = now_s + FIRE_MIN_SECONDS + rand * (FIRE_MAX_SECONDS - FIRE_MIN_SECONDS);
            proj_rows(end + 1) = enemy_rows(k) + 1;  
            proj_cols(end + 1) = enemy_cols(k);       
        end
    end

    % Projectile movement logic: all of them move at once, and one mask drops both vectors
    if now_s >= next_proj_step
        next_proj_step = now_s + PROJ_STEP_SECONDS;
        [proj_rows, proj_cols] = move_projectiles(proj_rows, proj_cols, NUM_ROWS);
    end

    % Collision logic: after both have moved, with immunity so one projectile is not several hits
    if player_health > 0 && now_s >= invuln_until
        [was_hit, proj_rows, proj_cols] = check_player_hit(proj_rows, proj_cols, PLAYER_ROW, player_col);

        if was_hit
            player_health = max(0, player_health - HIT_DAMAGE);
            invuln_until  = now_s + INVULN_SECONDS;
        end
    end

    % Build this frame's moving layer from scratch, in draw order
    foreground = BLANK_SPRITE * ones(NUM_ROWS, NUM_COLS);

    for k = 1:NUM_ENEMIES
        foreground(enemy_rows(k), enemy_cols(k)) = ENEMY_SPRITE;
    end

    for k = 1:numel(proj_rows)
        foreground(proj_rows(k), proj_cols(k)) = PROJ_SPRITE;
    end

    % Flash the plane while it is immune, so the hit is visible
    if player_health > 0 && (now_s >= invuln_until || mod(floor(now_s / 0.1), 2) == 0)
        foreground(PLAYER_ROW, player_col) = PLAYER_SPRITE;
    end

    foreground = draw_health_bar(foreground, player_health, MAX_HEALTH, ...
                                 HEALTH_BAR_ROW, HEALTH_BAR_COL, HEALTH_BAR_LEN, ...
                                 HEALTH_FULL_SPRITE, HEALTH_EMPTY_SPRITE);

    % Draw scene after inputs and actions complete
    drawScene(game_scene, world, foreground);

    % Stop once the bar is empty, after drawing the final frame
    if player_health <= 0
        disp('Game over: health reached zero.');
        break;
    end

    % Short wait so the figure can process key presses and the speed stays steady
    pause(FRAME_SECONDS);

end


function world = addPerimeterWall(world, wall_sprite, num_rows, num_cols, divider_col)

    % Create a basic wall in the perimeter
    world(1, :)        = wall_sprite;
    world(num_rows, :) = wall_sprite;
    world(:, 1)        = wall_sprite;
    world(:, num_cols) = wall_sprite;

    % Add divider between parts of the game
    world(:, divider_col) = wall_sprite;

end


% Function to move the player, clamped to the playfield column limits
function result = move_player(distance, position, col_min, col_max)

    result = min(col_max, max(col_min, position + distance));

end


% Function to step the enemies sideways, turning toward the player and bouncing off the walls
function [cols, dirs] = move_enemies(cols, dirs, player_col, track_chance, col_min, col_max)

    for k = 1:numel(cols)

        % Turn toward the player on most steps, otherwise carry on patrolling
        if rand < track_chance && cols(k) ~= player_col
            dirs(k) = sign(player_col - cols(k));
        end

        cols(k) = cols(k) + dirs(k);

        % Bounce, putting the enemy back on the last legal column in the same step
        if cols(k) < col_min
            dirs(k) = -dirs(k);
            cols(k) = col_min;
        elseif cols(k) > col_max
            dirs(k) = -dirs(k);
            cols(k) = col_max;
        end

    end

end


% Function to move every projectile down one unit and drop the ones that reached the wall
function [rows, cols] = move_projectiles(rows, cols, num_rows)

    rows = rows + 1;

    % The same mask on both vectors is what keeps row k and column k the same projectile
    keep = rows < num_rows;
    rows = rows(keep);
    cols = cols(keep);

end


% Function to test the projectiles against the player, removing whatever struck
function [was_hit, rows, cols] = check_player_hit(rows, cols, player_row, player_col)

    struck  = (rows == player_row) & (cols == player_col);
    was_hit = any(struck);

    rows = rows(~struck);
    cols = cols(~struck);

end


% Function to draw the health bar, its filled length proportional to the health left
function grid = draw_health_bar(grid, health, max_health, row, col0, bar_len, full_sprite, empty_sprite)

    filled = round(bar_len * health / max_health);

    for i = 1:bar_len
        if i <= filled
            grid(row, col0 + i - 1) = full_sprite;
        else
            grid(row, col0 + i - 1) = empty_sprite;
        end
    end

end
