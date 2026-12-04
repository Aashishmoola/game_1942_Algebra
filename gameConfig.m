function cfg = gameConfig()
% Every constant in the game, in one struct.

%% Grid
cfg.NUM_ROWS    = 30;
cfg.NUM_COLS    = round(30 * 16 / 9);                % Using 16:9 aspect ratio
cfg.DIVIDER_COL = round(0.75 * cfg.NUM_COLS);
cfg.PLAYER_ROW  = cfg.NUM_ROWS - 3;                  % At the bottom of playfeild (3 tall: rows 27-29)

%% HUD strip 
cfg.HUD_ROW0        = 2;                             % first HUD row, under the top wall
cfg.HUD_COL0        = 2;                             % first column inside the left wall
cfg.HUD_ROWS        = 2;                             % how tall the strip is
cfg.HUD_DIVIDER_ROW = cfg.HUD_ROW0 + cfg.HUD_ROWS;   % 4, wall between HUD and playfield
cfg.FIELD_ROW0      = cfg.HUD_DIVIDER_ROW + 1;       % 5, first playable row

%% Sprite sheet 
%  retro_pack_custom is retro_pack.png (32 x 32 grid of 16 x 16 sprites) plus extra rows appended at the bottom for custom art.
cfg.SHEET_FILE = 'resources/retro_pack_custom.png';
cfg.SPRITE_W   = 16;
cfg.SPRITE_H   = 16;
cfg.SHEET_COLS = 32;
cfg.BG_COLOR   = [45, 45, 45];

%% Zoom TODO (Implement to player screen size)
cfg.ZOOM = 2;

%% Sprite ids 
% NOTE: SPR holds single tiles while SHAPE holds multitile layouts.
cfg.SPR.blank       = 1;
cfg.SPR.wall        = 555;
cfg.SPR.bulletUp    = 1035;                       % player shot, thick blue vert line
cfg.SPR.bulletDown  = 1036;                       % enemy shot, thick red vert line
cfg.SPR.ocean       = 1;                          % TODO: pick a appr tile
cfg.SPR.hudBg       = 1;                          % blank, so BG_COLOR shows behind the HUD
cfg.SPR.heartHp     = 22 * cfg.SHEET_COLS + 24;   % 728, solid red heart
cfg.SPR.heartShield = 21 * cfg.SHEET_COLS + 26;   % 698, grey outline heart. TODO: blue heart from the custom sheet

%% Scrolling background 
S = load('resources/bg_map.mat', 'bgMap');
cfg.BG_MAP = S.bgMap;

%% Entity shapes 
cfg.SHAPE.player  = [1025 1026;    
                     1027 1028;    
                     1029 1030];   
cfg.SHAPE.playerShield = [1037 1038;   
                          1039 1040;   
                          1041 1042];  
cfg.HITBOX.player = [1 1;
                     1 1;
                     0 0];         
cfg.SHAPE.enemy   = [1031 1032;    
                     1033 1034];   
cfg.HITBOX.enemy  = ones(2);
cfg.SHAPE.boss    = [];
cfg.HITBOX.boss   = [];

%%  Speeds 
%  in tiles per frame, doubles 
cfg.SPEED.playerStep  = 1;
cfg.SPEED.bulletUp    = 0.8;
cfg.SPEED.bulletDown  = 0.4;
cfg.SPEED.enemyDrift  = 0.15;

%%  Cadences 
% frames, used as mod(frameCount, cadence) == 0)    
cfg.CADENCE.spawn    = 45;
cfg.CADENCE.bgScroll = 6;
cfg.CADENCE.tick     = 20;   

%%  Enemies 
cfg.ENEMY.HP           = 1;      % TODO: scale with game.quiz.band
cfg.ENEMY.WAVE_SIZE    = 2;      % enemies per spawn
cfg.ENEMY.FIRE_GAP     = 30;     % frames between shots, minimum
cfg.ENEMY.FIRE_JITTER  = 30;     % extra random frames on top of the gap
cfg.ENEMY.SWEEP_STEP   = 0.3;    % tiles per frame at the peak of a swing
cfg.ENEMY.SWEEP_RATE   = 0.1;    % radians of phase per frame
cfg.ENEMY.DECOY_CHANCE = 0.25;   % fraction of enemy shots that are harmless

%%  Rules 
cfg.FRAME_SECONDS = 0.10;   
cfg.START_HP      = 3;
cfg.START_SHIELD  = 0;
cfg.MAX_SHIELD    = 3;
cfg.INVULN_FRAMES = 20;   % after a hit, so one overlap is not three hits
cfg.BAND_LEN      = 5;    % questions per concept band
cfg.TIME_START    = 20;   % seconds on the timer at band 1
cfg.TIME_FLOOR    = 8;    % never tighter than this
cfg.MISS_REVIEW   = 3;    % consecutive misses before the review appears
cfg.FIRE_DELAY    = 8; 
cfg.GAME_SCORE_INC= 10;
end
