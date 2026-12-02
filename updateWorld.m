function game = updateWorld(game, in, cfg)
% UPDATEWORLD  Advance the player, the bullets and the enemies by one frame.
%
% INPUT
%   - game : struct, state before this frame      (see state.txt section 2)
%   - in   : struct, this frame's input           (see state.txt section 3)
%   - cfg  : struct of constants                  (see state.txt section 1)
%
% OUTPUT
%   - game : the same struct with player, bullets and enemies advanced,
%            hp and shield reduced by any hits, and dead entities removed
%
% WHAT THIS FILE MAY NOT DO
%   - No drawing. No call to drawScene, no sprite placed into a grid.
%   - No change to game.state. It decides damage; main decides what
%     damage means (see endConditions in main.m).
%   - No reading of the keyboard. Use in, which main already built.
%
% LOGIC, in this order
%   1. Player movement
%      - in.left / in.right move player.col by cfg.SPEED.playerStep.
%      - If player.penalty > 0, decrement it and ignore movement this
%        frame. That is the wrong-answer penalty under the grid decision.
%      - Clamp on the ENTITY EXTENTS, not the anchor: the whole shape must
%        stay between column 2 and cfg.DIVIDER_COL - 1. Use cellsOf.
%      - Decrement player.invuln toward 0.
%   2. Player fire
%      - Only when in.fire AND mod(game.frameCount, cfg.CADENCE.fire) == 0.
%        That cooldown is what stops a held key spawning a wall of bullets.
%      - Append one bullet: row above the plane, col at its centre,
%        vr = -cfg.SPEED.bulletUp, owner 1, decoy false.
%   3. Move bullets  (vectorised, all of them at once)
%      - game.bullets.row = game.bullets.row + game.bullets.vr;
%      - Cull off-grid with a logical mask applied to EVERY field of the
%        struct, or the vectors fall out of step and nothing works again.
%   4. COLLISION PASS 1  - after bullets move, before enemies move
%      - See the local helper below.
%   5. Enemy spawning
%      - When mod(game.frameCount, cfg.CADENCE.spawn) == 0, append a wave.
%      - Spawn at row 2, random columns inside the playfield, pattern
%        chosen from 'dive' | 'sweep', phase 0, hp from the band.
%   6. Enemy movement and fire
%      - Loop the struct array. Each pattern reads and writes only its own
%        .row .col .phase.
%           dive  : row = row + cfg.SPEED.enemyDrift
%           sweep : row drifts down, col = col + sin(phase) step
%           hold  : boss only, stays on its row and tracks the player
%      - An enemy fires when game.frameCount >= enemies(i).fireAt, then
%        sets fireAt = frameCount + a per-pattern gap.
%      - Some shots are decoys (bullets.decoy = true) so that a wrong
%        answer is survivable rather than fatal.
%      - Cull enemies that leave the bottom of the grid.
%   7. COLLISION PASS 2  - after enemies move
%      - The same helper, called a second time. This is the tunneling fix:
%        a bullet rising one tile on the frame an enemy falls one tile
%        swaps places with it and never shares a cell, so one pass misses it.
%
% CONSTRAINTS
%   - Positions stay double. Do not round here. cellsOf rounds.
%   - Keep step 3 vectorised; do not loop the bullets.

% TODO: implement

    p = game.player;

    % Consider the edge of the shape instead of the anchor (top left)
    cells = cellsOf(p);
    left_edge_col = min(cells(:, 2));
    right_edge_col = max(cells(:, 2));
    
    if p.penalty > 0
        p.penalty = p.penalty - 1;  % no movement this frame
    else 
        p.col = p.col + cfg.SPEED.playerStep * (in.right - in.left); % Ensure that movement cancells out if both right and left arrow is pressed
    end


    % Bound player between left wall + 1 and right divider wall -1 , retain subunit precision
    left_offset = 2 - left_edge_col;
    right_offset = right_edge_col - (cfg.DIVIDER_COL - 1);
    p.col = p.col + max(0, left_offset);
    p.col = p.col - max(0, right_offset);

    p.invuln = max(0, p.invuln - 1);

    game.player = p;
end


function game = resolveHits(game, cfg)
% RESOLVEHITS  One collision pass over the current positions.
%
% INPUT / OUTPUT
%   - game : struct in, same struct out with hp, shield, score and the
%            bullet and enemy lists updated
%
% LOGIC
%   - Player bullets (owner 1) against each enemy:
%       hit when the bullet cell is in cellsOf(enemy) under the enemy's
%       hitbox; drop the bullet, enemies(i).hp = hp - 1, add score,
%       remove the enemy at hp 0.
%   - Enemy bullets (owner 2, decoy false) against the player:
%       only when game.player.invuln == 0.
%       shield > 0 -> shield = shield - 1, else hp = hp - 1.
%       Either way set invuln = cfg.INVULN_FRAMES and drop the bullet.
%   - Decoy bullets pass through the player and are dropped silently.
%   - Enemy bodies against the player: same damage path as an enemy bullet.
%
% CONSTRAINTS
%   - Called TWICE per frame by updateWorld. It must therefore be safe to
%     run on a state it has already cleaned: no double damage, which is
%     what invuln guarantees.
%   - Build one keep-mask per list and apply it once at the end, rather
%     than deleting inside the loop and invalidating the indices.

% TODO: implement
end
