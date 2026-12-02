% MAIN  Entry point for the 1942-style algebra game.
%
% Run this file. Nothing else is run directly.
%
% RESPONSIBILITY
%   - Owns the frame loop and the state machine, and nothing else.
%   - No gameplay arithmetic here, no drawing here. Those belong to the
%     logic files and the display files respectively.
%
% INPUT
%   - none (entry point)
%
% OUTPUT
%   - none (draws to the figure, writes highscore.txt on exit)
%
% LOCAL FUNCTIONS (bottom of this file; nothing else calls them)
%   - readInput      : figure keystate -> in struct
%   - newGame        : fresh game struct
%   - loadHighScore  : read highscore.txt, 0 if missing
%   - saveHighScore  : write highscore.txt
%   - endConditions  : hp <= 0 -> gameover, boss dead -> win
%
% CALLS
%   - gameConfig              -> cfg          (once, before the loop)
%   - updateWorld, updateQuiz  (logic,   write game)
%   - renderFrame, drawPanel   (display, read game only)
%   - drawScene                (simpleGameEngine)
%
% DATA
%   - Every field of cfg, game and in is specified in state.txt.

clc;
clear;
close all;

% ---- Setup -------------------------------------------------------------
% - Build cfg once. Every constant in the game lives in gameConfig.
% - Build the scene once. Never rebuild it inside the loop.
% - Build the starting game struct, then overwrite its high score from disk.
cfg   = gameConfig();
scene = simpleGameEngine(cfg.SHEET_FILE, cfg.SPRITE_H, cfg.SPRITE_W, cfg.ZOOM, cfg.BG_COLOR);
game  = newGame(cfg);
game.highScore = loadHighScore();

% ---- Frame loop --------------------------------------------------------
% One pass of this loop is one frame. The three blocks below are the three
% bands of the architecture diagram, in order, and they never interleave.
while true

    % 1. INPUT ----------------------------------------------------------
    % - Read the keyboard exactly once per frame, into a struct.
    % - After this line nothing else in the program reads the keyboard.
    in = readInput(scene);
    if in.quit
        break;
    end

    % 2. LOGIC ----------------------------------------------------------
    % - Advance frameCount first: every cadence in the game is
    %   mod(game.frameCount, n) == 0, so it must tick before anything reads it.
    % - 'playing' is the only state that simulates. The others only wait
    %   for a key, so they fall through to the display block unchanged.
    % - Order matters: world before quiz, because applying an answer may
    %   teleport the player, and that should land on the next frame's
    %   collision check, not this one's.
    switch game.state
        case 'menu'
            % - any key -> state = 'playing', game = newGame(cfg) keeping highScore
        case 'playing'
            game.frameCount = game.frameCount + 1;
            game = updateWorld(game, in, cfg);
            game = updateQuiz(game, in, cfg);
            game = endConditions(game, cfg);
            % - in.pause -> state = 'paused'
        case 'paused'
            % - in.pause again -> state = 'playing'
        case 'gameover'
            % - save the high score once on entry, not every frame
            % - any key -> state = 'results'
        case 'win'
            % - same as gameover, different message
        case 'results'
            % - any key -> state = 'menu', restart from the highest band reached
    end

    % 3. DISPLAY --------------------------------------------------------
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
    pause(cfg.FRAME_SECONDS);
end

saveHighScore(max(game.score, game.highScore));


% ======================================================================
function in = readInput(scene)
% READINPUT  Turn the figure's key state into an input struct.
%
% INPUT
%   - scene : simpleGameEngine object (its my_figure holds the key state)
%
% OUTPUT
%   - in : struct, see state.txt section 3
%
% LOGIC
%   - key = guidata(scene.my_figure). It is 0 or empty when no key is down,
%     and a char array such as 'leftarrow' while one is held.
%   - Start with every field false / 0, then set the one that matches.
%     Never return a partly built struct: downstream code reads every field.
%   - Map: leftarrow -> left, rightarrow -> right, space -> fire,
%     p -> pause, escape -> quit, 1/2/3 -> choice.
%   - choice is 0 when no answer key is down, otherwise 1, 2 or 3.
%
% CONSTRAINTS
%   - guidata repeats while a key is held, so a key that should fire once
%     per press (pause, choice) is de-bounced by the caller comparing
%     against the previous frame, not here.
%   - This is the only function in the program allowed to touch the
%     keyboard. If polling replaces KeyPressFcn later, only this changes.

    in = struct('left', false, 'right', false, 'fire', false, ...
            'pause', false, 'quit', false, 'choice', 0, 'anyKey', false);

    key = guidata(scene.my_figure);

    if ischar(key) % Checks if key is char vector instead of number
        in.anyKey = true;
        switch key 
            case 'leftarraow', in.left = true;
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
%   - state = 'menu', frameCount = 0.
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

    game.state = 'playing'; % Set to playing as menu is not implememted yet
    game.frameCount = 0;

    shape = cfg.SHAPE.player;

    player_width = size(shape, 2);
    col_range = 2 + (cfg.DIVIDER_COL - 1); % Gets playable col range that player shape cna occupy
    player_col = round(col_range / 2) - floor(player_width / 2); % Sets player shape to the middle of that col range

    game.player = struct( ...
        'row', cfg.player.row, ...
        'col', player_col, ...
        'hp', cfg.START_HP, ...
        'shield', cfg.START_SHIELD, ...
        'invuln', 0, ...
        'shape', shape, ...
        'penalty', 0 );

end


function hs = loadHighScore()
% LOADHIGHSCORE  Read highscore.txt from the game folder.
%
% OUTPUT
%   - hs : double, 0 when the file is missing or unreadable
%
% LOGIC
%   - exist('highscore.txt','file') first; return 0 if absent.
%   - Read one number. Wrap in try/catch and return 0 on any error, so a
%     corrupt file never stops the game from starting.

hs = 0;
end


function saveHighScore(hs)
% SAVEHIGHSCORE  Write highscore.txt.
%
% INPUT
%   - hs : double, the score to store
%
% LOGIC
%   - Write the single number, plus the concepts mastered on the next line
%     once progression tracks them.
%   - Only call this on game over, win and exit. Not every frame.
end


function game = endConditions(game, cfg)
% ENDCONDITIONS  Decide whether the run is over.
%
% INPUT / OUTPUT
%   - game : struct in, same struct out with state possibly changed
%
% LOGIC
%   - player.hp <= 0            -> state = 'gameover'
%   - final band cleared and the boss is dead -> state = 'win'
%   - otherwise leave state alone
%
% WHY HERE
%   - State transitions belong to the file that owns the state machine.
%   - updateWorld decides damage; it does not decide what damage means.
end
