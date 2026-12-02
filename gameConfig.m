function cfg = gameConfig()
% GAMECONFIG  Every constant in the game, in one struct.
%
% INPUT
%   - none
%
% OUTPUT
%   - cfg : struct, see state.txt section 1
%
% LOGIC
%   - Build and return the struct. No logic, no state, no side effects.
%   - Called once by main before the loop. Never call it inside the loop:
%     it is cheap but it is not free, and nothing in it changes.
%
% RULE
%   - This is the only file in the project where a number is written down.
%     A literal anywhere else is a bug waiting to be found twice.

% ---- Grid --------------------------------------------------------------
% - NUM_ROWS around 30, not 60: at 60 rows the zoom floors to 1 and every
%   frame alpha-blends 6420 tiles. See section 1 of the design doc.
% - DIVIDER_COL splits playfield (left) from panel (right).
cfg.NUM_ROWS    = 30;
cfg.NUM_COLS    = round(30 * 16 / 9);
cfg.DIVIDER_COL = round(0.75 * cfg.NUM_COLS);
cfg.PLAYER_ROW  = cfg.NUM_ROWS - 3;      % near the bottom, as Lab 1 Part 7 shows
cfg.PANEL_COL0  = cfg.DIVIDER_COL + 2;   % first column text may be written to

% ---- Sprite sheet ------------------------------------------------------
% - retro_pack.png is a 32 x 32 grid of 16 x 16 sprites.
% - Sprite id = row * SHEET_COLS + col + 1, zero-based row and col.
cfg.SHEET_FILE = 'resources/retro_pack.png';
cfg.SPRITE_W   = 16;
cfg.SPRITE_H   = 16;
cfg.SHEET_COLS = 32;
cfg.BG_COLOR   = [45, 45, 45];

% ---- Zoom --------------------------------------------------------------
% - Compare each screen dimension against its OWN scene dimension, then
%   take the smaller ratio. The old formula compared min(screen) against
%   max(scene) and floored to 0 on every normal display.
% - TODO: compute from get(0,'ScreenSize') using the rule above.
cfg.ZOOM = 2;

% ---- Sprite ids --------------------------------------------------------
% - SPR holds single tiles. SHAPE holds multi-tile layouts.
cfg.SPR.blank       = 1;
cfg.SPR.wall        = 555;
cfg.SPR.bulletUp    = 12 * cfg.SHEET_COLS + 13;
cfg.SPR.bulletDown  = 12 * cfg.SHEET_COLS + 13;   % TODO: pick a distinct tile
cfg.SPR.ocean       = 1;                          % TODO: pick a water tile

% ---- Font --------------------------------------------------------------
% - Character tiles found in the sheet. drawText maps chars to these.
% - There is no +, -, = or / anywhere in retro_pack.png. Either add four
%   glyphs to a copy of the sheet or overlay MATLAB text() for equations.
cfg.FONT.digit0 = 948;    % '0'..'9' are 948..957
cfg.FONT.alphaA = 980;    % 'A'..'M' are 980..992
cfg.FONT.alphaN = 1012;   % 'N'..'Z' are 1012..1024
cfg.FONT.colon  = 958;
cfg.FONT.dot    = 959;
cfg.FONT.pct    = 960;
cfg.FONT.bang   = 820;
cfg.FONT.quest  = 822;
cfg.FONT.cross  = 825;
cfg.FONT.space  = 1;

% ---- Entity shapes -----------------------------------------------------
% - A shape is a small matrix of sprite ids. 0 means "no tile here".
% - The anchor of an entity is its TOP-LEFT cell, always, for every entity.
% - HITBOX is a second matrix the same size: 1 where a hit counts. Keep it
%   smaller than SHAPE so wingtips forgive, as 1942 does.
cfg.SHAPE.player  = 243;   % TODO: e.g. [0 p 0; p p p; 0 p 0] with p = player tile, 1x1 for now
cfg.HITBOX.player = 1;    % same size as shape for now
cfg.SHAPE.enemy   = [];
cfg.HITBOX.enemy  = [];
cfg.SHAPE.boss    = [];
cfg.HITBOX.boss   = [];

% ---- Speeds (tiles per frame, doubles) ---------------------------------
% - Positions are doubles. Only cellsOf rounds. That is how a 0.4 bullet
%   and a 0.15 plane can share one grid.
cfg.SPEED.playerStep  = 1;
cfg.SPEED.bulletUp    = 0.8;
cfg.SPEED.bulletDown  = 0.4;
cfg.SPEED.enemyDrift  = 0.15;

% ---- Cadences (frames; used as mod(frameCount, n) == 0) ----------------
% - One integer counter drives all of these. No separate timers.
cfg.CADENCE.fire     = 8;
cfg.CADENCE.spawn    = 45;
cfg.CADENCE.bgScroll = 6;
cfg.CADENCE.tick     = 20;   % one second of question timer at 20 fps

% ---- Rules -------------------------------------------------------------
cfg.FRAME_SECONDS = 0.05;
cfg.START_HP      = 3;
cfg.START_SHIELD  = 0;
cfg.MAX_SHIELD    = 3;
cfg.INVULN_FRAMES = 20;   % after a hit, so one overlap is not three hits
cfg.BAND_LEN      = 5;    % questions per concept band
cfg.TIME_START    = 20;   % seconds on the timer at band 1
cfg.TIME_FLOOR    = 8;    % never tighter than this
cfg.MISS_REVIEW   = 3;    % consecutive misses before the review appears
end
