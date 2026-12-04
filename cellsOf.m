function cells = cellsOf(ent)
% Returns the grid cells an entity currently occupies. Outputs Nx2 where each row is [row, col]

    % Find the non-zero sprite ids pos, returning a col vector for the row index and col index resp
    [r, c] = find(ent.shape ~= 0); 

    % Rounds and gives board pos matrix, '-1' for 1 indexing; [N X 1, N X 1] -> N X 2
    cells = [round(ent.row) + r - 1, round(ent.col) + c - 1]; 

    % Reshapes cells to N X 2, in edge cases (Bug)
    cells = reshape(cells, [], 2); 
end
