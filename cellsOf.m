function cells = cellsOf(ent)
% CELLSOF  The grid cells an entity currently occupies.
%
% INPUT
%   - ent : struct with
%             .row   double, may be fractional, TOP-LEFT anchor
%             .col   double, may be fractional, TOP-LEFT anchor
%             .shape matrix of sprite ids, 0 where the entity has no tile
%
% OUTPUT
%   - cells : Nx2 double, integer [row col] per occupied cell, one row each
%
% LOGIC
%   - [r, c] = find(ent.shape ~= 0) gives the offsets of the filled cells,
%     one-based from the top-left of the shape.
%   - cells = [round(ent.row) + r - 1, round(ent.col) + c - 1].
%   - Return a 0x2 when the shape is empty, never [], so that intersect
%     and ismember still work on the result without a size check.
%
% WHY THIS IS ITS OWN FILE
%   - It is the only function both layers call: the logic layer uses it to
%     collide, the display layer uses it to stamp. Everything else that is
%     used in one place only is a local function inside its caller.
%   - It is also the ONLY place in the project that rounds. Positions are
%     stored as doubles so a bullet can move 0.8 tiles and a plane 0.15;
%     because every consumer goes through this one function, collision and
%     drawing can never disagree about where something is.
%
% USED BY
%   - updateWorld.m : clamping the player, and both collision passes
%   - renderFrame.m : stamping shapes into the foreground grid
%
% RELATED
%   - A hitbox is a second matrix the same size as .shape, with 1 where a
%     hit counts. Call this function with ent.shape swapped for the hitbox
%     to get the smaller set of cells; do not add a second code path here.


    [r, c] = find(ent.shape ~= 0); % Find the non-zero sprite ids pos, returning a col vector for the row index and col index resp
    cells = [round(ent.row) + r - 1, round(ent.col) + c -1]; % Rounds and gives board pos matrix, '-1' for 1 indexing; [N X 1, N X 1] -> N X 2
    cells = reshape(cells, [], 2); % Reshapes cells to N X 2, in edge cases
end
