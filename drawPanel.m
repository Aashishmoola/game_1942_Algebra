function [bg, fg] = drawPanel(bg, fg, game, cfg)
% DRAWPANEL  Paint the right-hand panel, and any full-screen state over it.
%
% INPUT
%   - bg   : grid from renderFrame
%   - fg   : grid from renderFrame
%   - game : struct, READ ONLY     (see state.txt section 2)
%   - cfg  : struct of constants   (see state.txt section 1)
%
% OUTPUT
%   - bg, fg : the same grids with the panel and any screen drawn in
%
% WHAT THIS FILE MAY NOT DO
%   - No assignment into game.
%   - No call to drawScene.
%
% LOGIC
%   1. HUD, always drawn while playing, from cfg.PANEL_COL0 rightward
%      - HP      as repeated heart tiles, not a number: it is read at a glance
%      - SHIELD  likewise
%      - SCORE   and HIGH, right-aligned so the digits do not jump about
%      - LEVEL   and the band progress, e.g. 3/5
%      - All of it through drawText.
%   2. Question block, when game.quiz.active
%      - Visual hierarchy, which is the thing that stops the screen being
%        soup: the prompt and the timer are the biggest and sit highest,
%        nearest where the captain sprite will go. The HUD is secondary.
%      - The three options numbered 1, 2, 3 under the prompt.
%      - The timer as a bar that empties, not as a number counting down:
%        a bar reads as progress, a number reads as a threat.
%      - Colour carries meaning: the safe path green, incoming threat red.
%        The sheet has coloured variants of several tiles, so this costs
%        no new art.
%   3. Feedback line
%      - game.message for game.messageFrames frames, under the options.
%      - After a miss this is the worked solution, so give it room.
%   4. Full-screen states, drawn OVER both grids
%      - 'menu'     : title, 'PRESS ANY KEY', the controls in one line
%      - 'paused'   : one word, centred, everything else left visible
%      - 'gameover' : score, high score, 'PRESS ANY KEY'
%      - 'win'      : same, with the win line
%      - 'results'  : score, high score, concepts mastered, how to restart
%      - These are not a separate file. They are the same job as the panel,
%        text laid into a grid, and splitting them gains nothing.
%
% CONSTRAINTS
%   - The panel is cfg.NUM_COLS - cfg.DIVIDER_COL columns wide. At 16 px a
%     tile that is a real limit: count the characters before writing a line.
%   - Never write to a column left of cfg.DIVIDER_COL while playing. That
%     half belongs to renderFrame.

% TODO: implement
end
