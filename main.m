% MAIN  Entry point for the 1942-style algebra game.
clc;
clear;
close all;

%% Setup 
% Create a new game and the scene, initialise config struct
cfg   = gameConfig();
scene = simpleGameEngine(cfg.SHEET_FILE, cfg.SPRITE_H, cfg.SPRITE_W, cfg.ZOOM, cfg.BG_COLOR);
game  = newGame(cfg);


%% Frame loop 
% Last frame's input, so a held key can be told apart from a new press.
% Need to initalise input for first run
prev_in = readInput(scene);

while true
    % Start timer such that the pause between each loop is dynamic 
    frame_start = tic; 

    % Read input
    in = readInput(scene);
    if in.quit
        break;
    end

    %
    pause_pressed = in.pause && ~prev_in.pause;

    
    switch game.state
        % TODO: Implement the individuals layouts afterwards
        case "menu"
            % - any key -> state = "playing", game = newGame(cfg) keeping highScore
        case "playing"
            game.frameCount = game.frameCount + 1;
            game = updateWorld(game, in, cfg);
            game = updateQuiz(game, in, cfg);
            game = endConditions(game, cfg);

            %
            if pause_pressed && game.state == "playing"
                game.state = "paused";
            end
        case "paused"
            if pause_pressed
                game.state = "playing";
            end
        case "gameover"
            % - save the high score once on entry, not every frame
            % - any key -> state = "results"
        case "win"
            % - same as gameover, different message
        case "results"
            % - any key -> state = "menu", restart from the highest band reached
    end

    % Store previous input
    prev_in = in;

    % 3. DISPLAY 
    % - renderFrame paints the playfield, drawPanel paints the right-hand
    %   panel and any full-screen state over the top.
    % - Neither of them may assign into game. If one needs a value, it is
    %   already in game; if it is not, it belongs in the logic block above.
    % - drawScene is called exactly once per frame, always last.
    [bg, fg] = renderFrame(game, cfg);
    [bg, fg] = drawPanel(bg, fg, game, cfg);
    drawScene(scene, bg, fg);

    % - Fixed frame cap. Keep the pause last so input, logic and drawing
    %   all happen in the same slice.
    pause(cfg.FRAME_SECONDS - toc(frame_start));
end

saveHighScore(max(game.score, game.highScore));

function in = readInput(scene)

    %  Turn the figure's key state into an input struct.
    in = struct( ...
        'left', false, ...
        'right', false, ...
        'fire', false, ...
        'pause', false, ...
        'quit', false, ...
        'choice', 0, ...
        'anyKey', false );

    % The figure is only created by the first drawScene call.
    if isempty(scene.my_figure)
        return;
    end
    % Closing the window ends the game.
    if ~isvalid(scene.my_figure)
        in.quit = true;
        return;
    end

    key = guidata(scene.my_figure);

    if ischar(key) % Checks if key is char vector instead of number
        in.anyKey = true;
        switch key 
            case 'leftarrow', in.left = true;
            case 'rightarrow', in.right = true;
            case 'space', in.fire = true;
            case 'p', in.pause = true;
            case 'escape', in.quit = true;
            case {'1', '2', '3'}, in.choice = str2double(key); % Check for cases 1,2 and 3 simult
        
        end
    end    
end


function game = newGame(cfg)
% NEWGAME  Build a fresh game struct at the start of a run.
%
% INPUT
%   - cfg : struct from gameConfig
%
% OUTPUT
%   - game : struct, see state.txt section 2
%
% LOGIC
%   - state = "menu" (a string, not a char), frameCount = 0.
%   - player at row cfg.PLAYER_ROW, centred in the playfield, hp and shield
%     from cfg.START_HP and cfg.START_SHIELD, invuln = 0.
%   - bullets: empty parallel vectors, NOT an empty struct array. Use
%     zeros(1,0) so the vectorised updates still work on an empty set.
%   - enemies: 1x0 struct array with every field named, so enemies(end+1)
%     works without a field-mismatch error later.
%   - quiz: inactive, band 1, qInBand 0, missStreak 0.
%   - score 0, level 1, highScore 0 (main overwrites it from disk).
%
% CONSTRAINTS
%   - Every field listed in state.txt must exist here, even when empty.
%     A field created later in the run is the main source of crashes.

    game.state = "playing"; % Set to playing as menu is not implememted yet
    game.frameCount = 0;

    shape = cfg.SHAPE.player;

    player_width = size(shape, 2);
    col_range = 2 + (cfg.DIVIDER_COL - 1); % Gets playable col range that player shape cna occupy
    player_col = round(col_range / 2) - floor(player_width / 2); % Sets player shape to the middle of that col range

    game.player = struct( ...
        'row', cfg.PLAYER_ROW, ...
        'col', player_col, ...
        'hp', cfg.START_HP, ...
        'shield', cfg.START_SHIELD, ...
        'invuln', 0, ...
        'fireCooldown', 0, ...
        'shape', shape, ...
        'penalty', 0 );

    game.bullets = struct( ...
        'row', zeros(1,0), ...
        'col', zeros(1,0), ...
        'dir', zeros(1,0), ...
        'owner', zeros(1,0), ...
        'decoy', false(1,0) );

    game.enemies = struct( ...
        'row', {}, ...
        'col', {}, ...
        'hp', {}, ...
        'shape', {}, ...
        'pattern', {}, ...
        'phase', {}, ...
        'fireAt', {}, ...
        'isBoss', {} );

    game.quiz = struct( ...
        'active', false, ...
        'prompt', '', ...
        'options', {{'', '', ''}}, ...
        'answer', 1, ...
        'mechanic', 'move', ...
        'timeLeft', 0, ...
        'timeTotal', 0, ...
        'solution', '', ...
        'band', 1, ...
        'qInBand', 0, ...
        'missStreak', 0, ...
        'typed', '' );

    game.score = 0;
    game.highScore = 0;
    game.level = 1;
    game.message = '';
    game.messageFrames = 0;
end


function hs = loadHighScore()
    hs = 0;
end


function saveHighScore(hs)

end


function game = endConditions(game, cfg)
% ENDCONDITIONS  Decide whether the run is over.
%
% INPUT / OUTPUT
%   - game : struct in, same struct out with state possibly changed
%
% LOGIC
%   - player.hp <= 0            -> state = "gameover"
%   - final band cleared and the boss is dead -> state = "win"
%   - otherwise leave state alone
%
% WHY HERE
%   - State transitions belong to the file that owns the state machine.
%   - updateWorld decides damage; it does not decide what damage means.

    if game.player.hp <= 0
        game.state = "gameover";
    end
    % TODO: 'win' once the boss and bands exist
end
